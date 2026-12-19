-- UI language override independent of the WoW client locale.
-- Overlays Cell.L (shared by Cell + CUF) from CUF.LocaleData tables.
-- English clients use FRIZQT without Cyrillic — patch CELL_* fonts when Ukrainian is active.

---@class CUF
local CUF = select(2, ...)

---@class CUF.Language
local Language = {}
CUF.Language = Language

local SUPPORTED = {
    { id = "auto", labelKey = "UILanguage_Auto" },
    { id = "enUS", labelKey = "UILanguage_enUS" },
    { id = "ukUA", labelKey = "UILanguage_ukUA" },
}

-- Cell options Font objects (created in Cell/Widgets/Widgets.lua). Do not edit Cell —
-- re-point these at a Cyrillic-capable face when Ukrainian UI is enabled.
local CELL_FONT_OBJECTS = {
    "CELL_FONT_WIDGET_TITLE",
    "CELL_FONT_WIDGET_TITLE_DISABLE",
    "CELL_FONT_WIDGET",
    "CELL_FONT_WIDGET_SMALL",
    "CELL_FONT_WIDGET_DISABLE",
    "CELL_FONT_SPECIAL",
    "CELL_FONT_CLASS_TITLE",
    "CELL_FONT_CLASS",
}

---@type table<string, {path: string, size: number, flags: string}>?
local fontBackup

--- WoW English clients ship FRIZQT without Cyrillic glyphs (tofu □□□).
--- ARIALN is present on Classic clients and includes Cyrillic.
local CYRILLIC_FONT_CANDIDATES = {
    [[Fonts\ARIALN.TTF]],
    [[Fonts\FRIZQT___CYR.TTF]],
    [[Fonts\2002.TTF]],
}

---@return string
local function ResolveCyrillicFontPath()
    if not Language._cyrillicFontTester then
        Language._cyrillicFontTester = CreateFont("CUF_FONT_CYR_TEST")
    end
    local tester = Language._cyrillicFontTester
    for _, path in ipairs(CYRILLIC_FONT_CANDIDATES) do
        local ok = pcall(tester.SetFont, tester, path, 12, "")
        if ok then
            local got = tester:GetFont()
            if got then
                return path
            end
        end
    end
    if ChatFontNormal and ChatFontNormal.GetFont then
        local path = ChatFontNormal:GetFont()
        if path then return path end
    end
    return (GameFontNormal:GetFont())
end

local function BackupCellFonts()
    -- May run before Cell created CELL_FONT_* (early locale load); allow retry until we have entries.
    if fontBackup and next(fontBackup) then return end
    fontBackup = {}
    for _, name in ipairs(CELL_FONT_OBJECTS) do
        local fontObj = _G[name]
        if fontObj and fontObj.GetFont then
            local path, size, flags = fontObj:GetFont()
            if path then
                fontBackup[name] = { path = path, size = size or 13, flags = flags or "" }
            end
        end
    end
    if not next(fontBackup) then
        fontBackup = nil
    end
end

--- Switch Cell UI Font objects to a Cyrillic-capable face (or restore originals).
---@param enable boolean
function Language.ApplyCyrillicFonts(enable)
    BackupCellFonts()
    if not fontBackup then return end

    if enable then
        local path = ResolveCyrillicFontPath()
        for _, name in ipairs(CELL_FONT_OBJECTS) do
            local fontObj = _G[name]
            local backup = fontBackup[name]
            if fontObj and fontObj.SetFont and backup then
                pcall(fontObj.SetFont, fontObj, path, backup.size, backup.flags)
            end
        end
    else
        for name, backup in pairs(fontBackup) do
            local fontObj = _G[name]
            if fontObj and fontObj.SetFont then
                pcall(fontObj.SetFont, fontObj, backup.path, backup.size, backup.flags)
            end
        end
    end
end

---@return string
function Language.GetSetting()
    if CUF_DB and type(CUF_DB.uiLocale) == "string" and CUF_DB.uiLocale ~= "" then
        return CUF_DB.uiLocale
    end
    return "auto"
end

