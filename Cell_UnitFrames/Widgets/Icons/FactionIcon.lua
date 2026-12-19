---@class CUF
local CUF = select(2, ...)

---@class CUF.widgets
local W = CUF.widgets

local Handler = CUF.Handler
local Builder = CUF.Builder
local menu = CUF.Menu
local const = CUF.constants
local Util = CUF.Util

local TEX = {
    Alliance = "Interface\\Timer\\Alliance-Logo",
    Horde = "Interface\\Timer\\Horde-Logo",
}

-------------------------------------------------
-- MARK: AddWidget
-------------------------------------------------

menu:AddWidget(const.WIDGET_KIND.FACTION_ICON,
    Builder.MenuOptions.Anchor,
    Builder.MenuOptions.SingleSize,
    Builder.MenuOptions.FrameLevel)

---@param button CUFUnitButton
---@param unit Unit
---@param setting OPTION_KIND
---@param subSetting string
function W.UpdateFactionIconWidget(button, unit, setting, subSetting)
    button.widgets.factionIcon.Update(button)
end

Handler:RegisterWidget(W.UpdateFactionIconWidget, const.WIDGET_KIND.FACTION_ICON)

-------------------------------------------------
-- MARK: Update
-------------------------------------------------

---@param button CUFUnitButton
local function Update(button)
    local unit = button.states.displayedUnit
    if not unit then return end

    local factionIcon = button.widgets.factionIcon
    if not factionIcon.enabled then
        factionIcon:Hide()
        return
    end

    local faction = Util.SafeUnitFactionGroup(unit)
    local tex = faction and TEX[faction]
    if tex then
        factionIcon.tex:SetTexture(tex)
        factionIcon:Show()
    elseif factionIcon._isSelected then
        factionIcon.tex:SetTexture(TEX.Alliance)
        factionIcon:Show()
    else
        factionIcon:Hide()
    end
end

---@param self FactionIconWidget
local function Enable(self)
    self._owner:AddEventListener("UNIT_FACTION", Update)
    return true
end

---@param self FactionIconWidget
local function Disable(self)
    self._owner:RemoveEventListener("UNIT_FACTION", Update)
end

-------------------------------------------------
-- MARK: Create
-------------------------------------------------

---@param button CUFUnitButton
function W:CreateFactionIcon(button)
    ---@class FactionIconWidget: Frame, BaseWidget
    local factionIcon = CreateFrame("Frame", button:GetName() .. "_FactionIcon", button)
    button.widgets.factionIcon = factionIcon

    factionIcon:SetPoint("TOPRIGHT", 0, 0)
    factionIcon.enabled = false
    factionIcon.id = const.WIDGET_KIND.FACTION_ICON
    factionIcon._isSelected = false
    factionIcon._owner = button

    factionIcon.tex = factionIcon:CreateTexture(nil, "ARTWORK")
    factionIcon.tex:SetAllPoints(factionIcon)
    factionIcon.tex:SetTexture(TEX.Alliance)

    function factionIcon:_OnIsSelected()
        self.Update(self._owner)
    end

    factionIcon.Enable = Enable
    factionIcon.Disable = Disable
    factionIcon.Update = Update

    factionIcon.SetEnabled = W.SetEnabled
    factionIcon.SetPosition = W.SetPosition
    factionIcon._SetIsSelected = W.SetIsSelected
    factionIcon.SetWidgetSize = W.SetWidgetSize
    factionIcon.SetWidgetFrameLevel = W.SetWidgetFrameLevel
end

W:RegisterCreateWidgetFunc(const.WIDGET_KIND.FACTION_ICON, W.CreateFactionIcon)
