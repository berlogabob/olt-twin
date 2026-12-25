# What to measure

Made by `tools/build_plan.gd` from `data/plan.json`. The number is the one on the plan picture (`tools/plan_picture.gd`).
Type each real size into `data/plan.json`, set `measured` to `true`, and build again.

| No | Size | Now (m) | State |
|---|---|---|---|
| 1 | Inner width of the building, long wall to long wall | 7.0 | estimate |
| 2 | Tech Lab: end wall to the wall of the technician room | 14.0 | estimate |
| 3 | Technician room + storage block: length along the building | 4.5 | estimate |
| 4 | Block: depth from the long wall into the room (the rest is the free passage) | 5.0 | estimate |
| 5 | Physical Computing room: block wall to its end wall | 14.0 | estimate |
| 6 | Technician room: size along the building | 1.8 | estimate |
| 7 | Closed square beside the storage (crossed in the sketch): depth from the long wall | 1.8 | estimate |
| 8 | Ceiling height | 3.0 | estimate |
| 9 | Thickness of the inner walls | 0.15 | estimate |
| 10 | Door height | 2.1 | estimate |
| 11 | Tech Lab doors: from the block wall to the near edge of the door | 6.8 | estimate |
| 12 | Tech Lab doors: width (one on each long wall) | 1.8 | estimate |
| 13 | Physical Computing doors: from the block wall to the near edge of the door | 0.5 | estimate |
| 14 | Physical Computing doors: width (one on each long wall) | 1.5 | estimate |
| 15 | Doors of the technician room and of the storage | 0.9 | estimate |
| 16 | Tech Lab cabinet row: gap from the block wall to the first cabinet | 1.6 | estimate |
| 17 | Tech Lab cabinet row: width of one cabinet | 1.0 | estimate |
| 18 | Tech Lab cabinet row: depth | 0.6 | estimate |
| 19 | Tech Lab cabinet row: height | 2.0 | estimate |
| 20 | Tech Lab: long block on the other long wall, length from the block wall | 6.8 | estimate |
| 21 | Tech Lab: long block, depth | 0.9 | estimate |
| 22 | Tech Lab: hatched part of the long block, next to the block wall | 2.4 | estimate |
| 23 | Tech Lab: board on the cabinet wall, from the block wall to its near edge | 9.2 | estimate |
| 24 | Tech Lab: board, length | 3.1 | estimate |
| 25 | Tech Lab: strip at the end wall (the line across the room) | 0.95 | estimate |
| 26 | Storage: depth of the shelves | 0.6 | estimate |
| 27 | Technician room: depth of the cabinet on the long wall | 0.8 | estimate |

Also count the cabinets in the Tech Lab row (`counts.lab_cabinets`, now 5).
