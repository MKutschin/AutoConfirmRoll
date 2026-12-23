-- AutoConfirmRoll: settings page in the game's Options window (Options -> AddOns).
-- Uses the Settings API where the client has it (10.0+) and the older
-- Interface Options API otherwise, with the same panel for both.

local ADDON_NAME, ns = ...

local panel
local checkboxes = {}

-- { key in AutoConfirmRollDB, label, tooltip, inverted (checkbox shows "not value") }
local entries = {
    { "enabled", "Enable AutoConfirmRoll",
      "Master switch. When off, no confirmation dialog is answered." },
    { "confirmRolls", "Confirm loot rolls",
      "Accept the bind-on-pickup confirmation after you choose Need, Greed or Disenchant." },
    { "confirmLoot", "Confirm solo looting",
      "Accept the \"Looting this item will bind it to you\" dialog when you loot a bind-on-pickup item." },
    { "announce", "Announce in chat",
      "Print the item link in chat each time a confirmation is accepted." },
    { "minimapHide", "Show minimap button",
      "Show the AutoConfirmRoll button at the edge of the minimap.", true },
}

local function IsChecked(entry)
    local value = ns.db[entry[1]]
    if entry[4] then return not value end
    return value and true or false
end

function ns.RefreshOptions()
    if not panel then return end
    for _, cb in ipairs(checkboxes) do
        cb:SetChecked(IsChecked(cb.entry))
    end
end

local function CreateCheckbox(entry, index)
    local cb = CreateFrame("CheckButton", nil, panel, "UICheckButtonTemplate")
    cb:SetPoint("TOPLEFT", 16, -56 - (index - 1) * 32)
    cb.entry = entry

    local label = cb:CreateFontString(nil, "ARTWORK", "GameFontHighlight")
    label:SetPoint("LEFT", cb, "RIGHT", 4, 1)
    label:SetText(entry[2])
    cb:SetHitRectInsets(0, -label:GetStringWidth() - 8, 0, 0)

    cb:SetScript("OnClick", function(self)
        local checked = self:GetChecked() and true or false
        if entry[4] then
            ns.db[entry[1]] = not checked
        else
            ns.db[entry[1]] = checked
        end
        ns.UpdateMinimapButton()
    end)
    cb:SetScript("OnEnter", function(self)
        GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
        GameTooltip:SetText(entry[2], 1, 1, 1)
        GameTooltip:AddLine(entry[3], nil, nil, nil, true)
        GameTooltip:Show()
    end)
    cb:SetScript("OnLeave", GameTooltip_Hide)

    checkboxes[#checkboxes + 1] = cb
end

function ns.InitOptions()
    panel = CreateFrame("Frame", "AutoConfirmRollOptionsPanel", InterfaceOptionsFramePanelContainer or UIParent)
    panel.name = ADDON_NAME
    panel:Hide()

    local title = panel:CreateFontString(nil, "ARTWORK", "GameFontNormalLarge")
    title:SetPoint("TOPLEFT", 16, -16)
    title:SetText(ADDON_NAME)

    local subtitle = panel:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall")
    subtitle:SetPoint("TOPLEFT", title, "BOTTOMLEFT", 0, -8)
    subtitle:SetText("Skips the \"this item will bind to you\" confirmation. It never rolls for you.")

    for i, entry in ipairs(entries) do
        CreateCheckbox(entry, i)
    end

    panel:SetScript("OnShow", ns.RefreshOptions)

    if Settings and Settings.RegisterCanvasLayoutCategory then
        local category = Settings.RegisterCanvasLayoutCategory(panel, panel.name)
        Settings.RegisterAddOnCategory(category)
        ns.category = category
    elseif InterfaceOptions_AddCategory then
        InterfaceOptions_AddCategory(panel)
    end
end

function ns.OpenOptions()
    if InCombatLockdown() then
        ns.Print("the options can't be opened in combat. Try again afterwards.")
        return
    end
    if ns.category and Settings and Settings.OpenToCategory then
        Settings.OpenToCategory(ns.category:GetID())
    elseif InterfaceOptionsFrame_OpenToCategory then
        -- Older clients often open the window but not the page on the first call.
        InterfaceOptionsFrame_OpenToCategory(panel)
        InterfaceOptionsFrame_OpenToCategory(panel)
    else
        ns.Print("this client has no options window for addons. Use /acr instead.")
    end
end
