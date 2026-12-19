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

menu:AddWidget(const.WIDGET_KIND.FOCUS_ICON,
    Builder.MenuOptions.Anchor,
    Builder.MenuOptions.SingleSize,
    Builder.MenuOptions.FrameLevel)

---@param button CUFUnitButton
---@param unit Unit
---@param setting OPTION_KIND
---@param subSetting string
function W.UpdateFocusIconWidget(button, unit, setting, subSetting)
    button.widgets.focusIcon.Update(button)
end

Handler:RegisterWidget(W.UpdateFocusIconWidget, const.WIDGET_KIND.FOCUS_ICON)

-------------------------------------------------
-- MARK: Update
-------------------------------------------------

---@param button CUFUnitButton
local function Update(button)
    local unit = button.states.displayedUnit
    if not unit then return end

    local focusIcon = button.widgets.focusIcon
    if not focusIcon.enabled then
        focusIcon:Hide()
        return
    end

    if Util.SafeUnitIsUnit(unit, "focus") then
        focusIcon:Show()
    elseif focusIcon._isSelected then
        focusIcon:Show()
    else
        focusIcon:Hide()
    end
end

---@param self FocusIconWidget
local function Enable(self)
    self._owner:AddEventListener("PLAYER_FOCUS_CHANGED", Update, true)
    return true
end

---@param self FocusIconWidget
local function Disable(self)
    self._owner:RemoveEventListener("PLAYER_FOCUS_CHANGED", Update)
end

-------------------------------------------------
-- MARK: Create
-------------------------------------------------

---@param button CUFUnitButton
function W:CreateFocusIcon(button)
    ---@class FocusIconWidget: Frame, BaseWidget
    local focusIcon = CreateFrame("Frame", button:GetName() .. "_FocusIcon", button)
    button.widgets.focusIcon = focusIcon

    focusIcon:SetPoint("TOP", 0, 0)
    focusIcon.enabled = false
    focusIcon.id = const.WIDGET_KIND.FOCUS_ICON
    focusIcon._isSelected = false
    focusIcon._owner = button

    focusIcon.tex = focusIcon:CreateTexture(nil, "ARTWORK")
    focusIcon.tex:SetAllPoints(focusIcon)
    focusIcon.tex:SetTexture("Interface\\Minimap\\Tracking\\Focus")

    function focusIcon:_OnIsSelected()
        self.Update(self._owner)
    end

    focusIcon.Enable = Enable
    focusIcon.Disable = Disable
    focusIcon.Update = Update

    focusIcon.SetEnabled = W.SetEnabled
    focusIcon.SetPosition = W.SetPosition
    focusIcon._SetIsSelected = W.SetIsSelected
    focusIcon.SetWidgetSize = W.SetWidgetSize
    focusIcon.SetWidgetFrameLevel = W.SetWidgetFrameLevel
end

W:RegisterCreateWidgetFunc(const.WIDGET_KIND.FOCUS_ICON, W.CreateFocusIcon)
