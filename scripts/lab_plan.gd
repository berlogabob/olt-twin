class_name LabPlan
extends RefCounted
## Builds the lab rooms from the sizes in data/plan.json.
##
## The shape of the plan (which room is where) is in this file; every size is in plan.json.
## x runs along the building from the Tech Lab's end wall, z across it from the wall with
## the cabinet row. Rooms are named by their place codes (LEJ, LAB, BOOTH, STORE, PHC);
## everything else has a small letter in its name, so it is plain geometry.

const PLAN := "res://data/plan.json"

var sizes := {}  # key -> metres
var info := {}  # key -> {m, measured, what}
var counts := {}
var order := []  # keys in file order; position + 1 is the number on the plan picture
var marks := {}  # key -> Vector2 (x, z) where the picture shows the number
var root: Node3D
var _materials := {}


static func load_plan() -> LabPlan:
	var plan := LabPlan.new()
	var parsed: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(PLAN))
	plan.counts = parsed.get("counts", {})
	plan.info = parsed["sizes"]
	for key in plan.info:
		plan.order.append(key)
		plan.sizes[key] = float(plan.info[key]["m"])
	return plan


func s(key: String) -> float:
	return sizes[key]


func build() -> Node3D:
	var w := s("width")
	var lab := s("tech_lab_length")
	var block := s("block_length")
	var depth := s("block_depth")
	var total := lab + block + s("phc_length")
	var booth := s("booth_length")
	var inner := w - depth  # z of the block's wall on the passage side
	var shaft := w - s("shaft_depth")
	var small := s("small_door_width")
	var lab_door := lab - s("lab_door_from_block") - s("lab_door_width")
	var phc_door := lab + block + s("phc_door_from_block")

	root = Node3D.new()
	root.name = "LEJ"
	var tech := _room("LAB", "Tech Lab", 0, 0, lab, w)
	_room("BOOTH", "Technician", lab, inner, booth, depth)
	var store := _room("STORE", "Main storage", lab + booth, inner, block - booth, shaft - inner)
	_room("PHC", "Physical Computing", lab + block, 0, s("phc_length"), w)
	_box(root, "Passage", Vector3(block, 0.1, inner), Vector3(lab + block / 2, -0.05, inner / 2), "floor")
	_box(root, "Shaft", Vector3(block - booth, s("wall_height"), s("shaft_depth")),
			Vector3(lab + booth + (block - booth) / 2, s("wall_height") / 2, shaft + s("shaft_depth") / 2), "wall")

	var walls := Node3D.new()
	walls.name = "Walls"
	root.add_child(walls)
	var doors := [[lab_door, s("lab_door_width")], [phc_door, s("phc_door_width")]]
	_wall(walls, "LongWallCabinets", Vector2(0, 0), Vector2(total, 0), doors)
	_wall(walls, "LongWallBlock", Vector2(0, w), Vector2(total, w), doors)
	_wall(walls, "EndWallLab", Vector2(0, 0), Vector2(0, w), [])
	_wall(walls, "EndWallPhc", Vector2(total, 0), Vector2(total, w), [])
	_wall(walls, "BlockToLab", Vector2(lab, inner), Vector2(lab, w), [])
	_wall(walls, "BlockToPhc", Vector2(lab + block, inner), Vector2(lab + block, w), [])
	_wall(walls, "BlockToPassage", Vector2(lab, inner), Vector2(lab + block, inner),
			[[(booth - small) / 2, small], [booth + 0.3, small]])
	_wall(walls, "BoothToStorage", Vector2(lab + booth, inner), Vector2(lab + booth, shaft), [])

	# Tech Lab furniture, as plain boxes until the real models come.
	var cab_w := s("lab_cabinet_width")
	var cab_d := s("lab_cabinet_depth")
	var cab_h := s("lab_cabinet_height")
	for i in int(counts.get("lab_cabinets", 5)):
		var x := lab - s("lab_cabinets_from_block") - cab_w * (i + 0.5)
		_box(tech, "Cabinet%d" % (i + 1), Vector3(cab_w - 0.02, cab_h, cab_d), Vector3(x, cab_h / 2, cab_d / 2), "cabinet")
	var counter := s("counter_length")
	var counter_d := s("counter_depth")
	var counter_cab := s("counter_cabinet_length")
	_box(tech, "Counter", Vector3(counter - counter_cab, 0.9, counter_d),
			Vector3(lab - counter_cab - (counter - counter_cab) / 2, 0.45, w - counter_d / 2), "table")
	_box(tech, "CounterCabinet", Vector3(counter_cab, cab_h, counter_d), Vector3(lab - counter_cab / 2, cab_h / 2, w - counter_d / 2), "cabinet")
	_box(tech, "Board", Vector3(s("board_length"), 1.2, 0.05),
			Vector3(lab - s("board_from_block") - s("board_length") / 2, 1.5, 0.1), "board")
	var strip := s("end_strip_depth")
	_box(tech, "EndStrip", Vector3(strip, 0.04, w), Vector3(strip / 2, 0.02, w / 2), "table")
	_box(tech, "EndDesk", Vector3(0.5, 0.75, 1.25), Vector3(strip / 2, 0.4, w / 2), "cabinet")

	# Storage and technician room.
	var shelf := s("storage_shelf_depth")
	var store_len := block - booth
	_box(store, "ShelfLong", Vector3(store_len - 0.1, cab_h, shelf), Vector3(lab + booth + store_len / 2, cab_h / 2, shaft - shelf / 2), "cabinet")
	_box(store, "ShelfCorner", Vector3(0.9, cab_h, shelf), Vector3(lab + block - 0.5, cab_h / 2, inner + 0.2 + shelf / 2), "cabinet")
	var booth_cab := s("booth_cabinet_depth")
	_box(root.get_node("BOOTH"), "BoothCabinet", Vector3(booth - 0.1, cab_h, booth_cab), Vector3(lab + booth / 2, cab_h / 2, w - booth_cab / 2), "cabinet")

	marks = {
		"width": Vector2(2.5, w / 2), "tech_lab_length": Vector2(lab / 2, w / 2 + 1.2), "block_length": Vector2(lab + block / 2, w + 0.9),
		"block_depth": Vector2(lab + block + 0.5, inner + depth / 2), "phc_length": Vector2(lab + block + s("phc_length") / 2, w / 2 + 1.2),
		"booth_length": Vector2(lab + booth / 2, inner + 0.6), "shaft_depth": Vector2(lab + booth + store_len / 2, shaft + s("shaft_depth") / 2),
		"lab_door_from_block": Vector2(lab - s("lab_door_from_block") / 2, -0.8), "lab_door_width": Vector2(lab_door + s("lab_door_width") / 2, -0.8),
		"phc_door_from_block": Vector2(phc_door - 0.25, -0.8), "phc_door_width": Vector2(phc_door + s("phc_door_width") / 2 + 0.4, -0.8),
		"small_door_width": Vector2(lab + booth + 0.75, inner - 0.5),
		"lab_cabinets_from_block": Vector2(lab - s("lab_cabinets_from_block") / 2, 0.5), "lab_cabinet_width": Vector2(lab - s("lab_cabinets_from_block") - cab_w / 2, cab_d + 0.5),
		"lab_cabinet_depth": Vector2(lab - s("lab_cabinets_from_block") - cab_w * 2.5, cab_d + 0.5),
		"counter_length": Vector2(lab - counter / 2 - 1.0, w - counter_d - 0.5), "counter_depth": Vector2(lab - counter - 0.5, w - counter_d / 2),
		"counter_cabinet_length": Vector2(lab - counter_cab / 2, w - counter_d - 0.5),
		"board_from_block": Vector2(lab - s("board_from_block") + 0.6, 0.6), "board_length": Vector2(lab - s("board_from_block") - s("board_length") / 2, 0.6),
		"end_strip_depth": Vector2(strip / 2, w / 2 - 1.5), "storage_shelf_depth": Vector2(lab + booth + store_len / 2, shaft - shelf - 0.4),
		"booth_cabinet_depth": Vector2(lab + booth / 2, w - booth_cab - 0.5),
	}
	return root


