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

menu:AddWidget(const.WIDGET_KIND.THREAT_ICON,
    Builder.MenuOptions.Anchor,
    Builder.MenuOptions.SingleSize,
    Builder.MenuOptions.FrameLevel)

---@param button CUFUnitButton
---@param unit Unit
---@param setting OPTION_KIND
---@param subSetting string
function W.UpdateThreatIconWidget(button, unit, setting, subSetting)
    button.widgets.threatIcon.Update(button)
end

Handler:RegisterWidget(W.UpdateThreatIconWidget, const.WIDGET_KIND.THREAT_ICON)

-------------------------------------------------
-- MARK: Update
-------------------------------------------------

---@param button CUFUnitButton
local function Update(button)
    local unit = button.states.displayedUnit
    if not unit then return end

    local threatIcon = button.widgets.threatIcon
    if not threatIcon.enabled then
        threatIcon:Hide()
        return
    end

    local status = Util.SafeUnitThreatSituation(unit)
    if status and status > 0 then
        local r, g, b = GetThreatStatusColor(status)
        threatIcon.tex:SetVertexColor(r or 1, g or 1, b or 0)
        threatIcon:Show()
    elseif threatIcon._isSelected then
        local r, g, b = GetThreatStatusColor(3)
        threatIcon.tex:SetVertexColor(r or 1, g or 0, b or 0)
        threatIcon:Show()
    else
        threatIcon:Hide()
    end
end

---@param self ThreatIconWidget
local function Enable(self)
    self._owner:AddEventListener("UNIT_THREAT_SITUATION_UPDATE", Update)
    self._owner:AddEventListener("UNIT_THREAT_LIST_UPDATE", Update)
    return true
end

---@param self ThreatIconWidget
local function Disable(self)
    self._owner:RemoveEventListener("UNIT_THREAT_SITUATION_UPDATE", Update)
    self._owner:RemoveEventListener("UNIT_THREAT_LIST_UPDATE", Update)
end

-------------------------------------------------
-- MARK: Create
-------------------------------------------------

---@param button CUFUnitButton
function W:CreateThreatIcon(button)
    ---@class ThreatIconWidget: Frame, BaseWidget
    local threatIcon = CreateFrame("Frame", button:GetName() .. "_ThreatIcon", button)
    button.widgets.threatIcon = threatIcon

    threatIcon:SetPoint("TOPLEFT", 0, 0)
    threatIcon.enabled = false
    threatIcon.id = const.WIDGET_KIND.THREAT_ICON
    threatIcon._isSelected = false
    threatIcon._owner = button

    threatIcon.tex = threatIcon:CreateTexture(nil, "ARTWORK")
    threatIcon.tex:SetAllPoints(threatIcon)
    threatIcon.tex:SetTexture("Interface\\Buttons\\WHITE8X8")
    threatIcon.tex:SetVertexColor(1, 0, 0)

    function threatIcon:_OnIsSelected()
        self.Update(self._owner)
    end

    threatIcon.Enable = Enable
    threatIcon.Disable = Disable
    threatIcon.Update = Update

    threatIcon.SetEnabled = W.SetEnabled
    threatIcon.SetPosition = W.SetPosition
    threatIcon._SetIsSelected = W.SetIsSelected
    threatIcon.SetWidgetSize = W.SetWidgetSize
    threatIcon.SetWidgetFrameLevel = W.SetWidgetFrameLevel
end

W:RegisterCreateWidgetFunc(const.WIDGET_KIND.THREAT_ICON, W.CreateThreatIcon)
