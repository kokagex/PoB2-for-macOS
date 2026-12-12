-- run: cd src && luajit ../test/headless/test_skill_stat_scope.lua   (needs: eval "$(luarocks --lua-version 5.1 path)", </dev/null)
-- Guarantees: every gem tooltip builds when run from src/ (as headless and busted do), so skill stats
-- described in Data/StatDescriptions/Specific_Skill_Stat_Descriptions/ are found by their scope name.
io.stdout:setvbuf("no")
package.path = "../runtime/lua/?.lua;../runtime/lua/?/init.lua;" .. package.path
ResetViewport = function() end
dofile("HeadlessWrapper.lua")

local fails = 0
local function check(name, cond, detail)
	if cond then print("PASS", name) else fails = fails + 1; print("FAIL", name, detail or "") end
end

newBuild()
local slot = build.skillsTab.gemSlots[1].nameSpec
local function tooltipFor(gemData)
	slot.tooltip:Clear()
	local ok, err = pcall(slot.AddGemTooltip, slot, { gemData = gemData, level = gemData.naturalMaxLevel or 1, quality = 0, enabled = true, count = 1 })
	return ok, err
end

local boon
for _, gemData in pairs(build.data.gems) do
	if gemData.name == "Alchemist's Boon" then boon = gemData end
end
local ok, err = tooltipFor(boon)
check("Alchemist's Boon tooltip finds its specific skill stat scope", ok, err)

local failed = { }
for _, gemData in pairs(build.data.gems) do
	local gemOk, gemErr = tooltipFor(gemData)
	if not gemOk then failed[#failed + 1] = gemData.name .. ": " .. tostring(gemErr) end
end
table.sort(failed)
check("every gem tooltip builds", #failed == 0, #failed .. " failed, first: " .. tostring(failed[1]))

os.exit(fails == 0 and 0 or 1)
