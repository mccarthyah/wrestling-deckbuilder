extends SceneTree

# Run externally against the exported PCK. No scripts from tests/ belong in it.
func _init() -> void:
	await process_frame
	if ProjectSettings.has_setting("autoload/MCPRuntimeServer") or root.has_node("MCPRuntimeServer"):
		push_error("Development runtime in release")
		quit(1)
		return
	var gs = root.get_node("GameState")
	gs.muted = true
	gs.save_path = "user://pack_test.json"
	change_scene_to_file(ProjectSettings.get_setting("application/run/main_scene"))
	for i in 5:
		await process_frame
	if current_scene == null or current_scene.name != "MainMenu" or root.get_node("CardDB").cards.is_empty():
		push_error("Pack failed to start")
		quit(1)
		return
	gs.start_new_run(WrestlerData.get_playable_wrestlers()[3], 163)
	gs.set_current_enemy("the_immortal")
	change_scene_to_file("res://scenes/match/match.tscn")
	for i in 5:
		await process_frame
	if current_scene._portraits.size() != 2 or current_scene.bout.hand.size() != 5:
		push_error("Missing match controls")
		quit(1)
		return
	for portrait in current_scene._portraits:
		if portrait.texture == null or portrait.texture.atlas == null:
			push_error("Missing packaged artwork")
			quit(1)
			return
	print("Pack smoke complete")
	quit()
