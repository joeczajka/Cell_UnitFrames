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

menu:AddWidget(const.WIDGET_KIND.ABSORB_ICON,
    Builder.MenuOptions.Anchor,
    Builder.MenuOptions.SingleSize,
    Builder.MenuOptions.FrameLevel)

---@param button CUFUnitButton
---@param unit Unit
---@param setting OPTION_KIND
---@param subSetting string
function W.UpdateAbsorbIconWidget(button, unit, setting, subSetting)
    button.widgets.absorbIcon.Update(button)
end

Handler:RegisterWidget(W.UpdateAbsorbIconWidget, const.WIDGET_KIND.ABSORB_ICON)

-------------------------------------------------
-- MARK: Update
-------------------------------------------------

---@param button CUFUnitButton
local function Update(button)
    local unit = button.states.displayedUnit
    if not unit then return end

    local absorbIcon = button.widgets.absorbIcon
    if not absorbIcon.enabled then
        absorbIcon:Hide()
        return
    end

    if Util.SafeUnitHasAbsorb(unit) then
        absorbIcon:Show()
    elseif absorbIcon._isSelected then
        absorbIcon:Show()
    else
        absorbIcon:Hide()
    end
end

---@param self AbsorbIconWidget
local function Enable(self)
    self._owner:AddEventListener("UNIT_ABSORB_AMOUNT_CHANGED", Update)
    return true
end

---@param self AbsorbIconWidget
local function Disable(self)
    self._owner:RemoveEventListener("UNIT_ABSORB_AMOUNT_CHANGED", Update)
end

-------------------------------------------------
-- MARK: Create
-------------------------------------------------

---@param button CUFUnitButton
function W:CreateAbsorbIcon(button)
    ---@class AbsorbIconWidget: Frame, BaseWidget
    local absorbIcon = CreateFrame("Frame", button:GetName() .. "_AbsorbIcon", button)
    button.widgets.absorbIcon = absorbIcon

    absorbIcon:SetPoint("BOTTOMRIGHT", 0, 0)
    absorbIcon.enabled = false
    absorbIcon.id = const.WIDGET_KIND.ABSORB_ICON
    absorbIcon._isSelected = false
    absorbIcon._owner = button

    absorbIcon.tex = absorbIcon:CreateTexture(nil, "ARTWORK")
    absorbIcon.tex:SetAllPoints(absorbIcon)
    absorbIcon.tex:SetTexture("Interface\\Icons\\Spell_Holy_PowerWordShield")

    function absorbIcon:_OnIsSelected()
        self.Update(self._owner)
    end

    absorbIcon.Enable = Enable
    absorbIcon.Disable = Disable
    absorbIcon.Update = Update

    absorbIcon.SetEnabled = W.SetEnabled
    absorbIcon.SetPosition = W.SetPosition
    absorbIcon._SetIsSelected = W.SetIsSelected
    absorbIcon.SetWidgetSize = W.SetWidgetSize
    absorbIcon.SetWidgetFrameLevel = W.SetWidgetFrameLevel
end

W:RegisterCreateWidgetFunc(const.WIDGET_KIND.ABSORB_ICON, W.CreateAbsorbIcon)
