# OpenLabTwin 3D

The 3D twin of the Tech Lab storage, made in Godot. It shows where an item lies: type an item and its cell lights up, or click a cell and read what is inside. The data comes from [openlabtwin](https://github.com/berlogabob/openlabtwin); this repository holds only the 3D side.

Runs today with a demo cabinet and made-up data. Replace the demo with your models step by step.

## Start

1. Install [Godot 4.8](https://godotengine.org/download) (standard build, not .NET), Blender, and Git LFS (`brew install git-lfs`, then `git lfs install` once per machine).
2. Clone, open the folder in Godot, press Play.
3. Check from a terminal: `godot --headless --path . -s tests/check.gd` lists the places that have no 3D node yet and the nodes whose code is no place. It also rewrites `data/scene_codes.txt`, the list of all codes in the scene; commit it with the scene.

## Folders

| Folder | What goes in | Rule |
|---|---|---|
| `source/` | Blender files (`.blend`), floor plans, reference photos | Godot ignores it (`.gdignore`). `source/lab`, `source/campus`, `source/furniture`, `source/reference` |
| `models/` | Exported `.glb`, one file per thing | `models/rooms` (lab shell, campus floor), `models/furniture` (cabinet, rack, table), `models/props` (boxes, small things) |
| `textures/`, `materials/` | Shared pictures and Godot materials | Keep textures small (1024 px is plenty here) |
| `scenes/` | Godot scenes | `scenes/storage` one scene per furniture type, `scenes/rooms` one per room, `scenes/campus` the floor, `scenes/main.tscn` the app |
| `scripts/` | GDScript | |
| `data/` | `plan.json` (room sizes), `sample_twin.json` (made up, in git), `twin.json` (real, never in git) | |
| `tests/` | `check.gd` | |
| `tools/` | `build_plan.gd`, `plan_picture.gd` | Run from a terminal |
| `docs/` | `measure.md` | Written by `build_plan.gd` |

Names: lower case with underscores for files and folders (`cabinet_2door.blend`, `cabinet_2door.glb`, `cabinet_2door.tscn`). Capitals only for place codes on nodes.

## The lab plan comes from numbers

The rooms (Tech Lab, technician room, main storage, Physical Computing) are built by code from `data/plan.json`. Every size is one line there, marked as an estimate until you measure it.

1. Open [docs/measure.md](docs/measure.md): the list of what to measure, with numbers.
2. `godot --path . --resolution 2200x720 -s tools/plan_picture.gd` saves `build/plan.png`, the plan from above with the same numbers (orange = estimate, green = measured).
3. Type a real size into `data/plan.json`, set `"measured": true`.
4. `godot --headless --path . -s tools/build_plan.gd` rebuilds `scenes/rooms/lab_shell.tscn` and the list.

Where the rooms sit is in `scripts/lab_plan.gd`. The furniture there is plain boxes; your models replace them in `scenes/rooms/lab.tscn`, which holds the shell plus everything placed by hand.

## How a shelf cell is linked to an item

There is one rule, and nothing to register by hand:

> A node is a place when its name is a place code from OpenLabTwin. Inside a place, a child needs only the last part of its code.

So the cabinet with code `ARM1` is a node named `ARM1`. Its cell `ARM1-A2` is a child named `A2`. You model a cabinet type once, with cells `A1`, `A2`, `B1`…, and place it in the room several times as `ARM1`, `ARM2`, `ARM3`: every cell gets its full code by itself. Codes that exist already, such as `ARM1-L-S2` (cabinet, left door, shelf 2), work the same way: `ARM1` > `L` > `S2`.

The item side stays in OpenLabTwin. A movement puts an item in a place; the twin reads "place code, item, quantity" and lights the node with that code. If a place has no node yet, its nearest modelled parent lights up instead (the cabinet, then the room).

Cell codes: a letter for the column from the left, a number for the row from the top, `A1` top left (the same rule as the video wall). Each cell must exist as a place in the office app (Places) with that code before items can be put in it.

Four things to know:

- Capitals, digits and dashes are for place codes only. Every other node gets a name with a small letter in it (`Body`, `Shelf1`, `Floor`), and the check then tells you about a code that is misspelt or not in the office yet.
- A cell is a simple box that fills the cell's space, as an object named `A2` with a material named `slot`. The twin hides slot boxes and shows them only when lit. A place without a slot box (a plastic box, a whole cabinet) lights up as it is.
- Godot reads some name endings as commands, so a node name must not end in `-col`, `-convcol`, `-colonly`, `-convcolonly`, `-occ`, `-occonly`, `-navmesh`, `-vehicle`, `-wheel`, `-rigid`, `-noimp`, `-loop` or `-cycle` (capitals too).
- Blender renames a second object with the same name to `A2.001`. Keep each cabinet type in its own `.blend` or collection so names stay clean.

## From Blender to Godot

1. Model in metres, real sizes. Put the origin on the floor at the middle of the front edge, so furniture snaps to walls. Apply scale and rotation (Ctrl+A) before export.
2. Save the `.blend` in `source/…`.
3. Export `File > Export > glTF 2.0`, format **glTF Binary (.glb)**, into `models/…` with the same file name. Turn on "Selected objects" or "Active collection" if the file holds more than one thing. Turn on backface culling on materials.
4. Godot imports it when its window gets focus. Make a scene from it in `scenes/storage` (right click the `.glb` > New Inherited Scene) only when you need to add things in Godot; otherwise drag the `.glb` straight into a room scene.
5. In the room scene, rename each placed cabinet to its place code.
6. Run the check.

Build order that keeps things small: furniture types first (one cabinet, one rack, one box), then the lab room as walls and floor with the furniture placed in Godot, then the campus floor as plain walls. Don't model every item; the twin lists them as text.

## Git

- Commit: everything except `.godot/` (cache). The `.import` and `.uid` files that Godot writes beside each asset **are** committed, and move together with their file. Move and rename files inside Godot's FileSystem dock, not in Finder, so links don't break.
- Large files (`.blend`, `.glb`, pictures) go to Git LFS by themselves through `.gitattributes`. GitHub gives 10 GB of LFS storage and 10 GB of download a month for free; every saved version of a `.blend` counts, so commit a model when a step is done, not every few minutes.
- Daily: `git pull`, work, run the check, `git add -A`, `git commit -m "Cabinet 1 cells"`, `git push`. Close Godot, or at least don't have scenes unsaved, while you pull or switch branch.
- Scenes are text (`.tscn`) but merge badly. One person or agent edits a scene at a time; code and data can change in parallel.
- Free disk space on the Mac: `git lfs prune` removes old local copies of large files (they stay on GitHub); the `.godot/` folder can be deleted at any time, Godot rebuilds it.
- Blender's backup files (`.blend1`) are ignored.

## Data file

The lab node writes `twin.json` from the storage data (openlabtwin `scripts/twin.py`) and serves it on the lab network. The twin takes its data from the first of these that exists:

1. The address in Project Settings > `twin/data_url`, or `-- --data-url=http://192.168.1.131/twin/twin.json` on the command line. It is read at start and every 5 minutes; if the node can't be reached the twin keeps what it shows.
2. `data/twin.json`, a copy you saved by hand.
3. `data/sample_twin.json`, made up.

```json
{
  "generated_at": "2026-12-25T12:00:00Z",
  "places": [{"code": "ARM1-A2", "name": "Cabinet 1, cell A2", "parent": "ARM1", "kind": "storage"}],
  "stock":  [{"place": "ARM1-A2", "item": 101, "name": "HDMI cable", "qty": 6}],
  "units":  [{"tag": "TL-0001", "item": 104, "name": "VR headset", "place": "ARM1-A2", "condition": "ok"}],
  "loans":  []
}
```

No names of people. Real storage data is for staff only, so `twin.json` is never committed and is served on the lab network only.

## Next

1. Start the twin feed on the lab node (openlabtwin `docs/edge-node.md`, "Twin feed") and set `twin/data_url`.
2. Your models: furniture types, the lab, then the campus first floor.
3. Web export served by the node, so the office app can link to a place (`?place=ARM1-A2`) and the video wall can show the twin.
