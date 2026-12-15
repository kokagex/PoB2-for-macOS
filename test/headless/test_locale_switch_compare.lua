-- Guarantees: switching the locale re-translates the nodes of builds loaded in the Compare tab, in both directions.
io.stdout:setvbuf("no")
package.path = "../runtime/lua/?.lua;../runtime/lua/?/init.lua;" .. package.path
ResetViewport = function() end
dofile("HeadlessWrapper.lua")
local fails = 0
local function check(name, cond, detail)
	if cond then print("PASS", name) else fails = fails + 1; print("FAIL", name, detail or "") end
end
local function shownCount(spec)
	local n = 0
	for _, node in pairs(spec.nodes) do
		if node.dn_display then n = n + 1 end
	end
	return n
end
local function compareSpecAfter(startLocale, endLocale)
	i18n.setLocale(startLocale)
	newBuild()
	local xmlText = build:SaveDB("tmp"):gsub("PathOfBuilding", "PathOfBuilding2")
	local entry = new("CompareEntry"):CompareEntry(xmlText, "cmp")
	build.compareTab.compareEntries[1] = entry
	i18n.setLocale(endLocale)
	return entry.treeTab.specList[1], build.spec
end
local cmp, main = compareSpecAfter("en", "ja")
check("en -> ja: main build has ja titles", shownCount(main) > 0, shownCount(main))
check("en -> ja: compare build has ja titles", shownCount(cmp) == shownCount(main), shownCount(cmp) .. " vs " .. shownCount(main))
cmp = compareSpecAfter("ja", "en")
check("ja -> en: compare build keeps no ja titles", shownCount(cmp) == 0, shownCount(cmp))
os.exit(fails == 0 and 0 or 1)
