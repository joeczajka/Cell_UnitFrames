---@diagnostic disable: inject-field, undefined-field
---@class CUF
local CUF = select(2, ...)
local addonName = select(1, ...)

---@class CUF.database
local DB = CUF.DB

local L = CUF.L
local Util = CUF.Util

local changelog = {}
local function AddToChangelog(text)
    text = (#changelog + 1) .. ". " .. text
    if #changelog > 0 then
        text = "\n" .. text
    end
    table.insert(changelog, text)
end

local function ShowChangelog()
    if #changelog == 0 then return end

    local version = (C_AddOns and C_AddOns.GetAddOnMetadata and C_AddOns.GetAddOnMetadata(addonName, "Version"))
        or "?"
    local changelogsFrame = CUF:CreateInformationPopupFrame(L.NewVersion .. ": " .. version, 400, unpack(changelog))
    changelogsFrame:Show()
end

function DB:Revise()
    if not CUF_DB.version then return end

    if CUF_DB.version < 3 then
        Util.IterateAllUnitLayouts(function(layout)
            if not layout.widgets then return end

            local castBar = layout.widgets.castBar
            if not castBar then return end

            if castBar.color then
                if castBar.color.useClassColor ~= nil then
                    castBar.useClassColor = castBar.color.useClassColor
                end
                castBar.color = nil
            end

            if castBar.empower and castBar.empower.pipColors then
                castBar.empower.pipColors = nil
            end
        end)
    end
    if CUF_DB.version < 5 then
        -- Load late since we need proper screen size
        CUF:AddEventListener("LOADING_SCREEN_DISABLED", function()
            local sWidth = GetScreenWidth() / 2
            local sHeight = GetScreenHeight() / 2
            local buffer = 14

            Util.IterateAllUnitLayouts(function(layout)
                if not layout.point then return end
                local anchorPoint = layout.point

                local xPos, yPos = unpack(layout.position)
                local bWidth, bHeight = unpack(layout.size)
                local bOffsetX = bWidth / 2
                local bOffsetY = bHeight / 2

                local newX = xPos - sWidth
                local newY = yPos - sHeight

                if CellDB.general.menuPosition == "top_bottom" then
                    if anchorPoint == "BOTTOMLEFT" then
                        newY = newY + buffer + bOffsetY
                    elseif anchorPoint == "BOTTOMRIGHT" then
                        newY = newY + buffer + bOffsetY
                    elseif anchorPoint == "TOPLEFT" then
                        newY = newY - 4 - bOffsetY
                    elseif anchorPoint == "TOPRIGHT" then
                        newY = newY - 4 - bOffsetY
                    end
                else
                    if anchorPoint == "BOTTOMLEFT" then
                        newX = newX + buffer + bOffsetX
                    elseif anchorPoint == "BOTTOMRIGHT" then
                        newX = newX - 4 - bOffsetX
                    elseif anchorPoint == "TOPLEFT" then
                        newX = newX + buffer + bOffsetX
                    elseif anchorPoint == "TOPRIGHT" then
                        newX = newX - 4 - bOffsetX
                    end
                end

                layout.position = { newX, newY }
            end)

            CUF:Fire("UpdateUnitButtons")
            return true
        end)
    end
    if CUF_DB.version < 7 then
        Util.IterateAllUnitLayouts(function(layout)
            if not layout.widgets then return end

            if not layout.widgets.healthText then return end
            if layout.widgets.healthText.hideIfEmptyOrFull == nil then return end

            local hideIfEmptyOrFull = layout.widgets.healthText.hideIfEmptyOrFull
            layout.widgets.healthText.hideIfFull = hideIfEmptyOrFull
            layout.widgets.healthText.hideIfEmpty = hideIfEmptyOrFull

            layout.widgets.healthText.hideIfEmptyOrFull = nil
        end)
    end
    if CUF_DB.version < 9 then
        AddToChangelog("Custom Tag formats have been changed in a recent update. You may need to update your tags.")
    end
    if CUF_DB.version < 11 then
        Util.IterateAllUnitLayouts(function(layout, unit)
            if unit == "boss" and layout.growthDirection then
                if layout.growthDirection == "up" then
                    layout.growthDirection = CUF.constants.GROWTH_ORIENTATION.BOTTOM_TO_TOP
                elseif layout.growthDirection == "down" then
                    layout.growthDirection = CUF.constants.GROWTH_ORIENTATION.TOP_TO_BOTTOM
                end
            end
        end)
    end
    if CUF_DB.version < 13 then
        local curLayout = DB.GetMasterLayout()
        if not CellDB.layouts[curLayout] then
            curLayout = "default"
        end
        if CellDB.layouts[curLayout] and CellDB.layouts[curLayout].CUFUnits then
            for unit, unitLayout in pairs(CellDB.layouts[curLayout].CUFUnits) do
                if CUF_DB.blizzardFrames[unit] ~= nil then
                    CUF_DB.blizzardFrames[unit] = unitLayout.enabled
                end
                if unit == "player" then
                    CUF_DB.blizzardFrames.playerCastBar = unitLayout.hideBlizzardCastBar
                end
            end
        end

        Util.IterateAllUnitLayouts(function(layout)
            layout.hideBlizzardCastBar = nil
        end)
    end
    if CUF_DB.version < 17 then
        CUF:RegisterCallback("AddonLoaded", "AddonLoaded_Revise_17", function()
            Util.IterateAllUnitLayouts(function(layout)
                if not layout.widgets then return end

                if not layout.widgets.powerBar then
                    layout.widgets.powerBar = CUF.Util:CopyDeep(CUF.Defaults.Widgets.powerBar)
                end

                if layout.powerSize ~= nil then
                    if layout.barOrientation == "vertical" then
                        layout.widgets.powerBar.orientation = CUF.constants.GROWTH_ORIENTATION.BOTTOM_TO_TOP
                        layout.widgets.powerBar.sameWidthAsHealthBar = false
                        layout.widgets.powerBar.sameHeightAsHealthBar = true

                        layout.widgets.powerBar.position.point = "BOTTOMRIGHT"
                        layout.widgets.powerBar.position.relativePoint = "BOTTOMRIGHT"

                        if layout.powerSize > 0 then
                            layout.widgets.powerBar.size.width = layout.powerSize
                        else
                            layout.widgets.powerBar.size.width = CUF.Defaults.Widgets.powerBar.size.height
                        end

                        layout.widgets.powerBar.size.height = layout.size[2]
                    else
                        if layout.powerSize > 0 then
                            layout.widgets.powerBar.size.height = layout.powerSize
                            layout.widgets.powerBar.enabled = true
                        else
                            layout.widgets.powerBar.enabled = false
                        end

                        layout.widgets.powerBar.size.width = layout.size[1]
                    end

                    layout.powerSize = nil
                end

                if layout.powerFilter ~= nil then
                    layout.widgets.powerBar.powerFilter = layout.powerFilter
                    layout.powerFilter = nil
                end
            end)

            CUF:UnregisterCallback("AddonLoaded", "AddonLoaded_Revise_17")
        end)

        Util.IterateAllUnitLayouts(function(layout)
            if not layout.widgets then return end

            if not layout.widgets.castBar
                or layout.widgets.castBar.reverse == nil then
                return
            end

            if layout.widgets.castBar.reverse then
                layout.widgets.castBar.orientation = CUF.constants.GROWTH_ORIENTATION.RIGHT_TO_LEFT
            end

            layout.widgets.castBar.reverse = nil
        end)
    end
    if CUF_DB.version < 18 then
        local colors = DB.GetColors()
        if colors then
            if colors.shieldBar then
                if colors.shieldBar.texture then
                    colors.shieldBar.shieldTexture = colors.shieldBar.texture
                    colors.shieldBar.texture = nil
                end
                if colors.shieldBar.color then
                    colors.shieldBar.shieldColor = colors.shieldBar.color
                    colors.shieldBar.color = nil
                end
                if colors.shieldBar.overShield then
                    colors.shieldBar.overshieldColor = colors.shieldBar.overShield
                    colors.shieldBar.overShield = nil
                end
            end

            if colors.healAbsorb then
                if colors.healAbsorb.texture then
                    colors.healAbsorb.absorbTexture = colors.healAbsorb.texture
                    colors.healAbsorb.texture = nil
                end
                if colors.healAbsorb.color then
                    colors.healAbsorb.absorbColor = colors.healAbsorb.color
                    colors.healAbsorb.color = nil
                end
                if colors.healAbsorb.overAbsorb then
                    colors.healAbsorb.overabsorbColor = colors.healAbsorb.overAbsorb
                    colors.healAbsorb.overAbsorb = nil
                end
            end
        end
    end
    if CUF_DB.version < 23 then
        local textWidgets = {
            CUF.constants.WIDGET_KIND.NAME_TEXT,
            CUF.constants.WIDGET_KIND.HEALTH_TEXT,
            CUF.constants.WIDGET_KIND.POWER_TEXT,
            CUF.constants.WIDGET_KIND.LEVEL_TEXT,
        }
        local auraWidgets = {
            CUF.constants.WIDGET_KIND.BUFFS,
            CUF.constants.WIDGET_KIND.DEBUFFS,
            CUF.constants.WIDGET_KIND.TOTEMS,
        }

        Util.IterateAllUnitLayouts(function(layout)
            if not layout.widgets then return end

            for _, widgetName in pairs(textWidgets) do
                if layout.widgets[widgetName].position
                    and layout.widgets[widgetName].position.point then
                    layout.widgets[widgetName].position.relativePoint = layout.widgets[widgetName].position.point
                end
            end

            if layout.widgets.customText then
                for _, text in pairs(layout.widgets.customText.texts) do
                    if text.position and text.position.point then
                        text.position.relativePoint = text.position.point
                    end
                end
            end

            for _, auraWidgetName in pairs(auraWidgets) do
                if layout.widgets[auraWidgetName] then
                    if layout.widgets[auraWidgetName].font then
                        if layout.widgets[auraWidgetName].font.stacks
                            and layout.widgets[auraWidgetName].font.stacks.point then
                            layout.widgets[auraWidgetName].font.stacks.relativePoint = layout.widgets[auraWidgetName]
                                .font
                                .stacks.point
                        end
                        if layout.widgets[auraWidgetName].font.duration
                            and layout.widgets[auraWidgetName].font.duration.point then
                            layout.widgets[auraWidgetName].font.duration.relativePoint = layout.widgets[auraWidgetName]
                                .font
                                .duration.point
                        end
                    end
                end
            end

            if layout.widgets.castBar then
                if layout.widgets.castBar.timer and layout.widgets.castBar.timer.point then
                    layout.widgets.castBar.timer.relativePoint = layout.widgets.castBar.timer.point
                end
                if layout.widgets.castBar.spell and layout.widgets.castBar.spell.point then
                    layout.widgets.castBar.spell.relativePoint = layout.widgets.castBar.spell.point
                end
            end
        end)
    end
    if CUF_DB.version < 25 then
        AddToChangelog(
            "WoW 12 (Midnight): compatibility for secret API values across unit frames, auras, bars, and text; totems/GUID ticks; Compat shims for Cell raid frames and indicators (no Cell core edits required — see CHANGELOG.md)."
        )
    end
    if CUF_DB.version < 26 then
        AddToChangelog(
            "Cell - Unit Frames v1.2.0: version bump (revision 26). No setting changes — see CHANGELOG.md if you need the full Midnight / Compat notes."
        )
    end
    if CUF_DB.version < 27 then
        AddToChangelog(
            "Cell - Unit Frames v1.3.0: revision 27 — Midnight safe-bool helpers for highlight, private-aura combat defer in Compat, TargetedSpells note. See CHANGELOG.md."
        )
    end
    if CUF_DB.version < 28 then
        AddToChangelog(
            "Cell - Unit Frames v1.4.0: revision 28 — Midnight aura pipeline and target buff filters; see CHANGELOG.md. Patched Cell files (Base.lua, UnitButton.lua) may need re-applying after a stock Cell update."
        )
    end
    if CUF_DB.version < 29 then
        AddToChangelog(
            "Cell - Unit Frames v1.4.1: revision 29 — release dated 2026-04-02 (same fixes as v1.4.0); see CHANGELOG.md."
        )
    end
    if CUF_DB.version < 30 then
        AddToChangelog(
            "Cell - Unit Frames v1.4.2: revision 30 — AddPrivateAuraAnchor isContainer fix (Cell Built-in + CUF Compat). See CHANGELOG.md."
        )
    end
    if CUF_DB.version < 31 then
        AddToChangelog(
            "Cell - Unit Frames v1.4.3: revision 31 — Midnight shims in Compat only (secret sourceUnit for custom indicators, UTF-8 / UpdateTextWidth, unit-button GUID tick). Stock Cell folder can stay unmodified. See CHANGELOG.md."
        )
    end
    if CUF_DB.version < 32 then
        AddToChangelog(
            "Cell - Unit Frames v1.4.4: revision 32 — Compat GUID/UTF-8/custom-indicator hardening (party.units, repatcher, debug-nil fallbacks, IsPlayer GUID wraps) plus SafeUnitFullName for Blizzard GetUnitName(realm). See CHANGELOG.md."
        )
    end
    if CUF_DB.version < 33 then
        AddToChangelog(
            "Cell - Unit Frames v1.4.5: revision 33 — Slash commands (/cuf version, refresh), API helpers (revision/TOC/Midnight/SafeUnitFullName), tips/resettips alias. See CHANGELOG.md."
        )
    end
    if CUF_DB.version < 34 then
        AddToChangelog(
            "Cell - Unit Frames v1.4.6: revision 34 — Midnight aura cooldown: no secret duration into Cell SetCooldown; /cuf diag; Cell Base.lua sanitization if you use the bundled Cell patch. See CHANGELOG.md."
        )
    end
    if CUF_DB.version < 35 then
        AddToChangelog(
            "Cell - Unit Frames v1.4.7: revision 35 — post-update changelog title reads TOC version correctly (Version metadata); ruRU NewVersion string. See CHANGELOG.md."
        )
    end
    if CUF_DB.version < 36 then
        AddToChangelog(
            "Cell - Unit Frames v1.4.8: revision 36 — Midnight fixes: SmoothStatusBar when HP/power max is nil; fader range + secret booleans; cast bar notInterruptible. See CHANGELOG.md."
        )
    end
    if CUF_DB.version < 37 then
        AddToChangelog(
            "Cell - Unit Frames v1.4.9: revision 37 — Slash menu/backup/layout/debug; Util.IsSafeNumber; Cell aura cooldown sanitization. See CHANGELOG.md."
        )
    end
    if CUF_DB.version < 38 then
        AddToChangelog(
            "Cell - Unit Frames v1.5.0: revision 38 — Midnight: Cell F.IsInRange shim, SafeUnitAffectingCombat (fader/power/combat/compat). See CHANGELOG.md."
        )
    end
    if CUF_DB.version < 39 then
        AddToChangelog(
            "Cell - Unit Frames v1.5.1: revision 39 — Midnight: [perhp] custom tags; Cell party fade/combat-icon compat fixes; menu/widget bug fixes. See CHANGELOG.md."
        )
    end
    if CUF_DB.version < 40 then
        AddToChangelog(
            "Cell - Unit Frames v1.5.2: revision 40 — !Cell patch addon; UpdateTextWidth secret fix; improved Cell party fade with !Cell. See CHANGELOG.md."
        )
    end
    if CUF_DB.version < 41 then
        AddToChangelog(
            "Cell - Unit Frames v1.5.3: revision 41 — Midnight real % display (health/power tags + dropdown); target NPC names no longer show as Unknown. See CHANGELOG.md."
        )
    end
    if CUF_DB.version < 42 then
        AddToChangelog(
            "Cell - Unit Frames v1.5.4: revision 42 — Midnight SmoothStatusBar Clamp fix; !Cell LibGroupInfo arena patch. See CHANGELOG.md."
        )
    end
    if CUF_DB.version < 43 then
        AddToChangelog(
            "Cell - Unit Frames v1.5.5: revision 43 — Midnight unit-boolean guards (fader, health/power colors); health bar death-color refresh; backup restore guard. See CHANGELOG.md."
        )
    end
    if CUF_DB.version < 44 then
        AddToChangelog(
            "Cell - Unit Frames v1.6.0: revision 44 — New widgets: Classification / PvP / Threat icons + Status Text; healPrediction on target/focus/pet/boss; status tags (dnd/offline/ghost/status). See CHANGELOG.md."
        )
    end
    if CUF_DB.version < 45 then
        AddToChangelog(
            "Cell - Unit Frames v1.6.1: revision 45 — Quest/Phase icons; ToT/pet/boss widget unlocks; fader Casting; empower stage glow; tags pvp/combat/resting/threat/role/quest/phase. See CHANGELOG.md."
        )
    end
    if CUF_DB.version < 46 then
        AddToChangelog(
            "Cell - Unit Frames v1.6.2: revision 46 — UI Language (Auto/English/Ukrainian) in CUF General; full Ukrainian overlay for Cell+CUF menus, independent of client locale. See CHANGELOG.md."
        )
    end
    if CUF_DB.version < 47 then
        AddToChangelog(
            "Cell - Unit Frames v1.6.3: revision 47 — Combat Text widget; fader Vehicle condition; [vehicle] tag. See CHANGELOG.md."
        )
    end
    if CUF_DB.version < 48 then
        AddToChangelog(
            "Cell - Unit Frames v1.6.4: revision 48 — Portrait + Resurrection Icon widgets; dispel type priority; tags [level]/[class]/[resurrect]. See CHANGELOG.md."
        )
    end
    if CUF_DB.version < 49 then
        AddToChangelog(
            "Cell - Unit Frames v1.6.5: revision 49 — Summon / Spec icons; fader Injured; leader icon roster events; tags [summon]/[leader]/[spec]/[faction]. See CHANGELOG.md."
        )
    end
    if CUF_DB.version < 50 then
        AddToChangelog(
            "Cell - Unit Frames v1.6.6: revision 50 — Private Auras + Faction Icon; fader Dead; tags [heal]/[heal:short]/[race]. See CHANGELOG.md."
        )
    end
    if CUF_DB.version < 51 then
        AddToChangelog(
            "Cell - Unit Frames v1.6.7: revision 51 — Offline / Focus icons; highlight Focus; fader Offline; tags [guild]/[realm]/[plus]. See CHANGELOG.md."
        )
    end
    if CUF_DB.version < 52 then
        AddToChangelog(
            "Cell - Unit Frames v1.6.8: revision 52 — AFK / Target icons; fader AFK; tags [creature]/[reaction]/[title]/[smartlevel]. See CHANGELOG.md."
        )
    end
    if CUF_DB.version < 53 then
        AddToChangelog(
            "Cell - Unit Frames v1.6.9: revision 53 — DND / Soft Target icons; fader DND; tags [sex]/[threatpct]/[smartclass]. See CHANGELOG.md."
        )
    end
    if CUF_DB.version < 54 then
        AddToChangelog(
            "Cell - Unit Frames v1.6.10: revision 54 — Tapped Icon; highlight Soft Target; fader Resting; tags [tapped]/[speed]/[difficulty]. See CHANGELOG.md."
        )
    end
    if CUF_DB.version < 55 then
        AddToChangelog(
            "Cell - Unit Frames v1.6.11: revision 55 — Mouseover Icon; highlight Aggro; fader PvP; tags [aggro]/[healthcolor]/[powercolor]. See CHANGELOG.md."
        )
    end
    if CUF_DB.version < 56 then
        AddToChangelog(
            "Cell - Unit Frames v1.6.12: revision 56 — Vehicle Icon; highlight Mouseover; fader Aggro; tags [altpower]/[altpower:short]/[peraltpower]. See CHANGELOG.md."
        )
    end
    if CUF_DB.version < 57 then
        AddToChangelog(
            "Cell - Unit Frames v1.6.13: revision 57 — Targeting You icon; highlight Targeting You; fader Targeting You; tags [you]/[powername]/[altpower:name]. See CHANGELOG.md."
        )
    end
    if CUF_DB.version < 58 then
        AddToChangelog(
            "Cell - Unit Frames v1.6.14: revision 58 — Absorb Icon; highlight Absorb; fader Absorb; tags [family]/[rested]/[rested:short]. See CHANGELOG.md."
        )
    end
    if CUF_DB.version < 59 then
        AddToChangelog(
            "Cell - Unit Frames v1.6.15: revision 59 — Stagger Icon; highlight Stagger; fader Stagger; tags [stagger]/[stagger:short]/[perstagger]. See CHANGELOG.md."
        )
    end
    if CUF_DB.version < 60 then
        AddToChangelog(
            "Cell - Unit Frames v1.6.16: revision 60 — Charmed Icon; highlight Charmed; fader Charmed; tags [charmed]/[possessed]/[controlled]. See CHANGELOG.md."
        )
    end
    if CUF_DB.version < 61 then
        AddToChangelog(
            "Cell - Unit Frames v1.6.17: revision 61 — Feign Death Icon; highlight Feign; fader Feign; tags [feign]/[hidden]/[taxi]. See CHANGELOG.md."
        )
    end
    if CUF_DB.version < 62 then
        AddToChangelog(
            "Cell - Unit Frames v1.6.18: revision 62 — Enemy Player Icon; highlight Enemy Player; fader Enemy Player; tags [enemy]/[attack]/[assist]. See CHANGELOG.md."
        )
    end
    if CUF_DB.version < 63 then
        AddToChangelog(
            "Cell - Unit Frames v1.6.19: revision 63 — Low Health Icon; highlight Low Health; fader Low Health; tags [lowhp]/[execute]/[dying]. See CHANGELOG.md."
        )
    end
    if CUF_DB.version < 64 then
        AddToChangelog(
            "Cell - Unit Frames v1.6.20: revision 64 — Low Mana Icon; highlight Low Mana; fader Low Mana; tags [lowmana]/[oom]/[manacolor]. See CHANGELOG.md."
        )
    end
    if CUF_DB.version < 65 then
        AddToChangelog(
            "Cell - Unit Frames v1.6.21: revision 65 — Friendly Player Icon; highlight Friendly Player; fader Friendly Player; tags [friend]/[party]/[raid]. See CHANGELOG.md."
        )
    end
    if CUF_DB.version < 66 then
        AddToChangelog(
            "Cell - Unit Frames v1.6.22: revision 66 — Interruptible Icon; highlight Interruptible; fader Interruptible; tags [kick]/[locked]/[empower]. See CHANGELOG.md."
        )
    end
    if CUF_DB.version < 67 then
        AddToChangelog(
            "Cell - Unit Frames v1.6.23: revision 67 — Insecure Threat Icon; highlight Insecure; fader Insecure; tags [insecure]/[overtake]/[pulling]. See CHANGELOG.md."
        )
    end
    if CUF_DB.version < 68 then
        AddToChangelog(
            "Cell - Unit Frames v1.6.24: revision 68 — Stealth Icon; highlight Stealth; fader Stealth; tags [stealth]/[flying]/[swim]. See CHANGELOG.md."
        )
    end
    if CUF_DB.version < 69 then
        AddToChangelog(
            "Cell - Unit Frames v1.6.25: revision 69 — Mounted Icon; highlight Mounted; fader Mounted; tags [mounted]/[indoors]/[outdoors]. See CHANGELOG.md."
        )
    end
    if CUF_DB.version < 70 then
        AddToChangelog(
            "Cell - Unit Frames v1.6.26: revision 70 — Loss of Control Icon; highlight Loss of Control; fader Loss of Control; tags [stunned]/[silenced]/[rooted]. See CHANGELOG.md."
        )
    end
    if CUF_DB.version < 71 then
        AddToChangelog(
            "Cell - Unit Frames v1.6.27: revision 71 — Guildmate Icon; highlight Guildmate; fader Guildmate; tags [guildmate]/[gleader]/[inguild]. See CHANGELOG.md."
        )
    end
    if CUF_DB.version < 72 then
        AddToChangelog(
            "Cell - Unit Frames v1.6.28: revision 72 — Other Party Icon; highlight Other Party; fader Other Party; tags [otherparty]/[solo]/[grouped]. See CHANGELOG.md."
        )
    end

    ShowChangelog()
end
