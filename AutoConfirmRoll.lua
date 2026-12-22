-- AutoConfirmRoll
-- Skips the "Rolling on this item will bind it to you" confirmation
-- (and, optionally, the solo "Looting this item will bind it to you" one).

local ADDON_NAME, ns = ...

local defaults = {
    enabled      = true,  -- master switch
    confirmRolls = true,  -- Need/Greed/Disenchant rolls on BoP items
    confirmLoot  = true,  -- looting BoP items directly from a loot window
    announce     = false, -- print a chat line each time something is confirmed
    minimapHide  = false, -- hide the minimap button
    minimapAngle = 225,   -- position of the minimap button around the minimap, in degrees
}

local db
local frame = CreateFrame("Frame")

local function Print(msg)
    print("|cff33ff99" .. ADDON_NAME .. "|r: " .. msg)
end
ns.Print = Print

-- Blizzard's own handler (registered before any addon) usually shows the popup
-- before ours runs, but hide on the next frame too so event order can't leave one open.
local function HidePopup(which)
    StaticPopup_Hide(which)
    C_Timer.After(0, function() StaticPopup_Hide(which) end)
end

local function OnConfirmRoll(rollID, rollType)
    if not (db.enabled and db.confirmRolls) then return end
    ConfirmLootRoll(rollID, rollType)
    HidePopup("CONFIRM_LOOT_ROLL")
    if db.announce then
        local link = GetLootRollItemLink and GetLootRollItemLink(rollID)
        Print("confirmed roll on " .. (link or ("roll #" .. rollID)))
    end
end

local function OnConfirmLoot(slot)
    if not (db.enabled and db.confirmLoot) then return end
    ConfirmLootSlot(slot)
    HidePopup("LOOT_BIND")
    if db.announce then
        local link = GetLootSlotLink and GetLootSlotLink(slot)
        Print("confirmed loot of " .. (link or ("slot " .. slot)))
    end
end

frame:SetScript("OnEvent", function(_, event, ...)
    if event == "ADDON_LOADED" then
        if ... ~= ADDON_NAME then return end
        AutoConfirmRollDB = AutoConfirmRollDB or {}
        db = AutoConfirmRollDB
        for k, v in pairs(defaults) do
            if db[k] == nil then db[k] = v end
        end
        ns.db = db
        ns.InitOptions()
        ns.InitMinimapButton()
        frame:UnregisterEvent("ADDON_LOADED")
        frame:RegisterEvent("CONFIRM_LOOT_ROLL")
        frame:RegisterEvent("CONFIRM_DISENCHANT_ROLL")
        frame:RegisterEvent("LOOT_BIND_CONFIRM")
    elseif event == "CONFIRM_LOOT_ROLL" or event == "CONFIRM_DISENCHANT_ROLL" then
        OnConfirmRoll(...)
    elseif event == "LOOT_BIND_CONFIRM" then
        OnConfirmLoot(...)
    end
end)
frame:RegisterEvent("ADDON_LOADED")

-- /acr                 -> toggle on/off
-- /acr rolls|loot|announce -> toggle that option
-- /acr minimap         -> show or hide the minimap button
-- /acr config          -> open the settings page
-- /acr status          -> show settings
local options = { rolls = "confirmRolls", loot = "confirmLoot", announce = "announce" }

local function State(v) return v and "|cff00ff00on|r" or "|cffff0000off|r" end
ns.State = State

-- Keep the settings page and the minimap button in step with the slash commands.
local function SettingsChanged()
    ns.RefreshOptions()
    ns.UpdateMinimapButton()
end

SLASH_AUTOCONFIRMROLL1 = "/acr"
SlashCmdList.AUTOCONFIRMROLL = function(msg)
    msg = strtrim((msg or ""):lower())
    if msg == "" then
        db.enabled = not db.enabled
        Print("enabled " .. State(db.enabled))
        SettingsChanged()
    elseif options[msg] then
        local key = options[msg]
        db[key] = not db[key]
        Print(msg .. " " .. State(db[key]))
        SettingsChanged()
    elseif msg == "minimap" then
        db.minimapHide = not db.minimapHide
        Print("minimap button " .. State(not db.minimapHide))
        SettingsChanged()
    elseif msg == "config" or msg == "options" then
        ns.OpenOptions()
    elseif msg == "status" then
        Print(("enabled %s, rolls %s, loot %s, announce %s"):format(
            State(db.enabled), State(db.confirmRolls), State(db.confirmLoot), State(db.announce)))
    else
        Print("usage: /acr [rolls | loot | announce | minimap | config | status]")
    end
end