func _material(kind: String) -> StandardMaterial3D:
	if not _materials.has(kind):
		var colors := {"floor": Color(0.62, 0.64, 0.67), "wall": Color(0.9, 0.9, 0.88), "cabinet": Color(0.78, 0.74, 0.66),
				"table": Color(0.55, 0.6, 0.66), "board": Color(0.97, 0.97, 0.97)}
		var material := StandardMaterial3D.new()
		material.resource_name = kind
		material.albedo_color = colors[kind]
		_materials[kind] = material
	return _materials[kind]


func _box(parent: Node, name: String, size: Vector3, at: Vector3, kind: String) -> MeshInstance3D:
	var node := MeshInstance3D.new()
	node.name = name
	var mesh := BoxMesh.new()
	mesh.size = size
	mesh.material = _material(kind)
	node.mesh = mesh
	node.position = at
	parent.add_child(node)
	return node


## A room is a place: a node named by its code, with a floor and its name written on it.
func _room(code: String, title: String, x: float, z: float, length: float, across: float) -> Node3D:
	var room := Node3D.new()
	room.name = code
	root.add_child(room)
	_box(room, "Floor", Vector3(length, 0.1, across), Vector3(x + length / 2, -0.05, z + across / 2), "floor")
	var label := Label3D.new()
	label.name = "Title"
	label.text = title
	label.pixel_size = 0.01
	label.font_size = 48 if length > 3 else 24
	label.modulate = Color(0.15, 0.2, 0.3)
	label.rotation_degrees = Vector3(-90, 0, 0)
	label.position = Vector3(x + length / 2, 0.03, z + across / 2)
	room.add_child(label)
	return room


## A wall from a to b (x, z), with door openings as [distance from a, width].
func _wall(parent: Node, name: String, a: Vector2, b: Vector2, openings: Array) -> void:
	var holder := Node3D.new()
	holder.name = name
	holder.position = Vector3(a.x, 0, a.y)
	holder.rotation.y = -(b - a).angle()
	parent.add_child(holder)
	var height := s("wall_height")
	var thick := s("wall_thickness")
	var door := s("door_height")
	var at := 0.0
	var n := 0
	for opening in openings:
		n += 1
		_box(holder, "Part%d" % n, Vector3(opening[0] - at, height, thick), Vector3((at + opening[0]) / 2, height / 2, 0), "wall")
		_box(holder, "Above%d" % n, Vector3(opening[1], height - door, thick), Vector3(opening[0] + opening[1] / 2, (height + door) / 2, 0), "wall")
		at = opening[0] + opening[1]
	_box(holder, "Part%d" % (n + 1), Vector3(a.distance_to(b) - at, height, thick), Vector3((at + a.distance_to(b)) / 2, height / 2, 0), "wall")
