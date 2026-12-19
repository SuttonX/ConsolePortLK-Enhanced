-- WoW 3.3.5a. The server reports a category only. This addon never sends
-- game commands, changes a binding, or modifies a macro or action slot.
local prefix = "CPL1Context1"
local icons = {
    QUEST = "INV_Scroll_03",
    LOOT = "INV_Misc_Bag_10",
    TALK = "INV_Misc_Book_09",
    SERVICE = "INV_Misc_Coin_01",
    USE = "INV_Misc_Gear_01",
    HOSTILE = "Ability_MeleeDamage",
}
local frame = CreateFrame("Frame")
local kind, received, renew, elapsed = "NONE", nil, 0, 0
local overlay, anchor, drawn
local textures = {}
local inWorld = false

local function hide()
    if overlay then overlay:Hide() end
    drawn = nil
end

local function isILoot(button)
    if not button or not button.icon or not button:IsVisible() then return false end
    local slot = tonumber(button._state_action) or tonumber(button:GetAttribute("action"))
    if not slot or slot < 1 or slot > 120 then return false end
    if button._state_type and button._state_type ~= "action" then return false end
    local action, id = GetActionInfo(slot)
    if action ~= "macro" then return false end
    if not id or id == 0 then id = GetActionText(slot) end
    if not id then return false end
    local _, _, body = GetMacroInfo(id)
    if not body and GetMacroBody then body = GetMacroBody(id) end
    return type(body) == "string" and body:match("^%s*%.iloot%s*$") ~= nil
end

local function findButton()
    -- ConsolePortLK Enhanced names the main shoulder button CPB_T1.
    -- Also support a layout using a physical TL1 or the other action shoulder.
    if isILoot(CPB_T1) then return CPB_T1 end
    if isILoot(CPB_TL1) then return CPB_TL1 end
    if isILoot(CPB_T2) then return CPB_T2 end
end

local function refresh()
    if not inWorld or ConsolePortContextDisabled or not icons[kind] or not received or
        GetTime() - received > 5 or IsShiftKeyDown() or IsControlKeyDown() or
        IsAltKeyDown() or UnitIsDeadOrGhost("player") then
        hide()
        return
    end
    local button = findButton()
    if not button then hide() return end
    if anchor ~= button then
        hide()
        if InCombatLockdown() then return end
        anchor = button
        overlay = textures[button]
        if not overlay then
            overlay = button:CreateTexture(nil, "OVERLAY")
            overlay:SetPoint("TOPLEFT", button.icon, "TOPLEFT", 3, -3)
            overlay:SetPoint("BOTTOMRIGHT", button.icon, "BOTTOMRIGHT", -3, 3)
            textures[button] = overlay
        end
    end
    if drawn ~= kind then
        local path = "Interface\\Icons\\" .. icons[kind]
        if not button.isSquareMode and SetPortraitToTexture then SetPortraitToTexture(overlay, path)
        else overlay:SetTexture(path) end
        drawn = kind
        overlay:Show()
    end
end

local function subscribe(enabled)
    local me = UnitName("player")
    if inWorld and me and SendAddonMessage then
        SendAddonMessage(prefix, enabled and "ON" or "OFF", "WHISPER", me)
        renew = GetTime() + 20
    end
end

local function reset()
    received, kind = nil, "NONE"
    hide()
end

frame:RegisterEvent("PLAYER_ENTERING_WORLD")
frame:RegisterEvent("PLAYER_LEAVING_WORLD")
frame:RegisterEvent("CHAT_MSG_ADDON")
frame:RegisterEvent("MODIFIER_STATE_CHANGED")
frame:SetScript("OnEvent", function(_, event, channel, value, distribution, sender)
    if event == "PLAYER_ENTERING_WORLD" then
        inWorld = true
        reset()
        if not ConsolePortContextDisabled then subscribe(true) end
    elseif event == "PLAYER_LEAVING_WORLD" then
        inWorld = false
        reset()
    elseif event == "CHAT_MSG_ADDON" then
        if not inWorld or ConsolePortContextDisabled or channel ~= prefix or
            distribution ~= "WHISPER" or sender ~= UnitName("player") or
            (value ~= "NONE" and not icons[value]) then return end
        received, kind = GetTime(), value
        refresh()
    else
        refresh()
    end
end)

frame:SetScript("OnUpdate", function(_, dt)
    if not inWorld or ConsolePortContextDisabled then return end
    elapsed = elapsed + dt
    if elapsed < 0.15 then return end
    elapsed = 0
    if GetTime() >= renew then subscribe(true) end
    if received and GetTime() - received > 5 then reset()
    elseif kind ~= "NONE" then refresh() end
end)

SLASH_CONSOLEPORTL1CONTEXT1 = "/cpl1"
SlashCmdList["CONSOLEPORTL1CONTEXT"] = function(msg)
    local cmd = (msg or ""):lower():match("^%s*(.-)%s*$")
    if cmd == "on" or cmd == "off" then
        ConsolePortContextDisabled = cmd == "off"
        reset()
        subscribe(not ConsolePortContextDisabled)
    elseif cmd ~= "" and cmd ~= "status" then
        print("Usage: /cpl1 on | off | status")
        return
    end
    local state = ConsolePortContextDisabled and "OFF" or
        (received and GetTime() - received <= 5 and kind or "waiting for server")
    print("L1: " .. state .. " / .iloot button: " .. (findButton() and "found" or "not found"))
end
