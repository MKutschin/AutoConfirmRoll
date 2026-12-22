-- AutoConfirmRoll: minimap button.
-- Left-click opens the settings page, right-click turns the addon on or off,
-- dragging moves the button around the edge of the minimap.

local ADDON_NAME, ns = ...

local ICON = "Interface\\Buttons\\UI-GroupLoot-Dice-Up"

local button

local function UpdatePosition()
    local angle = math.rad(ns.db.minimapAngle or 225)
    local radius = Minimap:GetWidth() / 2 + 10
    button:ClearAllPoints()
    button:SetPoint("CENTER", Minimap, "CENTER", math.cos(angle) * radius, math.sin(angle) * radius)
end

local function OnDragUpdate()
    local mx, my = Minimap:GetCenter()
    local px, py = GetCursorPosition()
    local scale = Minimap:GetEffectiveScale()
    px, py = px / scale, py / scale
    ns.db.minimapAngle = math.deg(math.atan2(py - my, px - mx)) % 360
    UpdatePosition()
end

local function ShowTooltip(self)
    GameTooltip:SetOwner(self, "ANCHOR_LEFT")
    GameTooltip:SetText(ADDON_NAME, 1, 1, 1)
    GameTooltip:AddLine(("enabled %s, rolls %s, loot %s"):format(
        ns.State(ns.db.enabled), ns.State(ns.db.confirmRolls), ns.State(ns.db.confirmLoot)))
    GameTooltip:AddLine("Left-click: open settings", 0.8, 0.8, 0.8)
    GameTooltip:AddLine("Right-click: turn on or off", 0.8, 0.8, 0.8)
    GameTooltip:AddLine("Drag: move button", 0.8, 0.8, 0.8)
    GameTooltip:Show()
end

function ns.UpdateMinimapButton()
    if not button then return end
    if ns.db.minimapHide then
        button:Hide()
    else
        button:Show()
        UpdatePosition()
    end
    -- Grey the icon out while the addon is switched off.
    button.icon:SetDesaturated(not ns.db.enabled)
    if GameTooltip:IsOwned(button) then ShowTooltip(button) end
end

function ns.InitMinimapButton()
    button = CreateFrame("Button", "AutoConfirmRollMinimapButton", Minimap)
    button:SetSize(31, 31)
    button:SetFrameStrata("MEDIUM")
    button:SetFrameLevel(8)
    button:RegisterForClicks("LeftButtonUp", "RightButtonUp")
    button:RegisterForDrag("LeftButton")
    button:SetHighlightTexture("Interface\\Minimap\\UI-Minimap-ZoomButton-Highlight")

    local background = button:CreateTexture(nil, "BACKGROUND")
    background:SetSize(20, 20)
    background:SetTexture("Interface\\Minimap\\UI-Minimap-Background")
    background:SetPoint("TOPLEFT", 7, -5)

    local icon = button:CreateTexture(nil, "ARTWORK")
    icon:SetSize(18, 18)
    icon:SetTexture(ICON)
    icon:SetPoint("TOPLEFT", 6, -6)
    button.icon = icon

    local border = button:CreateTexture(nil, "OVERLAY")
    border:SetSize(53, 53)
    border:SetTexture("Interface\\Minimap\\MiniMap-TrackingBorder")
    border:SetPoint("TOPLEFT")

    button:SetScript("OnClick", function(_, mouseButton)
        if mouseButton == "RightButton" then
            ns.db.enabled = not ns.db.enabled
            ns.Print("enabled " .. ns.State(ns.db.enabled))
            ns.RefreshOptions()
            ns.UpdateMinimapButton()
        else
            ns.OpenOptions()
        end
    end)
    button:SetScript("OnDragStart", function(self)
        self:SetScript("OnUpdate", OnDragUpdate)
    end)
    button:SetScript("OnDragStop", function(self)
        self:SetScript("OnUpdate", nil)
    end)
    button:SetScript("OnEnter", ShowTooltip)
    button:SetScript("OnLeave", GameTooltip_Hide)

    ns.UpdateMinimapButton()
end
