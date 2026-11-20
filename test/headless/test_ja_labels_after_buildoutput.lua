-- run: cd src && luajit ../test/headless/test_ja_labels_after_buildoutput.lua   (needs: eval "$(luarocks --lua-version 5.1 path)", </dev/null)
-- Guarantees: with the ja locale active, labels that CalcsTab:BuildOutput writes (sidebar main skill label,
-- calcs-tab socket group row, as drawn by CalcSectionControl) contain no English "Main Skill" / "Socket Group" /
-- "Both" / "Set " text. Also that the item-craft mod source list has no hard-coded English "Rune-Influenced".
io.stdout:setvbuf("no")
package.path = "../runtime/lua/?.lua;../runtime/lua/?/init.lua;" .. package.path
ResetViewport = function() end
dofile("HeadlessWrapper.lua")
ResetViewport = ResetViewport or function() end

local fails = 0
local function check(name, cond, detail)
	if cond then print("PASS", name) else fails = fails + 1; print("FAIL", name, detail or "") end
end

i18n.init("ja")
newBuild()
build.calcsTab:BuildOutput()

local sidebar = build.controls.mainSkillLabel.label
local row = build.calcsTab.socketGroupRow.label
print("sidebar label:", sidebar)
print("calcs row label:", row)
local looked = i18n.lookup("calcs", row)
print("calcs row lookup:", looked)

local function hasEnglish(s)
	return s:find("Main Skill") or s:find("Socket Group") or s:find("Both") or s:find("Set %d") or s:find("Set ")
end
check("sidebar mainSkillLabel after BuildOutput has no English", not hasEnglish(sidebar), sidebar)
check("calcs socketGroupRow label after BuildOutput has no English", not hasEnglish(row), row)
local drawn = looked or row
check("calcs socketGroupRow label as drawn is Japanese", not hasEnglish(drawn) and drawn:find("ソケットグループ") ~= nil, drawn)

local f = assert(io.open("Classes/ItemsTab.lua")):read("*a")
check("ItemsTab mod source list: no hard-coded 'Rune-Influenced' label", not f:find('label = "Rune%-Influenced"'))

os.exit(fails == 0 and 0 or 1)
