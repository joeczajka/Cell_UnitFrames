---@class CUF
local CUF = select(2, ...)

local Cell = CUF.Cell
local L = CUF.L

local DB = CUF.DB
local const = CUF.constants

---@class CUF.Menu
local Menu = CUF.Menu

local unitFramesTab = Menu.unitFramesTab

---@class FaderTab: Menu.Tab
local FaderTab = {}
FaderTab.id = "Fader"
FaderTab.height = 535
FaderTab.paneHeight = 17

unitFramesTab:AddTab(FaderTab)

-------------------------------------------------
-- MARK: Show/Hide
-------------------------------------------------

---@param unit Unit
function FaderTab:ShowTab(unit)
    if not self.window then
        self:Create()

        self.window:Show()
        self.LoadUnit(unit)
        return
    end

    self.window:Show()
    self.LoadUnit(unit)
end

function FaderTab:HideTab()
    if not self.window or not self.window:IsShown() then return end
    self.window:Hide()
end

function FaderTab:IsShown()
    return self.window and self.window:IsShown()
end

---@param unit Unit
function FaderTab.LoadUnit(unit)
    if not FaderTab:IsShown() then return end

    local fader = DB.GetSelectedWidgetTable(const.WIDGET_KIND.FADER, unit) --[[@as FaderWidgetTable]]
    if not fader then
        CUF:Warn("[FaderTab] No layout for unit:", unit)
        return
    end
    FaderTab.unit = unit

    if unit == const.UNIT.PLAYER then
        FaderTab.targetCB:SetText(L.target)

        FaderTab.rangeCB:Hide()
        FaderTab.unitTargetCB:Hide()
    else
        FaderTab.targetCB:SetText(L.PlayerTarget)

        FaderTab.rangeCB:Show()
        FaderTab.unitTargetCB:Show()
    end

    FaderTab.enabledCB:SetChecked(fader.enabled)
    FaderTab.combatCB:SetChecked(fader.combat)
    FaderTab.hoverCB:SetChecked(fader.hover)
    FaderTab.targetCB:SetChecked(fader.target)
    FaderTab.castingCB:SetChecked(fader.casting)
    FaderTab.vehicleCB:SetChecked(fader.vehicle)
    FaderTab.healthCB:SetChecked(fader.health)
    FaderTab.deadCB:SetChecked(fader.dead)
    FaderTab.offlineCB:SetChecked(fader.offline)
    FaderTab.afkCB:SetChecked(fader.afk)
    FaderTab.dndCB:SetChecked(fader.dnd)
    FaderTab.restingCB:SetChecked(fader.resting)
    FaderTab.pvpCB:SetChecked(fader.pvp)
    FaderTab.aggroCB:SetChecked(fader.aggro)
    FaderTab.targetYouCB:SetChecked(fader.targetYou)
    FaderTab.absorbCB:SetChecked(fader.absorb)
    FaderTab.staggerCB:SetChecked(fader.stagger)
    FaderTab.charmedCB:SetChecked(fader.charmed)
    FaderTab.feignCB:SetChecked(fader.feign)
    FaderTab.enemyPlayerCB:SetChecked(fader.enemyPlayer)
    FaderTab.lowHealthCB:SetChecked(fader.lowHealth)
    FaderTab.lowManaCB:SetChecked(fader.lowMana)
    FaderTab.friendlyPlayerCB:SetChecked(fader.friendlyPlayer)
    FaderTab.interruptibleCB:SetChecked(fader.interruptible)
    FaderTab.insecureCB:SetChecked(fader.insecure)
    FaderTab.stealthCB:SetChecked(fader.stealth)
    FaderTab.mountedCB:SetChecked(fader.mounted)
    FaderTab.lossControlCB:SetChecked(fader.lossControl)
    FaderTab.guildmateCB:SetChecked(fader.guildmate)
    FaderTab.otherPartyCB:SetChecked(fader.otherParty)

    FaderTab.rangeCB:SetChecked(fader.range)
    FaderTab.unitTargetCB:SetChecked(fader.unitTarget)

    FaderTab.fadeDurationSlider:SetValue(fader.fadeDuration)
    FaderTab.maxAlphaSlider:SetValue(fader.maxAlpha)
    FaderTab.minAlphaSlider:SetValue(fader.minAlpha)

    FaderTab:SetEnabled(fader.enabled, fader.range)
end

