-- Optional WoW 3.3.5a chat filter for mod-interact-key and the solo loot patch.
-- Missing per-character preference means enabled, including on first login.
local announcements = {
    ["loot"] = true,
    ["quest giver"] = true,
    ["service NPC"] = true,
    ["NPC"] = true,
    ["object"] = true,
    ["hostile"] = true,
}

local function filterInteraction(_, event, message)
    if ConsolePortSilentDisabled or event ~= "CHAT_MSG_SYSTEM" or type(message) ~= "string" then
        return false
    end

    -- Some chat addons add WoW color escapes before other filters run.
    if message:find("|", 1, true) then
        message = message:gsub("|c%x%x%x%x%x%x%x%x", ""):gsub("|r", "")
    end
    if message == "ILoot: corpse empty." or
        message:match("^Nothing to interact with within %d+%.%d yards%.$") then
        return true
    end
    local kind = message:match("^Interacting with ([^:]+): .+ %(%d+%.%dy%)$")
    return announcements[kind] == true
end

ChatFrame_AddMessageEventFilter("CHAT_MSG_SYSTEM", filterInteraction)

SLASH_CONSOLEPORTSILENT1 = "/cpsilent"
SlashCmdList["CONSOLEPORTSILENT"] = function(input)
    local command = (input or ""):lower():match("^%s*(.-)%s*$")
    if command == "on" or command == "off" then
        ConsolePortSilentDisabled = command == "off"
    elseif command ~= "" and command ~= "status" then
        print("Usage: /cpsilent on | off | status")
        return
    end
    print("ConsolePort Silent Mode: " .. (ConsolePortSilentDisabled and "OFF" or "ON"))
end
