extends Node

# The legacy coins.dat is an import source only. Never copy the combined
# balance back to it: another launch could mistake it for a second deposit.
signal changed
signal purchased(id: String, kind: String)

const CLAIM := "bt.wallet.legacy.v1"
const RECEIPT_FILE := "user://wallet_migration.json"
const PURCHASES := ["magnet", "slow", "stabil"]

var online := false
var pending_buy := ""
var _init_data := ""
var _api := ""
var _store
var _key := ""
var _pending: Array = []
var _sent: Array = []
var _balance := 0
var _busy := false
var _away := false
var _blurred := false
var _refresh_pending := false
var _timer := Timer.new()
var _retry_seconds := 1.0
var _leave_callback: JavaScriptObject
var _return_callback: JavaScriptObject
var _visibility_callback: JavaScriptObject
var _blur_callback: JavaScriptObject
var _online_callback: JavaScriptObject
var _http := HTTPRequest.new()
var _crypto := Crypto.new()


func open(legacy: int) -> bool:
	if not OS.has_feature("web"):
		return false
	var data = JavaScriptBridge.eval("window.Telegram?.WebApp?.initData || ''", true)
	if not data is String or data.is_empty():
		return false
	_init_data = data
	_api = JavaScriptBridge.eval("window.BT_API", true) + "/api/wallet"
	# Used for local storage partitioning only; the Worker verifies initData.
	var uid = JavaScriptBridge.eval("String(JSON.parse(new URLSearchParams(window.Telegram.WebApp.initData).get('user') || '{}').id || '')", true)
	if not uid is String or not uid.is_valid_int():
		return false
	_store = JavaScriptBridge.get_interface("localStorage")
	_key = "bt.wallet.v1." + uid
	var raw = _store.getItem(_key)
	if raw is String:
		var saved = JSON.parse_string(raw)
		if saved is Dictionary:
			_pending = saved.get("events", [])
			_balance = int(saved.get("balance", 0))

	# Keep the same receipt across failed requests and scene reloads.
	var receipt := _legacy_receipt(uid, legacy)
	if receipt.get("owner") == uid and receipt.get("amount", 0) > 0:
		if not _pending.any(func(e): return e.id == receipt.id):
			_pending.push_front({"id": receipt.id, "kind": "legacy", "amount": int(receipt.amount)})
	_save()
	return true


func _legacy_receipt(uid: String, amount: int) -> Dictionary:
	var raw = _store.getItem(CLAIM)
	if raw == null and FileAccess.file_exists(RECEIPT_FILE):
		raw = FileAccess.get_file_as_string(RECEIPT_FILE)
	if raw == null:
		if amount <= 0:
			return {}
		raw = JSON.stringify({"owner": uid, "id": _id(), "amount": amount})
		# Keep the original event ID alongside coins.dat. If localStorage
		# alone is cleared, the server will recognize the replay.
		var file := FileAccess.open(RECEIPT_FILE, FileAccess.WRITE)
		if file:
			file.store_string(raw)
	_store.setItem(CLAIM, raw)
	var receipt = JSON.parse_string(raw)
	return receipt if receipt is Dictionary else {}


func _ready() -> void:
	_timer.one_shot = true
	add_child(_timer)
	_timer.timeout.connect(_send)
	_http.timeout = 7
	add_child(_http)
	_http.request_completed.connect(_receive)
	_leave_callback = JavaScriptBridge.create_callback(_leave)
	_return_callback = JavaScriptBridge.create_callback(_resume)
	_visibility_callback = JavaScriptBridge.create_callback(_visibility_changed)
	_blur_callback = JavaScriptBridge.create_callback(func(_args): _blurred = true)
	_online_callback = JavaScriptBridge.create_callback(_reconnected)
	_listen(true)
	_send()


func _exit_tree() -> void:
	_listen(false)


func _listen(enable: bool) -> void:
	# Telegram can minimize a Mini App without hiding the browser document.
	var win = JavaScriptBridge.get_interface("window")
	var app = win.Telegram.WebApp
	if enable:
		win.addEventListener("pagehide", _leave_callback)
		win.addEventListener("pageshow", _return_callback)
		win.addEventListener("blur", _blur_callback)
		win.addEventListener("focus", _return_callback)
		win.addEventListener("online", _online_callback)
		win.document.addEventListener("visibilitychange", _visibility_callback)
		app.onEvent("deactivated", _leave_callback)
		app.onEvent("activated", _return_callback)
	else:
		win.removeEventListener("pagehide", _leave_callback)
		win.removeEventListener("pageshow", _return_callback)
		win.removeEventListener("blur", _blur_callback)
		win.removeEventListener("focus", _return_callback)
		win.removeEventListener("online", _online_callback)
		win.document.removeEventListener("visibilitychange", _visibility_callback)
		app.offEvent("deactivated", _leave_callback)
		app.offEvent("activated", _return_callback)


