local kills = {
	{ stat = "normal_kills", var = "EviscerateNormalKills" },
	{ stat = "magic_kills", var = "EviscerateMagicKills" },
	{ stat = "rare_and_unique_kills", var = "EviscerateRareKills" },
}

local selectedStatSet = require("Modules.SelectedStatSet")
local constantStat = selectedStatSet.constant

return function(env, activeSkill)
	local statSet = selectedStatSet.of(env, activeSkill)
	if not statSet or not constantStat(statSet, "eviscerate_additional_flickers_from_" .. kills[1].stat) then
		return
	end
	if not activeSkill.eviscerateKills then
		activeSkill.eviscerateKills = true
		for _, kill in ipairs(kills) do
			activeSkill.baseSkillModList:NewMod("EviscerateStrikes", "BASE", constantStat(statSet, "eviscerate_additional_flickers_from_" .. kill.stat), "Eviscerate kills", { type = "Multiplier", var = kill.var }, { type = "MultiplierThreshold", var = "RemovableFrenzyCharge", threshold = 1 })
		end
	end
	if activeSkill.skillModList:GetMultiplier("RemovableFrenzyCharge", activeSkill.skillCfg) == 0 then
		activeSkill.skillModList:NewMod("Damage", "MORE", -100, "No Frenzy Charges")
	end
end
