-- Guarantees: Eviscerate's strike count, damage and speed follow the Frenzy Charges spent and the monsters killed:
-- strikes S = F * (3 + floor(quality * 0.05)) + normal + 2 * magic + 3 * (rare or unique), shown as AverageBurstHits;
-- each extra strike adds 2.5% damage per hit and the burst speed follows S / (1 + S / 5.8),
-- both as more multipliers that PoB rounds to 2 decimals (ModList MoreInternal). Damage is compared before enemy armour,
-- which mitigates bigger hits by a smaller share;
-- with no Frenzy Charges spent (useFrenzyCharges off) Eviscerate deals nothing even when kills are entered;
-- TotalDPS stays AverageDamage * Speed * DpsMultiplier. Does not cover hit chance, crit or damage types.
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
local function close(a, b)
	return a and b and math.abs(a - b) <= 2e-3 * math.abs(b)
end
local function round2(x)
	return math.floor(x * 100 + 0.5) / 100
end
local function damageMore(strikes)
	return round2(1 + (strikes - 1) * 0.025)
end
local function speedMore(strikes)
	return round2(strikes / (1 + strikes / 5.8))
end

local function makeCalc(gemText)
	newBuild()
	build.itemsTab:CreateDisplayItemFromRaw("Rarity: Rare\nTest Edge\nShortsword\nAdds 1000 to 2000 Physical Damage")
	build.itemsTab:AddDisplayItem()
	runCallback("OnFrame")
	build.skillsTab:PasteSocketGroup(gemText)
	runCallback("OnFrame")
	for i, g in ipairs(build.skillsTab.socketGroupList) do
		if g.gemList[1] and g.gemList[1].nameSpec == "Eviscerate" then build.mainSocketGroup = i end
	end
	return function(frenzy, normal, magic, rare)
		local input = build.configTab.input
		input.useFrenzyCharges = frenzy > 0
		input.overrideFrenzyCharges = frenzy > 0 and frenzy or nil
		input.multiplierEviscerateNormalKills = normal
		input.multiplierEviscerateMagicKills = magic
		input.multiplierEviscerateRareKills = rare
		build.configTab:BuildModList()
		build.buildFlag = true
		runCallback("OnFrame")
		return build.calcsTab.mainOutput
	end
end

local function checkScenario(label, calc, perCharge, frenzy, normal, magic, rare, base)
	local out = calc(frenzy, normal, magic, rare)
	local strikes = frenzy * perCharge + normal + 2 * magic + 3 * rare
	local damage = base.damage * damageMore(strikes)
	local speed = base.speed * speedMore(strikes)
	check(label .. ": strike count is " .. strikes, out.AverageBurstHits == strikes, tostring(out.AverageBurstHits))
	check(label .. ": average damage scales by 2.5% per extra strike", close(out.MainHand.PhysicalStoredHitAvg, damage), tostring(out.MainHand.PhysicalStoredHitAvg) .. " vs " .. tostring(damage))
	check(label .. ": speed follows S / (1 + S / 5.8)", near(out.Speed, speed), tostring(out.Speed) .. " vs " .. tostring(speed))
	check(label .. ": burst damage is average damage times strikes", near(out.AverageBurstDamage, out.AverageDamage * strikes), tostring(out.AverageBurstDamage))
	check(label .. ": TotalDPS is damage times speed", near(out.TotalDPS, out.AverageDamage * out.Speed * (out.DpsMultiplier or 1)), tostring(out.TotalDPS))
end

local function baseline(calc, perCharge)
	local one = calc(1, 0, 0, 0)
	return {
		damage = one.MainHand.PhysicalStoredHitAvg / damageMore(perCharge),
		speed = calc(0, 0, 0, 0).Speed,
	}
end

local calc = makeCalc("Eviscerate 20/0  1\n")
local base = baseline(calc, 3)
check("Eviscerate has positive damage with one Frenzy Charge", (base.damage or 0) > 0, tostring(base.damage))
checkScenario("1 charge", calc, 3, 1, 0, 0, 0, base)
checkScenario("3 charges", calc, 3, 3, 0, 0, 0, base)
checkScenario("3 charges and 2 normal kills", calc, 3, 3, 2, 0, 0, base)
checkScenario("2 charges, 1 magic and 1 rare kill", calc, 3, 2, 0, 1, 1, base)

local none = calc(0, 2, 0, 0)
check("No Frenzy Charges spent deals no damage even with 2 normal kills", none.TotalDPS == 0, tostring(none.TotalDPS))
local noneRare = calc(0, 0, 0, 5)
check("No Frenzy Charges spent deals no damage even with 5 rare kills", noneRare.TotalDPS == 0, tostring(noneRare.TotalDPS))

local maxCharges = calc(3, 0, 0, 0)
local defaultInput = build.configTab.input
defaultInput.useFrenzyCharges = true
defaultInput.overrideFrenzyCharges = nil
build.configTab:BuildModList()
build.buildFlag = true
runCallback("OnFrame")
check("Without an override the maximum 3 Frenzy Charges are spent", build.calcsTab.mainOutput.AverageBurstHits == maxCharges.AverageBurstHits, tostring(build.calcsTab.mainOutput.AverageBurstHits))

local calcQ = makeCalc("Eviscerate 20/20  1\n")
local baseQ = baseline(calcQ, 4)
checkScenario("quality 20, 3 charges", calcQ, 4, 3, 0, 0, 0, baseQ)

print(fails == 0 and "ALL PASS" or (fails .. " FAILED"))
os.exit(fails == 0 and 0 or 1)
