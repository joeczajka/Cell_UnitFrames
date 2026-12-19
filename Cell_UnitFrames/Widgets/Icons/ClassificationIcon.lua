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

menu:AddWidget(const.WIDGET_KIND.CLASSIFICATION_ICON,
    Builder.MenuOptions.Anchor,
    Builder.MenuOptions.SingleSize,
    Builder.MenuOptions.FrameLevel)

---@param button CUFUnitButton
---@param unit Unit
---@param setting OPTION_KIND
---@param subSetting string
function W.UpdateClassificationIconWidget(button, unit, setting, subSetting)
    button.widgets.classificationIcon.Update(button)
end

Handler:RegisterWidget(W.UpdateClassificationIconWidget, const.WIDGET_KIND.CLASSIFICATION_ICON)

-------------------------------------------------
-- MARK: Update
-------------------------------------------------

---@param button CUFUnitButton
local function Update(button)
    local unit = button.states.displayedUnit
    if not unit then return end

    local classificationIcon = button.widgets.classificationIcon
    if not classificationIcon.enabled then
        classificationIcon:Hide()
        return
    end

    local atlas = Util.GetUnitClassificationAtlas(unit)
    if atlas then
        classificationIcon.tex:SetAtlas(atlas)
        classificationIcon:Show()
    elseif classificationIcon._isSelected then
        classificationIcon.tex:SetAtlas("nameplates-icon-elite-gold")
        classificationIcon:Show()
    else
        classificationIcon:Hide()
    end
end

---@param self ClassificationIconWidget
local function Enable(self)
    self._owner:AddEventListener("UNIT_CLASSIFICATION_CHANGED", Update)
    return true
end

---@param self ClassificationIconWidget
local function Disable(self)
    self._owner:RemoveEventListener("UNIT_CLASSIFICATION_CHANGED", Update)
end

-------------------------------------------------
-- MARK: Create
-------------------------------------------------

---@param button CUFUnitButton
function W:CreateClassificationIcon(button)
    ---@class ClassificationIconWidget: Frame, BaseWidget
    local classificationIcon = CreateFrame("Frame", button:GetName() .. "_ClassificationIcon", button)
    button.widgets.classificationIcon = classificationIcon

    classificationIcon:SetPoint("TOPLEFT", 0, 0)
    classificationIcon.enabled = false
    classificationIcon.id = const.WIDGET_KIND.CLASSIFICATION_ICON
    classificationIcon._isSelected = false
    classificationIcon._owner = button

    classificationIcon.tex = classificationIcon:CreateTexture(nil, "ARTWORK")
    classificationIcon.tex:SetAllPoints(classificationIcon)
    classificationIcon.tex:SetAtlas("nameplates-icon-elite-gold")

    function classificationIcon:_OnIsSelected()
        self.Update(self._owner)
    end

    classificationIcon.Enable = Enable
    classificationIcon.Disable = Disable
    classificationIcon.Update = Update

    classificationIcon.SetEnabled = W.SetEnabled
    classificationIcon.SetPosition = W.SetPosition
    classificationIcon._SetIsSelected = W.SetIsSelected
    classificationIcon.SetWidgetSize = W.SetWidgetSize
    classificationIcon.SetWidgetFrameLevel = W.SetWidgetFrameLevel
end

W:RegisterCreateWidgetFunc(const.WIDGET_KIND.CLASSIFICATION_ICON, W.CreateClassificationIcon)
