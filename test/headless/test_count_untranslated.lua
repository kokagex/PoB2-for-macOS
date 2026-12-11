io.stdout:setvbuf("no")
package.path = "../runtime/lua/?.lua;../runtime/lua/?/init.lua;" .. package.path
ResetViewport = function() end
dofile("HeadlessWrapper.lua")

local fails = 0
local function check(name, cond, detail)
	if cond then print("PASS", name) else fails = fails + 1; print("FAIL", name, detail or "") end
end

i18n.init("ja")
local M = dofile("../scripts/i18n/untranslated.lua")

check("a mod line with a ja translation is not counted", not M.modLineMissed("+10 to maximum Life"), i18n.translateModLine("+10 to maximum Life"))
check("an English mod line absent from every dictionary is counted", M.modLineMissed("Zzq frobnicates 5 Wibbles"))
check("a line without Latin letters is not counted", not M.modLineMissed("+10%"))

local tmpl = i18n.modLineTemplate("Zzq frobnicates (5-8) Wibbles for 3 seconds")
check("modLineTemplate uses the same {N} keys translateModLine looks up", tmpl == "Zzq frobnicates {0} Wibbles for {1} seconds", tmpl)

local tree = main:LoadTree(latestTreeVersion)
local out = M.collect(tree)
for _, name in ipairs(M.categories) do
	check(name .. " has lines to count", out[name].total > 0, tostring(out[name].total))
end

local jaNameCounted, enNameNotCounted, jaStatCounted, entryCounted = {}, {}, {}, {}
for _, node in pairs(tree.nodes) do
	if node.dn and node.dn:find("%a") then
		local key = node.dn:match("^(.-)%s*$")
		if i18n.lookup("passiveNames", key) and out.nodeNames.missed[key] then
			entryCounted[#entryCounted + 1] = key
		end
		if node.dn_display and out.nodeNames.missed[key] then
			jaNameCounted[#jaNameCounted + 1] = key
		elseif not node.dn_display and not out.nodeNames.missed[key] then
			enNameNotCounted[#enNameNotCounted + 1] = key
		end
	end
	for i, line in ipairs(node.sd or {}) do
		local shown = node.sd_display and node.sd_display[i]
		if shown and shown ~= line and out.nodeStats.missed[line] then
			jaStatCounted[#jaStatCounted + 1] = line
		end
	end
end
check("no node name with a ja passive name entry is counted", #entryCounted == 0, table.concat(entryCounted, " | "))
check("no node name the tree shows in Japanese is counted", #jaNameCounted == 0, table.concat(jaNameCounted, " | "))
check("every node name the tree leaves in English is counted", #enNameNotCounted == 0, table.concat(enNameNotCounted, " | "))
check("no node stat line the tree shows in Japanese is counted", #jaStatCounted == 0, table.concat(jaStatCounted, " | "))

local uniqueList = data.uniques[next(data.uniques)]
uniqueList[#uniqueList + 1] = "Zzq Unreadable Title\nNoSuchBaseTypeAnywhere\n{{{{"
local withUnreadable = M.collect(tree)
uniqueList[#uniqueList] = nil
local skipped = table.concat(withUnreadable.skippedUniques or {}, " | ")
check("an unreadable unique is listed as skipped instead of vanishing", skipped:find("Zzq Unreadable Title", 1, true) ~= nil, skipped)

local implicitNotCounted = {}
for _, base in pairs(data.itemBases) do
	for raw in (base.implicit or ""):gmatch("[^\n]+") do
		local line = raw:gsub("^{[^}]*}", "")
		if M.modLineMissed(line) and not (out.baseImplicits and out.baseImplicits.missed[line]) then
			implicitNotCounted[#implicitNotCounted + 1] = line
		end
	end
end
check("every base implicit line left in English is counted under baseImplicits", #implicitNotCounted == 0, #implicitNotCounted .. " e.g. " .. tostring(implicitNotCounted[1]))

local baseNameWrong = {}
for _, base in pairs(data.itemBases) do
	local clean = base.name:gsub(" %(.+%)", "")
	if (i18n.lookup("baseNames", clean) ~= nil) == (out.baseNames.missed[clean] ~= nil) then
		baseNameWrong[#baseNameWrong + 1] = clean
	end
end
for key in pairs(out.baseNames.missed) do
	if key:find("^Metadata/") then baseNameWrong[#baseNameWrong + 1] = key end
end
check("baseNames counts a base by the name it shows, translated or not", #baseNameWrong == 0, #baseNameWrong .. " e.g. " .. tostring(baseNameWrong[1]))

local distinctionLost = {}
for _, list in pairs(data.itemBaseLists) do
	for _, entry in ipairs(list) do
		local visible = 0
		for _, b in ipairs(data.itemBasesByName[entry.name] or {}) do
			if not b.hidden then visible = visible + 1 end
		end
		if visible > 1 and not entry.label:find("(", 1, true) then
			distinctionLost[#distinctionLost + 1] = entry.name
		end
	end
end
check("a base list label keeps the (...) that tells same-named bases apart", #distinctionLost == 0, #distinctionLost .. " e.g. " .. tostring(distinctionLost[1]))

os.exit(fails == 0 and 0 or 1)
