---@class CUF
local CUF = select(2, ...)

---@class CUF.widgets
local W = CUF.widgets

local Handler = CUF.Handler
local Builder = CUF.Builder
local menu = CUF.Menu
local const = CUF.constants
local Util = CUF.Util

-------------------------------------------------
-- MARK: AddWidget
-------------------------------------------------

menu:AddWidget(const.WIDGET_KIND.LOW_MANA_ICON,
    Builder.MenuOptions.Anchor,
    Builder.MenuOptions.SingleSize,
    Builder.MenuOptions.FrameLevel)

---@param button CUFUnitButton
---@param unit Unit
---@param setting OPTION_KIND
---@param subSetting string
function W.UpdateLowManaIconWidget(button, unit, setting, subSetting)
    button.widgets.lowManaIcon.Update(button)
end

Handler:RegisterWidget(W.UpdateLowManaIconWidget, const.WIDGET_KIND.LOW_MANA_ICON)

-------------------------------------------------
-- MARK: Update
-------------------------------------------------

---@param button CUFUnitButton
local function Update(button)
    local unit = button.states.displayedUnit
    if not unit then return end

    local lowManaIcon = button.widgets.lowManaIcon
    if not lowManaIcon.enabled then
        lowManaIcon:Hide()
        return
    end

    if Util.SafeUnitIsLowMana(unit) then
        lowManaIcon:Show()
    elseif lowManaIcon._isSelected then
        lowManaIcon:Show()
    else
        lowManaIcon:Hide()
    end
end

---@param self LowManaIconWidget
local function Enable(self)
    self._owner:AddEventListener("UNIT_POWER_FREQUENT", Update)
    self._owner:AddEventListener("UNIT_DISPLAYPOWER", Update)
    self._owner:AddEventListener("UNIT_MAXPOWER", Update)
    return true
end

---@param self LowManaIconWidget
local function Disable(self)
    self._owner:RemoveEventListener("UNIT_POWER_FREQUENT", Update)
    self._owner:RemoveEventListener("UNIT_DISPLAYPOWER", Update)
    self._owner:RemoveEventListener("UNIT_MAXPOWER", Update)
end

-------------------------------------------------
-- MARK: Create
-------------------------------------------------

---@param button CUFUnitButton
function W:CreateLowManaIcon(button)
    ---@class LowManaIconWidget: Frame, BaseWidget
    local lowManaIcon = CreateFrame("Frame", button:GetName() .. "_LowManaIcon", button)
    button.widgets.lowManaIcon = lowManaIcon

    lowManaIcon:SetPoint("RIGHT", 0, 0)
    lowManaIcon.enabled = false
    lowManaIcon.id = const.WIDGET_KIND.LOW_MANA_ICON
    lowManaIcon._isSelected = false
    lowManaIcon._owner = button

    lowManaIcon.tex = lowManaIcon:CreateTexture(nil, "ARTWORK")
    lowManaIcon.tex:SetAllPoints(lowManaIcon)
    lowManaIcon.tex:SetTexture("Interface\\Icons\\INV_Elemental_Mote_Mana")

    function lowManaIcon:_OnIsSelected()
        self.Update(self._owner)
    end

    lowManaIcon.Enable = Enable
    lowManaIcon.Disable = Disable
    lowManaIcon.Update = Update

    lowManaIcon.SetEnabled = W.SetEnabled
    lowManaIcon.SetPosition = W.SetPosition
    lowManaIcon._SetIsSelected = W.SetIsSelected
    lowManaIcon.SetWidgetSize = W.SetWidgetSize
    lowManaIcon.SetWidgetFrameLevel = W.SetWidgetFrameLevel
end

W:RegisterCreateWidgetFunc(const.WIDGET_KIND.LOW_MANA_ICON, W.CreateLowManaIcon)
