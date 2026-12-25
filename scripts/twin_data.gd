class_name TwinData
extends RefCounted
## The storage data the twin shows: places, and what lies in each place.
## Format: docs in README.md, "Data file".

var generated := ""
var stamp := ""  # changes when the data changed
var places := {}  # code -> {code, name, parent, kind}
var contents := {}  # code -> Array of {item, qty, tag}


static func load_file(path: String) -> TwinData:
	return from_text(FileAccess.get_file_as_string(path))


## Returns empty data (no places) when the text is not a twin file.
static func from_text(text: String) -> TwinData:
	var data := TwinData.new()
	var parsed = JSON.parse_string(text)
	if typeof(parsed) != TYPE_DICTIONARY or not parsed.has("places"):
		push_warning("Not a twin data file")
		return data
	data.stamp = str(parsed.get("stamp", parsed.get("generated_at", "")))
	data.generated = str(parsed.get("generated_at", ""))
	for place in parsed.get("places", []):
		if not place.has("name"):
			place["name"] = place["code"]
		data.places[place["code"]] = place
	for row in parsed.get("stock", []):
		data._add(row["place"], {"item": _label(row), "qty": int(row.get("qty", 1)), "tag": ""})
	for row in parsed.get("units", []):
		if row.get("place") != null:
			data._add(row["place"], {"item": _label(row), "qty": 1, "tag": str(row.get("tag", ""))})
	return data


static func _label(row: Dictionary) -> String:
	return str(row.get("name", row.get("item", "?")))


func _add(code: String, entry: Dictionary) -> void:
	if not contents.has(code):
		contents[code] = []
	contents[code].append(entry)


## Codes of the places that hold an item whose name or tag contains the text.
func find(text: String) -> Array:
	var found := []
	var needle := text.strip_edges().to_lower()
	if needle.is_empty():
		return found
	for code in contents:
		for entry in contents[code]:
			if needle in entry["item"].to_lower() or needle in entry["tag"].to_lower():
				found.append(code)
				break
	return found


## "Tech Lab > Main storage > Cabinet 1 > cell A2"
func path_of(code: String) -> String:
	var names := []
	var at = code
	while at != null and places.has(at) and names.size() < 20:
		names.push_front(places[at]["name"])
		at = places[at].get("parent")
	return " > ".join(names)


## Number of units in a place and in everything inside it.
func total(code: String) -> int:
	var sum := 0
	for entry in contents.get(code, []):
		sum += entry["qty"]
	for other in places:
		if places[other].get("parent") == code:
			sum += total(other)
	return sum


## How many places lie above this one.
func depth(code: String) -> int:
	var n := 0
	var at = places.get(code, {}).get("parent")
	while at != null and places.has(at) and n < 20:
		n += 1
		at = places[at].get("parent")
	return n


func is_inside(code: String, ancestor: String) -> bool:
	var at = places.get(code, {}).get("parent")
	var n := 0
	while at != null and n < 20:
		if at == ancestor:
			return true
		at = places.get(at, {}).get("parent")
		n += 1
	return false
