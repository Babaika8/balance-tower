extends Node

# The legacy coins.dat is an import source only. Never copy the combined
# balance back to it: another launch could mistake it for a second deposit.
signal changed
signal purchased(id: String, kind: String)

const POLL_MS := 6000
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
var _next := 0
var _busy := false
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
	_http.timeout = 7
	add_child(_http)
	_http.request_completed.connect(_receive)
	_send()


func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_FOCUS_IN:
		_next = 0


func _process(_delta: float) -> void:
	if not _busy and Time.get_ticks_msec() >= _next:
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
	if online:
		_next = Time.get_ticks_msec() + (400 if kind == "placement" else 0)


func _send() -> void:
	_sent = _pending.slice(0, 32)
	var body := JSON.stringify({"initData": _init_data, "events": _sent})
	_busy = true
	if _http.request(_api, ["Content-Type: application/json"], HTTPClient.METHOD_POST, body) != OK:
		_failed()


func _failed() -> void:
	_busy = false
	online = false
	pending_buy = ""
	_next = Time.get_ticks_msec() + POLL_MS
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
	_next = Time.get_ticks_msec() + (POLL_MS if _pending.is_empty() else 0)
	changed.emit()
