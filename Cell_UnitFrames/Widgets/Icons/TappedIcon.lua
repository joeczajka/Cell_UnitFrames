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

menu:AddWidget(const.WIDGET_KIND.TAPPED_ICON,
    Builder.MenuOptions.Anchor,
    Builder.MenuOptions.SingleSize,
    Builder.MenuOptions.FrameLevel)

---@param button CUFUnitButton
---@param unit Unit
---@param setting OPTION_KIND
---@param subSetting string
function W.UpdateTappedIconWidget(button, unit, setting, subSetting)
    button.widgets.tappedIcon.Update(button)
end

Handler:RegisterWidget(W.UpdateTappedIconWidget, const.WIDGET_KIND.TAPPED_ICON)

-------------------------------------------------
-- MARK: Update
-------------------------------------------------

---@param button CUFUnitButton
local function Update(button)
    local unit = button.states.displayedUnit
    if not unit then return end

    local tappedIcon = button.widgets.tappedIcon
    if not tappedIcon.enabled then
        tappedIcon:Hide()
        return
    end

    if Util.SafeUnitIsTapDenied(unit) then
        tappedIcon:Show()
    elseif tappedIcon._isSelected then
        tappedIcon:Show()
    else
        tappedIcon:Hide()
    end
end

---@param self TappedIconWidget
local function Enable(self)
    self._owner:AddEventListener("UNIT_FACTION", Update)
    self._owner:AddEventListener("UNIT_FLAGS", Update)
    return true
end

---@param self TappedIconWidget
local function Disable(self)
    self._owner:RemoveEventListener("UNIT_FACTION", Update)
    self._owner:RemoveEventListener("UNIT_FLAGS", Update)
end

-------------------------------------------------
-- MARK: Create
-------------------------------------------------

---@param button CUFUnitButton
function W:CreateTappedIcon(button)
    ---@class TappedIconWidget: Frame, BaseWidget
    local tappedIcon = CreateFrame("Frame", button:GetName() .. "_TappedIcon", button)
    button.widgets.tappedIcon = tappedIcon

    tappedIcon:SetPoint("CENTER", 0, 0)
    tappedIcon.enabled = false
    tappedIcon.id = const.WIDGET_KIND.TAPPED_ICON
    tappedIcon._isSelected = false
    tappedIcon._owner = button

    tappedIcon.tex = tappedIcon:CreateTexture(nil, "ARTWORK")
    tappedIcon.tex:SetAllPoints(tappedIcon)
    tappedIcon.tex:SetTexture("Interface\\Buttons\\UI-GroupLoot-Pass-Up")

    function tappedIcon:_OnIsSelected()
        self.Update(self._owner)
    end

    tappedIcon.Enable = Enable
    tappedIcon.Disable = Disable
    tappedIcon.Update = Update

    tappedIcon.SetEnabled = W.SetEnabled
    tappedIcon.SetPosition = W.SetPosition
    tappedIcon._SetIsSelected = W.SetIsSelected
    tappedIcon.SetWidgetSize = W.SetWidgetSize
    tappedIcon.SetWidgetFrameLevel = W.SetWidgetFrameLevel
end

W:RegisterCreateWidgetFunc(const.WIDGET_KIND.TAPPED_ICON, W.CreateTappedIcon)
