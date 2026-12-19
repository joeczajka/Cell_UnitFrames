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

menu:AddWidget(const.WIDGET_KIND.SOFT_TARGET_ICON,
    Builder.MenuOptions.Anchor,
    Builder.MenuOptions.SingleSize,
    Builder.MenuOptions.FrameLevel)

---@param button CUFUnitButton
---@param unit Unit
---@param setting OPTION_KIND
---@param subSetting string
function W.UpdateSoftTargetIconWidget(button, unit, setting, subSetting)
    button.widgets.softTargetIcon.Update(button)
end

Handler:RegisterWidget(W.UpdateSoftTargetIconWidget, const.WIDGET_KIND.SOFT_TARGET_ICON)

-------------------------------------------------
-- MARK: Update
-------------------------------------------------

---@param button CUFUnitButton
local function Update(button)
    local unit = button.states.displayedUnit
    if not unit then return end

    local softTargetIcon = button.widgets.softTargetIcon
    if not softTargetIcon.enabled then
        softTargetIcon:Hide()
        return
    end

    if Util.SafeUnitIsSoftTarget(unit) then
        softTargetIcon:Show()
    elseif softTargetIcon._isSelected then
        softTargetIcon:Show()
    else
        softTargetIcon:Hide()
    end
end

---@param self SoftTargetIconWidget
local function Enable(self)
    self._owner:AddEventListener("PLAYER_SOFT_ENEMY_CHANGED", Update, true)
    self._owner:AddEventListener("PLAYER_SOFT_FRIEND_CHANGED", Update, true)
    self._owner:AddEventListener("PLAYER_SOFT_INTERACT_CHANGED", Update, true)
    return true
end

---@param self SoftTargetIconWidget
local function Disable(self)
    self._owner:RemoveEventListener("PLAYER_SOFT_ENEMY_CHANGED", Update)
    self._owner:RemoveEventListener("PLAYER_SOFT_FRIEND_CHANGED", Update)
    self._owner:RemoveEventListener("PLAYER_SOFT_INTERACT_CHANGED", Update)
end

-------------------------------------------------
-- MARK: Create
-------------------------------------------------

---@param button CUFUnitButton
function W:CreateSoftTargetIcon(button)
    ---@class SoftTargetIconWidget: Frame, BaseWidget
    local softTargetIcon = CreateFrame("Frame", button:GetName() .. "_SoftTargetIcon", button)
    button.widgets.softTargetIcon = softTargetIcon

    softTargetIcon:SetPoint("TOPRIGHT", 0, 0)
    softTargetIcon.enabled = false
    softTargetIcon.id = const.WIDGET_KIND.SOFT_TARGET_ICON
    softTargetIcon._isSelected = false
    softTargetIcon._owner = button

    softTargetIcon.tex = softTargetIcon:CreateTexture(nil, "ARTWORK")
    softTargetIcon.tex:SetAllPoints(softTargetIcon)
    softTargetIcon.tex:SetTexture("Interface\\Cursor\\Crosshairs")

    function softTargetIcon:_OnIsSelected()
        self.Update(self._owner)
    end

    softTargetIcon.Enable = Enable
    softTargetIcon.Disable = Disable
    softTargetIcon.Update = Update

    softTargetIcon.SetEnabled = W.SetEnabled
    softTargetIcon.SetPosition = W.SetPosition
    softTargetIcon._SetIsSelected = W.SetIsSelected
    softTargetIcon.SetWidgetSize = W.SetWidgetSize
    softTargetIcon.SetWidgetFrameLevel = W.SetWidgetFrameLevel
end

W:RegisterCreateWidgetFunc(const.WIDGET_KIND.SOFT_TARGET_ICON, W.CreateSoftTargetIcon)
