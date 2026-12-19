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

menu:AddWidget(const.WIDGET_KIND.STAGGER_ICON,
    Builder.MenuOptions.Anchor,
    Builder.MenuOptions.SingleSize,
    Builder.MenuOptions.FrameLevel)

---@param button CUFUnitButton
---@param unit Unit
---@param setting OPTION_KIND
---@param subSetting string
function W.UpdateStaggerIconWidget(button, unit, setting, subSetting)
    button.widgets.staggerIcon.Update(button)
end

Handler:RegisterWidget(W.UpdateStaggerIconWidget, const.WIDGET_KIND.STAGGER_ICON)

-------------------------------------------------
-- MARK: Update
-------------------------------------------------

---@param button CUFUnitButton
local function Update(button)
    local unit = button.states.displayedUnit
    if not unit then return end

    local staggerIcon = button.widgets.staggerIcon
    if not staggerIcon.enabled then
        staggerIcon:Hide()
        return
    end

    if Util.SafeUnitHasStagger(unit) then
        staggerIcon:Show()
    elseif staggerIcon._isSelected then
        staggerIcon:Show()
    else
        staggerIcon:Hide()
    end
end

---@param self StaggerIconWidget
local function Enable(self)
    self._owner:AddEventListener("UNIT_HEALTH", Update)
    self._owner:AddEventListener("UNIT_MAXHEALTH", Update)
    self._owner:AddEventListener("UNIT_AURA", Update)
    return true
end

---@param self StaggerIconWidget
local function Disable(self)
    self._owner:RemoveEventListener("UNIT_HEALTH", Update)
    self._owner:RemoveEventListener("UNIT_MAXHEALTH", Update)
    self._owner:RemoveEventListener("UNIT_AURA", Update)
end

-------------------------------------------------
-- MARK: Create
-------------------------------------------------

---@param button CUFUnitButton
function W:CreateStaggerIcon(button)
    ---@class StaggerIconWidget: Frame, BaseWidget
    local staggerIcon = CreateFrame("Frame", button:GetName() .. "_StaggerIcon", button)
    button.widgets.staggerIcon = staggerIcon

    staggerIcon:SetPoint("BOTTOMLEFT", 0, 0)
    staggerIcon.enabled = false
    staggerIcon.id = const.WIDGET_KIND.STAGGER_ICON
    staggerIcon._isSelected = false
    staggerIcon._owner = button

    staggerIcon.tex = staggerIcon:CreateTexture(nil, "ARTWORK")
    staggerIcon.tex:SetAllPoints(staggerIcon)
    staggerIcon.tex:SetTexture("Interface\\Icons\\Ability_Monk_IronskinBrew")

    function staggerIcon:_OnIsSelected()
        self.Update(self._owner)
    end

    staggerIcon.Enable = Enable
    staggerIcon.Disable = Disable
    staggerIcon.Update = Update

    staggerIcon.SetEnabled = W.SetEnabled
    staggerIcon.SetPosition = W.SetPosition
    staggerIcon._SetIsSelected = W.SetIsSelected
    staggerIcon.SetWidgetSize = W.SetWidgetSize
    staggerIcon.SetWidgetFrameLevel = W.SetWidgetFrameLevel
end

W:RegisterCreateWidgetFunc(const.WIDGET_KIND.STAGGER_ICON, W.CreateStaggerIcon)
