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

menu:AddWidget(const.WIDGET_KIND.SPEC_ICON,
    Builder.MenuOptions.Anchor,
    Builder.MenuOptions.SingleSize,
    Builder.MenuOptions.FrameLevel)

---@param button CUFUnitButton
---@param unit Unit
---@param setting OPTION_KIND
---@param subSetting string
function W.UpdateSpecIconWidget(button, unit, setting, subSetting)
    button.widgets.specIcon.Update(button)
end

Handler:RegisterWidget(W.UpdateSpecIconWidget, const.WIDGET_KIND.SPEC_ICON)

-------------------------------------------------
-- MARK: Update
-------------------------------------------------

---@param button CUFUnitButton
local function Update(button)
    local unit = button.states.displayedUnit
    if not unit then return end

    local specIcon = button.widgets.specIcon
    if not specIcon.enabled then
        specIcon:Hide()
        return
    end

    local _, icon = Util.SafeUnitSpec(unit)
    if icon then
        specIcon.tex:SetTexture(icon)
        specIcon:Show()
    elseif specIcon._isSelected then
        specIcon.tex:SetTexture("Interface\\Icons\\INV_Misc_QuestionMark")
        specIcon:Show()
    else
        specIcon:Hide()
    end
end

---@param self SpecIconWidget
local function Enable(self)
    self._owner:AddEventListener("PLAYER_SPECIALIZATION_CHANGED", Update, true)
    self._owner:AddEventListener("PLAYER_ENTERING_WORLD", Update, true)
    return true
end

---@param self SpecIconWidget
local function Disable(self)
    self._owner:RemoveEventListener("PLAYER_SPECIALIZATION_CHANGED", Update)
    self._owner:RemoveEventListener("PLAYER_ENTERING_WORLD", Update)
end

-------------------------------------------------
-- MARK: Create
-------------------------------------------------

---@param button CUFUnitButton
function W:CreateSpecIcon(button)
    ---@class SpecIconWidget: Frame, BaseWidget
    local specIcon = CreateFrame("Frame", button:GetName() .. "_SpecIcon", button)
    button.widgets.specIcon = specIcon

    specIcon:SetPoint("TOPLEFT", 0, 0)
    specIcon.enabled = false
    specIcon.id = const.WIDGET_KIND.SPEC_ICON
    specIcon._isSelected = false
    specIcon._owner = button

    specIcon.tex = specIcon:CreateTexture(nil, "ARTWORK")
    specIcon.tex:SetAllPoints(specIcon)
    specIcon.tex:SetTexture("Interface\\Icons\\INV_Misc_QuestionMark")

    function specIcon:_OnIsSelected()
        self.Update(self._owner)
    end

    specIcon.Enable = Enable
    specIcon.Disable = Disable
    specIcon.Update = Update

    specIcon.SetEnabled = W.SetEnabled
    specIcon.SetPosition = W.SetPosition
    specIcon._SetIsSelected = W.SetIsSelected
    specIcon.SetWidgetSize = W.SetWidgetSize
    specIcon.SetWidgetFrameLevel = W.SetWidgetFrameLevel
end

W:RegisterCreateWidgetFunc(const.WIDGET_KIND.SPEC_ICON, W.CreateSpecIcon)
