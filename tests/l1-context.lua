-- Run with lua tests/l1-context.lua from the repository root.
local handlers, messages, visible, texture, report = {}, {}, false, nil, print
local shift, ctrl, combat, now, dead = false, false, false, 1, false
local body, status = ".iloot"
local icon = {
    SetPoint = function() end,
    SetTexture = function(_, path) texture = path end,
    Show = function() visible = true end,
    Hide = function() visible = false end,
}
CPB_T1 = {icon = {}, _state_action = 4, _state_type = "action",
    IsVisible = function() return true end,
    CreateTexture = function() assert(not combat) return icon end}
function GetActionInfo(slot) assert(slot == 4) return "macro", 7 end
function GetMacroInfo(id) assert(id == 7) return "Interact", 1, body end
function UnitName() return "Tester" end
function UnitIsDeadOrGhost() return dead end
function GetTime() return now end
function IsShiftKeyDown() return shift end
function IsControlKeyDown() return ctrl end
function IsAltKeyDown() return false end
function InCombatLockdown() return combat end
function SendAddonMessage(prefix, msg, channel, who)
    assert(prefix == "CPL1Context1" and who == "Tester" and channel == "WHISPER")
    assert(msg == "ON" or msg == "OFF")
    table.insert(messages, msg)
end
function CreateFrame()
    return {RegisterEvent = function() end,
        SetScript = function(_, name, callback) handlers[name] = callback end}
end
function print(s) status = s end
SlashCmdList = {}
dofile("DualSense/ConsolePortContext/ConsolePortContext.lua")
local function event(...) handlers.OnEvent(nil, ...) end
local function receive(value, who, channel, prefix)
    event("CHAT_MSG_ADDON", prefix or "CPL1Context1", value, channel or "WHISPER", who or "Tester")
end
local function tick(dt)
    now = now + (dt or 0.2)
    handlers.OnUpdate(nil, dt or 0.2)
end
local command = assert(SlashCmdList.CONSOLEPORTL1CONTEXT)
event("PLAYER_ENTERING_WORLD")
assert(messages[1] == "ON" and not visible)
receive("QUEST", "Other")
receive("QUEST", nil, "PARTY")
receive("QUEST", nil, nil, "SOMETHING")
receive("unknown")
assert(not visible)
combat = true
receive("QUEST")
assert(not visible)
combat = false
tick()
assert(visible and texture:find("Scroll"))
command("status")
assert(status:find("QUEST") and status:find("found"))
shift = true
event("MODIFIER_STATE_CHANGED")
assert(not visible)
shift, ctrl = false, true
tick()
assert(not visible)
ctrl = false
tick()
assert(visible)
body = ".interact"
tick()
assert(not visible)
body = ".iloot\n/say extra"
tick()
assert(not visible)
body = " .iloot\n"
receive("LOOT")
assert(visible and texture:find("Bag"))
receive("NONE")
assert(not visible)
receive("TALK")
assert(visible and texture:find("Book"))
receive("USE")
assert(texture:find("Gear"))
receive("SERVICE")
assert(texture:find("Coin"))
dead = true
tick()
assert(not visible)
dead = false
tick(6)
assert(not visible)
tick(20)
assert(#messages == 2 and messages[2] == "ON")
command("off")
assert(messages[3] == "OFF" and ConsolePortContextDisabled)
receive("QUEST")
tick(25)
assert(not visible and #messages == 3)
command("on")
receive("QUEST")
assert(visible)
event("PLAYER_LEAVING_WORLD")
assert(not visible)
report("L1 context tests passed")
