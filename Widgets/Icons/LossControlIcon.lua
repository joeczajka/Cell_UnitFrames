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

menu:AddWidget(const.WIDGET_KIND.LOSS_CONTROL_ICON,
    Builder.MenuOptions.Anchor,
    Builder.MenuOptions.SingleSize,
    Builder.MenuOptions.FrameLevel)

---@param button CUFUnitButton
---@param unit Unit
---@param setting OPTION_KIND
---@param subSetting string
function W.UpdateLossControlIconWidget(button, unit, setting, subSetting)
    button.widgets.lossControlIcon.Update(button)
end

Handler:RegisterWidget(W.UpdateLossControlIconWidget, const.WIDGET_KIND.LOSS_CONTROL_ICON)

-------------------------------------------------
-- MARK: Update
-------------------------------------------------

---@param button CUFUnitButton
local function Update(button)
    local unit = button.states.displayedUnit
    if not unit then return end

    local lossControlIcon = button.widgets.lossControlIcon
    if not lossControlIcon.enabled then
        lossControlIcon:Hide()
        return
    end

    if Util.SafeUnitHasLossOfControl(unit) then
        lossControlIcon:Show()
    elseif lossControlIcon._isSelected then
        lossControlIcon:Show()
    else
        lossControlIcon:Hide()
    end
end

---@param self LossControlIconWidget
local function Enable(self)
    self._owner:AddEventListener("LOSS_OF_CONTROL_ADDED", Update, true)
    self._owner:AddEventListener("LOSS_OF_CONTROL_UPDATE", Update, true)
    return true
end

---@param self LossControlIconWidget
local function Disable(self)
    self._owner:RemoveEventListener("LOSS_OF_CONTROL_ADDED", Update)
    self._owner:RemoveEventListener("LOSS_OF_CONTROL_UPDATE", Update)
end

-------------------------------------------------
-- MARK: Create
-------------------------------------------------

---@param button CUFUnitButton
function W:CreateLossControlIcon(button)
    ---@class LossControlIconWidget: Frame, BaseWidget
    local lossControlIcon = CreateFrame("Frame", button:GetName() .. "_LossControlIcon", button)
    button.widgets.lossControlIcon = lossControlIcon

    lossControlIcon:SetPoint("LEFT", 0, 0)
    lossControlIcon.enabled = false
    lossControlIcon.id = const.WIDGET_KIND.LOSS_CONTROL_ICON
    lossControlIcon._isSelected = false
    lossControlIcon._owner = button

    lossControlIcon.tex = lossControlIcon:CreateTexture(nil, "ARTWORK")
    lossControlIcon.tex:SetAllPoints(lossControlIcon)
    lossControlIcon.tex:SetTexture("Interface\\Icons\\Spell_Frost_Stun")

    function lossControlIcon:_OnIsSelected()
        self.Update(self._owner)
    end

    lossControlIcon.Enable = Enable
    lossControlIcon.Disable = Disable
    lossControlIcon.Update = Update

    lossControlIcon.SetEnabled = W.SetEnabled
    lossControlIcon.SetPosition = W.SetPosition
    lossControlIcon._SetIsSelected = W.SetIsSelected
    lossControlIcon.SetWidgetSize = W.SetWidgetSize
    lossControlIcon.SetWidgetFrameLevel = W.SetWidgetFrameLevel
end

W:RegisterCreateWidgetFunc(const.WIDGET_KIND.LOSS_CONTROL_ICON, W.CreateLossControlIcon)
