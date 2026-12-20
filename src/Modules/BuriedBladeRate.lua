local selectedStatSet = require("Modules.SelectedStatSet")

local function hasStat(statSet, name)
	for _, stat in ipairs(statSet.stats or { }) do
		if stat == name then
			return true
		end
	end
end

return function(env, activeSkill, output)
	local statSet = selectedStatSet.of(env, activeSkill)
	if not statSet then
		return
	end
	local zapMs = selectedStatSet.constant(statSet, "blade_pillar_beam_frequency_ms")
	local erupts = hasStat(statSet, "is_buried_blade_stat_set") and output.Duration
	if not (zapMs or erupts) then
		return
	end
	if not activeSkill.buriedBladeCount then
		activeSkill.buriedBladeCount = true
		activeSkill.baseSkillModList:NewMod("BuriedBladeCount", "BASE", 1, "Buried Blade", { type = "Multiplier", var = "BuriedBladesInPresence" })
	end
	local blades = math.max(activeSkill.skillModList:Sum("BASE", activeSkill.skillCfg, "BuriedBladeCount"), 1)
	activeSkill.skillData.hitTimeOverride = (zapMs and zapMs / 1000 or output.Duration) / blades
end
