extends SceneTree
## Saves a picture of the plan from above, with a number at every size (orange = estimate,
## green = measured). Needs a window, so run it without --headless:
##   godot --path . --resolution 2200x720 -s tools/plan_picture.gd
## Writes build/plan.png. The numbers are explained in docs/measure.md.


func _init() -> void:
	var plan := LabPlan.load_plan()
	plan._material("wall").albedo_color = Color(0.15, 0.17, 0.2)
	var shell := plan.build()
	root.add_child(shell)
	shell.get_node("Walls").scale.y = 0.02  # low walls, so the doors show from above
	shell.get_node("Shaft").scale.y = 0.02
	for part in shell.get_node("Walls").find_children("Above*", "", true, false):
		part.visible = false
	for i in plan.order.size():
		var key: String = plan.order[i]
		if not plan.marks.has(key):
			continue
		var label := Label3D.new()
		label.text = str(i + 1)
		label.font_size = 40
		label.pixel_size = 0.01
		label.outline_size = 10
		label.no_depth_test = true
		label.modulate = Color(0.1, 0.55, 0.2) if plan.info[key]["measured"] else Color(0.9, 0.4, 0.0)
		label.rotation_degrees = Vector3(-90, 0, 0)
		label.position = Vector3(plan.marks[key].x, 4, plan.marks[key].y)
		root.add_child(label)
	var total := plan.s("tech_lab_length") + plan.s("block_length") + plan.s("phc_length")
	var width := plan.s("width")
	var camera := Camera3D.new()
	camera.projection = Camera3D.PROJECTION_ORTHOGONAL
	camera.keep_aspect = Camera3D.KEEP_WIDTH
	camera.size = total + 2.0
	camera.position = Vector3(total / 2, 30, width / 2)
	camera.rotation_degrees = Vector3(-90, 0, 0)
	root.add_child(camera)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-70, 20, 0)
	root.add_child(sun)
	var world := WorldEnvironment.new()
	world.environment = Environment.new()
	world.environment.background_mode = Environment.BG_COLOR
	world.environment.background_color = Color(1, 1, 1)
	world.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	world.environment.ambient_light_color = Color(1, 1, 1)
	world.environment.ambient_light_energy = 0.6
	root.add_child(world)
	for frame in 5:
		await process_frame
	DirAccess.make_dir_recursive_absolute("res://build")
	root.get_texture().get_image().save_png("res://build/plan.png")
	print("Saved build/plan.png")
	quit()