func _visibility_changed(args: Array) -> void:
	if JavaScriptBridge.get_interface("document").hidden:
		_leave(args)
	else:
		_resume(args)


func _leave(_args: Array) -> void:
	if _away:
		return
	_away = true
	_timer.stop()
	# This is best effort. The normal request still has to acknowledge the
	# same IDs on return. Never start a new boost purchase on page teardown.
	var events := []
	for e in _pending.slice(0, 32):
		if e.kind in PURCHASES:
			break
		events.append(e)
	if not events.is_empty():
		var body := JSON.stringify({"initData": _init_data, "events": events})
		JavaScriptBridge.get_interface("navigator").sendBeacon(_api, body)


func _resume(_args: Array) -> void:
	if not _away and not _blurred:
		return
	_away = false
	_blurred = false
	_refresh()


func _reconnected(_args: Array) -> void:
	if not _away and not online:
		_refresh()


func _refresh() -> void:
	if _busy:
		_refresh_pending = true
	else:
		_send()


func _id() -> String:
	return _crypto.generate_random_bytes(16).hex_encode()


func _save() -> void:
	_store.setItem(_key, JSON.stringify({"events": _pending, "balance": _balance}))


func shown_balance() -> int:
	var total := _balance
	for e in _pending:
		match e.kind:
			"legacy": total += int(e.amount)
			"perfect": total += 5
			"placement":
				var h := int(e.height)
				total += 1 + (h if h % 10 == 0 else 0)
	return total


func enqueue(kind: String, height := 0) -> void:
	var e := {"id": _id(), "kind": kind}
	if kind == "placement":
		e.height = height
	elif kind in PURCHASES:
		pending_buy = e.id
	_pending.append(e)
	_save()
	changed.emit()
	if not _busy and not _away and (online or _timer.is_stopped()):
		# Give Perfect a chance to join the placement in the same request.
		_timer.start(0.4 if kind == "placement" else 0.01)


func _send() -> void:
	if _busy or _away:
		return
	_timer.stop()
	_refresh_pending = false
	_sent = _pending.slice(0, 32)
	var body := JSON.stringify({"initData": _init_data, "events": _sent})
	_busy = true
	if _http.request(_api, ["Content-Type: application/json"], HTTPClient.METHOD_POST, body) != OK:
		_failed()


func _failed() -> void:
	_busy = false
	online = false
	pending_buy = ""
	# A failed initial read gets one retry. Only outstanding writes keep retrying.
	if not _away and (_refresh_pending or not _pending.is_empty() or _retry_seconds == 1.0):
		_timer.start(_retry_seconds)
		_retry_seconds = minf(_retry_seconds * 2.0, 60.0)
	changed.emit()


func _receive(result: int, code: int, _headers: PackedStringArray, body: PackedByteArray) -> void:
	if result != HTTPRequest.RESULT_SUCCESS or code != 200:
		_failed()
		return
	var reply = JSON.parse_string(body.get_string_from_utf8())
	if not reply is Dictionary or not reply.get("results") is Array or reply.results.size() != _sent.size() or not reply.has("balance"):
		_failed()
		return
	for i in _sent.size():
		if reply.results[i].get("id") != _sent[i].id or not reply.results[i].get("accepted") is bool:
			_failed()
			return

	_balance = int(reply.balance)
	_pending = _pending.slice(_sent.size())
	for i in _sent.size():
		var e: Dictionary = _sent[i]
		if e.kind == "legacy":
			_store.setItem(CLAIM, "{}")
		if e.kind in PURCHASES:
			if reply.results[i].accepted:
				# Do not activate a stale boost after a reload or timeout.
				if pending_buy == e.id:
					purchased.emit(e.id, e.kind)
				if pending_buy != e.id:
					_pending.append({"id": _id(), "kind": "refund", "purchase": e.id})
			if pending_buy == e.id:
				pending_buy = ""
	_save()
	_busy = false
	online = true
	_retry_seconds = 1.0
	if not _away and (_refresh_pending or not _pending.is_empty()):
		_timer.start(0.01)
	changed.emit()
