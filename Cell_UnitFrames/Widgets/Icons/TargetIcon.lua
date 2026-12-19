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

menu:AddWidget(const.WIDGET_KIND.TARGET_ICON,
    Builder.MenuOptions.Anchor,
    Builder.MenuOptions.SingleSize,
    Builder.MenuOptions.FrameLevel)

---@param button CUFUnitButton
---@param unit Unit
---@param setting OPTION_KIND
---@param subSetting string
function W.UpdateTargetIconWidget(button, unit, setting, subSetting)
    button.widgets.targetIcon.Update(button)
end

Handler:RegisterWidget(W.UpdateTargetIconWidget, const.WIDGET_KIND.TARGET_ICON)

-------------------------------------------------
-- MARK: Update
-------------------------------------------------

---@param button CUFUnitButton
local function Update(button)
    local unit = button.states.displayedUnit
    if not unit then return end

    local targetIcon = button.widgets.targetIcon
    if not targetIcon.enabled then
        targetIcon:Hide()
        return
    end

    if Util.SafeUnitIsUnit(unit, "target") then
        targetIcon:Show()
    elseif targetIcon._isSelected then
        targetIcon:Show()
    else
        targetIcon:Hide()
    end
end

---@param self TargetIconWidget
local function Enable(self)
    self._owner:AddEventListener("PLAYER_TARGET_CHANGED", Update, true)
    return true
end

---@param self TargetIconWidget
local function Disable(self)
    self._owner:RemoveEventListener("PLAYER_TARGET_CHANGED", Update)
end

-------------------------------------------------
-- MARK: Create
-------------------------------------------------

---@param button CUFUnitButton
function W:CreateTargetIcon(button)
    ---@class TargetIconWidget: Frame, BaseWidget
    local targetIcon = CreateFrame("Frame", button:GetName() .. "_TargetIcon", button)
    button.widgets.targetIcon = targetIcon

    targetIcon:SetPoint("BOTTOM", 0, 0)
    targetIcon.enabled = false
    targetIcon.id = const.WIDGET_KIND.TARGET_ICON
    targetIcon._isSelected = false
    targetIcon._owner = button

    targetIcon.tex = targetIcon:CreateTexture(nil, "ARTWORK")
    targetIcon.tex:SetAllPoints(targetIcon)
    targetIcon.tex:SetTexture("Interface\\Minimap\\Tracking\\Target")

    function targetIcon:_OnIsSelected()
        self.Update(self._owner)
    end

    targetIcon.Enable = Enable
    targetIcon.Disable = Disable
    targetIcon.Update = Update

    targetIcon.SetEnabled = W.SetEnabled
    targetIcon.SetPosition = W.SetPosition
    targetIcon._SetIsSelected = W.SetIsSelected
    targetIcon.SetWidgetSize = W.SetWidgetSize
    targetIcon.SetWidgetFrameLevel = W.SetWidgetFrameLevel
end

W:RegisterCreateWidgetFunc(const.WIDGET_KIND.TARGET_ICON, W.CreateTargetIcon)
