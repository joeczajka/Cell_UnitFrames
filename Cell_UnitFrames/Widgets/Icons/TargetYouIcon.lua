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

menu:AddWidget(const.WIDGET_KIND.TARGET_YOU_ICON,
    Builder.MenuOptions.Anchor,
    Builder.MenuOptions.SingleSize,
    Builder.MenuOptions.FrameLevel)

---@param button CUFUnitButton
---@param unit Unit
---@param setting OPTION_KIND
---@param subSetting string
function W.UpdateTargetYouIconWidget(button, unit, setting, subSetting)
    button.widgets.targetYouIcon.Update(button)
end

Handler:RegisterWidget(W.UpdateTargetYouIconWidget, const.WIDGET_KIND.TARGET_YOU_ICON)

-------------------------------------------------
-- MARK: Update
-------------------------------------------------

---@param button CUFUnitButton
local function Update(button)
    local unit = button.states.displayedUnit
    if not unit then return end

    local targetYouIcon = button.widgets.targetYouIcon
    if not targetYouIcon.enabled then
        targetYouIcon:Hide()
        return
    end

    if Util.SafeUnitIsTargetingPlayer(unit) then
        targetYouIcon:Show()
    elseif targetYouIcon._isSelected then
        targetYouIcon:Show()
    else
        targetYouIcon:Hide()
    end
end

---@param self TargetYouIconWidget
local function Enable(self)
    self._owner:AddEventListener("UNIT_TARGET", Update)
    return true
end

---@param self TargetYouIconWidget
local function Disable(self)
    self._owner:RemoveEventListener("UNIT_TARGET", Update)
end

-------------------------------------------------
-- MARK: Create
-------------------------------------------------

---@param button CUFUnitButton
function W:CreateTargetYouIcon(button)
    ---@class TargetYouIconWidget: Frame, BaseWidget
    local targetYouIcon = CreateFrame("Frame", button:GetName() .. "_TargetYouIcon", button)
    button.widgets.targetYouIcon = targetYouIcon

    targetYouIcon:SetPoint("TOP", 0, 0)
    targetYouIcon.enabled = false
    targetYouIcon.id = const.WIDGET_KIND.TARGET_YOU_ICON
    targetYouIcon._isSelected = false
    targetYouIcon._owner = button

    targetYouIcon.tex = targetYouIcon:CreateTexture(nil, "ARTWORK")
    targetYouIcon.tex:SetAllPoints(targetYouIcon)
    targetYouIcon.tex:SetTexture("Interface\\CURSOR\\Attack")

    function targetYouIcon:_OnIsSelected()
        self.Update(self._owner)
    end

    targetYouIcon.Enable = Enable
    targetYouIcon.Disable = Disable
    targetYouIcon.Update = Update

    targetYouIcon.SetEnabled = W.SetEnabled
    targetYouIcon.SetPosition = W.SetPosition
    targetYouIcon._SetIsSelected = W.SetIsSelected
    targetYouIcon.SetWidgetSize = W.SetWidgetSize
    targetYouIcon.SetWidgetFrameLevel = W.SetWidgetFrameLevel
end

W:RegisterCreateWidgetFunc(const.WIDGET_KIND.TARGET_YOU_ICON, W.CreateTargetYouIcon)
