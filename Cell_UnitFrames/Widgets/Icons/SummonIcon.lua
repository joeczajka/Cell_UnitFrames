---@class CUF
local CUF = select(2, ...)

---@class CUF.widgets
local W = CUF.widgets

local Handler = CUF.Handler
local Builder = CUF.Builder
local menu = CUF.Menu
local const = CUF.constants
local Util = CUF.Util

local SUMMON_TEXTURE = {
    pending = "Interface\\RaidFrame\\Raid-Icon-SummonPending",
    accepted = "Interface\\RaidFrame\\Raid-Icon-SummonAccepted",
    declined = "Interface\\RaidFrame\\Raid-Icon-SummonDeclined",
}

-------------------------------------------------
-- MARK: AddWidget
-------------------------------------------------

menu:AddWidget(const.WIDGET_KIND.SUMMON_ICON,
    Builder.MenuOptions.Anchor,
    Builder.MenuOptions.SingleSize,
    Builder.MenuOptions.FrameLevel)

---@param button CUFUnitButton
---@param unit Unit
---@param setting OPTION_KIND
---@param subSetting string
function W.UpdateSummonIconWidget(button, unit, setting, subSetting)
    button.widgets.summonIcon.Update(button)
end

Handler:RegisterWidget(W.UpdateSummonIconWidget, const.WIDGET_KIND.SUMMON_ICON)

-------------------------------------------------
-- MARK: Update
-------------------------------------------------

---@param button CUFUnitButton
local function Update(button)
    local unit = button.states.displayedUnit
    if not unit then return end

    local summonIcon = button.widgets.summonIcon
    if not summonIcon.enabled then
        summonIcon:Hide()
        return
    end

    local kind = Util.SafeIncomingSummonKind(unit)
    if kind then
        summonIcon.tex:SetTexture(SUMMON_TEXTURE[kind] or SUMMON_TEXTURE.pending)
        summonIcon:Show()
    elseif summonIcon._isSelected then
        summonIcon.tex:SetTexture(SUMMON_TEXTURE.pending)
        summonIcon:Show()
    else
        summonIcon:Hide()
    end
end

---@param self SummonIconWidget
local function Enable(self)
    self._owner:AddEventListener("INCOMING_SUMMON_CHANGED", Update)
    return true
end

---@param self SummonIconWidget
local function Disable(self)
    self._owner:RemoveEventListener("INCOMING_SUMMON_CHANGED", Update)
end

-------------------------------------------------
-- MARK: Create
-------------------------------------------------

---@param button CUFUnitButton
function W:CreateSummonIcon(button)
    ---@class SummonIconWidget: Frame, BaseWidget
    local summonIcon = CreateFrame("Frame", button:GetName() .. "_SummonIcon", button)
    button.widgets.summonIcon = summonIcon

    summonIcon:SetPoint("CENTER", 0, 0)
    summonIcon.enabled = false
    summonIcon.id = const.WIDGET_KIND.SUMMON_ICON
    summonIcon._isSelected = false
    summonIcon._owner = button

    summonIcon.tex = summonIcon:CreateTexture(nil, "ARTWORK")
    summonIcon.tex:SetAllPoints(summonIcon)
    summonIcon.tex:SetTexture(SUMMON_TEXTURE.pending)

    function summonIcon:_OnIsSelected()
        self.Update(self._owner)
    end

    summonIcon.Enable = Enable
    summonIcon.Disable = Disable
    summonIcon.Update = Update

    summonIcon.SetEnabled = W.SetEnabled
    summonIcon.SetPosition = W.SetPosition
    summonIcon._SetIsSelected = W.SetIsSelected
    summonIcon.SetWidgetSize = W.SetWidgetSize
    summonIcon.SetWidgetFrameLevel = W.SetWidgetFrameLevel
end

W:RegisterCreateWidgetFunc(const.WIDGET_KIND.SUMMON_ICON, W.CreateSummonIcon)
