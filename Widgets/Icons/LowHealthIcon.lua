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

menu:AddWidget(const.WIDGET_KIND.LOW_HEALTH_ICON,
    Builder.MenuOptions.Anchor,
    Builder.MenuOptions.SingleSize,
    Builder.MenuOptions.FrameLevel)

---@param button CUFUnitButton
---@param unit Unit
---@param setting OPTION_KIND
---@param subSetting string
function W.UpdateLowHealthIconWidget(button, unit, setting, subSetting)
    button.widgets.lowHealthIcon.Update(button)
end

Handler:RegisterWidget(W.UpdateLowHealthIconWidget, const.WIDGET_KIND.LOW_HEALTH_ICON)

-------------------------------------------------
-- MARK: Update
-------------------------------------------------

---@param button CUFUnitButton
local function Update(button)
    local unit = button.states.displayedUnit
    if not unit then return end

    local lowHealthIcon = button.widgets.lowHealthIcon
    if not lowHealthIcon.enabled then
        lowHealthIcon:Hide()
        return
    end

    if Util.SafeUnitIsLowHealth(unit) then
        lowHealthIcon:Show()
    elseif lowHealthIcon._isSelected then
        lowHealthIcon:Show()
    else
        lowHealthIcon:Hide()
    end
end

---@param self LowHealthIconWidget
local function Enable(self)
    self._owner:AddEventListener("UNIT_HEALTH", Update)
    self._owner:AddEventListener("UNIT_MAXHEALTH", Update)
    return true
end

---@param self LowHealthIconWidget
local function Disable(self)
    self._owner:RemoveEventListener("UNIT_HEALTH", Update)
    self._owner:RemoveEventListener("UNIT_MAXHEALTH", Update)
end

-------------------------------------------------
-- MARK: Create
-------------------------------------------------

---@param button CUFUnitButton
function W:CreateLowHealthIcon(button)
    ---@class LowHealthIconWidget: Frame, BaseWidget
    local lowHealthIcon = CreateFrame("Frame", button:GetName() .. "_LowHealthIcon", button)
    button.widgets.lowHealthIcon = lowHealthIcon

    lowHealthIcon:SetPoint("BOTTOM", 0, 0)
    lowHealthIcon.enabled = false
    lowHealthIcon.id = const.WIDGET_KIND.LOW_HEALTH_ICON
    lowHealthIcon._isSelected = false
    lowHealthIcon._owner = button

    lowHealthIcon.tex = lowHealthIcon:CreateTexture(nil, "ARTWORK")
    lowHealthIcon.tex:SetAllPoints(lowHealthIcon)
    lowHealthIcon.tex:SetTexture("Interface\\Icons\\INV_Misc_Bandage_08")

    function lowHealthIcon:_OnIsSelected()
        self.Update(self._owner)
    end

    lowHealthIcon.Enable = Enable
    lowHealthIcon.Disable = Disable
    lowHealthIcon.Update = Update

    lowHealthIcon.SetEnabled = W.SetEnabled
    lowHealthIcon.SetPosition = W.SetPosition
    lowHealthIcon._SetIsSelected = W.SetIsSelected
    lowHealthIcon.SetWidgetSize = W.SetWidgetSize
    lowHealthIcon.SetWidgetFrameLevel = W.SetWidgetFrameLevel
end

W:RegisterCreateWidgetFunc(const.WIDGET_KIND.LOW_HEALTH_ICON, W.CreateLowHealthIcon)
