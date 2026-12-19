---@class CUF
local CUF = select(2, ...)

local Cell = CUF.Cell
local F = Cell.funcs

---@class CUF.widgets
local W = CUF.widgets
---@class CUF.uFuncs
local U = CUF.uFuncs

local Util = CUF.Util
local Handler = CUF.Handler
local Builder = CUF.Builder
local menu = CUF.Menu
local const = CUF.constants
local DB = CUF.DB

--! AI followers, wrong value returned by UnitClassBase
local UnitClassBase = function(unit)
    return select(2, UnitClass(unit))
end

local GetTranslitCellNickname = Util.GetTranslitCellNickname

-------------------------------------------------
-- MARK: AddWidget
-------------------------------------------------
menu:AddWidget(const.WIDGET_KIND.NAME_TEXT,
    Builder.MenuOptions.TextColor,
    Builder.MenuOptions.TextWidth,
    Builder.MenuOptions.NameFormat,
    Builder.MenuOptions.FullAnchor,
    Builder.MenuOptions.Font,
    Builder.MenuOptions.FrameLevel)

---@param button CUFUnitButton
---@param unit Unit
---@param setting OPTION_KIND
---@param subSetting string
function W.UpdateNameTextWidget(button, unit, setting, subSetting)
    local widget = button.widgets.nameText
    local styleTable = DB.GetCurrentWidgetTable(const.WIDGET_KIND.NAME_TEXT, unit) --[[@as NameTextWidgetTable]]

    if not setting or setting == const.OPTION_KIND.WIDTH then
        widget.width = styleTable.width
    end
    if not setting or setting == const.OPTION_KIND.FORMAT then
        widget.format = styleTable.format
    end

    widget.Update(button)
end

Handler:RegisterWidget(W.UpdateNameTextWidget, const.WIDGET_KIND.NAME_TEXT)

-------------------------------------------------
-- MARK: Button Update Name
-------------------------------------------------

---@param button CUFUnitButton
local function Update(button)
    local unit = button.states.unit
    if not unit then return end

    button.states.name = UnitName(unit)
    button.states.fullName = Util.SafeUnitFullName(unit)
    -- Midnight: only substitute a cached name when we have one; keep secret names for SetText.
    if Cell.isMidnight then
        if button.states.name and F.IsSecretValue(button.states.name) and button.__unitName then
            button.states.name = button.__unitName
        end
        if button.states.fullName and F.IsSecretValue(button.states.fullName) then
            button.states.fullName = button.states.name
        end
    end
    button.states.guid = UnitGUID(unit)
    button.states.isPlayer = Util.SafeUnitIsPlayer(unit)
    button.states.class = UnitClassBase(unit) --! update class or it may be nil

    if not button.widgets.nameText.enabled then return end

    button.widgets.nameText:UpdateName()
    button.widgets.nameText:UpdateTextColor()
end

---@param self NameTextWidget
local function Enable(self)
    self._owner:AddEventListener("UNIT_NAME_UPDATE", Update)
    self:Show()

    return true
end

---@param self NameTextWidget
local function Disable(self)
    self._owner:RemoveEventListener("UNIT_NAME_UPDATE", Update)
end

-------------------------------------------------
-- MARK: CreateNameText
-------------------------------------------------

---@param button CUFUnitButton
function W:CreateNameText(button)
    ---@class NameTextWidget: TextWidget
    local nameText = W.CreateBaseTextWidget(button, const.WIDGET_KIND.NAME_TEXT)
    button.widgets.nameText = nameText

    nameText.width = CUF.Defaults.Options.fontWidth
    nameText.format = CUF.Defaults.Widgets.nameText.format

    function nameText:UpdateName()
        local name = GetTranslitCellNickname(button.states.name, button.states.fullName)
        if not name then
            nameText.text:SetText("")
            return
        end
        -- Midnight: never compare secret name string to "" in Lua.
        if Cell.isMidnight and F.IsSecretValue(name) then
            if self.format ~= CUF.constants.NameFormat.FULL_NAME then
                name = self.FormatName(name, self.format)
            end
            self.UpdateTextWidth(nameText.text, name, nameText.width, button)
            return
        end
        if name == "" then
            nameText.text:SetText("")
            return
        end

        if self.format ~= CUF.constants.NameFormat.FULL_NAME then
            name = self.FormatName(name, self.format)
        end

        self.UpdateTextWidth(nameText.text, name, nameText.width, button)
    end

    nameText.Update = Update
    nameText.Enable = Enable
    nameText.Disable = Disable

    nameText.FormatName = Util.FormatName
    nameText.UpdateTextWidth = Util.UpdateTextWidth
end

W:RegisterCreateWidgetFunc(const.WIDGET_KIND.NAME_TEXT, W.CreateNameText)
