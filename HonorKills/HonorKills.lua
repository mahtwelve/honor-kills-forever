local addonName = ...
local frame = CreateFrame("Frame", nil, UIParent)
frame:SetSize(185, 85)
frame:SetFrameStrata("BACKGROUND")

local background = frame:CreateTexture(nil, "BACKGROUND")
background:SetPoint("TOPLEFT", 4, -4)
background:SetPoint("BOTTOMRIGHT", -4, 4)
background:SetColorTexture(0.13, 0.09, 0.05, 0.60)

local border = frame:CreateTexture(nil, "BORDER")
border:SetAllPoints()
border:SetTexture(("Interface\\AddOns\\%s\\assets\\PanelBorder.tga"):format(addonName))
border:SetTextureSliceMargins(6, 6, 6, 6)

local hordeLogo = frame:CreateTexture(nil, "ARTWORK")
hordeLogo:SetTexture(("Interface\\AddOns\\%s\\assets\\Horde_32.blp"):format(addonName))
hordeLogo:SetSize(60, 60)
hordeLogo:SetPoint("CENTER")
hordeLogo:SetAlpha(0.46)

frame:SetMovable(true)
frame:SetClampedToScreen(true)
frame:EnableMouse(true)
frame:RegisterForDrag("LeftButton")
frame:Hide()

local label = frame:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
label:SetPoint("CENTER")
label:SetTextColor(1, 0.2, 0.3)

local function restorePosition()
    frame:ClearAllPoints()
    frame:SetPoint(HonorKillsDB.point or "CENTER", UIParent, HonorKillsDB.relativePoint or "CENTER",
        HonorKillsDB.xpos or 0, HonorKillsDB.ypos or 0)
end

local function readLifetimeKills()
    local total = GetPVPLifetimeStats()
    if not issecretvalue(total) and type(total) == "number" then
        return total
    end
end

local function updateStats(total)
    if not total or (HonorKillsDB.startHKpos and total < HonorKillsDB.startHKpos) then
        label:SetText("HK stats\nunavailable")
        return
    end

    HonorKillsDB.startHKpos = HonorKillsDB.startHKpos or total
    local kills = total - HonorKillsDB.startHKpos
    if kills == 0 then
        HonorKillsDB.startTime = nil
    elseif not HonorKillsDB.startTime or HonorKillsDB.startTime == 0 then
        HonorKillsDB.startTime = time()
    end

    local message = ("HK since reset: %d"):format(kills)
    if HonorKillsDB.isShowHKS ~= 0 then
        local elapsed = HonorKillsDB.startTime and math.max(time() - HonorKillsDB.startTime, 1) or 0
        local rate = elapsed > 0 and kills * 60 / elapsed or 0
        message = message .. ("\nHK per minute: %.2f\n(%d in %d min)"):format(rate, kills, math.floor(elapsed / 60))
    end
    if HonorKillsDB.isShowAllHK ~= 0 then
        message = message .. ("\nLifetime HK: %d"):format(total)
    end
    label:SetText(message)
end

local function refresh()
    updateStats(readLifetimeKills())
end

local function resetCounter()
    local total = readLifetimeKills()
    if not total then
        print("Honor Kills: HK stats are unavailable. Try again later.")
        return
    end
    HonorKillsDB.startHKpos = total
    HonorKillsDB.startTime = nil
    updateStats(total)
    print("Honor Kills: Honorable kill counter reset.")
end

local function about()
    print("Honor Kills for WoW Forever")
    print("Created by Omega Nosorog <Linux PvP>")
end

local function isOptionEnabled(key)
    return HonorKillsDB[key] ~= 0
end

local function toggleOption(key)
    HonorKillsDB[key] = isOptionEnabled(key) and 0 or 1
    refresh()
end

frame:SetScript("OnDragStart", frame.StartMoving)
frame:SetScript("OnDragStop", function(self)
    self:StopMovingOrSizing()
    local point, _, relativePoint, x, y = self:GetPoint()
    HonorKillsDB.point, HonorKillsDB.relativePoint, HonorKillsDB.xpos, HonorKillsDB.ypos = point, relativePoint, x, y
end)

frame:SetScript("OnMouseUp", function(self, button)
    if button == "RightButton" then
        MenuUtil.CreateContextMenu(self, function(_, menu)
            menu:CreateTitle("Honor Kills")
            menu:CreateButton("Reset counter", resetCounter)
            menu:CreateCheckbox("HK per minute", isOptionEnabled, toggleOption, "isShowHKS")
            menu:CreateCheckbox("Lifetime HK", isOptionEnabled, toggleOption, "isShowAllHK")
            menu:CreateButton("Refresh stats", refresh)
            menu:CreateButton("Hide (/honorkills show)", function() self:Hide() end)
            menu:CreateButton("About", about)
        end)
    end
end)

frame:RegisterEvent("ADDON_LOADED")
frame:SetScript("OnEvent", function(self, event, arg1, arg2)
    if event == "ADDON_LOADED" then
        if arg1 == addonName then
            HonorKillsDB = HonorKillsDB or {}
            restorePosition()
            self:UnregisterEvent("ADDON_LOADED")
            self:RegisterEvent("PLAYER_ENTERING_WORLD")
            self:RegisterEvent("PLAYER_PVP_KILLS_CHANGED")
            self:RegisterEvent("ADDON_RESTRICTION_STATE_CHANGED")
            if IsLoggedIn() then
                refresh()
            end
            self:Show()
        end
    elseif event ~= "ADDON_RESTRICTION_STATE_CHANGED" or arg2 == Enum.AddOnRestrictionState.Inactive then
        refresh()
    end
end)

SLASH_HONORKILLS1 = "/honorkills"
SlashCmdList.HONORKILLS = function(message)
    local command = message:match("^%s*(%S*)"):lower()
    if command == "show" then
        refresh()
        frame:Show()
    elseif command == "rc" then
        resetCounter()
    elseif command == "resetposition" then
        HonorKillsDB.point, HonorKillsDB.relativePoint, HonorKillsDB.xpos, HonorKillsDB.ypos = nil, nil, nil, nil
        restorePosition()
    elseif command == "?" then
        about()
    else
        print("Honor Kills: /honorkills show, /honorkills rc, /honorkills resetposition, /honorkills ?")
    end
end
