-- Run from the repository root with lua tests/silent-mode.lua.
local filter, response
SlashCmdList = {}
function ChatFrame_AddMessageEventFilter(event, callback)
    assert(event == "CHAT_MSG_SYSTEM" and not filter)
    filter = callback
end
local report = print
print = function(message) response = message end
dofile("DualSense/ConsolePortSilent/ConsolePortSilent.lua")
assert(SLASH_CONSOLEPORTSILENT1 == "/cpsilent")
local command = assert(SlashCmdList.CONSOLEPORTSILENT)
local count = 0
local function check(hidden, message, event)
    local result, replacement = filter({}, event or "CHAT_MSG_SYSTEM", message)
    assert(result == hidden and replacement == nil, tostring(message))
    count = count + 1
end

local success = "ILoot: corpse empty."
local routine = {
    success,
    "|cffffff00ILoot: corpse empty.|r",
    "Nothing to interact with within 5.5 yards.",
    "Nothing to interact with within 10.0 yards.",
    "Interacting with loot: Young Thistle Boar (0.0y)",
    "Interacting with quest giver: Conservator Ilthalaine (3.4y)",
    "Interacting with service NPC: Vendor (1.2y)",
    "Interacting with NPC: Trainer (East) (0.2y)",
    "Interacting with object: Chest (4.1y)",
    "Interacting with hostile: Wolf (5.0y)",
}
command("")
assert(response:match("ON$"))
for _, message in ipairs(routine) do check(true, message) end
check(false, nil)
check(false, success, "CHAT_MSG_SAY")
check(false, success, "CHAT_MSG_LOOT")
check(false, success, "CHAT_MSG_MONEY")
check(false, "You receive loot: [Splintered Tusk]")
check(false, "ILoot: loot remains. Check bag space and item restrictions.")
check(false, "ILoot: only personal solo kills. Use right-click for other loot.")
check(false, "ILoot: move closer and check line of sight.")
check(false, "ILoot: core did not open this corpse. Test a fresh kill with right-click.")
check(false, "ILoot: close the previous loot window first.")
check(false, "The interact command is disabled on this server.")
check(false, "Interacting with player: Someone (0.0y)")
check(false, "Notice: " .. success)
check(false, success .. " Extra message")
command(" OFF ")
assert(ConsolePortSilentDisabled and response:match("OFF$"))
for _, message in ipairs(routine) do check(false, message) end
command("invalid")
assert(response:match("Usage"))
command("status")
assert(response:match("OFF$"))
command("on")
assert(not ConsolePortSilentDisabled and response:match("ON$"))
check(true, success)
report(count .. " Silent Mode filter checks passed")
