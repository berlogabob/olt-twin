extends SceneTree
## Rebuilds the lab rooms from data/plan.json:
##   godot --headless --path . -s tools/build_plan.gd
## Writes scenes/rooms/lab_shell.tscn and docs/measure.md (what is still an estimate).


func _init() -> void:
	var plan := LabPlan.load_plan()
	var shell := plan.build()
	_own(shell, shell)
	var packed := PackedScene.new()
	packed.pack(shell)
	ResourceSaver.save(packed, "res://scenes/rooms/lab_shell.tscn")
	var lines := ["# What to measure", "",
			"Made by `tools/build_plan.gd` from `data/plan.json`. The number is the one on the plan picture (`tools/plan_picture.gd`).",
			"Type each real size into `data/plan.json`, set `measured` to `true`, and build again.", "",
			"| No | Size | Now (m) | State |", "|---|---|---|---|"]
	var left := 0
	for i in plan.order.size():
		var entry: Dictionary = plan.info[plan.order[i]]
		if not entry["measured"]:
			left += 1
		lines.append("| %d | %s | %s | %s |" % [i + 1, entry["what"], str(entry["m"]), "measured" if entry["measured"] else "estimate"])
	lines.append("")
	lines.append("Also count the cabinets in the Tech Lab row (`counts.lab_cabinets`, now %d)." % int(plan.counts.get("lab_cabinets", 5)))
	var file := FileAccess.open("res://docs/measure.md", FileAccess.WRITE)
	file.store_string("\n".join(lines) + "\n")
	file.close()
	print("Built scenes/rooms/lab_shell.tscn. %d of %d sizes are still estimates (docs/measure.md)." % [left, plan.order.size()])
	shell.free()
	quit()


func _own(node: Node, owner: Node) -> void:
	for child in node.get_children():
		child.owner = owner
		_own(child, owner)
