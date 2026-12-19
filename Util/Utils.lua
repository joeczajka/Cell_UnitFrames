---@class CUF
local CUF = select(2, ...)

local Cell = CUF.Cell
local F = Cell.funcs
local DB = CUF.DB
local L = CUF.L
local P = CUF.PixelPerfect

---@class CUF.Util
local Util = CUF.Util

local const = CUF.constants

--- Midnight 12.0+: fill direction uses StatusBarFillStyle or SetReverseFill (not string "STANDARD").
--- Prefer SetReverseFill(bool) — stable when Enum.UIStatusBarFillStyle is absent (retail uses Enum.StatusBarFillStyle).
---@param bar StatusBar|SmoothStatusBar
---@param reverse boolean use reverse fill when true
--- Midnight 12.0+: abbreviate numeric secrets for display (F.FormatNumber uses Lua math and fails on secrets).
---@param n number|string|nil
---@return string
function Util.SecretAbbrevNumber(n)
    if n == nil then
        return ""
    end
    if AbbreviateNumbers then
        local ok, s = pcall(AbbreviateNumbers, n)
        if ok then
            -- Never compare secret strings to "" in Lua (Midnight 12.0+).
            if F.IsSecretValue(s) then
                return s
            end
            if type(s) == "string" and s ~= "" then
                return s
            end
        end
    end
    local ok2, s2 = pcall(tostring, n)
    if ok2 then
        if F.IsSecretValue(s2) then
            return s2
        end
        if type(s2) == "string" and s2 ~= "" then
            return s2
        end
    end
    return "?"
end

-- Midnight 12.0+: health % via HealPredictionCalculator + curves (no Lua math on secrets).
local _pct01to100, _pct01toNeg100
local _scratchHealthCalc

function Util.GetMidnightPercentCurves()
    if _pct01to100 then
        return _pct01to100, _pct01toNeg100
    end
    if not C_CurveUtil then
        return nil, nil
    end
    _pct01to100 = C_CurveUtil.CreateCurve()
    _pct01to100:AddPoint(0.0, 0.0)
    _pct01to100:AddPoint(1.0, 100.0)
    _pct01toNeg100 = C_CurveUtil.CreateCurve()
    _pct01toNeg100:AddPoint(0.0, 0.0)
    _pct01toNeg100:AddPoint(1.0, -100.0)
    return _pct01to100, _pct01toNeg100
end

---@param unit UnitToken
---@param calc? UnitHealPredictionCalculator
function Util.RefreshUnitHealthCalculator(unit, calc)
    calc = calc or _scratchHealthCalc
    if not calc or not unit or not UnitGetDetailedHealPrediction then
        return calc
    end
    pcall(UnitGetDetailedHealPrediction, unit, "player", calc)
    return calc
end

---@param unit UnitToken
---@param button CUFUnitButton?
---@return UnitHealPredictionCalculator?
function Util.GetUnitHealthCalculator(unit, button)
    if not Cell.isMidnight or not CreateUnitHealPredictionCalculator then
        return nil
    end
    local calc = button and button.widgets and button.widgets.healthCalculator
    if not calc then
        if not _scratchHealthCalc then
            _scratchHealthCalc = CreateUnitHealPredictionCalculator()
        end
        calc = _scratchHealthCalc
    end
    return Util.RefreshUnitHealthCalculator(unit, calc)
end

---@param unit UnitToken
---@param short boolean?
---@param deficit boolean? missing-health percent when true
---@param button CUFUnitButton?
---@return string?
function Util.FormatMidnightHealthPercent(unit, short, deficit, button)
    local calc = Util.GetUnitHealthCalculator(unit, button)
    if not calc then
        return nil
    end
    local pos, neg = Util.GetMidnightPercentCurves()
    if not pos then
        return nil
    end
    local curve = deficit and neg or pos
    local ok, pct = pcall(function()
        if deficit then
            return calc:EvaluateMissingHealthPercent(curve)
        end
        return calc:EvaluateCurrentHealthPercent(curve)
    end)
    if not ok or pct == nil then
        return nil
    end
    if short then
        return string.format("%.0f%%", pct)
    end
    return string.format("%.2f%%", pct)
end

---@param unit UnitToken
---@param short boolean?
---@return string?
function Util.FormatMidnightPowerPercent(unit, short)
    if not Cell.isMidnight or not unit or not UnitPowerPercent then
        return nil
    end
    local scale = CurveConstants and CurveConstants.ScaleTo100
    if not scale then
        return nil
    end
    local ok, pct = pcall(UnitPowerPercent, unit, nil, true, scale)
    if not ok or pct == nil then
        return nil
    end
    if short then
        return string.format("%d%%", pct)
    end
    return string.format("%.2f%%", pct)
end

function Util.StatusBarSetFillStyle(bar, reverse)
    if not bar then return end
    if bar.SetReverseFill then
        bar:SetReverseFill(reverse)
        return
    end
    if not bar.SetFillStyle then return end
    local e = Enum and (Enum.StatusBarFillStyle or Enum.UIStatusBarFillStyle)
    if e then
        local rev = e.Reverse or e.Reversed
        bar:SetFillStyle(reverse and rev or e.Standard)
    else
        bar:SetFillStyle(reverse and "REVERSE" or "STANDARD")
    end
end

local GetWeaponEnchantInfo = GetWeaponEnchantInfo
local GetClassColor = GetClassColor

-------------------------------------------------
-- MARK: Prop Hunting
-------------------------------------------------

---@param frame Frame
---@param name string
---@return Frame|CellUnknowFrame? child
function Util.findChildByName(frame, name)
    for _, child in pairs({ frame:GetChildren() }) do
        ---@cast child CellUnknowFrame
        local childName = child:GetName() or (child.title and child.title:GetText()) or ""

        if childName == name or childName == L[name] then
            return child
        end
    end
end

---@param frame Frame
---@param prop string
---@return Frame|CellUnknowFrame? child
function Util.findChildByProp(frame, prop)
    for _, child in pairs({ frame:GetChildren() }) do
        ---@cast child CellUnknowFrame
        if child[prop] or child[L[prop]] then
            return child
        end
    end
end

-------------------------------------------------
-- MARK: Table Functions
-------------------------------------------------

---@param tableA table
---@param tableB table
---@param propsToIgnore? table<string, boolean>
function Util:AddMissingProps(tableA, tableB, propsToIgnore)
    if type(tableA) ~= "table" or type(tableB) ~= "table" then return end
    propsToIgnore = propsToIgnore or {}

    for key, bVal in pairs(tableB) do
        if tableA[key] == nil then
            tableA[key] = Util:CopyDeep(bVal)
        elseif type(tableA[key]) ~= type(bVal) then
            tableA[key] = Util:CopyDeep(bVal)
        elseif type(bVal) == "table" and not propsToIgnore[key] then
            self:AddMissingProps(tableA[key], bVal, propsToIgnore)
        end
    end
end

---@param table table
---@param oldKey string
---@param newKey string
function Util:RenameProp(table, oldKey, newKey)
    if type(table) ~= "table" then return end

    for curKey, entry in pairs(table) do
        if type(entry) == "table" then
            self:RenameProp(entry, oldKey, newKey)
        elseif curKey == oldKey then
            table[newKey] = entry
            table[oldKey] = nil
        end
    end
end

---@generic T: table
---@param table T
---@param seen table?
---@return T
function Util:CopyDeep(table, seen)
    -- Handle non-tables and previously-seen tables.
    if type(table) ~= 'table' then return table end
    if seen and seen[table] then return seen[table] end

    -- New table; mark it as seen an copy recursively.
    local s = seen or {}
    local res = {}
    s[table] = res
    for k, v in next, table do res[self:CopyDeep(k, s)] = self:CopyDeep(v, s) end
    return setmetatable(res, getmetatable(table))
end

--- Check if a table is a valid copy of another table, used for import checks
---
--- This function will check if a table is a valid copy of another table.
--- It will check if the table has the same structure as the template table.
--- @param table table The table to check
--- @param template table The template table to check against
--- @param allowMissing boolean? Whether to allow missing keys
--- @return boolean
function Util:IsValidCopy(table, template, allowMissing)
    if type(table) ~= "table" or type(template) ~= "table" then
        return false
    end

    for k, v in pairs(template) do
        if (not table[k] and not allowMissing)
            or (not self:IsPropSameType(table[k], v)) then
            return false
        end

        if type(v) == "table" then
            if not Util:IsValidCopy(table[k], v, allowMissing) then
                return false
            end
        end
    end

    -- TODO: Maybe check if table has keys not present in template?
    -- right now that is dealt with in SafeImport so for now w/e

    return true
end

--- Safely perform an import
---
--- This does not overwrite the current table.
--- It instead iterates over the imported table and copies the valid props to the current table.
---@param imported table
---@param current table
function Util:SafeImport(imported, current)
    for k, v in pairs(imported) do
        if current[k] and self:IsPropSameType(current[k], v) then
            current[k] = self:CopyDeep(v)
        end
    end
end

--- Deep copies mixins into an existing object
---@param object table
---@param ... table[]
function Util:Mixin(object, ...)
    for i = 1, select("#", ...) do
        Mixin(object, Util:CopyDeep(select(i, ...)))
    end
end

-------------------------------------------------
-- MARK: IterateAllUnitButtons
-------------------------------------------------

---@param func fun(button: CUFUnitButton, unit: string, ...)
---@param unitToIterate string?
function Util:IterateAllUnitButtons(func, unitToIterate, ...)
    for _, unit in pairs(CUF.constants.UNIT) do
        if unit == "boss" then
            for _, button in pairs(CUF.unitButtons.boss) do
                func(button, unit, ...)
            end
        else
            if not unitToIterate or unitToIterate == unit then
                func(CUF.unitButtons[unit], unit, ...)
            end
        end
    end
end

---@param func fun(layout: UnitLayout, unit: Unit)
function Util.IterateAllUnitLayouts(func)
    for _, layoutTable in pairs(CellDB.layouts) do
        if layoutTable.CUFUnits then
            for unit, unitLayout in pairs(layoutTable.CUFUnits) do
                func(unitLayout, unit)
            end
        end
    end
end

-------------------------------------------------
-- MARK: Compat
-------------------------------------------------

--[[
Copyright (c) 2006-2007, Kyle Smith
All rights reserved.

Redistribution and use in source and binary forms, with or without
modification, are permitted provided that the following conditions are met:

    * Redistributions of source code must retain the above copyright notice,
      this list of conditions and the following disclaimer.
    * Redistributions in binary form must reproduce the above copyright
      notice, this list of conditions and the following disclaimer in the
      documentation and/or other materials provided with the distribution.
    * Neither the name of the author nor the names of its contributors may be
      used to endorse or promote products derived from this software without
      specific prior written permission.

THIS SOFTWARE IS PROVIDED BY THE COPYRIGHT HOLDERS AND CONTRIBUTORS "AS IS"
AND ANY EXPRESS OR IMPLIED WARRANTIES, INCLUDING, BUT NOT LIMITED TO, THE
IMPLIED WARRANTIES OF MERCHANTABILITY AND FITNESS FOR A PARTICULAR PURPOSE ARE
DISCLAIMED. IN NO EVENT SHALL THE COPYRIGHT OWNER OR CONTRIBUTORS BE LIABLE
FOR ANY DIRECT, INDIRECT, INCIDENTAL, SPECIAL, EXEMPLARY, OR CONSEQUENTIAL
DAMAGES (INCLUDING, BUT NOT LIMITED TO, PROCUREMENT OF SUBSTITUTE GOODS OR
SERVICES; LOSS OF USE, DATA, OR PROFITS; OR BUSINESS INTERRUPTION) HOWEVER
CAUSED AND ON ANY THEORY OF LIABILITY, WHETHER IN CONTRACT, STRICT LIABILITY,
OR TORT (INCLUDING NEGLIGENCE OR OTHERWISE) ARISING IN ANY WAY OUT OF THE USE
OF THIS SOFTWARE, EVEN IF ADVISED OF THE POSSIBILITY OF SUCH DAMAGE.
--]]

-- Below are compatted versions of some of the uft8 fns from Cell that will fail more gracefully

