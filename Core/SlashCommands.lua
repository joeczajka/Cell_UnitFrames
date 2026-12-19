---@class CUF
local CUF = select(2, ...)

local Debug = CUF.Debug
local DB = CUF.DB

local ADDON_NAME = "Cell_UnitFrames"

---@param s string?
---@return string
local function strlowerSafe(s)
    return s and strlower(s) or ""
end

SLASH_CUF1 = "/cuf"
function SlashCmdList.CUF(msg, editbox)
    local command, rest = msg:match("^(%S*)%s*(.-)$")
    command = strlowerSafe(command)

    if command == "test" then
        CUF.vars.testMode = not CUF.vars.testMode
        CUF:Print("Test mode: " .. (CUF.vars.testMode and "ON" or "OFF"))
    elseif command == "dev" then
        CUF.SetDebugMode(not CUF.IsInDebugMode())
        Debug:ToggleDebugWindow()
        CUF:Print("Debug: " .. (CUF.IsInDebugMode() and "ON" or "OFF"))
    elseif command == "debug" then
        local sub = strlowerSafe((rest or ""):match("^(%S*)"))
        if sub == "on" or sub == "1" or sub == "true" then
            CUF.SetDebugMode(true)
        elseif sub == "off" or sub == "0" or sub == "false" then
            CUF.SetDebugMode(false)
        elseif sub == "status" then
            CUF:Print("Saved debug logging (CUF_DB.debug):", CUF.IsInDebugMode() and "on" or "off", "| use /cuf dev for dev window")
            return
        else
            CUF.SetDebugMode(not CUF.IsInDebugMode())
        end
        CUF:Print("Saved debug logging:", CUF.IsInDebugMode() and "ON" or "OFF", "(no dev window — use /cuf dev for that)")
    elseif command == "restore" then
        local backupType, extra = rest:match("^(%S+)%s*(.*)$")
        backupType = strlowerSafe(backupType)
        local opt = strlowerSafe((extra or ""):match("^(%S*)"))
        if backupType ~= "automatic" and backupType ~= "manual" then
            CUF:Print("Usage: /cuf restore <automatic|manual> [force]")
            return
        end
        if opt ~= "" and opt ~= "force" then
            CUF:Print("Usage: /cuf restore <automatic|manual> [force]")
            return
        end
        DB.RestoreFromBackup(backupType)
    elseif command == "edit" then
        CUF.uFuncs:EditMode()
    elseif command == "menu" then
        if not _G.CellLayoutsPreviewButton then
            local F = CUF.Cell and CUF.Cell.funcs
            if F and F.ShowOptionsFrame then
                F.ShowOptionsFrame()
            end
            CUF:Print("Cell options opened. Open Cell → Layouts once if needed, then run |cff00ccff/cuf menu|r again.")
            return
        end
        CUF.Menu:ShowMenu()
    elseif command == "backup" then
        if not CellDB or not CellDB.layouts then
            CUF:Print("CellDB not ready; open Cell once or /reload, then try again.")
            return
        end
        DB.CreateManualBackup()
    elseif command == "backups" then
        local auto = DB.GetBackupInfo("automatic")
        local manual = DB.GetBackupInfo("manual")
        if auto == "" and manual == "" then
            CUF:Print("No backups found yet. Automatic backups are created on version upgrades; use /cuf backup for manual.")
        else
            if auto ~= "" then CUF:Print(auto) end
            if manual ~= "" then CUF:Print(manual) end
        end
    elseif command == "layout" then
        local cellCur = (CUF.Cell and CUF.Cell.vars and CUF.Cell.vars.currentLayout) or "?"
        CUF:Print(
            "master (CUF):",
            tostring(DB.GetMasterLayout(true)),
            "| active:",
            tostring(DB.GetMasterLayout()),
            "| menu:",
            tostring(CUF.vars.selectedLayout or "?"),
            "| Cell:",
            tostring(cellCur)
        )
    elseif command == "tips" or command == "resettips" then
        for tip, _ in pairs(CUF_DB.helpTips) do
            CUF.DB.SetHelpTip(tip, false)
        end
        CUF:Print("All Help Tips have been reset, reload to see them again")
    elseif command == "version" then
        local tocVersion = (C_AddOns and C_AddOns.GetAddOnMetadata) and C_AddOns.GetAddOnMetadata(ADDON_NAME, "Version")
        local cellVer = CUF.Cell and (CUF.Cell.version or CUF.Cell.versionNum) or "?"
        CUF:Print(
            "Cell - Unit Frames",
            tocVersion or "?",
            "| internal",
            tostring(CUF.version),
            "| Cell",
            tostring(cellVer),
            "| Midnight",
            CUF.Cell and CUF.Cell.isMidnight and "yes" or "no"
        )
    elseif command == "refresh" or command == "repatch" then
        if CUF.Compat and CUF.Compat.RefreshCellMidnightUnitButtonGuidPatches then
            CUF.Compat:RefreshCellMidnightUnitButtonGuidPatches()
        end
        CUF:Print("Compat unit-button refresh issued (Midnight GUID patches + token maps).")
    elseif command == "diag" then
        local function countKeys(t)
            if type(t) ~= "table" then
                return 0
            end
            local n = 0
            for _ in pairs(t) do
                n = n + 1
            end
            return n
        end
        local tocVersion = (C_AddOns and C_AddOns.GetAddOnMetadata) and C_AddOns.GetAddOnMetadata(ADDON_NAME, "Version") or "?"
        local _, _, _, tocInterface = GetBuildInfo()
        local cellVer = "?"
        if CUF.Cell then
            cellVer = tostring(CUF.Cell.version or CUF.Cell.versionNum or "?")
        end
        local groupType = (CUF.Cell and CUF.Cell.vars and CUF.Cell.vars.groupType) or "?"
        CUF:Print("--- CUF diagnostics (copy/paste for bug reports) ---")
        CUF:Print("WoW interface:", tocInterface or "?", "| combat:", InCombatLockdown() and "yes" or "no")
        CUF:Print("Cell_UnitFrames TOC:", tocVersion, "| CUF.version:", tostring(CUF.version))
        local forkVer = (CUF.Cell and CUF.Cell.vars and CUF.Cell.vars.cufForkVersion) or "stock Cell"
        CUF:Print("Cell:", cellVer, "| fork:", forkVer, "| Midnight:", CUF.Cell and CUF.Cell.isMidnight and "yes" or "no", "| group:", tostring(groupType))
        CUF:Print(
            "layout master:",
            tostring(DB.GetMasterLayout(true)),
            "| active:",
            tostring(DB.GetMasterLayout()),
            "| menu:",
            tostring(CUF.vars.selectedLayout or "?")
        )
        CUF:Print("CUF unit button entries:", countKeys(CUF.unitButtons))
        if CUF.Cell then
            CUF:Print(
                "Compat GUID ticker:",
                CUF.Cell.__cufMidnightGuidRepatchTicker and "on" or "off",
                "| UTF8 shim:",
                CUF.Cell.__cufUtf8StringShims and "on" or "off",
                "| IsInRange shim:",
                CUF.Cell.__cufIsInRangeWrapped and "on" or "off"
            )
        end
        CUF:Print("Tip: /console scriptErrors 1 | retail: Esc > Options > AddOns > Profiler")
        CUF:Print("Note activity when hitch: instance/M+/raid/target swap/other addons.")
    elseif command == "tags" then
        CUF.widgets:ShowTooltipFrame()
    elseif command == "pixel" then
        CUF:Print(CUF.PixelPerfect.DebugInfo())
    else
        CUF:Print("Available commands:" .. "\n" ..
            "/cuf test - toggle test mode" .. "\n" ..
            "/cuf dev - toggle debug mode + dev window" .. "\n" ..
            "/cuf debug [on|off|toggle|status] - saved debug logging only" .. "\n" ..
            "/cuf edit - toggle edit mode" .. "\n" ..
            "/cuf menu - open Cell Unit Frames options" .. "\n" ..
            "/cuf backup - save a manual layout backup" .. "\n" ..
            "/cuf backups - show automatic and manual backup info" .. "\n" ..
            "/cuf restore <automatic|manual> [force] - restore a backup" .. "\n" ..
            "/cuf layout - show active / selected layout names" .. "\n" ..
            "/cuf tips | /cuf resettips - reset all help tips" .. "\n" ..
            "/cuf version - addon / Cell / Midnight info" .. "\n" ..
            "/cuf refresh | /cuf repatch - re-apply Midnight Compat patches" .. "\n" ..
            "/cuf diag - copy/paste info for FPS / bug reports" .. "\n" ..
            "/cuf tags - show available tags" .. "\n" ..
            "/cuf pixel - show pixel debug info"
        )
    end
end
