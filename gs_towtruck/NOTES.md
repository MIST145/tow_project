# NOTES - Tow point editor

## Files changed
- `flatbed/client/cl_towpoint_editor.lua` (new, client). Loaded automatically by the existing `flatbed/client/cl_*.lua` glob in `fxmanifest.lua`, so the manifest is unchanged.
- `config.lua`: added `Config.TowPointEditorCommand = 'gsropeeditor'`.

## What it does
Command `/gsropeeditor` (name configurable in `Config.TowPointEditorCommand`). Same availability as `/gseditor`: no ACE restriction. To restrict it, change the last argument of `RegisterCommand` at the bottom of the file to `true` and grant `add_ace group.admin command.gsropeeditor allow`.

1. A laser starts from the camera. Green means a valid target, red means invalid. `E` selects, `Backspace` cancels. A valid target is a networked vehicle within 30 m whose model exists in `Config.FlatBedModels`.
2. A menu opens, titled with the model name, with a read-only `Model` row and two options: `default` and `lowered`.
3. Selecting an option closes the menu and moves the bed with the existing logic (`OriginRaiseFlatbed` / `OriginLowerFlatbed`, which end up in `RaiseFlatbed` / `LowerFlatbed` in `cl_main.lua`).
   - `default`: bed raised (state 0). If it is already raised nothing moves.
   - `lowered`: bed goes to state 2 of that model in `Config.FlatBedModels`.
   The editor waits until `bedMoving` is false and `bedLowered` matches the target before continuing (20 s timeout).
4. The laser starts again, in the style of `StartEntityOffsetMode()` (line + sphere on the hit point). `E` captures the point as `GetOffsetFromEntityGivenWorldCoords(vehicle, hit)`, which is the inverse of the `GetOffsetFromEntityInWorldCoords(vehicle, x, y, z)` call that `towrope/client/cl_main.js` uses with `Config.TowVehicles`. `Backspace` returns to the menu without saving.
5. The menu reopens with the captured values shown on that option. Repeat for the other position. Any option can be redone.
6. When both positions are set, `COPY` appears. It prints the line to the console and copies it to the clipboard:
   `[GetHashKey('flatbed')]: { default: [0.0, 0.9, 0.6], lowered: [0.0, -3.5, 0.8] },`
   Values are rounded to 4 decimals with trailing zeros trimmed (at least one decimal kept).

## Behaviour to know
- The selected vehicle must already be in `Config.FlatBedModels`. Models that only exist in `Config.TowVehicles` with a fixed `[x, y, z]` (kamacho, mesa3, slamtruck) are rejected because they have no bed to move.
- If the vehicle has no bed yet, the editor asks the server for one with the existing `gs_flatbed:CreateBedEntity` event (the same one `cl_main.lua` uses when a player sits in a flatbed) and waits up to 12 s.
- If a rope is attached to the flatbed, `IsFlatbedUsingRope` shows its usual notification and the bed is not moved.
- The bed is left in the last position chosen. Use the target options to raise it again.
- The model name comes from `GetDisplayNameFromVehicleModel`, accepted only when `joaat(name)` equals the vehicle hash. Otherwise an input dialog asks for the spawn name and validates it the same way.

## Findings in the reference resource (not changed)
- `mist_bonepicker/cl_main.lua`, `startLaserMode`: `GetShapeTestResult` returns `(status, hit, endCoords, surfaceNormal, entityHit)`. The code reads the second value as `hitCoords`, so it receives the boolean `hit`, and `DrawLine` fails when the ray hits something. `RayCastGamePlayCamera` in `offset_menu.lua` reads the values correctly and was used as the base for the new laser.
- `mist_bonepicker/offset_menu.lua`, `StartEntityOffsetMode`: prints the entity id every frame (`print('^3[ENTITY ID]^7: ' ..)`). That line was not copied.

## Existing issues in gs_towtruck (not changed)
- The server events in `flatbed/server/sv_main.lua` (`CreateBedEntity`, `DeleteBedEntity`, `LowerFlatbed`, `RaiseFlatbed`, `AttachVehicle`, `DetachVehicle`) do not check who is calling them. The editor reuses `CreateBedEntity`, `LowerFlatbed` and `RaiseFlatbed` exactly as the target options do.
- `README.md` mentions `/flatbededitor` and `command.flatbededitor`, but `config.lua` registers `gseditor` and the command is not restricted.

## Validation done
- `cl_towpoint_editor.lua` parses with a Lua interpreter (no CfxLua-only syntax in the new file).
- `COPY` output tested against the requested format and produced the exact example line.
- Number formatting tested for 0.0, negative values, values with more than 4 decimals and values that round to zero.
- `manifest.py` reports OK. `audit.py` reports one finding in the new file (`Wait(0)` in the laser loop, needed for drawing and input, and it ends on select/cancel).
- Not tested in game: FXServer is not available here. Native signatures were checked against the offline catalogue only (the online lookup needs network access).
