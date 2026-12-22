extends SceneTree

var failures := 0


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	var user_dir := OS.get_user_data_dir().simplify_path()
	if not (user_dir.begins_with("/tmp/") or user_dir.begins_with("/private/tmp/")):
		push_error("Refusing to test outside a temporary user:// directory: " + user_dir)
		quit(1)
		return
	if OS.has_environment("BT_COINS") or OS.get_environment("BT_SKIN") != "0":
		push_error("Run with BT_SKIN=0 and BT_COINS unset.")
		quit(1)
		return

	if _test_gameplay():
		print("Gameplay regression: PASS")
		quit(0)
	else:
		quit(1)


func _test_gameplay() -> bool:
	var game = load("res://main.tscn").instantiate()
	root.add_child(game)

	var zen = game.zen_world
	if zen._flowers.is_empty():
		push_error("Missing sakura joints.")
		return false
	var crown: Node3D = zen._flowers[0]
	var branch: Node3D = crown.get_parent()
	var start_branch := branch.rotation.z
	var start_crown := crown.rotation.z
	for player in zen._viewport.find_children("*", "AnimationPlayer", true, false):
		if player.is_playing():
			player.advance(1.0)
	if is_equal_approx(start_branch, branch.rotation.z) or is_equal_approx(start_crown, crown.rotation.z):
		push_error("Sakura branch or crown did not move after advancing all clips.")
		return false

	var initial: int = game.coins
	game._award_coins(6)
	_expect_coins("award", game.coins, initial + 6)
	game.coins = -1  # A no-op load must not pass the persistence check.
	game._load_coins()
	_expect_coins("immediate reload", game.coins, initial + 6)

	if not game.stones.is_empty():
		push_error("Expected an empty tower at startup.")
		return false
	game.coins = 100
	game._arm_boost("stabil", 40)
	_expect_coins("stabil on empty tower", game.coins, 100)

	game.coins = 100
	game._arm_boost("slow", 35)
	_expect_coins("first slow", game.coins, 65)
	if game.slow_until_ms <= Time.get_ticks_msec():
		push_error("First slow did not activate.")
		return false
	game._arm_boost("slow", 35)
	_expect_coins("repeat slow", game.coins, 65)

	if not game.has_method("_reward_placement"):
		push_error("Missing _reward_placement(height: int).")
		return false
	var before: int = game.coins
	game._reward_placement(10)
	_expect_coins("height 10", game.coins, before + 11)
	game.stable_score = 9
	game.stable_top_y = game.ground_top_y
	game._continue_game()
	if game.score != 9:
		push_error("Continue did not restore the previous height.")
		return false
	game._reward_placement(10)
	_expect_coins("repeat height 10", game.coins, before + 11)
	game._restart()
	before = game.coins
	game._reward_placement(10)
	_expect_coins("height 10 after restart", game.coins, before + 11)

	var stone := RigidBody2D.new()
	game.add_child(stone)
	stone.position = Vector2(game.base_x, game.ground_top_y - game.ssize.y * .5)
	stone.set_meta("placed", true)
	before = game.coins
	game._check_perfect(stone, null, 1)
	if not zen.feedback.visible or not zen.feedback.precise:
		push_error("Missing Zen perfect feedback.")
		return false
	game._check_perfect(stone, null, 1)
	_expect_coins("perfect paid once", game.coins, before + 5)
	stone.queue_free()
	game._restart()
	if zen.feedback.visible:
		push_error("Zen feedback persisted after restart.")
		return false
	return failures == 0


func _expect_coins(label: String, actual: int, expected: int) -> void:
	if actual != expected:
		failures += 1
		push_error("%s: expected %d coins, got %d" % [label, expected, actual])
