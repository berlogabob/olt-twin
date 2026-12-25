extends SceneTree
## Checks the scene against the data: which places have a 3D node and which are missing.
## Run: godot --headless --path . -s tests/check.gd
## Uses data/twin.json when it is there, otherwise the sample. Fails when a place inside a
## modelled place has no node, or when a node is named like a code that is no place.
## Writes data/scene_codes.txt: every node named like a code, as a chain (LEJ/STORE/ARM1/A2).


func _init() -> void:
	var real := "res://data/twin.json"
	var use_real := FileAccess.file_exists(real)
	var data := TwinData.load_file(real if use_real else "res://data/sample_twin.json")
	var scene: Node = load("res://scenes/main.tscn").instantiate()
	var nodes := TwinPlaces.index(scene, data.places)
	var missing := TwinPlaces.missing(data.places, nodes)
	print("%d of %d places have a 3D node." % [nodes.size(), data.places.size()])
	for code in missing:
		print("  no node: %s (%s)" % [code, data.path_of(code)])
	var unknown := TwinPlaces.unknown(scene, data.places)
	for name in unknown:
		print("  no place: node %s" % name)
	var chains := TwinPlaces.chains(scene)
	chains.sort()
	var file := FileAccess.open("res://data/scene_codes.txt", FileAccess.WRITE)
	file.store_string("\n".join(chains) + "\n")
	file.close()
	var failed := false
	if use_real:
		failed = not missing.is_empty() or not unknown.is_empty()
	else:
		failed = missing != ["ARM9"] or not unknown.is_empty() or chains.size() != 16 or not nodes.has("ARM1-A2") \
				or String(nodes["ARM2-B2"].get_parent().name) != "ARM2" or data.find("hdmi").size() != 2 or data.total("ARM1") != 23 or data.path_of("ARM1-A2") != "Tech Lab (zone) > Main storage > Cabinet 1 > Cabinet 1, cell A2"
	scene.free()
	print("FAILED" if failed else "OK")
	quit(1 if failed else 0)
