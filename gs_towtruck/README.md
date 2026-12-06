# gs_towtruck (gs_flatbed + gs_towrope)

Merged resource. Replaces BOTH `gs_flatbed` and `gs_towrope`. Remove or stop them, otherwise events and state bags are registered twice.

## Install
1. Delete or disable `gs_flatbed` and `gs_towrope` in server.cfg.
2. `ensure gs_towtruck`
3. To use the flatbed editor, grant the command to admins in server.cfg: `add_ace group.admin command.flatbededitor allow`

## Adding a new flatbed model
1. `config.lua` -> `Config.FlatBedModels`: add the model with the 3 bed states (raised / retracted / lowered). The flatbed editor can generate this block for you.
2. `config.js` -> `Config.TowVehicles`: add the same model with `{ default = rope point, lowered = rope point when the bed is lowered }`.
   The rope switches to `lowered` while the `bedLowered` state bag (set by the flatbed code) is true.
Both configs must contain the model (one is Lua, the other JS, so they cannot share a table).

## Flatbed editor (v1.2.0)
Developer tool to position the bed of a new flatbed model visually. Command: `/flatbededitor` (configurable in `Config.FlatbedEditorCommand`).
- Enter the flatbed model and the bed prop model. A test vehicle spawns in front of you.
- Choose the state to position (0 raised, 1 retracted, 2 lowered) from the menu. Adjust with the arrows, scroll for Z, `H` switches between MOVE, ROTATE and SPEED, hold Shift for fine steps.
- `E` saves the state, `Backspace` / `ESC` cancels the current adjustment.
- The config block is copied to the clipboard, paste it into `Config.FlatBedModels`.
- `Eliminar tudo` deletes the test vehicle and the bed.

## Winch mode (v1.2.0)
With a rope already attached to a vehicle, look at the tow vehicle with the target and choose **Use Winch** (works from outside the vehicle, no need to sit in it).
- Hold **Arrow Up** to pull (shorten the rope), **Arrow Down** to release (lengthen it, up to `Config.MaxRopeLength`).
- **Arrow Left / Right** steer the wheels of the towed vehicle.
- **E** removes the rope and attaches the towed vehicle to the flatbed bed (the bed must be present and not moving).
- **X** or the **Stop Winch** target option ends the mode and removes the rope.
- Walking further than `Config.Winch.MaxUseDistance`, entering a vehicle or detaching the rope manually ends the mode and keeps the rope.
- Needs `ox_target` or `qb-target`. Everything is configurable under `Config.Winch` and `Config.Locales` in `config.js`.
- If the wheels turn the wrong way, set `Config.Winch.InvertSteer = true`.

## Layout
- `flatbed/` Lua: bed movement, attach/detach vehicles, editor, ox_target / qb-target bridge
- `towrope/` JS: rope, winch (driver toggle + target winch mode in `cl_winch.js`), job check
- `stream/` bed model and ytyp