-- ABNF from RFC 3629
--
-- UTF8-octets = *( UTF8-char )
-- UTF8-char   = UTF8-1 / UTF8-2 / UTF8-3 / UTF8-4
-- UTF8-1      = %x00-7F
-- UTF8-2      = %xC2-DF UTF8-tail
-- UTF8-3      = %xE0 %xA0-BF UTF8-tail / %xE1-EC 2( UTF8-tail ) /
--               %xED %x80-9F UTF8-tail / %xEE-EF 2( UTF8-tail )
-- UTF8-4      = %xF0 %x90-BF 2( UTF8-tail ) / %xF1-F3 3( UTF8-tail ) /
--               %xF4 %x80-8F 2( UTF8-tail )
-- UTF8-tail   = %x80-BF

-- returns the number of bytes used by the UTF-8 character at byte i in s
-- also doubles as a UTF-8 character validator (this part is compatted to return 1 instead of erroring)
---@param s string
---@param i number
---@return number
local function utf8charbytes(s, i)
    -- argument defaults
    i = i or 1

    -- argument checking
    if type(s) ~= "string" then
        error("bad argument #1 to 'utf8charbytes' (string expected, got " .. type(s) .. ")")
    end
    if type(i) ~= "number" then
        error("bad argument #2 to 'utf8charbytes' (number expected, got " .. type(i) .. ")")
    end

    local c = s:byte(i)

    -- determine bytes needed for character, based on RFC 3629
    -- validate byte 1
    if c > 0 and c <= 127 then
        -- UTF8-1
        return 1
    elseif c >= 194 and c <= 223 then
        -- UTF8-2
        local c2 = s:byte(i + 1)
        if not c2 or c2 < 128 or c2 > 191 then
            -- Invalid UTF-8 sequence, skip 1 byte
            return 1
        end
        return 2
    elseif c >= 224 and c <= 239 then
        -- UTF8-3
        local c2 = s:byte(i + 1)
        local c3 = s:byte(i + 2)

        if not c2 or not c3 then
            -- UTF-8 string terminated early, skip 1 byte
            return 1
        end

        -- validate byte 2 and byte 3 based on c
        if (c == 224 and (c2 < 160 or c2 > 191)) or
            (c == 237 and (c2 < 128 or c2 > 159)) or
            (c2 < 128 or c2 > 191) or
            (c3 < 128 or c3 > 191) then
            -- Invalid UTF-8 sequence, skip 1 byte
            return 1
        end

        return 3
    elseif c >= 240 and c <= 244 then
        -- UTF8-4
        local c2 = s:byte(i + 1)
        local c3 = s:byte(i + 2)
        local c4 = s:byte(i + 3)

        if not c2 or not c3 or not c4 then
            -- UTF-8 string terminated early, skip 1 byte
            return 1
        end

        -- validate byte 2, byte 3, and byte 4
        if (c == 240 and (c2 < 144 or c2 > 191)) or
            (c == 244 and (c2 < 128 or c2 > 143)) or
            (c2 < 128 or c2 > 191) or
            (c3 < 128 or c3 > 191) or
            (c4 < 128 or c4 > 191) then
            -- Invalid UTF-8 sequence, skip 1 byte
            return 1
        end

        return 4
    else
        -- Invalid first byte, skip 1 byte
        return 1
    end
end

-- returns the number of characters in a UTF-8 string
---@param s string
---@return number
local function utf8len(s)
    -- argument checking
    if type(s) ~= "string" then
        error("bad argument #1 to 'utf8len' (string expected, got " .. type(s) .. ")")
    end

    local pos = 1
    local bytes = s:len()
    local len = 0

    while pos <= bytes do
        len = len + 1
        pos = pos + utf8charbytes(s, pos)
    end

    return len
end

-- functions identically to string.sub except that i and j are UTF-8 characters
-- instead of bytes
local function utf8sub(s, i, j)
    -- argument defaults
    j = j or -1

    -- argument checking
    if type(s) ~= "string" then
        error("bad argument #1 to 'utf8sub' (string expected, got " .. type(s) .. ")")
    end
    if type(i) ~= "number" then
        error("bad argument #2 to 'utf8sub' (number expected, got " .. type(i) .. ")")
    end
    if type(j) ~= "number" then
        error("bad argument #3 to 'utf8sub' (number expected, got " .. type(j) .. ")")
    end

    local pos       = 1
    local bytes     = s:len()
    local len       = 0

    -- only set l if i or j is negative
    local l         = (i >= 0 and j >= 0) or utf8len(s)
    local startChar = (i >= 0) and i or l + i + 1
    local endChar   = (j >= 0) and j or l + j + 1

    -- can't have start before end!
    if startChar > endChar then
        return ""
    end

    -- byte offsets to pass to string.sub
    local startByte, endByte = 1, bytes

    while pos <= bytes do
        len = len + 1

        if len == startChar then
            startByte = pos
        end

        pos = pos + utf8charbytes(s, pos)

        if len == endChar then
            endByte = pos - 1
            break
        end
    end

    return s:sub(startByte, endByte)
end


-------------------------------------------------
-- MARK: Util
-------------------------------------------------

--- Midnight: after SetText(unit name), FontString width can be a secret number even when the Lua string is readable.
---@param fs FontString
---@param maxWidth number
---@param percent number
---@return boolean? true/false when measurable; nil when secret or error (caller should show full text)
local function FontStringFitsWidthPercent(fs, maxWidth, percent)
    if Cell.isMidnight then
        local ok, result = pcall(function()
            local w = fs:GetStringWidth()
            if not Util.IsSafeNumber(w) or not Util.IsSafeNumber(maxWidth) then
                return nil
            end
            return w / maxWidth <= percent
        end)
        if not ok or result == nil then
            return nil
        end
        return result
    end
    return fs:GetStringWidth() / maxWidth <= percent
end

---@param fs FontString
---@param text string?
---@param widthTable FontWidthOpt
---@param relativeTo Frame
function Util.UpdateTextWidth(fs, text, widthTable, relativeTo)
    if not text or not widthTable then return end
    if Cell.isMidnight and F.IsSecretValue(text) then
        fs:SetText(text)
        return
    end

    if widthTable.type == "unlimited" then
        fs:SetText(text)
    elseif widthTable.type == "percentage" then
        local percent = widthTable.value or 0.75
        local maxWidth
        if Cell.isMidnight then
            local okMax, w = pcall(function()
                return relativeTo:GetWidth() - 2
            end)
            if not okMax or not Util.IsSafeNumber(w) then
                fs:SetText(text)
                return
            end
            maxWidth = w
        else
            maxWidth = relativeTo:GetWidth() - 2
        end
        local len = utf8len(text)
        for i = len, 0, -1 do
            fs:SetText(utf8sub(text, 1, i))
            local fits = FontStringFitsWidthPercent(fs, maxWidth, percent)
            if fits == nil then
                fs:SetText(text)
                return
            end
            if fits then
                break
            end
        end
    elseif widthTable.type == "length" then
        if string.len(text) == utf8len(text) then -- en
            fs:SetText(utf8sub(text, 1, widthTable.value))
        else                                      -- non-en
            fs:SetText(utf8sub(text, 1, widthTable.auxValue))
        end
    end
end

-- Returns a table of all fonts.
---@return string[]
function Util:GetFontItems()
    local items, fonts, defaultFontName, defaultFont = F.GetFontItems()

    local newItems = {}
    for idx, item in pairs(items) do
        newItems[idx] = item.text
    end

    return newItems
end

-- Convert a value to a boolean
---@param value any
---@return boolean
function Util:ToBool(value)
    if value == nil or type(value) ~= "boolean" then return false end
    return value
end

-- Convert a value to a number
---@param value any
---@return number
function Util:ToNumber(value)
    if value == nil or type(value) ~= "number" then return 0 end
    return value
end

-- Convert a value to a string
---@param value any
---@return string
function Util:ToString(value)
    if value == nil or type(value) ~= "string" then
        if type(value) == "number" then return tostring(value) end
        return ""
    end

    return value
end

-- Returns rgb values for a unit's power color
--
-- Doesn't return type prop from F.GetPowerColor
---@param unit Unit
---@return number, number, number
function Util:GetPowerColor(unit)
    local r, g, b, type = F.GetPowerColor(unit)

    return r, g, b
end

---@param unit UnitToken
---@param class? string
---@param guid? string
---@return number, number, number
function Util:GetUnitClassColor(unit, class, guid)
    class = class or select(2, UnitClass(unit))
    guid = guid or UnitGUID(unit)

    -- Player
    if Util.SafeUnitIsPlayer(unit) or UnitInPartyIsAI(unit) then
        return F.GetClassColor(class)
    end

    local selectionType = UnitSelectionType(unit)

    -- Friendly
    if F.IsValueNonSecret(selectionType) and selectionType == 3 then
        return unpack(DB.GetColors().reaction.friendly)
    end

    -- Hostile
    if F.IsValueNonSecret(selectionType) and selectionType == 0 then
        return unpack(DB.GetColors().reaction.hostile)
    end

    -- Pet
    if F.IsValueNonSecret(selectionType) and selectionType == 4 then
        if UnitIsEnemy(unit, "player") then
            return unpack(DB.GetColors().reaction.hostile)
        end

        if unit == "pet" and DB.GetColors().reaction.useClassColorForPet then
            return F.GetClassColor(select(2, UnitClass("player")))
        end

        return unpack(DB.GetColors().reaction.pet)
    end

    -- Neutral
    return unpack(DB.GetColors().reaction.neutral)
end

--- Converts a dictionary table to an array eg.
---
--- { ["key"] = "value", ["key2"] = "value2" }
---
--- becomes { "value", "value2" }
---@param dictionary table
---@return table array
function Util.DictionaryToArray(dictionary)
    local array = {}
    for _, value in pairs(dictionary) do
        table.insert(array, value)
    end
    return array
end

---@return string[]
function Util:GetAllLayoutNames()
    local layoutNames = {}
    for layoutName, _ in pairs(CellDB.layouts) do
        table.insert(layoutNames, layoutName)
    end

    return layoutNames
end

---@param formatted boolean?
---@return string
function Util:GetAllLayoutNamesAsString(formatted)
    local layoutNames = {}

    for layoutName, _ in pairs(CellDB.layouts) do
        table.insert(layoutNames, Util:FormatLayoutName(layoutName, formatted))
    end

    return table.concat(layoutNames, ", ")
end

--- Check if two values have the same type
---@param a any
---@param b any
---@return boolean
function Util:IsPropSameType(a, b)
    return type(a) == type(b)
end

---@param unit Unit
function Util:ButtonIsAnchoredToParent(unit)
    return DB.CurrentLayoutTable()[unit].anchorToParent
end

---@param unit Unit
function Util:ButtonIsMirrored(unit)
    return DB.CurrentLayoutTable()[unit].mirrorPlayer
end

---@param healthBarColorType UnitButtonColorType
---@param healthLossColorType UnitButtonColorType
---@param percent number
---@param isDeadOrGhost boolean
---@param r number
---@param g number
---@param b number
---@return number barR
---@return number barG
---@return number barB
---@return number lossR
---@return number lossG
---@return number lossB
function Util:GetHealthBarColor(healthBarColorType, healthLossColorType, percent, isDeadOrGhost, r, g, b)
    if healthBarColorType == const.UnitButtonColorType.CELL then
        return F.GetHealthBarColor(percent, isDeadOrGhost, r, g, b)
    end

    local barR, barG, barB, lossR, lossG, lossB
    percent = percent or 1

    local colors = DB.GetColors().unitFrames

    -- bar
    if percent == 1 and colors.useFullColor then
        barR, barG, barB = unpack(colors.fullColor)
    else
        if healthBarColorType == const.UnitButtonColorType.CLASS_COLOR then
            barR, barG, barB = r, g, b
        elseif healthBarColorType == const.UnitButtonColorType.CLASS_COLOR_DARK then
            barR, barG, barB = r * 0.2, g * 0.2, b * 0.2
        else
            barR, barG, barB = unpack(colors.barColor)
        end
    end

    -- loss
    if isDeadOrGhost and colors.useDeathColor then
        lossR, lossG, lossB = unpack(colors.deathColor)
    else
        if healthLossColorType == const.UnitButtonColorType.CLASS_COLOR then
            lossR, lossG, lossB = r, g, b
        elseif healthLossColorType == const.UnitButtonColorType.CLASS_COLOR_DARK then
            lossR, lossG, lossB = r * 0.2, g * 0.2, b * 0.2
        else
            lossR, lossG, lossB = unpack(colors.lossColor)
        end
    end

    return barR, barG, barB, lossR, lossG, lossB
