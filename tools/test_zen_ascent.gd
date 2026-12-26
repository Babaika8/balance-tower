extends SceneTree

# Run with BT_SKIN=0 and an isolated user directory.
func _initialize() -> void:
	create_timer(10.0).timeout.connect(func(): quit(1))
	_check.call_deferred()


func _check() -> void:
	var game = load("res://main.tscn").instantiate()
	root.add_child(game)
	game.set_physics_process(false)
	game.set_process(false)
	var world = game.zen_world
	if not is_instance_valid(world):
		push_error("Zen scene missing")
		quit(1)
		return
	world.set_process(false)
	var ascent = world._ascent
	var samples := {
		99: ["coast"], 109: ["bamboo", "coast"], 121: ["bamboo"],
		138: ["village", "bamboo", "festival"], 150: ["village", "festival"],
		177: ["village", "festival"],
		197: ["autumn", "village", "festival"], 211: ["autumn"],
		230: ["snow", "autumn", "flakes"], 242: ["snow", "flakes"],
		256: ["heavens", "snow", "flakes"], 269: ["heavens"],
		283: ["heavens", "dragon"], 300: ["heavens", "dragon"],
		320: ["heavens", "dragon"], 0: [],
	}
	for level in samples:
		game.camera.position.y = game.start_cam_y - level * world.STONE_HEIGHT
		world._process(0.016)
		var active := []
		for scene in ascent._scenes:
			if scene.is_visible_in_tree():
				active.append(scene.get_script().resource_path.get_file().get_basename().trim_prefix("zen_"))
		if world._coast.is_visible_in_tree():
			active.append("coast")
		if ascent._festival.is_visible_in_tree():
			active.append("festival")
		if ascent._snowfall.is_visible_in_tree():
			active.append("flakes")
		if ascent._scenes[0]._dragon.is_visible_in_tree():
			active.append("dragon")
		if active != samples[level]:
			push_error("Height %s: expected %s, got %s" % [level, samples[level], active])
			quit(1)
			return
		if level == 283:
			var sky = ascent._scenes[0]
			if sky._dragon._head + 100 >= -sky.edge or sky._dragon.modulate.a < 1:
				push_error("Dragon must enter fully opaque from beyond the left edge")
				quit(1)
				return
	print("PASS: Zen transitions, finale and restart")
	quit(0)
