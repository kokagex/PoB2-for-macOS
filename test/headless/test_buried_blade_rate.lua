-- Guarantees: Buried Blade hits at its own rate instead of the weapon's attack rate:
-- Charged Blades zap every blade_pillar_beam_frequency_ms per blade, Eruption once per blade per Duration,
-- both scaled by the "# of Buried Blades in your Presence" config, which the Config tab shows even with no per-blade mods, while the skill that creates the blades keeps its attack rate.
io.stdout:setvbuf("no")
package.path = "../runtime/lua/?.lua;../runtime/lua/?/init.lua;" .. package.path
ResetViewport = function() end
dofile("HeadlessWrapper.lua")
local fails = 0
local function check(name, cond, detail)
	if cond then print("PASS", name) else fails = fails + 1; print("FAIL", name, detail or "") end
end
local function near(a, b)
	return a and b and math.abs(a - b) < 1e-6
end

newBuild()
build.itemsTab:CreateDisplayItemFromRaw("Rarity: Normal\nBroadsword\nBroadsword")
build.itemsTab:AddDisplayItem()
runCallback("OnFrame")
build.skillsTab:PasteSocketGroup("Earthrend 20/0  1\n")
runCallback("OnFrame")

local group, groupIndex
for i, g in ipairs(build.skillsTab.socketGroupList) do
	if g.gemList[1] and g.gemList[1].nameSpec == "Earthrend" then group, groupIndex = g, i end
end
build.mainSocketGroup = groupIndex

local function calc(skillId, statSetIndex, blades)
	for i, skill in ipairs(group.displaySkillList) do
		if skill.activeEffect.grantedEffect.id == skillId then group.mainActiveSkill = i end
	end
	group.gemList[1].statSet = { [skillId] = statSetIndex }
	build.configTab.input.multiplierBuriedBladesInPresence = blades
	build.configTab:BuildModList()
	build.buildFlag = true
	runCallback("OnFrame")
	return build.calcsTab.mainOutput
end

local function hitSum(out, damageType)
	return (out.MainHand[damageType .. "Min"] or 0) + (out.MainHand[damageType .. "Max"] or 0)
end

local function baseMultiplier(statSetIndex)
	calc("TriggeredBladePillarPlayer", statSetIndex, nil)
	return build.calcsTab.mainEnv.player.mainSkill.activeEffect.grantedEffectLevel.baseMultiplier
end

local slashBefore = calc("EarthrendPlayer", 2, nil)
local slashSpeed = slashBefore.HitSpeed or slashBefore.Speed

local zap1 = calc("TriggeredBladePillarPlayer", 2, nil)
check("Charged Blades with no blades set zaps once per 0.8 s", near(zap1.HitSpeed, 1 / 0.8), tostring(zap1.HitSpeed))
local zap5 = calc("TriggeredBladePillarPlayer", 2, 5)
check("Charged Blades with 5 blades zaps 5 / 0.8 per second", near(zap5.HitSpeed, 5 / 0.8), tostring(zap5.HitSpeed))
check("Charged Blades DPS uses the zap rate", near(zap5.TotalDPS, zap5.AverageDamage * zap5.HitSpeed * (zap5.DpsMultiplier or 1)), tostring(zap5.TotalDPS))

local erupt1 = calc("TriggeredBladePillarPlayer", 1, nil)
check("Eruption has a duration", (erupt1.Duration or 0) > 0, tostring(erupt1.Duration))
check("Eruption with no blades set hits once per Duration", near(erupt1.HitSpeed, 1 / erupt1.Duration), tostring(erupt1.HitSpeed))
local erupt5 = calc("TriggeredBladePillarPlayer", 1, 5)
check("Eruption with 5 blades hits 5 per Duration", near(erupt5.HitSpeed, 5 / erupt5.Duration), tostring(erupt5.HitSpeed))

check("Lv20 Eruption hits for 78% of weapon damage", near(baseMultiplier(1), 0.78), tostring(baseMultiplier(1)))
check("Lv20 Charged Blades hits for 43% of weapon damage", near(baseMultiplier(2), 0.43), tostring(baseMultiplier(2)))
check("Charged Blades is all lightning", hitSum(zap5, "Physical") == 0 and hitSum(zap5, "Lightning") > 0, tostring(hitSum(zap5, "Physical")))

calc("TriggeredBladePillarPlayer", 2, nil)
check("Config tab shows the Buried Blades count for a build with no per-blade mods", build.calcsTab.mainEnv.multipliersUsed["BuriedBladesInPresence"] ~= nil)
local field = build.configTab.varControls["multiplierBuriedBladesInPresence"]
check("Config tab count field is shown", field and field:IsShown(), tostring(field and field:IsShown()))

local slashAfter = calc("EarthrendPlayer", 2, 5)
check("Earthrend itself keeps its attack rate", near(slashAfter.HitSpeed or slashAfter.Speed, slashSpeed), tostring(slashAfter.HitSpeed or slashAfter.Speed) .. " vs " .. tostring(slashSpeed))
check("Earthrend itself has no hit time override", slashAfter.HitTime == nil, tostring(slashAfter.HitTime))

print(fails == 0 and "ALL PASS" or (fails .. " FAILED"))
os.exit(fails == 0 and 0 or 1)