CUF:RegisterCallback("LoadPageDB", "FaderTab_LoadUnit", FaderTab.LoadUnit)

---@param enabled boolean?
---@param rangeEnabled boolean?
function FaderTab:SetEnabled(enabled, rangeEnabled)
    enabled = enabled or self.enabledCB:GetChecked()
    rangeEnabled = rangeEnabled or self.rangeCB:GetChecked()

    self.combatCB:SetEnabled(enabled and not rangeEnabled)
    self.rangeCB:SetEnabled(enabled)
    self.hoverCB:SetEnabled(enabled)
    self.targetCB:SetEnabled(enabled and not rangeEnabled)
    self.unitTargetCB:SetEnabled(enabled and not rangeEnabled)
    self.castingCB:SetEnabled(enabled and not rangeEnabled)
    self.vehicleCB:SetEnabled(enabled and not rangeEnabled)
    self.healthCB:SetEnabled(enabled and not rangeEnabled)
    self.deadCB:SetEnabled(enabled and not rangeEnabled)
    self.offlineCB:SetEnabled(enabled and not rangeEnabled)
    self.afkCB:SetEnabled(enabled and not rangeEnabled)
    self.dndCB:SetEnabled(enabled and not rangeEnabled)
    self.restingCB:SetEnabled(enabled and not rangeEnabled)
    self.pvpCB:SetEnabled(enabled and not rangeEnabled)
    self.aggroCB:SetEnabled(enabled and not rangeEnabled)
    self.targetYouCB:SetEnabled(enabled and not rangeEnabled)
    self.absorbCB:SetEnabled(enabled and not rangeEnabled)
    self.staggerCB:SetEnabled(enabled and not rangeEnabled)
    self.charmedCB:SetEnabled(enabled and not rangeEnabled)
    self.feignCB:SetEnabled(enabled and not rangeEnabled)
    self.enemyPlayerCB:SetEnabled(enabled and not rangeEnabled)
    self.lowHealthCB:SetEnabled(enabled and not rangeEnabled)
    self.lowManaCB:SetEnabled(enabled and not rangeEnabled)
    self.friendlyPlayerCB:SetEnabled(enabled and not rangeEnabled)
    self.interruptibleCB:SetEnabled(enabled and not rangeEnabled)
    self.insecureCB:SetEnabled(enabled and not rangeEnabled)
    self.stealthCB:SetEnabled(enabled and not rangeEnabled)
    self.mountedCB:SetEnabled(enabled and not rangeEnabled)
    self.lossControlCB:SetEnabled(enabled and not rangeEnabled)
    self.guildmateCB:SetEnabled(enabled and not rangeEnabled)
    self.otherPartyCB:SetEnabled(enabled and not rangeEnabled)

    self.fadeDurationSlider:SetEnabled(enabled)
    self.maxAlphaSlider:SetEnabled(enabled)
    self.minAlphaSlider:SetEnabled(enabled)
end

-------------------------------------------------
-- MARK: Create
-------------------------------------------------

function FaderTab:SetOption(opt, val)
    DB.GetSelectedWidgetTable("fader", self.unit)[opt] = val
    CUF:Fire("UpdateWidget", CUF.vars.selectedLayout, CUF.vars.selectedUnit, const.WIDGET_KIND.FADER, opt)
end

