---@class CUF
local CUF = select(2, ...)

local Cell = CUF.Cell
local F = Cell.funcs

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

menu:AddWidget(const.WIDGET_KIND.PVP_ICON,
    Builder.MenuOptions.Anchor,
    Builder.MenuOptions.SingleSize,
    Builder.MenuOptions.FrameLevel)

---@param button CUFUnitButton
---@param unit Unit
---@param setting OPTION_KIND
---@param subSetting string
function W.UpdatePvPIconWidget(button, unit, setting, subSetting)
    button.widgets.pvpIcon.Update(button)
end

Handler:RegisterWidget(W.UpdatePvPIconWidget, const.WIDGET_KIND.PVP_ICON)

-------------------------------------------------
-- MARK: Update
-------------------------------------------------

local TEX_FFA = "Interface\\TargetingFrame\\UI-PVP-FFA"
local TEX_ALLIANCE = "Interface\\TargetingFrame\\UI-PVP-Alliance"
local TEX_HORDE = "Interface\\TargetingFrame\\UI-PVP-Horde"

---@param button CUFUnitButton
local function Update(button)
    local unit = button.states.displayedUnit
    if not unit then return end

    local pvpIcon = button.widgets.pvpIcon
    if not pvpIcon.enabled then
        pvpIcon:Hide()
        return
    end

    local isFFA = Util.SafeUnitIsPVPFreeForAll(unit)
    local isPVP = Util.SafeUnitIsPVP(unit)

    if isFFA then
        pvpIcon.tex:SetTexture(TEX_FFA)
        pvpIcon.tex:SetTexCoord(0, 0.625, 0, 0.625)
        pvpIcon:Show()
    elseif isPVP then
        local faction = UnitFactionGroup(unit)
        if faction ~= nil and F.IsSecretValue and F.IsSecretValue(faction) then
            pvpIcon:Hide()
            return
        end
        if faction == "Horde" then
            pvpIcon.tex:SetTexture(TEX_HORDE)
            pvpIcon.tex:SetTexCoord(0.08, 0.58, 0.045, 0.545)
            pvpIcon:Show()
        elseif faction == "Alliance" then
            pvpIcon.tex:SetTexture(TEX_ALLIANCE)
            pvpIcon.tex:SetTexCoord(0.07, 0.58, 0.06, 0.57)
            pvpIcon:Show()
        elseif pvpIcon._isSelected then
            pvpIcon.tex:SetTexture(TEX_ALLIANCE)
            pvpIcon.tex:SetTexCoord(0.07, 0.58, 0.06, 0.57)
            pvpIcon:Show()
        else
            pvpIcon:Hide()
        end
    elseif pvpIcon._isSelected then
        pvpIcon.tex:SetTexture(TEX_ALLIANCE)
        pvpIcon.tex:SetTexCoord(0.07, 0.58, 0.06, 0.57)
        pvpIcon:Show()
    else
        pvpIcon:Hide()
    end
end

---@param self PvPIconWidget
local function Enable(self)
    self._owner:AddEventListener("UNIT_FACTION", Update)
    self._owner:AddEventListener("PLAYER_FLAGS_CHANGED", Update, true)
    return true
end

---@param self PvPIconWidget
local function Disable(self)
    self._owner:RemoveEventListener("UNIT_FACTION", Update)
    self._owner:RemoveEventListener("PLAYER_FLAGS_CHANGED", Update)
end

-------------------------------------------------
-- MARK: Create
-------------------------------------------------

---@param button CUFUnitButton
function W:CreatePvPIcon(button)
    ---@class PvPIconWidget: Frame, BaseWidget
    local pvpIcon = CreateFrame("Frame", button:GetName() .. "_PvPIcon", button)
    button.widgets.pvpIcon = pvpIcon

    pvpIcon:SetPoint("TOPLEFT", 0, 0)
    pvpIcon.enabled = false
    pvpIcon.id = const.WIDGET_KIND.PVP_ICON
    pvpIcon._isSelected = false
    pvpIcon._owner = button

    pvpIcon.tex = pvpIcon:CreateTexture(nil, "ARTWORK")
    pvpIcon.tex:SetAllPoints(pvpIcon)
    pvpIcon.tex:SetTexture(TEX_ALLIANCE)
    pvpIcon.tex:SetTexCoord(0.07, 0.58, 0.06, 0.57)

    function pvpIcon:_OnIsSelected()
        self.Update(self._owner)
    end

    pvpIcon.Enable = Enable
    pvpIcon.Disable = Disable
    pvpIcon.Update = Update

    pvpIcon.SetEnabled = W.SetEnabled
    pvpIcon.SetPosition = W.SetPosition
    pvpIcon._SetIsSelected = W.SetIsSelected
    pvpIcon.SetWidgetSize = W.SetWidgetSize
    pvpIcon.SetWidgetFrameLevel = W.SetWidgetFrameLevel
end

W:RegisterCreateWidgetFunc(const.WIDGET_KIND.PVP_ICON, W.CreatePvPIcon)