end

---@class WeaponEnchantInfo
---@field hasMainHandEnchant boolean
---@field mainHandExpiration number?
---@field mainHandCharges number?
---@field mainHandEnchantID number?
---@field hasOffHandEnchant boolean?
---@field offHandExpiration number?
---@field offHandCharges number?
---@field offHandEnchantID number?
---@field hasRangedEnchant boolean?
---@field rangedExpiration number?
---@field rangedCharges number?
---@field rangedEnchantID number?

--- Returns weapon enchant info as a table
--- Returns nil if no weapon enchant info can be found
---@return WeaponEnchantInfo?
function Util:GetWeaponEnchantInfo()
    local hasMainHandEnchant, mainHandExpiration, mainHandCharges, mainHandEnchantID,
    hasOffHandEnchant, offHandExpiration, offHandCharges, offHandEnchantID,
    hasRangedEnchant, rangedExpiration, rangedCharges, rangedEnchantID =
        GetWeaponEnchantInfo()

    if hasMainHandEnchant ~= nil then
        return {
            hasMainHandEnchant = hasMainHandEnchant,
            mainHandExpiration = mainHandExpiration,
            mainHandCharges = mainHandCharges,
            mainHandEnchantID = mainHandEnchantID,
            hasOffHandEnchant = hasOffHandEnchant,
            offHandExpiration = offHandExpiration,
            offHandCharges = offHandCharges,
            offHandEnchantID = offHandEnchantID,
            hasRangedEnchant = hasRangedEnchant,
            rangedExpiration = rangedExpiration,
            rangedCharges = rangedCharges,
            rangedEnchantID = rangedEnchantID,
        }
    end
end

local LSM = LibStub("LibSharedMedia-3.0", true)
LSM:Register("statusbar", "Cell Shield", const.Textures.CELL_SHIELD)
LSM:Register("statusbar", "Cell Overshield", const.Textures.CELL_OVERSHIELD)
LSM:Register("statusbar", "Cell Overabsorb", const.Textures.CELL_OVERABSORB)
LSM:Register("statusbar", "Blizzard Shield Fill", const.Textures.BLIZZARD_SHIELD_FILL)
LSM:Register("statusbar", "Blizzard Shield Overlay", const.Textures.BLIZZARD_SHIELD_OVERLAY)
LSM:Register("statusbar", "Blizzard Overshield", const.Textures.BLIZZARD_OVERSHIELD)
LSM:Register("statusbar", "Blizzard Absorb Fill", const.Textures.BLIZZARD_ABSORB_FILL)
LSM:Register("statusbar", "Blizzard Overabsorb", const.Textures.BLIZZARD_OVERABSORB)

local textures
Util.textureToName = {}

---@return table<string,string>
function Util:GetTextures()
    if textures then return textures end

    textures = F.Copy(LSM:HashTable("statusbar"))
    for name, texture in pairs(textures) do
        self.textureToName[texture] = name
    end

    return textures
end

local LibTranslit = LibStub("LibTranslit-1.0")

--- Get potential translit nickname for a given name
---@param name string
---@param fullName string
---@return string
function Util.GetTranslitCellNickname(name, fullName)
    if Cell.isMidnight and name ~= nil and F.IsSecretValue(name) then
        return name
    end
    if CELL_NICKTAG_ENABLED and Cell.NickTag then
        -- GetNickname fun(self: Cell_NickTag, name: string, default: string?, silent: boolean?): string?
        name = Cell.NickTag:GetNickname(name, name, true)
    end
    name = F.GetNickname(name, fullName)

    if CellDB["general"]["translit"] then
        name = LibTranslit:Transliterate(name)
    end

    return name
end

-------------------------------------------------
-- MARK: Unit Info
-------------------------------------------------

---@param unit UnitToken
---@return string name
---@return string? nameWithServer
function Util:GetUnitName(unit)
    local name, server = UnitName(unit)

    local nameWithServer
    if server then
        local serverOk = not Cell.isMidnight or not F.IsSecretValue(server)
        if serverOk and server ~= "" then
            nameWithServer = name .. "-" .. server
        end
    end

    return name, nameWithServer
end

---@param unit UnitToken
---@return string unitName
function Util:GetUnitNameWithServer(unit)
    local name, nameWithServer = self:GetUnitName(unit)
    return nameWithServer or name
end

--- PLAYER_SPECIALIZATION_CHANGED listener: F.IsPlayer(UnitGUID) breaks if GUID is secret (Midnight).
---@param unit UnitToken?
---@return boolean
function Util.UnitIsPlayerForSpecEvents(unit)
    if not unit then return false end
    if not Cell.isMidnight then
        return F.IsPlayer(UnitGUID(unit))
    end
    local guid = UnitGUID(unit)
    if guid ~= nil and F.IsSecretValue(guid) then
        return Util.SafeUnitIsPlayer(unit)
    end
    return F.IsPlayer(guid)
end

--- `UnitExists` / `UnitIsUnit` can error on Midnight for some tokens; used by fader, event routing, class bar.
---@param unitToken UnitToken?
---@return boolean
--- Midnight: `UnitExists` / `UnitIsUnit` / `UnitIsPlayer` may return secret booleans — never use `ok and value` (boolean test on secret).
---@param v any
---@return boolean
--- Midnight: `F.IsValueNonSecret(nil)` is true — still unsafe for math / SmoothStatusBar.
---@param n any
---@return boolean
function Util.IsSafeNumber(n)
    if n == nil then
        return false
    end
    if Cell.isMidnight and F.IsValueNonSecret then
        return F.IsValueNonSecret(n)
    end
    return true
end

function Util.ApiBoolToLuaBool(v)
    -- Never `v == nil` / `v == false` before secret check — comparing secret `v` errors on Midnight.
    if Cell.isMidnight and F.IsValueNonSecret then
        local okNs, ns = pcall(function()
            return F.IsValueNonSecret(v)
        end)
        if not okNs or not ns then
            return false
        end
    end
    local ok, falsy = pcall(function()
        return v == nil or v == false
    end)
    if not ok or falsy then
        return false
    end
    return true
end

function Util.SafeUnitExists(unitToken)
    if not unitToken then return false end
    local ok, exists = pcall(UnitExists, unitToken)
    if not ok then
        return false
    end
    return Util.ApiBoolToLuaBool(exists)
end

---@param u1 UnitToken?
---@param u2 UnitToken?
---@return boolean
function Util.SafeUnitIsUnit(u1, u2)
    if not u1 or not u2 then return false end
    local ok, same = pcall(UnitIsUnit, u1, u2)
    if not ok then
        return false
    end
    return Util.ApiBoolToLuaBool(same)
end

--- `UnitIsPlayer` can follow the same failure modes as `UnitExists` on some Midnight tokens.
---@param unitToken UnitToken?
---@return boolean
function Util.SafeUnitIsPlayer(unitToken)
    if not unitToken then return false end
    local ok, isPlayer = pcall(UnitIsPlayer, unitToken)
    if not ok then
        return false
    end
    return Util.ApiBoolToLuaBool(isPlayer)
end

--- `UnitAffectingCombat` may return a secret boolean on Midnight — never use in `if not UnitAffectingCombat(...)`.
---@param unitToken UnitToken?
---@return boolean
function Util.SafeUnitAffectingCombat(unitToken)
    if not unitToken then
        return false
    end
    local ok, inCombat = pcall(UnitAffectingCombat, unitToken)
    if not ok then
        return false
    end
    return Util.ApiBoolToLuaBool(inCombat)
end

--- Generic Midnight-safe boolean Unit* helper.
---@param api fun(...): any
---@param ... any
---@return boolean
local function SafeUnitBool(api, ...)
    local ok, v = pcall(api, ...)
    if not ok then
        return false
    end
    return Util.ApiBoolToLuaBool(v)
end

---@param unitToken UnitToken?
---@return boolean
function Util.SafeUnitIsAFK(unitToken)
    if not unitToken then return false end
    return SafeUnitBool(UnitIsAFK, unitToken)
end

---@param unitToken UnitToken?
---@return boolean
function Util.SafeUnitIsDND(unitToken)
    if not unitToken then return false end
    return SafeUnitBool(UnitIsDND, unitToken)
end

---@param unitToken UnitToken?
---@return boolean
function Util.SafeUnitIsDead(unitToken)
    if not unitToken then return false end
    return SafeUnitBool(UnitIsDead, unitToken)
end

---@param unitToken UnitToken?
---@return boolean
function Util.SafeUnitIsGhost(unitToken)
    if not unitToken then return false end
    return SafeUnitBool(UnitIsGhost, unitToken)
end

---@param unitToken UnitToken?
---@return boolean
function Util.SafeUnitIsDeadOrGhost(unitToken)
    if not unitToken then return false end
    return SafeUnitBool(UnitIsDeadOrGhost, unitToken)
end

---@param unitToken UnitToken?
---@return boolean
function Util.SafeUnitIsConnected(unitToken)
    if not unitToken then return false end
    return SafeUnitBool(UnitIsConnected, unitToken)
end

---@param unitToken UnitToken?
---@return boolean
function Util.SafeUnitIsPVP(unitToken)
    if not unitToken then return false end
    return SafeUnitBool(UnitIsPVP, unitToken)
end

---@param unitToken UnitToken?
---@return boolean
function Util.SafeUnitIsPVPFreeForAll(unitToken)
    if not unitToken then return false end
    return SafeUnitBool(UnitIsPVPFreeForAll, unitToken)
end

--- Threat status 0–3, or nil when unavailable / secret on Midnight.
---@param unitToken UnitToken?
---@param mobUnit UnitToken?
---@return number|nil
function Util.SafeUnitThreatSituation(unitToken, mobUnit)
    if not unitToken then return nil end
    local ok, status
    if mobUnit then
        ok, status = pcall(UnitThreatSituation, unitToken, mobUnit)
    else
        ok, status = pcall(UnitThreatSituation, unitToken)
    end
    if not ok or status == nil then
        return nil
    end
    if not Util.IsSafeNumber(status) then
        return nil
    end
    return status
end

--- Priority status label: Ghost > Dead > Offline > AFK > DND.
---@param unitToken UnitToken?
---@return string|nil
function Util.GetUnitStatusText(unitToken)
    if not unitToken or not Util.SafeUnitExists(unitToken) then
        return nil
    end
    if Util.SafeUnitIsGhost(unitToken) then
        return L.Ghost
    end
    if Util.SafeUnitIsDead(unitToken) then
        return L["Dead"] or L.Dead
    end
    if Util.SafeUnitIsPlayer(unitToken) and not Util.SafeUnitIsConnected(unitToken) then
        return L.Offline
    end
    if Util.SafeUnitIsAFK(unitToken) then
        return L.AFK
    end
    if Util.SafeUnitIsDND(unitToken) then
        return L.DND
    end
    return nil
end

--- Cell `F.UnitFullName` calls `GetUnitName(unit, true)` — Blizzard may compare a secret realm string (Midnight).
--- Build "name-realm" using `GetUnitName(unit, false)` plus `GetNormalizedRealmName()` only when both are non-secret.
---@param unit UnitToken?
---@return string|nil
function Util.SafeUnitFullName(unit)
    if not unit then
        return
    end
    if not Util.SafeUnitIsPlayer(unit) then
        return
    end
    if not Cell.isMidnight then
        return F.UnitFullName(unit)
    end
    local ok, name = pcall(GetUnitName, unit, false)
    if not ok or not name then
        return
    end
    if F.IsSecretValue(name) then
        return
    end
    if string.find(name, "-", 1, true) then
        return name
    end
    local srvOk, srv = pcall(GetNormalizedRealmName)
    if srvOk and srv and not F.IsSecretValue(srv) then
        return name .. "-" .. srv
    end
    return name
end

