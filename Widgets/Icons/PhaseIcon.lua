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

menu:AddWidget(const.WIDGET_KIND.PHASE_ICON,
    Builder.MenuOptions.Anchor,
    Builder.MenuOptions.SingleSize,
    Builder.MenuOptions.FrameLevel)

---@param button CUFUnitButton
---@param unit Unit
---@param setting OPTION_KIND
---@param subSetting string
function W.UpdatePhaseIconWidget(button, unit, setting, subSetting)
    button.widgets.phaseIcon.Update(button)
end

Handler:RegisterWidget(W.UpdatePhaseIconWidget, const.WIDGET_KIND.PHASE_ICON)

-------------------------------------------------
-- MARK: Update
-------------------------------------------------

---@param button CUFUnitButton
local function Update(button)
    local unit = button.states.displayedUnit
    if not unit then return end

    local phaseIcon = button.widgets.phaseIcon
    if not phaseIcon.enabled then
        phaseIcon:Hide()
        return
    end

    local reason = Util.SafeUnitPhaseReason(unit)
    local show = reason ~= nil
        and Util.SafeUnitIsPlayer(unit)
        and Util.SafeUnitIsConnected(unit)

    if show then
        phaseIcon:Show()
    elseif phaseIcon._isSelected then
        phaseIcon:Show()
    else
        phaseIcon:Hide()
    end
end

---@param self PhaseIconWidget
local function Enable(self)
    self._owner:AddEventListener("UNIT_PHASE", Update)
    self._owner:AddEventListener("UNIT_CONNECTION", Update)
    self._owner:AddEventListener("UNIT_FLAGS", Update)
    return true
end

---@param self PhaseIconWidget
local function Disable(self)
    self._owner:RemoveEventListener("UNIT_PHASE", Update)
    self._owner:RemoveEventListener("UNIT_CONNECTION", Update)
    self._owner:RemoveEventListener("UNIT_FLAGS", Update)
end

-------------------------------------------------
-- MARK: Create
-------------------------------------------------

---@param button CUFUnitButton
function W:CreatePhaseIcon(button)
    ---@class PhaseIconWidget: Frame, BaseWidget
    local phaseIcon = CreateFrame("Frame", button:GetName() .. "_PhaseIcon", button)
    button.widgets.phaseIcon = phaseIcon

    phaseIcon:SetPoint("TOPLEFT", 0, 0)
    phaseIcon.enabled = false
    phaseIcon.id = const.WIDGET_KIND.PHASE_ICON
    phaseIcon._isSelected = false
    phaseIcon._owner = button

    phaseIcon.tex = phaseIcon:CreateTexture(nil, "ARTWORK")
    phaseIcon.tex:SetAllPoints(phaseIcon)
    phaseIcon.tex:SetTexture("Interface\\TargetingFrame\\UI-PhasingIcon")

    function phaseIcon:_OnIsSelected()
        self.Update(self._owner)
    end

    phaseIcon.Enable = Enable
    phaseIcon.Disable = Disable
    phaseIcon.Update = Update

    phaseIcon.SetEnabled = W.SetEnabled
    phaseIcon.SetPosition = W.SetPosition
    phaseIcon._SetIsSelected = W.SetIsSelected
    phaseIcon.SetWidgetSize = W.SetWidgetSize
    phaseIcon.SetWidgetFrameLevel = W.SetWidgetFrameLevel
end

W:RegisterCreateWidgetFunc(const.WIDGET_KIND.PHASE_ICON, W.CreatePhaseIcon)
