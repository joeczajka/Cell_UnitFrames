---@class Cell
local Cell = _G.Cell
if not Cell or not Cell.iFuncs then
    return
end

local F = Cell.funcs
local I = Cell.iFuncs

local origCheckDebuffType = I.CheckDebuffType
if type(origCheckDebuffType) ~= "function" then
    return
end

--- Midnight: dispelName on auraInfo is often secret before HandleDebuff runs CheckDebuffType.
function I.CheckDebuffType(debuffType, spellId)
    if (not debuffType or debuffType == "") and spellId and F.IsValueNonSecret and F.IsValueNonSecret(spellId) then
        if C_Spell and C_Spell.GetSpellInfo then
            local info = C_Spell.GetSpellInfo(spellId)
            if info and info.dispelType and info.dispelType ~= "" then
                if not issecretvalue or not issecretvalue(info.dispelType) then
                    debuffType = info.dispelType
                end
            end
        end
    end
    return origCheckDebuffType(debuffType, spellId)
end