--- Power bar / power text filters use `F.IsPlayer` / `IsPet` / … on `UnitGUID`.
--- On Midnight, GUID may be a secret string — those checks must not run on it; use unit APIs instead.
---@param owner { states: { unit: UnitToken, guid?: string, inVehicle?: boolean } }
---@param getRole fun(owner: table): string?
---@return string? class
---@return string? role
function Util.GetPowerFilterClassAndRole(owner, getRole)
    local unit = owner.states.unit
    if owner.states.inVehicle then
        return "VEHICLE", nil
    end
    local guid = owner.states.guid or UnitGUID(unit)
    local useGuid = guid and (not Cell.isMidnight or not F.IsSecretValue(guid))

    if useGuid then
        if F.IsPlayer(guid) then
            return select(2, UnitClass(unit)), getRole(owner)
        elseif F.IsPet(guid) then
            return "PET", nil
        elseif F.IsNPC(guid) then
            if UnitInPartyIsAI(unit) then
                return select(2, UnitClass(unit)), getRole(owner)
            end
            return "NPC", nil
        elseif F.IsVehicle and F.IsVehicle(guid) then
            return "VEHICLE", nil
        end
        return nil, nil
    end

    if Util.SafeUnitIsPlayer(unit) then
        return select(2, UnitClass(unit)), getRole(owner)
    end
    if UnitInPartyIsAI(unit) then
        return select(2, UnitClass(unit)), getRole(owner)
    end
    if UnitPlayerControlled(unit) then
        return "PET", nil
    end
    return "NPC", nil
end

---@param unit UnitToken
---@return number? subgroup
function Util:GetUnitSubgroup(unit)
    local name, nameWithServer = self:GetUnitName(unit)
    if Cell.isMidnight then
        if name ~= nil and F.IsSecretValue(name) then return end
        if nameWithServer ~= nil and F.IsSecretValue(nameWithServer) then return end
    end
    for i = 1, GetNumGroupMembers() do
        local rName, rank, subgroup = GetRaidRosterInfo(i)
        if Cell.isMidnight and rName ~= nil and F.IsSecretValue(rName) then
            -- Secret roster name — cannot compare in Lua on Midnight.
        elseif rName == name or rName == nameWithServer then
            return subgroup
        end
    end
end

---@param unit UnitToken
---@param localized boolean
---@return string? classification
function Util:GetUnitClassification(unit, localized)
    local classification = UnitClassification(unit)
    if classification ~= nil and F.IsSecretValue(classification) then
        return localized and "?" or nil
    end
    if localized then
        return L[classification]
    end
    return classification
end

local gold, silver = "|A:nameplates-icon-elite-gold:16:16|a", "|A:nameplates-icon-elite-silver:16:16|a"
local typeIcon = { elite = gold, worldboss = gold, rareelite = silver, rare = silver }

---@param unit UnitToken
---@return string? icon
function Util:GetUnitClassificationIcon(unit)
    local c = UnitClassification(unit)
    if c ~= nil and F.IsSecretValue(c) then
        return nil
    end
    return typeIcon[c]
end

--- Atlas name for elite/rare classification icons (nil for normal/trivial/minus).
---@param unit UnitToken?
---@return string|nil atlas
function Util.GetUnitClassificationAtlas(unit)
    if not unit then return nil end
    local c = UnitClassification(unit)
    if c == nil then return nil end
    if F.IsSecretValue and F.IsSecretValue(c) then
        return nil
    end
    if c == "worldboss" or c == "elite" then
        return "nameplates-icon-elite-gold"
    elseif c == "rareelite" or c == "rare" then
        return "nameplates-icon-elite-silver"
    end
    return nil
end

---@param unitToken UnitToken?
---@return boolean
function Util.SafeUnitIsQuestBoss(unitToken)
    if not unitToken or not UnitIsQuestBoss then
        return false
    end
    return SafeUnitBool(UnitIsQuestBoss, unitToken)
end

--- Returns Enum.PhaseReason when unit is in a different phase, else nil.
---@param unitToken UnitToken?
---@return number|nil
function Util.SafeUnitPhaseReason(unitToken)
    if not unitToken or not UnitPhaseReason then
        return nil
    end
    local ok, reason = pcall(UnitPhaseReason, unitToken)
    if not ok or reason == nil then
        return nil
    end
    if not Util.IsSafeNumber(reason) then
        return nil
    end
    return reason
end

---@param unitToken UnitToken?
---@return boolean
function Util.SafeUnitIsResting(unitToken)
    -- IsResting() is player-only; for other units treat as false.
    if not unitToken or unitToken ~= "player" then
        return false
    end
    local ok, resting = pcall(IsResting)
    if not ok then
        return false
    end
    return Util.ApiBoolToLuaBool(resting)
end

---@param unitToken UnitToken?
---@return string|nil role TANK/HEALER/DAMAGER/NONE
function Util.SafeUnitGroupRole(unitToken)
    if not unitToken then return nil end
    local ok, role = pcall(UnitGroupRolesAssigned, unitToken)
    if not ok or role == nil then
        return nil
    end
    if F.IsSecretValue and F.IsSecretValue(role) then
        return nil
    end
    if role == "NONE" or role == "" then
        return nil
    end
    return role
end

---@param unitToken UnitToken?
---@return boolean
function Util.SafeUnitCastingOrChanneling(unitToken)
    if not unitToken then return false end
    local okCast, name = pcall(UnitCastingInfo, unitToken)
    if okCast and name ~= nil then
        if not (F.IsSecretValue and F.IsSecretValue(name)) then
            return true
        end
        -- Secret cast name still means a cast is active.
        return true
    end
    local okChan, chanName = pcall(UnitChannelInfo, unitToken)
    if okChan and chanName ~= nil then
        return true
    end
    return false
end

---@param unitToken UnitToken?
---@return boolean
function Util.SafeUnitInVehicle(unitToken)
    if not unitToken then
        return false
    end
    if UnitInVehicle then
        return SafeUnitBool(UnitInVehicle, unitToken)
    end
    if UnitHasVehicleUI then
        return SafeUnitBool(UnitHasVehicleUI, unitToken)
    end
    return false
end

---@param unitToken UnitToken?
---@return boolean
function Util.SafeUnitHasIncomingResurrection(unitToken)
    if not unitToken or not UnitHasIncomingResurrection then
        return false
    end
    return SafeUnitBool(UnitHasIncomingResurrection, unitToken)
end

--- Localized class name and file token (`WARRIOR`, …). Nil when unavailable / secret.
---@param unitToken UnitToken?
---@return string? className
---@return string? classFile
function Util.SafeUnitClass(unitToken)
    if not unitToken then
        return nil, nil
    end
    local ok, className, classFile = pcall(UnitClass, unitToken)
    if not ok then
        return nil, nil
    end
    if F.IsSecretValue then
        if className ~= nil and F.IsSecretValue(className) then
            className = nil
        end
        if classFile ~= nil and F.IsSecretValue(classFile) then
            classFile = nil
        end
    end
    return className, classFile
end

--- UnitEffectiveLevel, or nil when unavailable / secret. Boss skull is `-1`.
---@param unitToken UnitToken?
---@return number|nil
function Util.SafeUnitEffectiveLevel(unitToken)
    if not unitToken then
        return nil
    end
    local ok, level = pcall(UnitEffectiveLevel, unitToken)
    if not ok or not Util.IsSafeNumber(level) then
        return nil
    end
    return level
end

---@param unitToken UnitToken?
---@return boolean
function Util.SafeUnitIsGroupLeader(unitToken)
    if not unitToken then return false end
    return SafeUnitBool(UnitIsGroupLeader, unitToken)
end

---@param unitToken UnitToken?
---@return boolean
function Util.SafeUnitIsGroupAssistant(unitToken)
    if not unitToken then return false end
    return SafeUnitBool(UnitIsGroupAssistant, unitToken)
end

--- Incoming raid/group summon: "pending" / "accepted" / "declined", or nil.
---@param unitToken UnitToken?
---@return "pending"|"accepted"|"declined"|nil
function Util.SafeIncomingSummonKind(unitToken)
    if not unitToken or not C_IncomingSummon then
        return nil
    end
    local okHas, has = pcall(C_IncomingSummon.HasIncomingSummon, unitToken)
    if not okHas or not Util.ApiBoolToLuaBool(has) then
        return nil
    end
    local okSt, status = pcall(C_IncomingSummon.IncomingSummonStatus, unitToken)
    if not okSt or not Util.IsSafeNumber(status) then
        return nil
    end
    local enum = Enum and Enum.SummonStatus
    local pending = enum and enum.Pending or 1
    local accepted = enum and enum.Accepted or 2
    local declined = enum and enum.Declined or 3
    if status == pending then
        return "pending"
    end
    if status == accepted then
        return "accepted"
    end
    if status == declined then
        return "declined"
    end
    return nil
end

--- Spec name and icon file id for the player unit. Nil for other units / unavailable.
---@param unitToken UnitToken?
---@return string? specName
---@return number|string|nil specIcon
function Util.SafeUnitSpec(unitToken)
    if not unitToken or not Util.SafeUnitIsUnit(unitToken, "player") then
        return nil, nil
    end
    local getSpec = (C_SpecializationInfo and C_SpecializationInfo.GetSpecialization) or GetSpecialization
    local getInfo = (C_SpecializationInfo and C_SpecializationInfo.GetSpecializationInfo) or GetSpecializationInfo
    if not getSpec or not getInfo then
        return nil, nil
    end
    local ok, specIndex = pcall(getSpec)
    if not ok or not Util.IsSafeNumber(specIndex) or specIndex < 1 then
        return nil, nil
    end
    local okInfo, specID, name, _, icon = pcall(getInfo, specIndex)
    if not okInfo then
        return nil, nil
    end
    if name ~= nil and F.IsSecretValue and F.IsSecretValue(name) then
        name = nil
    end
    if icon ~= nil and not Util.IsSafeNumber(icon) then
        icon = nil
    end
    return name, icon
end

---@param unitToken UnitToken?
---@return string? faction Alliance/Horde
function Util.SafeUnitFactionGroup(unitToken)
    if not unitToken then return nil end
    local ok, faction = pcall(UnitFactionGroup, unitToken)
    if not ok or faction == nil then
        return nil
    end
    if F.IsSecretValue and F.IsSecretValue(faction) then
        return nil
    end
    if faction == "" or faction == "Neutral" then
        return nil
    end
    return faction
end

--- True when current health is below max. Secret values on Midnight fall back to the percent calculator.
---@param unitToken UnitToken?
---@return boolean
function Util.SafeUnitIsInjured(unitToken)
    if not unitToken then
        return false
    end
    local okCur, cur = pcall(UnitHealth, unitToken)
    local okMax, maxHp = pcall(UnitHealthMax, unitToken)
    if okCur and okMax and Util.IsSafeNumber(cur) and Util.IsSafeNumber(maxHp) then
        return maxHp > 0 and cur < maxHp
    end
    if Cell.isMidnight then
        local calc = Util.GetUnitHealthCalculator(unitToken)
        local pos = Util.GetMidnightPercentCurves()
        if calc and pos then
            local ok, pct = pcall(function()
                return calc:EvaluateCurrentHealthPercent(pos)
            end)
            if ok and Util.IsSafeNumber(pct) then
                return pct < 100
            end
        end
    end
    return false
end

--- Incoming heals, or nil when none / unavailable / secret.
---@param unitToken UnitToken?
---@return number|nil
function Util.SafeUnitIncomingHeals(unitToken)
    if not unitToken or not UnitGetIncomingHeals then
        return nil
    end
    local ok, amount = pcall(UnitGetIncomingHeals, unitToken)
    if not ok or not Util.IsSafeNumber(amount) or amount <= 0 then
        return nil
    end
    return amount
end

---@param unitToken UnitToken?
---@return string?
function Util.SafeUnitRace(unitToken)
    if not unitToken then
        return nil
    end
    local ok, race = pcall(UnitRace, unitToken)
    if not ok or race == nil then
        return nil
    end
    if F.IsSecretValue and F.IsSecretValue(race) then
        return nil
    end
    if race == "" then
        return nil
    end
    return race
end

---@param unitToken UnitToken?
---@return string?
function Util.SafeUnitGuild(unitToken)
    if not unitToken or not GetGuildInfo then
        return nil
    end
    local ok, guild = pcall(GetGuildInfo, unitToken)
    if not ok or guild == nil or guild == "" then
        return nil
    end
    if F.IsSecretValue and F.IsSecretValue(guild) then
        return nil
    end
    return guild