--- Resolved locale id that will actually be applied ("enUS" or "ukUA"), or nil for auto-passthrough.
---@return string|nil
function Language.Resolve()
    local setting = Language.GetSetting()
    if setting == "auto" then
        if GetLocale() == "ukUA" then
            return "ukUA"
        end
        return nil -- keep whatever Cell / per-locale CUF files already applied
    end
    if setting == "ukUA" or setting == "enUS" then
        return setting
    end
    return nil
end

function Language.RefreshAliases()
    local L = CUF.L
    if not L then return end

    -- Keep in sync with Locales/Aliases.lua
    L.invertColor = L["Invert Color"]
    L.dispels = L["Dispels"]
    L.barColor = L["Health Bar Color"]
    L.lossColor = L["Health Loss Color"]
    L.useFullColor = L["Enable Full Health Color"]
    L.useDeathColor = L["Enable Death Color"]
    L.barAlpha = L["Health Bar Alpha"]
    L.lossAlpha = L["Health Loss Alpha"]
    L.backgroundAlpha = L["Background Alpha"]
    L.none = L["None"]
    L.pixel = L["Pixel"]
    L.shine = L["Shine"]
    L.proc = L["Proc"]
    L.healPrediction = L["Heal Prediction"]
    L.shieldTexture = L["Shield Texture"]
    L.overshieldTexture = L["Overshield Texture"]
    L.unitFrames = L.UnitFrames
end

---@param tbl table<string, string>?
---@param into table
local function ApplyTable(tbl, into)
    if type(tbl) ~= "table" or type(into) ~= "table" then return end
    for k, v in pairs(tbl) do
        into[k] = v
    end
end

--- Apply Cell English identity for every key we ship in Cell.ukUA.
---@param keys table<string, string>
---@param into table
local function RestoreCellEnglish(keys, into)
    if type(keys) ~= "table" or type(into) ~= "table" then return end
    for k in pairs(keys) do
        into[k] = k
    end
end

function Language.Apply()
    local L = Cell and Cell.L
    if not L then return end

    CUF.L = L
    local data = CUF.LocaleData
    if not data then
        Language.RefreshAliases()
        return
    end

    local locale = Language.Resolve()
    if locale == "ukUA" then
        ApplyTable(data.Cell and data.Cell.ukUA, L)
        ApplyTable(data.CUF and data.CUF.ukUA, L)
        Language.ApplyCyrillicFonts(true)
    elseif locale == "enUS" then
        RestoreCellEnglish(data.Cell and data.Cell.ukUA, L)
        ApplyTable(data.CUF and data.CUF.enUS, L)
        Language.ApplyCyrillicFonts(false)
    else
        -- auto on non-uk client: leave strings as-is; keep Latin Cell fonts
        Language.ApplyCyrillicFonts(false)
    end

    Language.RefreshAliases()
    if CUF.Fire then
        CUF:Fire("LocaleApplied", locale or "auto")
    end
end

---@param locale string
---@param promptReload boolean?
function Language.SetLocale(locale, promptReload)
    if locale ~= "auto" and locale ~= "enUS" and locale ~= "ukUA" then
        return
    end
    CUF_DB.uiLocale = locale
    Language.Apply()

    if promptReload ~= false then
        local Menu = CUF.Menu
        local text = (CUF.L and CUF.L.UILanguageReload) or
            "A UI reload is required for all texts to update.\nReload now?"
        if Menu and Menu.ShowPopup then
            Menu:ShowPopup(text, function()
                ReloadUI()
            end)
        else
            ReloadUI()
        end
    end
end

function Language.GetDropdownItems()
    local L = CUF.L
    local items = {}
    for _, row in ipairs(SUPPORTED) do
        local label = (L and L[row.labelKey]) or row.id
        items[#items + 1] = {
            text = label,
            value = row.id,
            onClick = function()
                if Language.GetSetting() == row.id then return end
                Language.SetLocale(row.id, true)
            end,
        }
    end
    return items
end

-- If SavedVariables already exist, apply as soon as locale tables are registered.
if CUF_DB then
    Language.Apply()
end
