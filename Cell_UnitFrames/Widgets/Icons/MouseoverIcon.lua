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

menu:AddWidget(const.WIDGET_KIND.MOUSEOVER_ICON,
    Builder.MenuOptions.Anchor,
    Builder.MenuOptions.SingleSize,
    Builder.MenuOptions.FrameLevel)

---@param button CUFUnitButton
---@param unit Unit
---@param setting OPTION_KIND
---@param subSetting string
function W.UpdateMouseoverIconWidget(button, unit, setting, subSetting)
    button.widgets.mouseoverIcon.Update(button)
end

Handler:RegisterWidget(W.UpdateMouseoverIconWidget, const.WIDGET_KIND.MOUSEOVER_ICON)

-------------------------------------------------
-- MARK: Update
-------------------------------------------------

---@param button CUFUnitButton
local function Update(button)
    local unit = button.states.displayedUnit
    if not unit then return end

    local mouseoverIcon = button.widgets.mouseoverIcon
    if not mouseoverIcon.enabled then
        mouseoverIcon:Hide()
        return
    end

    if Util.SafeUnitIsMouseover(unit) then
        mouseoverIcon:Show()
    elseif mouseoverIcon._isSelected then
        mouseoverIcon:Show()
    else
        mouseoverIcon:Hide()
    end
end

---@param self MouseoverIconWidget
local function Enable(self)
    self._owner:AddEventListener("UPDATE_MOUSEOVER_UNIT", Update, true)
    return true
end

---@param self MouseoverIconWidget
local function Disable(self)
    self._owner:RemoveEventListener("UPDATE_MOUSEOVER_UNIT", Update)
end

-------------------------------------------------
-- MARK: Create
-------------------------------------------------

---@param button CUFUnitButton
function W:CreateMouseoverIcon(button)
    ---@class MouseoverIconWidget: Frame, BaseWidget
    local mouseoverIcon = CreateFrame("Frame", button:GetName() .. "_MouseoverIcon", button)
    button.widgets.mouseoverIcon = mouseoverIcon

    mouseoverIcon:SetPoint("RIGHT", 0, 0)
    mouseoverIcon.enabled = false
    mouseoverIcon.id = const.WIDGET_KIND.MOUSEOVER_ICON
    mouseoverIcon._isSelected = false
    mouseoverIcon._owner = button

    mouseoverIcon.tex = mouseoverIcon:CreateTexture(nil, "ARTWORK")
    mouseoverIcon.tex:SetAllPoints(mouseoverIcon)
    mouseoverIcon.tex:SetTexture("Interface\\CURSOR\\Point")

    function mouseoverIcon:_OnIsSelected()
        self.Update(self._owner)
    end

    mouseoverIcon.Enable = Enable
    mouseoverIcon.Disable = Disable
    mouseoverIcon.Update = Update

    mouseoverIcon.SetEnabled = W.SetEnabled
    mouseoverIcon.SetPosition = W.SetPosition
    mouseoverIcon._SetIsSelected = W.SetIsSelected
    mouseoverIcon.SetWidgetSize = W.SetWidgetSize
    mouseoverIcon.SetWidgetFrameLevel = W.SetWidgetFrameLevel
end

W:RegisterCreateWidgetFunc(const.WIDGET_KIND.MOUSEOVER_ICON, W.CreateMouseoverIcon)