end

--- Cross-realm name only. Same-realm players return nil.
---@param unitToken UnitToken?
---@return string?
function Util.SafeUnitRealm(unitToken)
    if not unitToken or not Util.SafeUnitIsPlayer(unitToken) then
        return nil
    end
    local ok, _, realm = pcall(UnitName, unitToken)
    if not ok or realm == nil or realm == "" then
        return nil
    end
    if F.IsSecretValue and F.IsSecretValue(realm) then
        return nil
    end
    return realm
end

--- "+" for elite / rareelite / worldboss.
---@param unitToken UnitToken?
---@return string?
function Util.SafeUnitPlus(unitToken)
    if not unitToken then
        return nil
    end
    local classification = Util:GetUnitClassification(unitToken)
    if classification == "elite" or classification == "rareelite" or classification == "worldboss" then
        return "+"
    end
    return nil
end

---@param unitToken UnitToken?
---@return string?
function Util.SafeUnitCreatureType(unitToken)
    if not unitToken then
        return nil
    end
    local ok, creatureType = pcall(UnitCreatureType, unitToken)
    if not ok or creatureType == nil or creatureType == "" then
        return nil
    end
    if F.IsSecretValue and F.IsSecretValue(creatureType) then
        return nil
    end
    return creatureType
end

--- UnitReaction vs player: 1–8, or nil when unavailable / secret.
---@param unitToken UnitToken?
---@return number|nil
function Util.SafeUnitReaction(unitToken)
    if not unitToken then
        return nil
    end
    local ok, reaction = pcall(UnitReaction, unitToken, "player")
    if not ok or not Util.IsSafeNumber(reaction) then
        return nil
    end
    return reaction
end

--- Hostile / Neutral / Friendly from UnitReaction vs player.
---@param unitToken UnitToken?
---@return string?
function Util.SafeUnitReactionText(unitToken)
    local reaction = Util.SafeUnitReaction(unitToken)
    if not reaction then
        return nil
    end
    if reaction <= 3 then
        return L.hostile
    end
    if reaction == 4 then
        return L.neutral
    end
    return L.friendly
end

--- Player title only (name stripped from UnitPVPName).
---@param unitToken UnitToken?
---@return string?
function Util.SafeUnitTitle(unitToken)
    if not unitToken or not UnitPVPName then
        return nil
    end
    local ok, pvpName = pcall(UnitPVPName, unitToken)
    if not ok or pvpName == nil or pvpName == "" then
        return nil
    end
    if F.IsSecretValue and F.IsSecretValue(pvpName) then
        return nil
    end
    local nameOk, name = pcall(UnitName, unitToken)
    if not nameOk or name == nil or name == "" then
        return nil
    end
    if F.IsSecretValue and F.IsSecretValue(name) then
        return nil
    end
    if pvpName == name then
        return nil
    end
    local startPos, endPos = string.find(pvpName, name, 1, true)
    if not startPos then
        return nil
    end
    local title = (string.sub(pvpName, 1, startPos - 1) .. string.sub(pvpName, endPos + 1))
        :gsub("^[%s,]+", "")
        :gsub("[%s,]+$", "")
    if title == "" then
        return nil
    end
    return title
end

--- Level with elite +, or ?? for skull bosses.
---@param unitToken UnitToken?
---@return string?
function Util.SafeUnitSmartLevel(unitToken)
    local level = Util.SafeUnitEffectiveLevel(unitToken)
    if level == nil then
        return nil
    end
    local plus = Util.SafeUnitPlus(unitToken) or ""
    if level < 0 then
        return "??" .. plus
    end
    return tostring(level) .. plus
end

--- True when the unit is a retail soft target (enemy / friend / interact).
---@param unitToken UnitToken?
---@return boolean
function Util.SafeUnitIsSoftTarget(unitToken)
    if not unitToken then
        return false
    end
    return Util.SafeUnitIsUnit(unitToken, "softenemy")
        or Util.SafeUnitIsUnit(unitToken, "softfriend")
        or Util.SafeUnitIsUnit(unitToken, "softinteract")
end

--- Localized Male / Female, or nil when unknown / secret.
---@param unitToken UnitToken?
---@return string?
function Util.SafeUnitSex(unitToken)
    if not unitToken then
        return nil
    end
    local ok, sex = pcall(UnitSex, unitToken)
    if not ok or not Util.IsSafeNumber(sex) then
        return nil
    end
    if sex == 2 then
        return L.Male
    end
    if sex == 3 then
        return L.Female
    end
    return nil
end

--- Scaled threat percent vs the unit's target, or player vs this unit.
---@param unitToken UnitToken?
---@return number|nil
function Util.SafeUnitThreatPercent(unitToken)
    if not unitToken or not UnitDetailedThreatSituation then
        return nil
    end

    local function percent(actor, mob)
        if not actor or not mob then
            return nil
        end
        local ok, _, _, scaled = pcall(UnitDetailedThreatSituation, actor, mob)
        if not ok or not Util.IsSafeNumber(scaled) or scaled <= 0 then
            return nil
        end
        return scaled
    end

    return percent(unitToken, unitToken .. "target") or percent("player", unitToken)
end

--- Player class name, or creature type for NPCs.
---@param unitToken UnitToken?
---@return string?
function Util.SafeUnitSmartClass(unitToken)
    if not unitToken then
        return nil
    end
    if Util.SafeUnitIsPlayer(unitToken) then
        return Util.SafeUnitClass(unitToken)
    end
    return Util.SafeUnitCreatureType(unitToken)
end

---@param unitToken UnitToken?
---@return boolean
function Util.SafeUnitIsTapDenied(unitToken)
    if not unitToken then
        return false
    end
    return SafeUnitBool(UnitIsTapDenied, unitToken)
end

--- Movement speed as a percent of baseline run speed (7 yd/s). Nil when stationary / unavailable.
---@param unitToken UnitToken?
---@return number|nil
function Util.SafeUnitSpeedPercent(unitToken)
    if not unitToken or not GetUnitSpeed then
        return nil
    end
    local ok, speed = pcall(GetUnitSpeed, unitToken)
    if not ok or not Util.IsSafeNumber(speed) or speed <= 0 then
        return nil
    end
    return (speed / 7) * 100
end

--- Quest-difficulty RGB for the unit's effective level.
---@param unitToken UnitToken?
---@return number|nil r
---@return number|nil g
---@return number|nil b
function Util.SafeUnitDifficultyColor(unitToken)
    local level = Util.SafeUnitEffectiveLevel(unitToken)
    if level == nil or not GetQuestDifficultyColor then
        return nil
    end
    local queryLevel = level
    if queryLevel < 0 then
        queryLevel = 1000
    end
    local ok, color = pcall(GetQuestDifficultyColor, queryLevel)
    if not ok or type(color) ~= "table" then
        return nil
    end
    local r, g, b = color.r, color.g, color.b
    if not Util.IsSafeNumber(r) or not Util.IsSafeNumber(g) or not Util.IsSafeNumber(b) then
        return nil
    end
    return r, g, b
end

--- True when the unit is the current world mouseover.
---@param unitToken UnitToken?
---@return boolean
function Util.SafeUnitIsMouseover(unitToken)
    if not unitToken then
        return false
    end
    return Util.SafeUnitIsUnit(unitToken, "mouseover")
end

--- True when the unit is tanking (threat status 3).
---@param unitToken UnitToken?
---@return boolean
function Util.SafeUnitHasAggro(unitToken)
    local status = Util.SafeUnitThreatSituation(unitToken)
    return status ~= nil and status >= 3
end

--- Health as a percent of max, or nil when unavailable / secret.
---@param unitToken UnitToken?
---@return number|nil
function Util.SafeUnitHealthPercent(unitToken)
    if not unitToken then
        return nil
    end
    local ok, hp = pcall(UnitHealth, unitToken)
    local okMax, maxHp = pcall(UnitHealthMax, unitToken)
    if not ok or not okMax or not Util.IsSafeNumber(hp) or not Util.IsSafeNumber(maxHp) or maxHp <= 0 then
        return nil
    end
    return (hp / maxHp) * 100
end

--- Green → yellow → red by health percent.
---@param unitToken UnitToken?
---@return number|nil r
---@return number|nil g
---@return number|nil b
function Util.SafeUnitHealthColor(unitToken)
    local pct = Util.SafeUnitHealthPercent(unitToken)
    if not pct then
        return nil
    end
    if pct >= 50 then
        local t = (pct - 50) / 50
        return 1 - t, 1, 0
    end
    return 1, pct / 50, 0
end

--- Current power-type color, or nil when unavailable / secret.
---@param unitToken UnitToken?
---@return number|nil r
---@return number|nil g
---@return number|nil b
function Util.SafeUnitPowerColor(unitToken)
    if not unitToken then
        return nil
    end
    local ok, r, g, b = pcall(Util.GetPowerColor, Util, unitToken)
    if not ok or not Util.IsSafeNumber(r) or not Util.IsSafeNumber(g) or not Util.IsSafeNumber(b) then
        return nil
    end
    return r, g, b
end

--- Alternate (boss) power current and max. Nil when the unit has no bar.
---@param unitToken UnitToken?
---@return number|nil current
---@return number|nil maxPower
function Util.SafeUnitAlternatePower(unitToken)
    if not unitToken then
        return nil, nil
    end
    local powerType = 10
    if Enum and Enum.PowerType and Enum.PowerType.Alternate then
        powerType = Enum.PowerType.Alternate
    end
    local ok, current = pcall(UnitPower, unitToken, powerType)
    local okMax, maxPower = pcall(UnitPowerMax, unitToken, powerType)
    if not ok or not okMax or not Util.IsSafeNumber(current) or not Util.IsSafeNumber(maxPower) or maxPower <= 0 then
        return nil, nil
    end
    return current, maxPower
end

--- Alternate power as a percent of its max.
---@param unitToken UnitToken?
---@return number|nil
function Util.SafeUnitAlternatePowerPercent(unitToken)
    local current, maxPower = Util.SafeUnitAlternatePower(unitToken)
    if current == nil or not maxPower or maxPower <= 0 then
        return nil
    end
    return (current / maxPower) * 100
end

--- True when the unit's target is the player.
---@param unitToken UnitToken?
---@return boolean
function Util.SafeUnitIsTargetingPlayer(unitToken)
    if not unitToken then
        return false
    end
    return Util.SafeUnitIsUnit(unitToken .. "target", "player")
end

--- Localized name of the unit's current power type.
---@param unitToken UnitToken?
---@return string?
function Util.SafeUnitPowerName(unitToken)
    if not unitToken then
        return nil
    end
    local ok, _, token = pcall(UnitPowerType, unitToken)
    if not ok or type(token) ~= "string" or token == "" then
        return nil
    end
    if F.IsSecretValue and F.IsSecretValue(token) then
        return nil
    end
    local name = _G[token]
    if type(name) == "string" and name ~= "" then
        if F.IsSecretValue and F.IsSecretValue(name) then
            return nil
        end
        return name
    end
    return token
end

--- Name of the unit's alternate (boss) power bar.
---@param unitToken UnitToken?
---@return string?
function Util.SafeUnitAlternatePowerName(unitToken)
    if not unitToken or not GetUnitPowerBarStrings then
        return nil
    end
    local ok, name = pcall(GetUnitPowerBarStrings, unitToken)
    if not ok or type(name) ~= "string" or name == "" then
        return nil
    end
    if F.IsSecretValue and F.IsSecretValue(name) then
        return nil
    end
    return name
end

--- Total absorb shield on the unit, or nil when there is none / the value is secret.
---@param unitToken UnitToken?
---@return number|nil
function Util.SafeUnitTotalAbsorbs(unitToken)
    if not unitToken or not UnitGetTotalAbsorbs then
        return nil
    end
    local ok, amount = pcall(UnitGetTotalAbsorbs, unitToken)
    if not ok or not Util.IsSafeNumber(amount) or amount <= 0 then
        return nil
    end
    return amount
end

--- True when the unit has a positive absorb shield.
---@param unitToken UnitToken?
---@return boolean
function Util.SafeUnitHasAbsorb(unitToken)
    return Util.SafeUnitTotalAbsorbs(unitToken) ~= nil
end

