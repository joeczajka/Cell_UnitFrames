---@class CUF
local CUF = select(2, ...)

---@class CUF.widgets
local W = CUF.widgets

local Handler = CUF.Handler
local Builder = CUF.Builder
local menu = CUF.Menu
local const = CUF.constants
local DB = CUF.DB
local Util = CUF.Util

local CLASS_ICON_TCOORDS = CLASS_ICON_TCOORDS
local SetPortraitTexture = SetPortraitTexture

-------------------------------------------------
-- MARK: AddWidget
-------------------------------------------------

menu:AddWidget(const.WIDGET_KIND.PORTRAIT,
    Builder.MenuOptions.Anchor,
    Builder.MenuOptions.SingleSize,
    Builder.MenuOptions.PortraitType,
    Builder.MenuOptions.FrameLevel)

---@param button CUFUnitButton
---@param unit Unit
---@param setting OPTION_KIND
---@param subSetting string
function W.UpdatePortraitWidget(button, unit, setting, subSetting)
    local portrait = button.widgets.portrait
    local styleTable = DB.GetCurrentWidgetTable(const.WIDGET_KIND.PORTRAIT, unit)
    if not setting or setting == const.OPTION_KIND.TYPE then
        portrait.portraitType = styleTable.type or const.PortraitType.UNIT
    end
    portrait.Update(button)
end

Handler:RegisterWidget(W.UpdatePortraitWidget, const.WIDGET_KIND.PORTRAIT)

-------------------------------------------------
-- MARK: Update
-------------------------------------------------

---@param tex Texture
---@param unit UnitToken
local function ApplyUnitPortrait(tex, unit)
    tex:SetTexture("Interface\\CharacterFrame\\TemporaryPortrait-Monster")
    tex:SetTexCoord(0, 1, 0, 1)
    if SetPortraitTexture then
        pcall(SetPortraitTexture, tex, unit)
    end
end

---@param tex Texture
---@param unit UnitToken
---@return boolean applied
local function ApplyClassPortrait(tex, unit)
    local _, classFile = Util.SafeUnitClass(unit)
    local coords = classFile and CLASS_ICON_TCOORDS and CLASS_ICON_TCOORDS[classFile]
    if not coords then
        return false
    end
    tex:SetTexture("Interface\\TargetingFrame\\UI-Classes-Circles")
    tex:SetTexCoord(unpack(coords))
    return true
end

---@param button CUFUnitButton
local function Update(button)
    local unit = button.states.displayedUnit
    local portrait = button.widgets.portrait
    if not portrait.enabled then
        portrait:Hide()
        return
    end

    if not unit or not Util.SafeUnitExists(unit) then
        if portrait._isSelected then
            unit = "player"
        else
            portrait:Hide()
            return
        end
    end

    if portrait.portraitType == const.PortraitType.CLASS then
        if not ApplyClassPortrait(portrait.tex, unit) then
            ApplyUnitPortrait(portrait.tex, unit)
        end
    else
        ApplyUnitPortrait(portrait.tex, unit)
    end

    portrait:Show()
end

---@param self PortraitWidget
local function Enable(self)
    self._owner:AddEventListener("UNIT_PORTRAIT_UPDATE", Update)
    self._owner:AddEventListener("UNIT_MODEL_CHANGED", Update)
    self._owner:AddEventListener("UNIT_NAME_UPDATE", Update)
    self._owner:AddEventListener("UNIT_FACTION", Update)
    return true
end

---@param self PortraitWidget
local function Disable(self)
    self._owner:RemoveEventListener("UNIT_PORTRAIT_UPDATE", Update)
    self._owner:RemoveEventListener("UNIT_MODEL_CHANGED", Update)
    self._owner:RemoveEventListener("UNIT_NAME_UPDATE", Update)
    self._owner:RemoveEventListener("UNIT_FACTION", Update)
end

-------------------------------------------------
-- MARK: Create
-------------------------------------------------

---@param button CUFUnitButton
function W:CreatePortrait(button)
    ---@class PortraitWidget: Frame, BaseWidget
    local portrait = CreateFrame("Frame", button:GetName() .. "_Portrait", button)
    button.widgets.portrait = portrait

    portrait:SetPoint("LEFT", 0, 0)
    portrait.enabled = false
    portrait.id = const.WIDGET_KIND.PORTRAIT
    portrait._isSelected = false
    portrait._owner = button
    portrait.portraitType = const.PortraitType.UNIT

    portrait.tex = portrait:CreateTexture(nil, "ARTWORK")
    portrait.tex:SetAllPoints(portrait)
    portrait.tex:SetTexture("Interface\\CharacterFrame\\TemporaryPortrait-Monster")

    function portrait:_OnIsSelected()
        self.Update(self._owner)
    end

    portrait.Enable = Enable
    portrait.Disable = Disable
    portrait.Update = Update

    portrait.SetEnabled = W.SetEnabled
    portrait.SetPosition = W.SetPosition
    portrait._SetIsSelected = W.SetIsSelected
    portrait.SetWidgetSize = W.SetWidgetSize
    portrait.SetWidgetFrameLevel = W.SetWidgetFrameLevel
end

W:RegisterCreateWidgetFunc(const.WIDGET_KIND.PORTRAIT, W.CreatePortrait)
