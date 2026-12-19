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

menu:AddWidget(const.WIDGET_KIND.DND_ICON,
    Builder.MenuOptions.Anchor,
    Builder.MenuOptions.SingleSize,
    Builder.MenuOptions.FrameLevel)

---@param button CUFUnitButton
---@param unit Unit
---@param setting OPTION_KIND
---@param subSetting string
function W.UpdateDndIconWidget(button, unit, setting, subSetting)
    button.widgets.dndIcon.Update(button)
end

Handler:RegisterWidget(W.UpdateDndIconWidget, const.WIDGET_KIND.DND_ICON)

-------------------------------------------------
-- MARK: Update
-------------------------------------------------

---@param button CUFUnitButton
local function Update(button)
    local unit = button.states.displayedUnit
    if not unit then return end

    local dndIcon = button.widgets.dndIcon
    if not dndIcon.enabled then
        dndIcon:Hide()
        return
    end

    if Util.SafeUnitIsDND(unit) then
        dndIcon:Show()
    elseif dndIcon._isSelected then
        dndIcon:Show()
    else
        dndIcon:Hide()
    end
end

---@param self DndIconWidget
local function Enable(self)
    self._owner:AddEventListener("PLAYER_FLAGS_CHANGED", Update)
    return true
end

---@param self DndIconWidget
local function Disable(self)
    self._owner:RemoveEventListener("PLAYER_FLAGS_CHANGED", Update)
end

-------------------------------------------------
-- MARK: Create
-------------------------------------------------

---@param button CUFUnitButton
function W:CreateDndIcon(button)
    ---@class DndIconWidget: Frame, BaseWidget
    local dndIcon = CreateFrame("Frame", button:GetName() .. "_DndIcon", button)
    button.widgets.dndIcon = dndIcon

    dndIcon:SetPoint("TOPLEFT", 0, 0)
    dndIcon.enabled = false
    dndIcon.id = const.WIDGET_KIND.DND_ICON
    dndIcon._isSelected = false
    dndIcon._owner = button

    dndIcon.tex = dndIcon:CreateTexture(nil, "ARTWORK")
    dndIcon.tex:SetAllPoints(dndIcon)
    dndIcon.tex:SetTexture("Interface\\FriendsFrame\\StatusIcon-DnD")

    function dndIcon:_OnIsSelected()
        self.Update(self._owner)
    end

    dndIcon.Enable = Enable
    dndIcon.Disable = Disable
    dndIcon.Update = Update

    dndIcon.SetEnabled = W.SetEnabled
    dndIcon.SetPosition = W.SetPosition
    dndIcon._SetIsSelected = W.SetIsSelected
    dndIcon.SetWidgetSize = W.SetWidgetSize
    dndIcon.SetWidgetFrameLevel = W.SetWidgetFrameLevel
end

W:RegisterCreateWidgetFunc(const.WIDGET_KIND.DND_ICON, W.CreateDndIcon)