--- Creature family (for example Wolf, Cat). Nil for players and secret values.
---@param unitToken UnitToken?
---@return string|nil
function Util.SafeUnitCreatureFamily(unitToken)
    if not unitToken or not UnitCreatureFamily then
        return nil
    end
    local ok, family = pcall(UnitCreatureFamily, unitToken)
    if not ok or type(family) ~= "string" or family == "" then
        return nil
    end
    if F.IsSecretValue and F.IsSecretValue(family) then
        return nil
    end
    return family
end

--- Rested (exhaustion) XP for the player, or nil when not rested / not the player.
---@param unitToken UnitToken?
---@return number|nil
function Util.SafeUnitRestedXP(unitToken)
    if unitToken ~= "player" or not GetXPExhaustion then
        return nil
    end
    local ok, amount = pcall(GetXPExhaustion)
    if not ok or not Util.IsSafeNumber(amount) or amount <= 0 then
        return nil
    end
    return amount
end

--- Rested XP as a percent of a level (exhaustion / UnitXPMax * 100).
---@param unitToken UnitToken?
---@return number|nil
function Util.SafeUnitRestedPercent(unitToken)
    local amount = Util.SafeUnitRestedXP(unitToken)
    if not amount or not UnitXPMax then
        return nil
    end
    local ok, maxXP = pcall(UnitXPMax, "player")
    if not ok or not Util.IsSafeNumber(maxXP) or maxXP <= 0 then
        return nil
    end
    return (amount / maxXP) * 100
end

--- Current stagger pool, or nil when the unit has none / the value is secret.
---@param unitToken UnitToken?
---@return number|nil
function Util.SafeUnitStagger(unitToken)
    if not unitToken or not UnitStagger then
        return nil
    end
    local ok, amount = pcall(UnitStagger, unitToken)
    if not ok or not Util.IsSafeNumber(amount) or amount <= 0 then
        return nil
    end
    return amount
end

--- True when the unit has a positive stagger pool.
---@param unitToken UnitToken?
---@return boolean
function Util.SafeUnitHasStagger(unitToken)
    return Util.SafeUnitStagger(unitToken) ~= nil
end

--- Stagger as a percent of max health.
---@param unitToken UnitToken?
---@return number|nil
function Util.SafeUnitStaggerPercent(unitToken)
    local amount = Util.SafeUnitStagger(unitToken)
    if not amount or not UnitHealthMax then
        return nil
    end
    local ok, maxHp = pcall(UnitHealthMax, unitToken)
    if not ok or not Util.IsSafeNumber(maxHp) or maxHp <= 0 then
        return nil
    end
    return (amount / maxHp) * 100
end

--- True when the unit is charmed. Midnight-safe.
---@param unitToken UnitToken?
---@return boolean
function Util.SafeUnitIsCharmed(unitToken)
    if not unitToken or not UnitIsCharmed then
        return false
    end
    return SafeUnitBool(UnitIsCharmed, unitToken)
end

--- True when the unit is possessed.
---@param unitToken UnitToken?
---@return boolean
function Util.SafeUnitIsPossessed(unitToken)
    if not unitToken or not UnitIsPossessed then
        return false
    end
    return SafeUnitBool(UnitIsPossessed, unitToken)
end

--- True when a player controls the unit (players, pets, and charmed units).
---@param unitToken UnitToken?
---@return boolean
function Util.SafeUnitPlayerControlled(unitToken)
    if not unitToken or not UnitPlayerControlled then
        return false
    end
    return SafeUnitBool(UnitPlayerControlled, unitToken)
end

--- True when the unit is feigning death.
---@param unitToken UnitToken?
---@return boolean
function Util.SafeUnitIsFeignDeath(unitToken)
    if not unitToken or not UnitIsFeignDeath then
        return false
    end
    return SafeUnitBool(UnitIsFeignDeath, unitToken)
end

--- True, false, or nil when visibility is missing or secret.
---@param unitToken UnitToken?
---@return boolean|nil
function Util.SafeUnitIsVisible(unitToken)
    if not unitToken or not UnitIsVisible then
        return nil
    end
    local ok, visible = pcall(UnitIsVisible, unitToken)
    if not ok then
        return nil
    end
    if F.IsSecretValue and F.IsSecretValue(visible) then
        return nil
    end
    return Util.ApiBoolToLuaBool(visible)
end

--- True when the unit is on a taxi (flight path).
---@param unitToken UnitToken?
---@return boolean
function Util.SafeUnitOnTaxi(unitToken)
    if not unitToken or not UnitOnTaxi then
        return false
    end
    return SafeUnitBool(UnitOnTaxi, unitToken)
end

--- True when the unit is hostile to the player.
---@param unitToken UnitToken?
---@return boolean
function Util.SafeUnitIsEnemy(unitToken)
    if not unitToken or not UnitIsEnemy then
        return false
    end
    return SafeUnitBool(UnitIsEnemy, "player", unitToken)
end

--- True when the unit is a hostile player.
---@param unitToken UnitToken?
---@return boolean
function Util.SafeUnitIsEnemyPlayer(unitToken)
    return Util.SafeUnitIsPlayer(unitToken) and Util.SafeUnitIsEnemy(unitToken)
end

--- True when the player can attack the unit.
---@param unitToken UnitToken?
---@return boolean
function Util.SafeUnitCanAttack(unitToken)
    if not unitToken or not UnitCanAttack then
        return false
    end
    return SafeUnitBool(UnitCanAttack, "player", unitToken)
end

--- True when the player can assist the unit.
---@param unitToken UnitToken?
---@return boolean
function Util.SafeUnitCanAssist(unitToken)
    if not unitToken or not UnitCanAssist then
        return false
    end
    return SafeUnitBool(UnitCanAssist, "player", unitToken)
end

--- Alive and at or below a health percent. False when dead, ghost, empty, or secret.
---@param unitToken UnitToken?
---@param threshold number
---@return boolean
function Util.SafeUnitIsHealthAtMost(unitToken, threshold)
    if not unitToken or Util.SafeUnitIsDeadOrGhost(unitToken) then
        return false
    end
    local pct = Util.SafeUnitHealthPercent(unitToken)
    if not pct or pct <= 0 then
        return false
    end
    return pct <= threshold
end

--- Alive and at or below 35% health.
---@param unitToken UnitToken?
---@return boolean
function Util.SafeUnitIsLowHealth(unitToken)
    return Util.SafeUnitIsHealthAtMost(unitToken, 35)
end

--- Alive and at or below 20% health.
---@param unitToken UnitToken?
---@return boolean
function Util.SafeUnitIsExecuteHealth(unitToken)
    return Util.SafeUnitIsHealthAtMost(unitToken, 20)
end

--- Alive and at or below 10% health.
---@param unitToken UnitToken?
---@return boolean
function Util.SafeUnitIsDying(unitToken)
    return Util.SafeUnitIsHealthAtMost(unitToken, 10)
end

local function ManaPowerType()
    if Enum and Enum.PowerType and Enum.PowerType.Mana then
        return Enum.PowerType.Mana
    end
    return 0
end

--- Current and max mana. Nil when the unit is dead, has no mana pool, or the value is secret.
---@param unitToken UnitToken?
---@return number|nil current
---@return number|nil maxMana
function Util.SafeUnitMana(unitToken)
    if not unitToken or not UnitPower or not UnitPowerMax then
        return nil, nil
    end
    if Util.SafeUnitIsDeadOrGhost(unitToken) then
        return nil, nil
    end
    local powerType = ManaPowerType()
    local ok, current = pcall(UnitPower, unitToken, powerType)
    local okMax, maxMana = pcall(UnitPowerMax, unitToken, powerType)
    if not ok or not okMax or not Util.IsSafeNumber(current) or not Util.IsSafeNumber(maxMana) or maxMana <= 0 then
        return nil, nil
    end
    return current, maxMana
end

--- Mana as a percent of max. Nil when the unit has no usable mana pool.
---@param unitToken UnitToken?
---@return number|nil
function Util.SafeUnitManaPercent(unitToken)
    local current, maxMana = Util.SafeUnitMana(unitToken)
    if not current or not maxMana then
        return nil
    end
    return (current / maxMana) * 100
end

--- Living mana user at or below 20% mana.
---@param unitToken UnitToken?
---@return boolean
function Util.SafeUnitIsLowMana(unitToken)
    local pct = Util.SafeUnitManaPercent(unitToken)
    return pct ~= nil and pct <= 20
end

--- Living mana user with an empty mana pool.
---@param unitToken UnitToken?
---@return boolean
function Util.SafeUnitIsOutOfMana(unitToken)
    local current = Util.SafeUnitMana(unitToken)
    return current ~= nil and current <= 0
end

--- Mana color from full blue to empty red. Nil when mana is unavailable.
---@param unitToken UnitToken?
---@return number|nil r
---@return number|nil g
---@return number|nil b
function Util.SafeUnitManaColor(unitToken)
    local pct = Util.SafeUnitManaPercent(unitToken)
    if not pct then
        return nil
    end
    local t = pct / 100
    return 1 - (t * 0.8), 0.15 + (t * 0.4), 0.15 + (t * 0.85)
end

--- True when the unit is friendly to the player.
---@param unitToken UnitToken?
---@return boolean
function Util.SafeUnitIsFriend(unitToken)
    if not unitToken or not UnitIsFriend then
        return false
    end
    return SafeUnitBool(UnitIsFriend, "player", unitToken)
end

--- True for a friendly player other than yourself.
---@param unitToken UnitToken?
---@return boolean
function Util.SafeUnitIsFriendlyPlayer(unitToken)
    if not unitToken or Util.SafeUnitIsUnit(unitToken, "player") then
        return false
    end
    return Util.SafeUnitIsPlayer(unitToken) and Util.SafeUnitIsFriend(unitToken)
end

--- True when another unit is in your party.
---@param unitToken UnitToken?
---@return boolean
function Util.SafeUnitInParty(unitToken)
    if not unitToken or not UnitInParty or Util.SafeUnitIsUnit(unitToken, "player") then
        return false
    end
    return SafeUnitBool(UnitInParty, unitToken)
end

--- True when another unit is in your raid.
---@param unitToken UnitToken?
---@return boolean
function Util.SafeUnitInRaid(unitToken)
    if not unitToken or not UnitInRaid or Util.SafeUnitIsUnit(unitToken, "player") then
        return false
    end
    return SafeUnitBool(UnitInRaid, unitToken)
end

--- Explicit boolean, or nil when the value is missing or secret.
---@param v any
---@return boolean|nil
local function KnownCastBool(v)
    if Cell and Cell.isMidnight and F and F.IsValueNonSecret then
        local okNs, ns = pcall(F.IsValueNonSecret, v)
        if not okNs or not ns then
            return nil
        end
    end
    local ok, kind = pcall(type, v)
    if not ok or kind ~= "boolean" then
        return nil
    end
    return v
end

local function CastNameActive(name)
    if F and F.IsSecretValue then
        local okSecret, secret = pcall(F.IsSecretValue, name)
        if okSecret and secret then
            return true
        end
    end
    local ok, present = pcall(function()
        return name ~= nil
    end)
    return ok and present == true
end

--- Cast lock state. notInterruptible is nil when unknown. empowering is true only for a safe stage count.
---@param unitToken UnitToken?
---@return boolean|nil casting
---@return boolean|nil notInterruptible
---@return boolean empowering
local function ReadCastLock(unitToken)
    if not unitToken then
        return nil, nil, false
    end
    if UnitCastingInfo then
        local ok, name, _, _, _, _, _, _, notInterruptible = pcall(UnitCastingInfo, unitToken)
        if ok and CastNameActive(name) then
            return true, KnownCastBool(notInterruptible), false
        end
    end
    if UnitChannelInfo then
        local ok, name, _, _, _, _, _, notInterruptible, _, _, numStages = pcall(UnitChannelInfo, unitToken)
        if ok and CastNameActive(name) then
            local empowering = Util.IsSafeNumber(numStages) and numStages > 0
            return true, KnownCastBool(notInterruptible), empowering
        end
    end
    return false, nil, false
end

--- True while a cast or channel is known to be interruptible.
---@param unitToken UnitToken?
---@return boolean
function Util.SafeUnitIsInterruptibleCast(unitToken)
    local casting, notInterruptible = ReadCastLock(unitToken)
    return casting == true and notInterruptible == false
