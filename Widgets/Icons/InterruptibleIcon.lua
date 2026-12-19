---@class CUF
local CUF = select(2, ...)

---@class CUF.widgets
local W = CUF.widgets

local Handler = CUF.Handler
local Builder = CUF.Builder
local menu = CUF.Menu
local const = CUF.constants
local Util = CUF.Util

local CAST_EVENTS = {
    "UNIT_SPELLCAST_START",
    "UNIT_SPELLCAST_STOP",
    "UNIT_SPELLCAST_CHANNEL_START",
    "UNIT_SPELLCAST_CHANNEL_STOP",
    "UNIT_SPELLCAST_EMPOWER_START",
    "UNIT_SPELLCAST_EMPOWER_STOP",
    "UNIT_SPELLCAST_INTERRUPTED",
    "UNIT_SPELLCAST_FAILED",
    "UNIT_SPELLCAST_INTERRUPTIBLE",
    "UNIT_SPELLCAST_NOT_INTERRUPTIBLE",
}

-------------------------------------------------
-- MARK: AddWidget
-------------------------------------------------

menu:AddWidget(const.WIDGET_KIND.INTERRUPTIBLE_ICON,
    Builder.MenuOptions.Anchor,
    Builder.MenuOptions.SingleSize,
    Builder.MenuOptions.FrameLevel)

---@param button CUFUnitButton
---@param unit Unit
---@param setting OPTION_KIND
---@param subSetting string
function W.UpdateInterruptibleIconWidget(button, unit, setting, subSetting)
    button.widgets.interruptibleIcon.Update(button)
end

Handler:RegisterWidget(W.UpdateInterruptibleIconWidget, const.WIDGET_KIND.INTERRUPTIBLE_ICON)

-------------------------------------------------
-- MARK: Update
-------------------------------------------------

---@param button CUFUnitButton
local function Update(button)
    local unit = button.states.displayedUnit
    if not unit then return end

    local interruptibleIcon = button.widgets.interruptibleIcon
    if not interruptibleIcon.enabled then
        interruptibleIcon:Hide()
        return
    end

    if Util.SafeUnitIsInterruptibleCast(unit) then
        interruptibleIcon:Show()
    elseif interruptibleIcon._isSelected then
        interruptibleIcon:Show()
    else
        interruptibleIcon:Hide()
    end
end

---@param self InterruptibleIconWidget
local function Enable(self)
    for _, event in ipairs(CAST_EVENTS) do
        self._owner:AddEventListener(event, Update)
    end
    return true
end

---@param self InterruptibleIconWidget
local function Disable(self)
    for _, event in ipairs(CAST_EVENTS) do
        self._owner:RemoveEventListener(event, Update)
    end
end

-------------------------------------------------
-- MARK: Create
-------------------------------------------------

---@param button CUFUnitButton
function W:CreateInterruptibleIcon(button)
    ---@class InterruptibleIconWidget: Frame, BaseWidget
    local interruptibleIcon = CreateFrame("Frame", button:GetName() .. "_InterruptibleIcon", button)
    button.widgets.interruptibleIcon = interruptibleIcon

    interruptibleIcon:SetPoint("LEFT", 0, 0)
    interruptibleIcon.enabled = false
    interruptibleIcon.id = const.WIDGET_KIND.INTERRUPTIBLE_ICON
    interruptibleIcon._isSelected = false
    interruptibleIcon._owner = button

    interruptibleIcon.tex = interruptibleIcon:CreateTexture(nil, "ARTWORK")
    interruptibleIcon.tex:SetAllPoints(interruptibleIcon)
    interruptibleIcon.tex:SetTexture("Interface\\Icons\\Ability_Kick")

    function interruptibleIcon:_OnIsSelected()
        self.Update(self._owner)
    end

    interruptibleIcon.Enable = Enable
    interruptibleIcon.Disable = Disable
    interruptibleIcon.Update = Update

    interruptibleIcon.SetEnabled = W.SetEnabled
    interruptibleIcon.SetPosition = W.SetPosition
    interruptibleIcon._SetIsSelected = W.SetIsSelected
    interruptibleIcon.SetWidgetSize = W.SetWidgetSize
    interruptibleIcon.SetWidgetFrameLevel = W.SetWidgetFrameLevel
end

W:RegisterCreateWidgetFunc(const.WIDGET_KIND.INTERRUPTIBLE_ICON, W.CreateInterruptibleIcon)
