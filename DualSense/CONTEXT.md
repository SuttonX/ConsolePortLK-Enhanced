# L1 Context · 0.1.0 preview

[Български](#инсталация) · [Base setup](README.md) · [Server patch](AzerothCore/iloot-context.patch) · [Client addon](ConsolePortContext)

Use the existing one-line `.iloot` macro on Action Button 4. Approaching an eligible object only changes the preview. One unmodified L1 press asks the server to select and use one target. The server checks again at press time, so moving can change the result. The preview never sends a use command.

| L1 icon | Server reports |
| --- | --- |
| Scroll | A clickable quest objective or an eligible quest container |
| Bag | Personal solo loot |
| Book | Quest giver or conversation |
| Coin | Service NPC |
| Gear | Other usable game object |
| Weapon | Hostile targeting if enabled by the server |
| Original macro | No eligible target, modifier held or preview unavailable |

A valid selected NPC can win when `InteractKey.PreferCurrentTarget` is enabled. Otherwise personal loot comes first, then eligible quest objects, then NPCs, ordinary objects and optional hostiles. Nearest wins within a category. Clear your selection and face the object for a clean test. L1 respects `InteractKey.TargetHostile`. R1 and the original `.interact` are unchanged.

## Server upgrade

This is an **incremental** patch for [iloot-solo.patch](AzerothCore/iloot-solo.patch) on [Talotan/mod-interact-key b2d29f3](https://github.com/Talotan/mod-interact-key/tree/b2d29f330f09ef7213c715b42f4499f400904803). If starting from scratch, follow the [base server setup](README.md#server-installation) first. The API reference is [AzerothCore Playerbot](https://github.com/mod-playerbots/azerothcore-wotlk/tree/020e207d73eb66a1b69abce654df262aba905259). The server changes use the [module license](AzerothCore/LICENSE).

Copy the incremental patch to `$HOME/iloot-context.patch` on the build host. Review local edits and adjust paths. Build before restarting. No SQL changes.

```bash
core="$HOME/azerothcore-wotlk"
module="$core/modules/mod-interact-key"
patchfile="$HOME/iloot-context.patch"
git -C "$module" status --short
git -C "$module" apply --check "$patchfile" &&
  git -C "$module" apply "$patchfile" &&
  (cd "$core" && ./acore.sh compiler build)
```

If any step fails, stop and inspect the output. After a successful build, restart worldserver gracefully. The preview needs the normal addon channel (`AddonChannel = 1`). The macro can work without a preview.

To roll back the added functionality, use the same path variables and remove **only** the context patch. Rebuild, then restart worldserver after success.

```bash
git -C "$module" apply -R --check "$patchfile" &&
  git -C "$module" apply -R "$patchfile" &&
  (cd "$core" && ./acore.sh compiler build)
```

## Client and test

With WoW closed, copy [ConsolePortContext](ConsolePortContext) to `Interface/AddOns/ConsolePortContext`. Enable the addon and ConsolePortBar. Keep the macro body exactly `.iloot`. The overlay checks visible shoulder buttons for that macro and does not change saved bindings or action slots. Silent Mode is independent.

* Type `/cpl1` for the latest category and macro detection. `/cpl1 off` and `/cpl1 on` control the preview per character. If the status reads **waiting for server**, check the patched build and addon channel. If the button is missing, check the active bar, especially in stealth.
* Stand next to a clickable object needed for a current quest. Confirm no progression without pressing L1. Press once, allow any opening cast to complete, then verify the quest counter or normal loot window.
* Test a quest giver and one personal kill. Check that the normal icon returns with Ctrl or Shift and on moving away.
* The addon uses a self-whisper subscription, renewed every 20 seconds. The server scans subscribed players at most once per 350 ms, sends category changes and periodic heartbeats, and expires subscriptions after 45 seconds. The client clears stale icons after five seconds.
* Direct-use objects and objects with a core-selected opening spell use the usual worldserver handlers. Quest items used from bags, scripted sequences, special keys and profession requirements may still need manual input. No automatic quest acceptance, turn-in, item granting or group looting. Chest loot may require manual pickup.
* Local checks cover Lua behavior and simulated server selection and dispatch. On a Playerbot server with a DualSense, the build succeeded and the icon changed near corpses, NPCs and quest givers. Quest-object activation and pickup still need in-game verification.

## Инсталация

1. На сървъра с работеща `.iloot` постави само новия [iloot-context.patch](AzerothCore/iloot-context.patch) в домашната папка на потребителя, който компилира. Изпълни първия блок от [Server upgrade](#server-upgrade). Рестартирай worldserver само след успешна компилация. Вторият блок премахва новия пач при нужда.
2. Затвори WoW и копирай [ConsolePortContext](ConsolePortContext) в `Interface/AddOns/`. Остави L1 на Action Button 4 с единствен ред `.iloot`. Silent Mode и R1 остават без промяна.
3. Провери с `/cpl1`. При **waiting for server** провери обновения worldserver и `AddonChannel = 1`. При **button: not found** провери активната лента и макрото. С `/cpl1 off` и `/cpl1 on` управляваш иконата за конкретния герой.
4. Махни избраната цел, застани до активен обект за задача и се обърни към него. Свитъкът показва разпознат обект. Натисни L1 веднъж и изчакай отварянето. Провери брояча на задачата или прозореца за плячка. При доближаване без натискане се сменя само иконата.

Избраният NPC може да е с предимство според настройките. След него приоритет имат личната плячка, обектите за задачи, NPC и другите обекти. Чантата означава плячка, книгата показва разговор, монетата показва услуга, а зъбното колело означава обикновен обект. Предмети от раницата, специални ключове, професии и отделни скриптирани задачи може да изискват ръчно действие. Версията е за тест на сървъра.
