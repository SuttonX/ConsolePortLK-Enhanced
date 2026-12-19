# DualSense on WoW 3.3.5a

Use this layout with the [standard addon installation](../README.md#installation). L1 and R1 are configurable examples. The layout works independently of any server changes.

## Add the Steam Input template

On Linux, exit Steam fully and run from the repository root as the desktop user.

```bash
bash DualSense/SteamInput/install_wow_dualsense.sh
```

You can pass the Steam root as the first argument. The script checks native and Flatpak Steam paths, skips identical copies and refuses to replace conflicting templates. For a manual install, copy [the VDF](SteamInput/controller_ps5_wow_consoleportlk.vdf) into Steam's `controller_base/templates/` directory.

Start Steam and choose **WoW → Controller Layout → Browse Layouts → Templates → WoW 3.3.5 ConsolePortLK - DualSense → Apply Layout**. Launch the client through that Steam shortcut. Select PS5 with `/cp type` and use `/cp recalibrate` for a new layout.

| Control | Active Steam output | ConsolePort setting |
| --- | --- | --- |
| L1 | F7 | Action Button 4 |
| R1 | F8 | Targeting Functions → Target Nearest Enemy |
| L2 / R2 | Left Ctrl / Left Shift | Modifier 2 / Modifier 1 |
| Cross / Circle / Square / Triangle | F11 / F10 / F12 / F9 | Calibrate face buttons |
| D-pad up / right / down / left | F1 / F2 / F3 / F4 | Calibrate D-pad |
| Left stick / right stick | WASD / mouse | Movement / pointer |
| L3 / R3 | Left / right mouse click | Pointer buttons |
| Touchpad | Absolute mouse, left click | Pointer |

If Square takes a screenshot, move Steam's screenshot hotkey off F12 and check WoW's screenshot binding. The installer does not change global shortcuts.