end

--- True while a cast or channel is known to be uninterruptible.
---@param unitToken UnitToken?
---@return boolean
function Util.SafeUnitIsUninterruptibleCast(unitToken)
    local casting, notInterruptible = ReadCastLock(unitToken)
    return casting == true and notInterruptible == true
end

--- True while the unit is empowering a spell.
---@param unitToken UnitToken?
---@return boolean
function Util.SafeUnitIsEmpowering(unitToken)
    local _, _, empowering = ReadCastLock(unitToken)
    return empowering == true
end

--- True while the unit is insecurely tanking (threat status 2).
---@param unitToken UnitToken?
---@return boolean
function Util.SafeUnitHasInsecureThreat(unitToken)
    local status = Util.SafeUnitThreatSituation(unitToken)
    return status ~= nil and status == 2
end

--- True while the unit has higher threat than the tank but is not the target (status 1).
---@param unitToken UnitToken?
---@return boolean
function Util.SafeUnitIsOvertaking(unitToken)
    local status = Util.SafeUnitThreatSituation(unitToken)
    return status ~= nil and status == 1
end

--- True while scaled threat is at least 90% and the unit is not securely tanking.
---@param unitToken UnitToken?
---@return boolean
function Util.SafeUnitIsPullingThreat(unitToken)
    local status = Util.SafeUnitThreatSituation(unitToken)
    if status ~= nil and status >= 3 then
        return false
    end
    local pct = Util.SafeUnitThreatPercent(unitToken)
    return pct ~= nil and pct >= 90
end

--- Player-only boolean API. False for other units, a missing API, errors, or a secret value.
---@param unitToken UnitToken?
---@param api function?
---@return boolean
local function PlayerOnlyBool(unitToken, api)
    if not unitToken or not api or not Util.SafeUnitIsUnit(unitToken, "player") then
        return false
    end
    return SafeUnitBool(api)
end

--- True while you are stealthed. Other units stay false.
---@param unitToken UnitToken?
---@return boolean
function Util.SafeUnitIsStealthed(unitToken)
    return PlayerOnlyBool(unitToken, IsStealthed)
end

--- True while you are flying. Other units stay false.
---@param unitToken UnitToken?
---@return boolean
function Util.SafeUnitIsFlying(unitToken)
    return PlayerOnlyBool(unitToken, IsFlying)
end

--- True while you are swimming. Other units stay false.
---@param unitToken UnitToken?
---@return boolean
function Util.SafeUnitIsSwimming(unitToken)
    return PlayerOnlyBool(unitToken, IsSwimming)
end

--- True while you are mounted. Other units stay false.
---@param unitToken UnitToken?
---@return boolean
function Util.SafeUnitIsMounted(unitToken)
    return PlayerOnlyBool(unitToken, IsMounted)
end

--- True while you are indoors. Other units stay false.
---@param unitToken UnitToken?
---@return boolean
function Util.SafeUnitIsIndoors(unitToken)
    return PlayerOnlyBool(unitToken, IsIndoors)
end

--- True while you are outdoors. Other units stay false.
---@param unitToken UnitToken?
---@return boolean
function Util.SafeUnitIsOutdoors(unitToken)
    return PlayerOnlyBool(unitToken, IsOutdoors)
end

local function EntryLocType(entry)
    if type(entry) ~= "table" then
        return nil
    end
    local locType = entry.locType
    if F and F.IsSecretValue then
        local okSecret, secret = pcall(F.IsSecretValue, locType)
        if okSecret and secret then
            return nil
        end
    end
    local okKind, kind = pcall(type, locType)
    if not okKind or kind ~= "string" or locType == "" then
        return nil
    end
    return locType
end

local function LossControlType(data)
    if type(data) ~= "table" then
        return nil
    end
    if type(data[1]) == "table" then
        local fromList = EntryLocType(data[1])
        if fromList then
            return fromList
        end
    end
    return EntryLocType(data)
end

--- Active loss-of-control type for you, or nil when none, unknown, or secret.
---@param unitToken UnitToken?
---@return string|nil
function Util.SafeUnitLossOfControl(unitToken)
    if not unitToken or not Util.SafeUnitIsUnit(unitToken, "player") then
        return nil
    end
    if not C_LossOfControl or not C_LossOfControl.GetActiveLossOfControlData then
        return nil
    end
    local ok, data = pcall(C_LossOfControl.GetActiveLossOfControlData, 1)
    if not ok or type(data) ~= "table" then
        ok, data = pcall(C_LossOfControl.GetActiveLossOfControlData)
    end
    if not ok then
        return nil
    end
    return LossControlType(data)
end

--- True while you have any loss of control. Other units stay false.
---@param unitToken UnitToken?
---@return boolean
function Util.SafeUnitHasLossOfControl(unitToken)
    return Util.SafeUnitLossOfControl(unitToken) ~= nil
end

--- True when your loss-of-control type contains the given plain text.
---@param unitToken UnitToken?
---@param needle string
---@return boolean
function Util.SafeUnitLossOfControlHas(unitToken, needle)
    local locType = Util.SafeUnitLossOfControl(unitToken)
    if not locType or type(needle) ~= "string" then
        return false
    end
    return locType:find(needle, 1, true) ~= nil
end

--- True when the unit is in your guild. A missing API stays false.
---@param unitToken UnitToken?
---@return boolean
function Util.SafeUnitInMyGuild(unitToken)
    if not unitToken or not UnitIsInMyGuild then
        return false
    end
    return SafeUnitBool(UnitIsInMyGuild, unitToken)
end

--- True for another unit in your guild. Your own frame stays false.
---@param unitToken UnitToken?
---@return boolean
function Util.SafeUnitIsGuildmate(unitToken)
    if not unitToken or Util.SafeUnitIsUnit(unitToken, "player") then
        return false
    end
    return Util.SafeUnitInMyGuild(unitToken)
end

--- True while you are in a guild. Other units stay false.
---@param unitToken UnitToken?
---@return boolean
function Util.SafeUnitIsInGuild(unitToken)
    if not unitToken or not Util.SafeUnitIsUnit(unitToken, "player") or not IsInGuild then
        return false
    end
    return SafeUnitBool(IsInGuild)
end

--- True while you lead your guild. Other units stay false.
---@param unitToken UnitToken?
---@return boolean
function Util.SafeUnitIsGuildLeader(unitToken)
    if not unitToken or not Util.SafeUnitIsUnit(unitToken, "player") or not IsGuildLeader then
        return false
    end
    return SafeUnitBool(IsGuildLeader)
end

local function ReadPlayerInGroup(unitToken)
    if not unitToken or not Util.SafeUnitIsUnit(unitToken, "player") or not IsInGroup then
        return nil
    end
    local ok, value = pcall(IsInGroup)
    if not ok then
        return nil
    end
    if F and F.IsSecretValue then
        local okSecret, secret = pcall(F.IsSecretValue, value)
        if okSecret and secret then
            return nil
        end
    end
    local okKind, kind = pcall(type, value)
    if not okKind then
        return nil
    end
    if kind == "boolean" then
        return value
    end
    if kind == "nil" then
        return false
    end
    if kind == "number" then
        return value ~= 0
    end
    return nil
end

--- True when the unit is in a party other than yours.
---@param unitToken UnitToken?
---@return boolean
function Util.SafeUnitInOtherParty(unitToken)
    if not unitToken or not UnitInOtherParty then
        return false
    end
    return SafeUnitBool(UnitInOtherParty, unitToken)
end

--- True while you are in a party or raid. Other units stay false.
---@param unitToken UnitToken?
---@return boolean
function Util.SafeUnitIsGrouped(unitToken)
    return ReadPlayerInGroup(unitToken) == true
end

--- True while you are not in a party or raid. Other units stay false.
---@param unitToken UnitToken?
---@return boolean
function Util.SafeUnitIsSolo(unitToken)
    return ReadPlayerInGroup(unitToken) == false
end

-------------------------------------------------
-- MARK: Frames
-------------------------------------------------

---@param name? string
---@param parent Frame
---@param width number
---@param height number
---@param isTransparent? boolean
---@param isShown? boolean
---@param template? string
---@return Frame
function CUF:CreateFrame(name, parent, width, height, isTransparent, isShown, template)
    local f = Cell.CreateFrame(name, parent, width, height, isTransparent, template)
    P.Size(f, width, height)
    if isShown then f:Show() end
    return f
end

---@param parent Frame
---@param text string?
---@param size { [1]: number, [2]: number }
---@param onClick? function
---@param buttonColor? "red"|"red-hover"|"green"|"green-hover"|"blue"|"blue-hover"|"yellow"|"yellow-hover"|"accent"|"accent-hover"|"chartreuse"|"magenta"|"transparent"|"transparent-white"|"transparent-light"|"transparent-accent"|"none"
---@param noBorder? boolean
---@param noBackground? boolean
---@param fontNormal? string
---@param fontDisable? string
---@param template? Template
---@param ... any
---@return CellButton
function CUF:CreateButton(parent, text, size, onClick, buttonColor, noBorder, noBackground, fontNormal, fontDisable,
                          template, ...)
    local b = Cell.CreateButton(parent, text, (buttonColor or "accent-hover"), size or 16, noBorder, noBackground,
        fontNormal,
        fontDisable,
        template,
        ...)
    P.Size(b, size[1], size[2])

    if onClick then
        b:SetScript("OnClick", onClick)
    end

    return b
end

---@param parent Frame
---@param width number
---@param height number
---@param text? string
---@param isTransparent? boolean
---@param isMultiLine? boolean
---@param isNumeric? boolean
---@param font? string
---@return EditBox
function CUF:CreateEditBox(parent, width, height, text, isTransparent, isMultiLine, isNumeric, font)
    local editBox = Cell.CreateEditBox(parent, width, height, isTransparent, isMultiLine, isNumeric, font)
    P.Size(editBox, width, height)

    if text then
        local label = editBox:CreateFontString(nil, "OVERLAY", CUF.constants.FONTS.CELL_WIDGET)
        label:SetText(text)
        label:SetPoint("BOTTOMLEFT", editBox, "TOPLEFT", 0, 2)
    end

    return editBox
end

---@param parent Frame
---@param width number
---@param text string
---@param onAccept function?
---@param onReject function?
---@param mask boolean?
---@param hasEditBox boolean?
---@param dropdowns boolean?
function CUF:CreateConfirmPopup(parent, width, text, onAccept, onReject, mask, hasEditBox, dropdowns)
    return Cell.CreateConfirmPopup(parent, width, text, onAccept, onReject, mask, hasEditBox, dropdowns)
end

--- Create a pop up frame with a header and a text area
---@param title string?
---@param width number
---@param ... string
function CUF:CreateInformationPopupFrame(title, width, ...)
    local f = CreateFrame("Frame", nil, UIParent, "BackdropTemplate")
    f:EnableMouse(true)
    f:SetMovable(true)
    f:SetFrameStrata("HIGH")
    f:SetFrameLevel(1)
    f:SetClampedToScreen(true)
    f:SetClampRectInsets(0, 0, 20, 0)
    f:SetWidth(width)
    f:SetPoint("CENTER")
    f:Hide()
    Cell.StylizeFrame(f)

    -- header
    local header = CreateFrame("Frame", nil, f, "BackdropTemplate")
    f.header = header
    header:EnableMouse(true)
    header:SetClampedToScreen(true)
    header:RegisterForDrag("LeftButton")
    header:SetScript("OnDragStart", function()
        f:StartMoving()
    end)
    header:SetScript("OnDragStop", function() f:StopMovingOrSizing() end)
    header:SetPoint("LEFT")
    header:SetPoint("RIGHT")
    header:SetPoint("BOTTOM", f, "TOP", 0, -1)
    header:SetHeight(20)
    Cell.StylizeFrame(header, { 0.115, 0.115, 0.115, 1 })

    header.text = header:CreateFontString(nil, "OVERLAY", const.FONTS.CLASS_TITLE)
    header.text:SetText("Cell UnitFrames - " .. (title or L.Info))
    header.text:SetPoint("CENTER", header)

    header.closeBtn = Cell.CreateButton(header, "×", "red", { 20, 20 }, false, false, "CELL_FONT_SPECIAL",
        "CELL_FONT_SPECIAL")
    header.closeBtn:SetPoint("TOPRIGHT")
    header.closeBtn:SetScript("OnClick", function() f:Hide() end)

    local content = f:CreateFontString(nil, "OVERLAY", const.FONTS.CELL_WIDGET)
    content:SetScale(1)
    content:SetPoint("TOP", header, "BOTTOM", 0, -10)
    content:SetWidth(f:GetWidth() - 30)
    content:SetJustifyH("CENTER")
    content:SetSpacing(5)

    local txt = ""
    for _, line in ipairs({ ... }) do
        txt = txt .. line .. "\n"
    end

    content:SetText(txt)

    -- update height
    f:SetHeight(content:GetStringHeight() + 20 + 5)

    return f