function FaderTab:Create()
    local sectionWidth = unitFramesTab.tabAnchor:GetWidth()

    self.window = CUF:CreateFrame("CUF_Menu_UnitFrame_Fader", unitFramesTab.window,
        sectionWidth,
        self.height, true)
    self.window:SetPoint("TOPLEFT", unitFramesTab.tabAnchor, "TOPLEFT")
    self.unit = const.UNIT.PLAYER

    local checkBoxSection = CUF:CreateFrame("CUF_Menu_UnitFrame_Fader_CheckBoxSection", self.window, sectionWidth - 10,
        440, false, true)
    checkBoxSection:SetPoint("TOPLEFT", self.window, "TOPLEFT", 5, -5)

    ---@type CellCheckButton
    local enabledCB = Cell.CreateCheckButton(checkBoxSection, L["Enabled"], function(checked, cb)
        self:SetOption("enabled", checked)
        self:SetEnabled(checked)
    end)
    enabledCB:SetPoint("TOPLEFT", 10, -8)
    self.enabledCB = enabledCB

    ---@type CellCheckButton
    local combatCB = Cell.CreateCheckButton(checkBoxSection, L.Combat, function(checked, cb)
        self:SetOption("combat", checked)
    end)
    combatCB:SetPoint("TOPLEFT", enabledCB, "BOTTOMLEFT", 0, -20)
    self.combatCB = combatCB

    ---@type CellCheckButton
    local hoverCB = Cell.CreateCheckButton(checkBoxSection, L.Hover, function(checked, cb)
        self:SetOption("hover", checked)
    end)
    hoverCB:SetPoint("TOPLEFT", combatCB, "TOPRIGHT", 100, 0)
    self.hoverCB = hoverCB

    ---@type CellCheckButton
    local targetCB = Cell.CreateCheckButton(checkBoxSection, L.target, function(checked, cb)
        self:SetOption("target", checked)
    end)
    targetCB:SetPoint("TOPLEFT", hoverCB, "TOPRIGHT", 100, 0)
    self.targetCB = targetCB

    ---@type CellCheckButton
    local rangeCB = Cell.CreateCheckButton(checkBoxSection, L.Range, function(checked, cb)
        self:SetOption("range", checked)
        self:SetEnabled(nil, checked)
    end)
    rangeCB:SetPoint("TOPLEFT", enabledCB, "TOPRIGHT", 100, 0)
    self.rangeCB = rangeCB

    ---@type CellCheckButton
    local unitTargetCB = Cell.CreateCheckButton(checkBoxSection, L.UnitTarget, function(checked, cb)
        self:SetOption("unitTarget", checked)
    end)
    unitTargetCB:SetPoint("TOPLEFT", rangeCB, "TOPRIGHT", 100, 0)
    self.unitTargetCB = unitTargetCB

    ---@type CellCheckButton
    local castingCB = Cell.CreateCheckButton(checkBoxSection, L.Casting, function(checked, cb)
        self:SetOption("casting", checked)
    end)
    castingCB:SetPoint("TOPLEFT", combatCB, "BOTTOMLEFT", 0, -20)
    self.castingCB = castingCB

    ---@type CellCheckButton
    local vehicleCB = Cell.CreateCheckButton(checkBoxSection, L.Vehicle, function(checked, cb)
        self:SetOption("vehicle", checked)
    end)
    vehicleCB:SetPoint("TOPLEFT", castingCB, "TOPRIGHT", 100, 0)
    self.vehicleCB = vehicleCB

    ---@type CellCheckButton
    local healthCB = Cell.CreateCheckButton(checkBoxSection, L.Injured, function(checked, cb)
        self:SetOption("health", checked)
    end, L.InjuredTooltip)
    healthCB:SetPoint("TOPLEFT", vehicleCB, "TOPRIGHT", 100, 0)
    self.healthCB = healthCB

    ---@type CellCheckButton
    local deadCB = Cell.CreateCheckButton(checkBoxSection, L.Dead, function(checked, cb)
        self:SetOption("dead", checked)
    end, L.DeadTooltip)
    deadCB:SetPoint("TOPLEFT", castingCB, "BOTTOMLEFT", 0, -20)
    self.deadCB = deadCB

    ---@type CellCheckButton
    local offlineCB = Cell.CreateCheckButton(checkBoxSection, L.Offline, function(checked, cb)
        self:SetOption("offline", checked)
    end, L.OfflineTooltip)
    offlineCB:SetPoint("TOPLEFT", deadCB, "TOPRIGHT", 100, 0)
    self.offlineCB = offlineCB

    ---@type CellCheckButton
    local afkCB = Cell.CreateCheckButton(checkBoxSection, L.AFK, function(checked, cb)
        self:SetOption("afk", checked)
    end, L.AFKTooltip)
    afkCB:SetPoint("TOPLEFT", offlineCB, "TOPRIGHT", 100, 0)
    self.afkCB = afkCB

    ---@type CellCheckButton
    local dndCB = Cell.CreateCheckButton(checkBoxSection, L.DND, function(checked, cb)
        self:SetOption("dnd", checked)
    end, L.DNDTooltip)
    dndCB:SetPoint("TOPLEFT", deadCB, "BOTTOMLEFT", 0, -20)
    self.dndCB = dndCB

    ---@type CellCheckButton
    local restingCB = Cell.CreateCheckButton(checkBoxSection, L.Resting, function(checked, cb)
        self:SetOption("resting", checked)
    end, L.RestingTooltip)
    restingCB:SetPoint("TOPLEFT", dndCB, "TOPRIGHT", 100, 0)
    self.restingCB = restingCB

    ---@type CellCheckButton
    local pvpCB = Cell.CreateCheckButton(checkBoxSection, L.PvP, function(checked, cb)
        self:SetOption("pvp", checked)
    end, L.PvPTooltip)
    pvpCB:SetPoint("TOPLEFT", restingCB, "TOPRIGHT", 100, 0)
    self.pvpCB = pvpCB

    ---@type CellCheckButton
    local aggroCB = Cell.CreateCheckButton(checkBoxSection, L.Aggro, function(checked, cb)
        self:SetOption("aggro", checked)
    end, L.AggroTooltip)
    aggroCB:SetPoint("TOPLEFT", dndCB, "BOTTOMLEFT", 0, -20)
    self.aggroCB = aggroCB

    ---@type CellCheckButton
    local targetYouCB = Cell.CreateCheckButton(checkBoxSection, L.TargetYou, function(checked, cb)
        self:SetOption("targetYou", checked)
    end, L.TargetYouTooltip)
    targetYouCB:SetPoint("TOPLEFT", aggroCB, "TOPRIGHT", 100, 0)
    self.targetYouCB = targetYouCB

    ---@type CellCheckButton
    local absorbCB = Cell.CreateCheckButton(checkBoxSection, L.absorb, function(checked, cb)
        self:SetOption("absorb", checked)
    end, L.absorbTooltip)
    absorbCB:SetPoint("TOPLEFT", targetYouCB, "TOPRIGHT", 100, 0)
    self.absorbCB = absorbCB

    ---@type CellCheckButton
    local staggerCB = Cell.CreateCheckButton(checkBoxSection, L.stagger, function(checked, cb)
        self:SetOption("stagger", checked)
    end, L.staggerTooltip)
    staggerCB:SetPoint("TOPLEFT", aggroCB, "BOTTOMLEFT", 0, -20)
    self.staggerCB = staggerCB

    ---@type CellCheckButton
    local charmedCB = Cell.CreateCheckButton(checkBoxSection, L.charmed, function(checked, cb)
        self:SetOption("charmed", checked)
    end, L.charmedTooltip)
    charmedCB:SetPoint("TOPLEFT", staggerCB, "TOPRIGHT", 100, 0)
    self.charmedCB = charmedCB

    ---@type CellCheckButton
    local feignCB = Cell.CreateCheckButton(checkBoxSection, L.feign, function(checked, cb)
        self:SetOption("feign", checked)
    end, L.feignTooltip)
    feignCB:SetPoint("TOPLEFT", charmedCB, "TOPRIGHT", 100, 0)
    self.feignCB = feignCB

    ---@type CellCheckButton
    local enemyPlayerCB = Cell.CreateCheckButton(checkBoxSection, L.enemyPlayer, function(checked, cb)
        self:SetOption("enemyPlayer", checked)
    end, L.enemyPlayerTooltip)
    enemyPlayerCB:SetPoint("TOPLEFT", staggerCB, "BOTTOMLEFT", 0, -20)
    self.enemyPlayerCB = enemyPlayerCB

    ---@type CellCheckButton
    local lowHealthCB = Cell.CreateCheckButton(checkBoxSection, L.lowHealth, function(checked, cb)
        self:SetOption("lowHealth", checked)
    end, L.lowHealthTooltip)
    lowHealthCB:SetPoint("TOPLEFT", enemyPlayerCB, "TOPRIGHT", 100, 0)
    self.lowHealthCB = lowHealthCB

    ---@type CellCheckButton
    local lowManaCB = Cell.CreateCheckButton(checkBoxSection, L.lowMana, function(checked, cb)
        self:SetOption("lowMana", checked)
    end, L.lowManaTooltip)
    lowManaCB:SetPoint("TOPLEFT", lowHealthCB, "TOPRIGHT", 100, 0)
    self.lowManaCB = lowManaCB

    ---@type CellCheckButton
    local friendlyPlayerCB = Cell.CreateCheckButton(checkBoxSection, L.friendlyPlayer, function(checked, cb)
        self:SetOption("friendlyPlayer", checked)
    end, L.friendlyPlayerTooltip)
    friendlyPlayerCB:SetPoint("TOPLEFT", enemyPlayerCB, "BOTTOMLEFT", 0, -20)
    self.friendlyPlayerCB = friendlyPlayerCB

    ---@type CellCheckButton
    local interruptibleCB = Cell.CreateCheckButton(checkBoxSection, L.interruptible, function(checked, cb)
        self:SetOption("interruptible", checked)
    end, L.interruptibleTooltip)
    interruptibleCB:SetPoint("TOPLEFT", friendlyPlayerCB, "TOPRIGHT", 100, 0)
    self.interruptibleCB = interruptibleCB

    ---@type CellCheckButton
    local insecureCB = Cell.CreateCheckButton(checkBoxSection, L.insecure, function(checked, cb)
        self:SetOption("insecure", checked)
    end, L.insecureTooltip)
    insecureCB:SetPoint("TOPLEFT", interruptibleCB, "TOPRIGHT", 100, 0)
    self.insecureCB = insecureCB

    ---@type CellCheckButton
    local stealthCB = Cell.CreateCheckButton(checkBoxSection, L.stealth, function(checked, cb)
        self:SetOption("stealth", checked)
    end, L.stealthTooltip)
    stealthCB:SetPoint("TOPLEFT", friendlyPlayerCB, "BOTTOMLEFT", 0, -20)
    self.stealthCB = stealthCB

    ---@type CellCheckButton
    local mountedCB = Cell.CreateCheckButton(checkBoxSection, L.mounted, function(checked, cb)
        self:SetOption("mounted", checked)
    end, L.mountedTooltip)
    mountedCB:SetPoint("TOPLEFT", stealthCB, "TOPRIGHT", 100, 0)
    self.mountedCB = mountedCB

    ---@type CellCheckButton
    local lossControlCB = Cell.CreateCheckButton(checkBoxSection, L.lossControl, function(checked, cb)
        self:SetOption("lossControl", checked)
    end, L.lossControlTooltip)
    lossControlCB:SetPoint("TOPLEFT", mountedCB, "TOPRIGHT", 100, 0)
    self.lossControlCB = lossControlCB

    ---@type CellCheckButton
    local guildmateCB = Cell.CreateCheckButton(checkBoxSection, L.guildmate, function(checked, cb)
        self:SetOption("guildmate", checked)
    end, L.guildmateTooltip)
    guildmateCB:SetPoint("TOPLEFT", stealthCB, "BOTTOMLEFT", 0, -20)
    self.guildmateCB = guildmateCB

    ---@type CellCheckButton
    local otherPartyCB = Cell.CreateCheckButton(checkBoxSection, L.otherParty, function(checked, cb)
        self:SetOption("otherParty", checked)
    end, L.otherPartyTooltip)
    otherPartyCB:SetPoint("TOPLEFT", guildmateCB, "TOPRIGHT", 100, 0)
    self.otherPartyCB = otherPartyCB

    local sliderSection = CUF:CreateFrame("CUF_Menu_UnitFrame_Fader_SliderSection", self.window, sectionWidth - 10,
        60, false, true)
    sliderSection:SetPoint("TOPLEFT", checkBoxSection, "BOTTOMLEFT", 0, -10)

    ---@type CellSlider
    local fadeDurationSlider = Cell.CreateSlider(L.FadeDuration, sliderSection, 0, 4, 117, 0.01, function(value)
        self:SetOption("fadeDuration", value)
    end)
    fadeDurationSlider:SetPoint("TOPLEFT", sliderSection, "TOPLEFT", 5, -25)
    self.fadeDurationSlider = fadeDurationSlider

    ---@type CellSlider
    local minAlphaSlider = Cell.CreateSlider(L.MinAlpha, sliderSection, 0, 1, 117, 0.01, function(value)
        self:SetOption("minAlpha", value)
    end)
    minAlphaSlider:SetPoint("TOPLEFT", fadeDurationSlider, "TOPRIGHT", 30, 0)
    self.minAlphaSlider = minAlphaSlider

    ---@type CellSlider
    local maxAlphaSlider = Cell.CreateSlider(L.MaxAlpha, sliderSection, 0, 1, 117, 0.01, function(value)
        self:SetOption("maxAlpha", value)
    end)
    maxAlphaSlider:SetPoint("TOPLEFT", minAlphaSlider, "TOPRIGHT", 30, 0)
    self.maxAlphaSlider = maxAlphaSlider
end
