extends Node3D
## The twin: loads the storage data, matches places to nodes, finds items and shows a place.

const REAL_DATA := "res://data/twin.json"
const SAMPLE_DATA := "res://data/sample_twin.json"

## Walls are cut at this height (metres) so you can look into the rooms. 0 keeps them whole.
@export var cut_walls_at := 1.1

var data: TwinData
var nodes := {}  # code -> Node
var lit := []  # codes highlighted now
var glow := StandardMaterial3D.new()

@onready var camera: Camera3D = $Camera
@onready var search: LineEdit = $Hud/Panel/Box/Search
@onready var info: Label = $Hud/Panel/Box/Info


func _ready() -> void:
	glow.albedo_color = Color(1.0, 0.72, 0.0, 0.55)
	glow.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	glow.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	if cut_walls_at > 0:
		for holder in find_children("Walls", "Node3D", true, false) + find_children("Shaft", "Node3D", true, false):
			for part in TwinPlaces.parts(holder):
				if part is MeshInstance3D and part.mesh is BoxMesh and part.mesh.size.y > cut_walls_at:
					part.scale.y = cut_walls_at / part.mesh.size.y
					part.position.y = cut_walls_at / 2 if part.position.y <= part.mesh.size.y / 2 + 0.01 else part.position.y
				if String(part.name).begins_with("Above"):
					part.visible = false
	data = TwinData.load_file(REAL_DATA if FileAccess.file_exists(REAL_DATA) else SAMPLE_DATA)
	nodes = TwinPlaces.index(self, data.places)
	for code in nodes:
		for part in TwinPlaces.parts(nodes[code]):
			if TwinPlaces.is_slot(part):
				part.visible = false
				part.set_meta("slot", true)
	var missing := TwinPlaces.missing(data.places, nodes)
	print("Twin: %d of %d places have a 3D node." % [nodes.size(), data.places.size()])
	if not missing.is_empty():
		print("No 3D node yet: ", ", ".join(missing))
	var unknown := TwinPlaces.unknown(self, data.places)
	if not unknown.is_empty():
		print("Node names that are no place code: ", ", ".join(unknown))
	search.text_changed.connect(_on_search)
	info.text = "Type an item, or click a place.\n%d places in 3D. Data: %s" % [nodes.size(), data.generated]


func _on_search(text: String) -> void:
	var codes := data.find(text)
	highlight(codes)
	if text.strip_edges().is_empty():
		info.text = ""
	elif codes.is_empty():
		info.text = "Nothing found."
	else:
		var lines := []
		for code in codes:
			lines.append("%s%s" % [data.path_of(code), "" if nodes.has(code) else " (not in 3D yet)"])
		info.text = "\n".join(lines)


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		var code := place_at(event.position)
		highlight([code] if code != "" else [])
		info.text = describe(code) if code != "" else ""


## Shows these places and nothing else. A place with no node lights its nearest modelled parent.
func highlight(codes: Array) -> void:
	for code in lit:
		_light(code, false)
	lit = []
	for code in codes:
		var at = code
		while at != null and not nodes.has(at) and data.places.has(at):
			at = data.places[at].get("parent")
		if at != null and nodes.has(at) and not lit.has(at):
			lit.append(at)
			_light(at, true)


func _light(code: String, on: bool) -> void:
	for part in TwinPlaces.parts(nodes[code]):
		if part.has_meta("slot"):
			part.visible = on
			part.material_override = glow if on else null
		else:
			part.material_overlay = glow if on else null


func describe(code: String) -> String:
	var lines := [data.path_of(code), "Code %s, %d units inside" % [code, data.total(code)]]
	for entry in data.contents.get(code, []):
		lines.append("  %d x %s %s" % [entry["qty"], entry["item"], entry["tag"]])
	return "\n".join(lines)


## The place under a screen point: the nearest one hit, then the deepest place inside it.
func place_at(screen: Vector2) -> String:
	var from := camera.project_ray_origin(screen)
	var dir := camera.project_ray_normal(screen)
	var hits := {}  # code -> distance
	for code in nodes:
		for part in TwinPlaces.parts(nodes[code]):
			var to_local: Transform3D = part.global_transform.affine_inverse()
			var hit = part.get_aabb().intersects_ray(to_local * from, to_local.basis * dir)
			if hit != null:
				var d: float = from.distance_to(part.global_transform * hit)
				if not hits.has(code) or d < hits[code]:
					hits[code] = d
	var best := ""
	for code in hits:
		if best == "" or hits[code] < hits[best]:
			best = code
	if best == "":
		return ""
	var deep: String = best
	for code in hits:
		if data.is_inside(code, best) and (data.depth(code) > data.depth(deep) or (data.depth(code) == data.depth(deep) and hits[code] < hits[deep])):
			deep = code
	return deep
