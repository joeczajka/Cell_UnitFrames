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

menu:AddWidget(const.WIDGET_KIND.QUEST_ICON,
    Builder.MenuOptions.Anchor,
    Builder.MenuOptions.SingleSize,
    Builder.MenuOptions.FrameLevel)

---@param button CUFUnitButton
---@param unit Unit
---@param setting OPTION_KIND
---@param subSetting string
function W.UpdateQuestIconWidget(button, unit, setting, subSetting)
    button.widgets.questIcon.Update(button)
end

Handler:RegisterWidget(W.UpdateQuestIconWidget, const.WIDGET_KIND.QUEST_ICON)

-------------------------------------------------
-- MARK: Update
-------------------------------------------------

---@param button CUFUnitButton
local function Update(button)
    local unit = button.states.displayedUnit
    if not unit then return end

    local questIcon = button.widgets.questIcon
    if not questIcon.enabled then
        questIcon:Hide()
        return
    end

    if Util.SafeUnitIsQuestBoss(unit) then
        questIcon:Show()
    elseif questIcon._isSelected then
        questIcon:Show()
    else
        questIcon:Hide()
    end
end

---@param self QuestIconWidget
local function Enable(self)
    -- Quest boss state can change with unit / classification style updates.
    self._owner:AddEventListener("UNIT_CLASSIFICATION_CHANGED", Update)
    self._owner:AddEventListener("UNIT_FACTION", Update)
    return true
end

---@param self QuestIconWidget
local function Disable(self)
    self._owner:RemoveEventListener("UNIT_CLASSIFICATION_CHANGED", Update)
    self._owner:RemoveEventListener("UNIT_FACTION", Update)
end

-------------------------------------------------
-- MARK: Create
-------------------------------------------------

---@param button CUFUnitButton
function W:CreateQuestIcon(button)
    ---@class QuestIconWidget: Frame, BaseWidget
    local questIcon = CreateFrame("Frame", button:GetName() .. "_QuestIcon", button)
    button.widgets.questIcon = questIcon

    questIcon:SetPoint("TOPLEFT", 0, 0)
    questIcon.enabled = false
    questIcon.id = const.WIDGET_KIND.QUEST_ICON
    questIcon._isSelected = false
    questIcon._owner = button

    questIcon.tex = questIcon:CreateTexture(nil, "ARTWORK")
    questIcon.tex:SetAllPoints(questIcon)
    questIcon.tex:SetTexture("Interface\\TargetingFrame\\PortraitQuestBadge")

    function questIcon:_OnIsSelected()
        self.Update(self._owner)
    end

    questIcon.Enable = Enable
    questIcon.Disable = Disable
    questIcon.Update = Update

    questIcon.SetEnabled = W.SetEnabled
    questIcon.SetPosition = W.SetPosition
    questIcon._SetIsSelected = W.SetIsSelected
    questIcon.SetWidgetSize = W.SetWidgetSize
    questIcon.SetWidgetFrameLevel = W.SetWidgetFrameLevel
end

W:RegisterCreateWidgetFunc(const.WIDGET_KIND.QUEST_ICON, W.CreateQuestIcon)
