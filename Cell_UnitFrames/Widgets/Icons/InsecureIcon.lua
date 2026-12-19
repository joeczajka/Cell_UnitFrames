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

menu:AddWidget(const.WIDGET_KIND.INSECURE_ICON,
    Builder.MenuOptions.Anchor,
    Builder.MenuOptions.SingleSize,
    Builder.MenuOptions.FrameLevel)

---@param button CUFUnitButton
---@param unit Unit
---@param setting OPTION_KIND
---@param subSetting string
function W.UpdateInsecureIconWidget(button, unit, setting, subSetting)
    button.widgets.insecureIcon.Update(button)
end

Handler:RegisterWidget(W.UpdateInsecureIconWidget, const.WIDGET_KIND.INSECURE_ICON)

-------------------------------------------------
-- MARK: Update
-------------------------------------------------

---@param button CUFUnitButton
local function Update(button)
    local unit = button.states.displayedUnit
    if not unit then return end

    local insecureIcon = button.widgets.insecureIcon
    if not insecureIcon.enabled then
        insecureIcon:Hide()
        return
    end

    if Util.SafeUnitHasInsecureThreat(unit) then
        insecureIcon:Show()
    elseif insecureIcon._isSelected then
        insecureIcon:Show()
    else
        insecureIcon:Hide()
    end
end

---@param self InsecureIconWidget
local function Enable(self)
    self._owner:AddEventListener("UNIT_THREAT_SITUATION_UPDATE", Update)
    self._owner:AddEventListener("UNIT_THREAT_LIST_UPDATE", Update)
    return true
end

---@param self InsecureIconWidget
local function Disable(self)
    self._owner:RemoveEventListener("UNIT_THREAT_SITUATION_UPDATE", Update)
    self._owner:RemoveEventListener("UNIT_THREAT_LIST_UPDATE", Update)
end

-------------------------------------------------
-- MARK: Create
-------------------------------------------------

---@param button CUFUnitButton
function W:CreateInsecureIcon(button)
    ---@class InsecureIconWidget: Frame, BaseWidget
    local insecureIcon = CreateFrame("Frame", button:GetName() .. "_InsecureIcon", button)
    button.widgets.insecureIcon = insecureIcon

    insecureIcon:SetPoint("RIGHT", 0, 0)
    insecureIcon.enabled = false
    insecureIcon.id = const.WIDGET_KIND.INSECURE_ICON
    insecureIcon._isSelected = false
    insecureIcon._owner = button

    insecureIcon.tex = insecureIcon:CreateTexture(nil, "ARTWORK")
    insecureIcon.tex:SetAllPoints(insecureIcon)
    insecureIcon.tex:SetTexture("Interface\\Icons\\Ability_Defend")

    function insecureIcon:_OnIsSelected()
        self.Update(self._owner)
    end

    insecureIcon.Enable = Enable
    insecureIcon.Disable = Disable
    insecureIcon.Update = Update

    insecureIcon.SetEnabled = W.SetEnabled
    insecureIcon.SetPosition = W.SetPosition
    insecureIcon._SetIsSelected = W.SetIsSelected
    insecureIcon.SetWidgetSize = W.SetWidgetSize
    insecureIcon.SetWidgetFrameLevel = W.SetWidgetFrameLevel
end

W:RegisterCreateWidgetFunc(const.WIDGET_KIND.INSECURE_ICON, W.CreateInsecureIcon)
