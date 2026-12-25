class_name TwinPlaces
extends RefCounted
## Matches 3D nodes to place codes.
##
## The rule: a node is a place when its name is a place code, or when the code of the
## nearest place above it, a dash and its name make a place code. So a cabinet scene
## with cells named A1, A2, B1 placed in the room as ARM1 gives ARM1-A1, ARM1-A2, ARM1-B1,
## and the same cabinet placed again as ARM2 gives ARM2-A1 and so on.


## Returns code -> Node for every place found under root.
static func index(root: Node, codes: Dictionary) -> Dictionary:
	var found := {}
	_walk(root, "", codes, found)
	return found


static func _walk(node: Node, above: String, codes: Dictionary, found: Dictionary) -> void:
	var own := String(node.name)
	var code := ""
	if above != "" and codes.has(above + "-" + own):
		code = above + "-" + own
	elif codes.has(own):
		code = own
	if code != "" and not found.has(code):
		found[code] = node
		above = code
	for child in node.get_children():
		_walk(child, above, codes, found)


## Codes in the data that have no node, limited to places inside a modelled place.
static func missing(codes: Dictionary, found: Dictionary) -> Array:
	var out := []
	for code in codes:
		if not found.has(code) and found.has(codes[code].get("parent")):
			out.append(code)
	out.sort()
	return out


## Every visible 3D part of a place.
static func parts(node: Node) -> Array:
	var out := []
	if node is GeometryInstance3D:
		out.append(node)
	for child in node.get_children():
		out.append_array(parts(child))
	return out


## True for a cell volume: a mesh whose material is named "slot" (in Blender or Godot).
## The twin hides it until the cell is highlighted.
static func is_slot(part: Node) -> bool:
	if part is MeshInstance3D and part.mesh != null and part.mesh.get_surface_count() > 0:
		var material: Material = part.get_active_material(0)
		return material != null and material.resource_name.to_lower().begins_with("slot")
	return false
