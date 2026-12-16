-- run: cd src && luajit ../test/headless/test_power_builder_report.lua   (needs: eval "$(luarocks --lua-version 5.1 path)", </dev/null)
-- Guarantees: the node power coroutine finishes without an error and the power report lists nodes with a
-- positive score, so the tree tab never ends up with a silently empty "Show Node Power" list.
io.stdout:setvbuf("no")
package.path = "../runtime/lua/?.lua;../runtime/lua/?/init.lua;" .. package.path
ResetViewport = function() end
dofile("HeadlessWrapper.lua")

local fails = 0
local function check(name, cond, detail)
	if cond then print("PASS", name) else fails = fails + 1; print("FAIL", name, detail or "") end
end

newBuild()
runCallback("OnFrame")

local lifeStat
for _, stat in ipairs(data.powerStatList) do
	if stat.stat == "Life" then lifeStat = stat end
end
local calcsTab, treeTab = build.calcsTab, build.treeTab
calcsTab.nodePowerMaxDepth = 10
treeTab:SetPowerCalc(lifeStat)

local progress = { }
build.powerBuilderProgressCallback = function(percent) table.insert(progress, percent) end

local clock = 0
GetTime = function() clock = clock + 5; return clock end

local builder = coroutine.create(calcsTab.PowerBuilder)
local ok, err = true, nil
while ok and coroutine.status(builder) ~= "dead" do
	ok, err = coroutine.resume(builder, calcsTab)
end
check("power builder finishes without an error", ok, err)

local positive = 0
for _, entry in ipairs(treeTab:BuildPowerReportList(lifeStat)) do
	if entry.power > 0 then positive = positive + 1 end
end
check("power report lists nodes that raise Life", positive > 0, tostring(positive))

local highest = 0
for _, percent in ipairs(progress) do highest = math.max(highest, percent) end
check("progress is reported and never passes 100%", #progress > 0 and highest <= 100, #progress .. " reports, highest " .. highest)

os.exit(fails == 0 and 0 or 1)
