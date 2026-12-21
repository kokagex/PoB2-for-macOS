-- Guarantees: the passive lines "Skills that have consumed a Frenzy Charge Gain N% of Damage as Extra X Damage"
-- add X damage equal to N% of the hit to a skill that consumes Frenzy Charges, only while Frenzy Charges are spent,
-- and never to a skill that does not consume them; the shipped ModCache entry for each tree line is what the parser makes now.
-- Does not cover Power or Endurance Charge wordings (no such line exists in the data).
io.stdout:setvbuf("no")
package.path = "../runtime/lua/?.lua;../runtime/lua/?/init.lua;" .. package.path
ResetViewport = function() end
dofile("HeadlessWrapper.lua")
local fails = 0
local function check(name, cond, detail)
	if cond then print("PASS", name) else fails = fails + 1; print("FAIL", name, detail or "") end
end
local function serialize(list)
	local parts = { }
	local sink = { write = function(_, ...) for _, s in ipairs({ ... }) do table.insert(parts, tostring(s)) end end }
	if list then writeLuaTable(sink, list) else table.insert(parts, "nil") end
	return table.concat(parts)
end

local cache = LoadModule("Data/ModCache")
for _, element in ipairs({ "Lightning", "Cold", "Fire" }) do
	local line = "Skills that have consumed a Frenzy Charge Gain 15% of Damage as Extra " .. element .. " Damage"
	modLib.parseModCache[line] = nil
	local parsed = modLib.parseMod(line)
	check(element .. " line is understood", parsed ~= nil and parsed[1] ~= nil)
	check(element .. " line cache matches the parser", cache[line] ~= nil and serialize(cache[line][1]) == serialize(parsed), serialize(cache[line] and cache[line][1]) .. " vs " .. serialize(parsed))
end

local function calc(gemText, frenzy, withLine)
	newBuild()
	build.itemsTab:CreateDisplayItemFromRaw("Rarity: Rare\nTest Edge\nShortsword\nAdds 1000 to 2000 Physical Damage")
	build.itemsTab:AddDisplayItem()
	runCallback("OnFrame")
	if gemText then
		build.skillsTab:PasteSocketGroup(gemText)
		runCallback("OnFrame")
		build.mainSocketGroup = #build.skillsTab.socketGroupList
	end
	local input = build.configTab.input
	input.useFrenzyCharges = frenzy > 0
	input.overrideFrenzyCharges = frenzy > 0 and frenzy or nil
	input.customMods = withLine and "Skills that have consumed a Frenzy Charge Gain 15% of Damage as Extra Lightning Damage" or ""
	build.configTab:BuildModList()
	build.buildFlag = true
	runCallback("OnFrame")
	return build.calcsTab.mainOutput.MainHand, build.calcsTab.mainEnv.player.mainSkill.activeEffect.grantedEffect.name
end

local hand = calc("Eviscerate 20/0  1\n", 2, true)
local ratio = (hand.LightningStoredHitAvg or 0) / hand.PhysicalStoredHitAvg
check("Eviscerate with the line gains lightning worth 15% of its hit", math.abs(ratio - 0.15) < 1e-3, tostring(ratio))
hand = calc("Eviscerate 20/0  1\n", 2, false)
check("Eviscerate without the line has no lightning", (hand.LightningStoredHitAvg or 0) == 0, tostring(hand.LightningStoredHitAvg))
local name
hand, name = calc(nil, 2, true)
check("the default attack does not consume Frenzy Charges", name ~= "Eviscerate", name)
check("a skill that does not consume Frenzy Charges gains nothing from the line", (hand.LightningStoredHitAvg or 0) == 0, tostring(hand.LightningStoredHitAvg))

print(fails == 0 and "ALL PASS" or (fails .. " FAILED"))
os.exit(fails == 0 and 0 or 1)
