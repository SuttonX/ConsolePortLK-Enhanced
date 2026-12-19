# DualSense on WoW 3.3.5a

[Български](README.bg.md) · [Back to the addon](../README.md)

Use **L1** for interaction and **R1** for enemy targeting. The Steam layout and the in-game guide work independently of the server patch. Only servers running the patched module understand `.iloot`. If your setup already works, keep your calibration and macro.

## 1. Install the client files

Back up `Interface/AddOns` and `WTF` with WoW closed. From this branch, copy these eight folders directly into `Interface/AddOns/`. Keep the other repository files outside the game.

| Core | Modules |
| --- | --- |
| ConsolePort | ConsolePortAdvanced, ConsolePortBar, ConsolePortHelp |
| ConsolePortLoader | ConsolePortKeyboard, ConsolePortUI_Loot, ConsolePortUI_Menu |

If upgrading from a different ConsolePort edition, see [migration notes](../README.md#installation) before mixing saved profiles. For the new guide, open **/cp help → Controller → DualSense**.

## 2. Add the Steam Input template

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

## 3. Configure L1

1. On a patched server, stand next to a fresh solo kill and type `.iloot` in chat. Check loot messages and bags. If the command is unknown, the server owner needs the [server steps](#server-installation).
2. In `/macro`, create a macro with just the line below. Preserve anything currently on **Action Button 4**, then place the macro there on the active bar.
3. In `/cp config`, set the unmodified L1 and R1 bindings in the table and save. Disable the Standard Interact override on L1 and Smart Interaction. Check that no other addon overrides F7.
4. Test with both triggers released. Try F7, then L1 near a quest giver and a fresh personal kill. Check R1 separately. If a form or stealth changes the bar, verify slot 4 on that page.

```text
.iloot
```

Each press uses the module's normal target selection. It can open NPC dialogue without a selected target or collect money and eligible items from **one nearby personal kill outside a group**. Inventory limits and loot permissions still apply. Use ordinary right-click for groups, including parties with bots. The original `.interact` remains available.

## L1 Context preview

[Upgrade the existing .iloot setup](CONTEXT.md) to interact with supported quest objects and preview the nearby action on L1. Remove this incremental patch before reversing the base patch.

## Silent Mode

To quiet the chat without rebuilding the server, close WoW and copy the optional [ConsolePortSilent](ConsolePortSilent) folder directly into `Interface/AddOns/`. Check that `Interface/AddOns/ConsolePortSilent/ConsolePortSilent.toc` exists. Start WoW and enable **ConsolePort Silent Mode** in the character selection screen's AddOns list. The filter starts on, with separate preferences for each character.

| Command | Effect |
| --- | --- |
| `/cpsilent` | Show the current setting |
| `/cpsilent off` | Show all interaction messages for troubleshooting |
| `/cpsilent on` | Hide routine messages again |

The filter recognizes the English empty-corpse confirmation, the no-target message with its radius, and the module's target announcements with distances. It leaves loot, money, dialogue, group restrictions, range errors and inventory warnings visible. It does not change server behavior, key bindings or other players' chat.

## Server installation

For server operators only. This [patch](AzerothCore/iloot-solo.patch) applies to [Talotan/mod-interact-key at b2d29f3](https://github.com/Talotan/mod-interact-key/tree/b2d29f330f09ef7213c715b42f4499f400904803). It targets AzerothCore with the [Playerbot branch](https://github.com/mod-playerbots/azerothcore-wotlk/tree/Playerbot). Install and enable that module first. Skip this step if `.iloot` already works.

From the repository root on the build host, adjust the core path if necessary. Review any local edits before applying the patch.

```bash
core="$HOME/azerothcore-wotlk"
module="$core/modules/mod-interact-key"
patchfile="$PWD/DualSense/AzerothCore/iloot-solo.patch"
git -C "$module" status --short
git -C "$module" apply --check "$patchfile" &&
  git -C "$module" apply "$patchfile" &&
  (cd "$core" && ./acore.sh compiler build)
```

After a successful build, restart worldserver gracefully using your usual process manager. No SQL changes are included. If the check fails, compare your module revision and local edits with the linked source. Never force the patch.

To undo the server change, restore the macro to `.interact` and use the same path variables.

```bash
git -C "$module" apply --reverse --check "$patchfile" &&
  git -C "$module" apply --reverse "$patchfile" &&
  (cd "$core" && ./acore.sh compiler build)
```

Restart worldserver after the rebuild. The separate server patch follows the [module's GPL v2 license](AzerothCore/LICENSE). The addon and Steam Input additions use the [project license](../LICENSE).
