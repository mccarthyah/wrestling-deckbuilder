extends SceneTree

# Run through tests/run.ps1 -CheckRuntime on Windows. Check the real listener
# and registry, then use the toolkit's in-process scene and input handlers.
var toolkit


func settle() -> void:
	for frame in 5:
		await process_frame
	if current_scene:
		print("Runtime scene ", current_scene.name, ", nodes ", get_node_count())


func press_button(prefix: String) -> bool:
	for button in current_scene.find_children("*", "Button", true, false):
		if not button.text.strip_edges().begins_with(prefix) or not button.is_visible_in_tree():
			continue
		var path := str(button.get_path())
		if button.disabled or toolkit._resolve_runtime_node(path) != button:
			break
		var result: Dictionary = toolkit._dispatch_click_node({"node_path": path})
		await settle()
		return result.get("pressed_emitted", false)
	push_error("Missing or inactive button: " + prefix)
	return false


func _init() -> void:
	await process_frame
	var sandbox := ProjectSettings.globalize_path("res://.godot/").simplify_path().path_join("testdata") + "/"
	if not ProjectSettings.globalize_path("user://").simplify_path().begins_with(sandbox):
		push_error("Runtime test requires an isolated user directory.")
		quit(1)
		return
	var paths = load("res://addons/godot_mcp_toolkit/registry/store/registry_paths.gd")
	toolkit = root.get_node_or_null("MCPRuntimeServer")
	if toolkit == null:
		toolkit = load("res://addons/godot_mcp_toolkit/runtime/mcp_runtime_server.gd").new()
		toolkit.name = "MCPRuntimeServer"
		root.add_child(toolkit)
	if toolkit._transport == null or not toolkit._transport.is_listening():
		push_error("Godot MCP runtime listener unavailable.")
		quit(1)
		return
	var port: int = toolkit._transport.get_bound_port()
	var entry = JSON.parse_string(FileAccess.get_file_as_string(paths.runtime_entry_file_path()))
	if not entry is Dictionary or entry.get("runtime_port") != port or entry.get("runtime_pid") != OS.get_process_id():
		push_error("MCP registry does not identify this running game.")
		quit(1)
		return
	print("Runtime listener and registry agree on port ", port)
	root.size = Vector2i(1280, 720)
	var gs = root.get_node("GameState")
	gs.muted = true
	if not OS.get_cmdline_user_args().has("resume"):
		gs.start_new_run(WrestlerData.get_playable_wrestlers()[0], 12340)
		gs.apply_match_win(EnemyData.get_enemy(gs.get_current_node().enemy_id), false)
		gs.advance_node()
		if not gs.checkpoint():
			push_error(gs.save_error)
			quit(1)
			return
		gs.reset_all()
	change_scene_to_file("res://scenes/main_menu.tscn")
	await settle()
	if not await press_button("CONTINUE CAREER") or gs.current_node_index != 1 or gs.matches_won != 1:
		push_error("First locker room checkpoint did not restore.")
		quit(1)
		return
	for action in ["ENTER LOCKER ROOM", "Study Tape", "Skip", "Go solo", "CONTINUE", "ENTER THE RING"]:
		if not await press_button(action):
			quit(1)
			return
	var match_scene = toolkit._resolve_runtime_node("/root/Match")
	if not match_scene or match_scene.bout.hand.size() != 5 or match_scene.bout.heat != gs.bonus_start_heat + 10:
		push_error("Match did not receive the expected opening hand and Study Tape bonus.")
		quit(1)
		return
	gs.reset_all()
	if not gs.load_checkpoint(true) or gs.current_node_index != 2 or gs.next_heat != 10:
		push_error("Second bout checkpoint was not persisted.")
		quit(1)
		return
	print("Runtime check complete")
	quit()