end

---@param frame Frame
---@param anchor "ANCHOR_TOP" | "ANCHOR_BOTTOM" | "ANCHOR_LEFT" | "ANCHOR_RIGHT" | "ANCHOR_TOPLEFT" | "ANCHOR_TOPRIGHT" | "ANCHOR_BOTTOMLEFT" | "ANCHOR_BOTTOMRIGHT" | "ANCHOR_CURSOR"
---@param x number
---@param y number
---@param ... any
function CUF:SetTooltips(frame, anchor, x, y, ...)
    Cell.SetTooltips(frame, anchor, x, y, ...)
end

---@param frame Frame
function CUF:ClearTooltips(frame)
    Cell.ClearTooltips(frame)
end

---@param icon Texture
---@param zoomLevel number
function Util.SetIconZoom(icon, zoomLevel)
    zoomLevel = math.max(0, math.min(zoomLevel, 100))

    local scale = 1 - (zoomLevel / 100) -- scale ranges from 1 (no zoom) to 0 (full zoom)
    -- Calculate offset to center the zoomed portion
    local offset = (1 - scale) / 2

    icon:SetTexCoord(offset, offset + scale, offset, offset + scale)
end

-------------------------------------------------
-- MARK: Glow
-------------------------------------------------

local LCG = LibStub("LibCustomGlow-1.0")
---@class GlowFrame: Frame
---@field __glowing string?

---@param frame GlowFrame|CellAuraIcon
---@param color RGBAOpt?
---@param N number?
---@param frequency number?
---@param length number?
---@param thickness number?
---@param xOffset number?
---@param yOffset number?
---@param border boolean?
---@param key string?
---@param frameLevel number?
function Util.GlowStart_Pixel(frame, color, N, frequency, length, thickness, xOffset, yOffset, border, key, frameLevel)
    if frame.__glowing ~= "Pixel" then
        Util.GlowStop(frame, key)
    end

    LCG.PixelGlow_Start(frame, color, N, frequency, length, thickness, xOffset, yOffset, border, key, frameLevel)
    frame.__glowing = "Pixel"
end

---@param frame GlowFrame|CellAuraIcon
---@param color RGBAOpt?
---@param N number?
---@param frequency number?
---@param scale number?
---@param xOffset number?
---@param yOffset number?
---@param key string?
---@param frameLevel number?
function Util.GlowStart_Shine(frame, color, N, frequency, scale, xOffset, yOffset, key, frameLevel)
    if frame.__glowing ~= "Shine" then
        Util.GlowStop(frame, key)
    end

    LCG.AutoCastGlow_Start(frame, color, N, frequency, scale, xOffset, yOffset, key, frameLevel)
    frame.__glowing = "Shine"
end

---@param frame GlowFrame|CellAuraIcon
---@param color RGBAOpt?
---@param duration number?
---@param startAnim boolean?
---@param xOffset number?
---@param yOffset number?
---@param key string?
---@param frameLevel number?
function Util.GlowStart_Proc(frame, color, duration, startAnim, xOffset, yOffset, key, frameLevel)
    if frame.__glowing ~= "Proc" then
        Util.GlowStop(frame, key)
    end

    LCG.ProcGlow_Start(frame, color, duration, startAnim, xOffset, yOffset, key, frameLevel)
    frame.__glowing = "Proc"
end

---@param frame GlowFrame|CellAuraIcon
---@param color RGBAOpt?
---@param frequency number?
---@param frameLevel number?
function Util.GlowStart_Normal(frame, color, frequency, frameLevel)
    if frame.__glowing ~= "Normal" then
        Util.GlowStop(frame)
    end

    LCG.ButtonGlow_Start(frame, color, frequency, frameLevel)
    frame.__glowing = "Normal"
end

---@param frame GlowFrame|CellAuraIcon
---@param key string?
function Util.GlowStop(frame, key)
    if not frame.__glowing then return end

    LCG.ButtonGlow_Stop(frame, key)
    LCG.PixelGlow_Stop(frame, key)
    LCG.AutoCastGlow_Stop(frame, key)
    LCG.ProcGlow_Stop(frame, key)

    frame.__glowing = nil
end

-------------------------------------------------
-- MARK: Formatting
-------------------------------------------------

-- Function to capitalize the first letter to a series of strings
---@param ... string
---@return string
function Util:ToTitleCase(...)
    local args = { ... }
    local function capitalizeFirst(word)
        return word:gsub("^%l", string.upper)
    end

    for i, str in ipairs(args) do
        args[i] = capitalizeFirst(str)
    end

    return table.concat(args)
end

--- Returns a formatted timestamp "15:30:10:350"
---@param showSec boolean?
---@param showMillisec boolean?
---@return string
function Util:GetFormattedTimeStamp(showSec, showMillisec)
    local time = date("*t")

    if showMillisec then
        local millisec = math.floor(GetTime() * 1000) % 1000
        return string.format("%02d:%02d:%02d:%03d", time.hour, time.min, time.sec, millisec)
    end
    if showSec then
        return string.format("%02d:%02d:%02d", time.hour, time.min, time.sec)
    end

    return string.format("%02d:%02d", time.hour, time.min)
end

--- Returns a formatted date "January 1"
---@return string
function Util:GetFormattedDate()
    local d = C_DateAndTime.GetCurrentCalendarTime()
    local month = CALENDAR_FULLDATE_MONTH_NAMES[d.month]

    if d.monthDay == 0 or month == nil then
        return tostring(date("%b %d"))
    end

    return string.format("%s %d", month, d.monthDay)
end

-- Trims whitespace from the start and end of a string
--
-- https://snippets.bentasker.co.uk/page-1706031030-Trim-whitespace-from-string-LUA.html
---@param string string
---@return string
function Util:trim(string)
    return string:match '^()%s*$' and '' or string:match '^%s*(.*%S)'
end

--- Splits a full name string into the specified format.
--- @param fullName string The full name (e.g., "Lars Erik Olsen Larsen")
--- @param format NameFormat
--- @return string
function Util.FormatName(fullName, format)
    if not fullName then return "Unknown" end
    if Cell.isMidnight and F.IsSecretValue(fullName) then
        return fullName
    end

    local nameParts = {}
    for name in fullName:gmatch("%S+") do
        table.insert(nameParts, name)
    end

    if #nameParts == 1 then
        return fullName
    end

    local firstName = nameParts[1] or ""
    local lastName = nameParts[#nameParts] or ""
    if lastName == "" then return fullName end

    if format == CUF.constants.NameFormat.FULL_NAME then
        return fullName
    elseif format == CUF.constants.NameFormat.LAST_NAME then
        return lastName
    elseif format == CUF.constants.NameFormat.FIRST_NAME then
        return firstName
    elseif format == CUF.constants.NameFormat.FIRST_NAME_LAST_INITIAL then
        return string.format("%s %s.", firstName, lastName:sub(1, 1))
    elseif format == CUF.constants.NameFormat.FIRST_INITIAL_LAST_NAME then
        return string.format("%s. %s", firstName:sub(1, 1), lastName)
    end

    return fullName
end

--- Replaces "default" with _G.DEFAULT
---@param layoutName string
---@param color boolean? whether to color the name gold
---@return string
function Util:FormatLayoutName(layoutName, color)
    ---@diagnostic disable-next-line: undefined-field
    local normalizedLayoutName = layoutName == "default" and _G.DEFAULT or layoutName
    if color then
        return "|cFFFFD700" .. normalizedLayoutName .. "|r"
    end

    return normalizedLayoutName
end

--- Formats a duration in seconds to a string
---
--- Format is 1w, 2d, 3h, 4m, 5
---@param duration number
---@return string
function Util.FormatDuration(duration)
    if duration >= 604800 then
        return math.floor(duration / 604800) .. "w"
    elseif duration >= 86400 then
        return math.floor(duration / 86400) .. "d"
    elseif duration >= 3600 then
        return math.floor(duration / 3600) .. "h"
    elseif duration >= 60 then
        return math.floor(duration / 60) .. "m"
    else
        return tostring(duration)
    end
end

--- Function to fetch Blizzard's class color string
--- @param className string
--- @return string?
function Util.GetClassColorCode(className)
    local _, _, _, colorStr = GetClassColor(className:upper())
    if colorStr then
        return colorStr
    end
    return nil
end

--- Wrap a string with a predefined color code
---@param string string
---@param color FormatColorType
---@return string
function Util.ColorWrap(string, color)
    if Cell.isMidnight and string ~= nil and F.IsSecretValue(string) then
        return string
    end
    ---@type string?
    local colorCode = const.FormatColors[color]
    if not colorCode then
        colorCode = Util.GetClassColorCode(color)
    end
    if not colorCode then
        return string
    end

    return string.format("|c%s%s|r", colorCode, string)
end

--- Converts an RGB color to a hex color used for string formatting
---
--- Returns an open color code without "|r" suffix
---
--- eg. "|cffFFFFFF"
---@param r number|table
---@param g number?
---@param b number?
---@return string
function Util.RGBToOpenColorCode(r, g, b)
    if type(r) == "table" then
        r, g, b = unpack(r)
    end

    if not r then
        return "|cffFFFFFF"
    end

    return string.format("|cff%02x%02x%02x", r * 255, g * 255, b * 255)
end

--- Shortens a string to a given length
---@param str string
---@param maxLength number
function Util.ShortenString(str, maxLength)
    if Cell.isMidnight and str ~= nil and F.IsSecretValue(str) then
        return str
    end
    return utf8sub(str, 1, maxLength)
end

---@param max number
---@param min number?
---@param percent boolean?
---@param short boolean?
---@param unit UnitToken?
---@param deficitPercent boolean?
---@return string? result
---@return boolean? isPositive
function Util.FormatText(max, min, percent, short, unit, deficitPercent)
    local isPositive = true
    if percent then
        if min == nil then return end
        if Cell.isMidnight then
            if not F.IsValueNonSecret(min) or not F.IsValueNonSecret(max) then
                if unit then
                    local s = Util.FormatMidnightHealthPercent(unit, short, deficitPercent)
                    if s then
                        return s, isPositive
                    end
                end
                -- Last resort when calculator/curve path unavailable
                return Util.SecretAbbrevNumber(min) .. " / " .. Util.SecretAbbrevNumber(max), isPositive
            end
        end
        if max == nil or max == 0 then return end

        local val = min / max * 100
        isPositive = val > 0

        if short then
            return string.format("%d%%", val), isPositive
        end

        return string.format("%.2f%%", val), isPositive
    end

    if max == nil then return end
    if Cell.isMidnight and not F.IsValueNonSecret(max) then
        if short then
            return Util.SecretAbbrevNumber(max), isPositive
        end
        local ok, s = pcall(tostring, max)
        return (ok and s) or "?", isPositive
    end

    isPositive = max >= 0
    if short then
        return F.FormatNumber(max), isPositive
    end

    return tostring(max), isPositive
end

-------------------------------------------------
-- MARK: Debug
-------------------------------------------------

function CUF:Print(...)
    print("|cffffa500[CUF]|r", ...)
end

function CUF:Warn(...)
    CUF:Print("|cFFFF3030[WARN]|r", ...)
end

---@param ... any
function CUF:Log(...)
    if not CUF.IsInDebugMode() then return end
    print("[" .. Util:GetFormattedTimeStamp(true, true) .. "]", "|cffffa500[CUF]|r", ...)
end

---@param data any
---@param name string|number
function CUF:DevAdd(data, name)
    if not CUF.IsInDebugMode() or not DevTool then return end

    DevTool:AddData(data, name)
end
