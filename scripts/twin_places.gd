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


## True when a node name is written like a place code: capitals, digits and dashes only.
## Every other node (Body, Shelf1, Floor) is plain geometry.
static func looks_like_code(node: Node) -> bool:
	var regex := RegEx.create_from_string("^[A-Z0-9]+(-[A-Z0-9]+)*$")
	return regex.search(String(node.name)) != null


## Every node named like a code, as the chain of such names above it: "LEJ/STORE/ARM1/A2".
## This list needs no data, so it can be compared with the places table anywhere.
static func chains(node: Node, above := "") -> Array:
	var out := []
	if looks_like_code(node):
		above = String(node.name) if above == "" else above + "/" + String(node.name)
		out.append(above)
	for child in node.get_children():
		out.append_array(chains(child, above))
	return out


## Nodes named like a code that match no place in the data.
static func unknown(root: Node, codes: Dictionary) -> Array:
	var matched := {}
	var found := index(root, codes)
	for code in found:
		matched[found[code]] = true
	var out := []
	_unknown(root, root, matched, out)
	return out


static func _unknown(root: Node, node: Node, matched: Dictionary, out: Array) -> void:
	if looks_like_code(node) and not matched.has(node):
		out.append(String(root.get_path_to(node)))
	for child in node.get_children():
		_unknown(root, child, matched, out)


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
