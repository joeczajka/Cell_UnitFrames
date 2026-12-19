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

menu:AddWidget(const.WIDGET_KIND.CHARMED_ICON,
    Builder.MenuOptions.Anchor,
    Builder.MenuOptions.SingleSize,
    Builder.MenuOptions.FrameLevel)

---@param button CUFUnitButton
---@param unit Unit
---@param setting OPTION_KIND
---@param subSetting string
function W.UpdateCharmedIconWidget(button, unit, setting, subSetting)
    button.widgets.charmedIcon.Update(button)
end

Handler:RegisterWidget(W.UpdateCharmedIconWidget, const.WIDGET_KIND.CHARMED_ICON)

-------------------------------------------------
-- MARK: Update
-------------------------------------------------

---@param button CUFUnitButton
local function Update(button)
    local unit = button.states.displayedUnit
    if not unit then return end

    local charmedIcon = button.widgets.charmedIcon
    if not charmedIcon.enabled then
        charmedIcon:Hide()
        return
    end

    if Util.SafeUnitIsCharmed(unit) then
        charmedIcon:Show()
    elseif charmedIcon._isSelected then
        charmedIcon:Show()
    else
        charmedIcon:Hide()
    end
end

---@param self CharmedIconWidget
local function Enable(self)
    self._owner:AddEventListener("UNIT_FLAGS", Update)
    return true
end

---@param self CharmedIconWidget
local function Disable(self)
    self._owner:RemoveEventListener("UNIT_FLAGS", Update)
end

-------------------------------------------------
-- MARK: Create
-------------------------------------------------

---@param button CUFUnitButton
function W:CreateCharmedIcon(button)
    ---@class CharmedIconWidget: Frame, BaseWidget
    local charmedIcon = CreateFrame("Frame", button:GetName() .. "_CharmedIcon", button)
    button.widgets.charmedIcon = charmedIcon

    charmedIcon:SetPoint("TOPLEFT", 0, 0)
    charmedIcon.enabled = false
    charmedIcon.id = const.WIDGET_KIND.CHARMED_ICON
    charmedIcon._isSelected = false
    charmedIcon._owner = button

    charmedIcon.tex = charmedIcon:CreateTexture(nil, "ARTWORK")
    charmedIcon.tex:SetAllPoints(charmedIcon)
    charmedIcon.tex:SetTexture("Interface\\Icons\\Spell_Shadow_ShadowWordDominate")

    function charmedIcon:_OnIsSelected()
        self.Update(self._owner)
    end

    charmedIcon.Enable = Enable
    charmedIcon.Disable = Disable
    charmedIcon.Update = Update

    charmedIcon.SetEnabled = W.SetEnabled
    charmedIcon.SetPosition = W.SetPosition
    charmedIcon._SetIsSelected = W.SetIsSelected
    charmedIcon.SetWidgetSize = W.SetWidgetSize
    charmedIcon.SetWidgetFrameLevel = W.SetWidgetFrameLevel
end

W:RegisterCreateWidgetFunc(const.WIDGET_KIND.CHARMED_ICON, W.CreateCharmedIcon)
