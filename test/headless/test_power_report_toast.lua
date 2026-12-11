-- run: cd src && luajit ../test/headless/test_power_report_toast.lua   (needs: eval "$(luarocks --lua-version 5.1 path)", </dev/null)
-- Guarantees: the power report progress callback runs without error, shows one toast in the active
-- language that later progress updates replace, and the completion callback takes that toast away.
io.stdout:setvbuf("no")
package.path = "../runtime/lua/?.lua;../runtime/lua/?/init.lua;" .. package.path
ResetViewport = function() end
dofile("HeadlessWrapper.lua")

local fails = 0
local function check(name, cond, detail)
	if cond then print("PASS", name) else fails = fails + 1; print("FAIL", name, detail or "") end
end

i18n.init("ja")
newBuild()
local treeTab = build.treeTab

local function progress(percent, pathPower)
	treeTab.lastProgressToastUpdate = -1e9
	return pcall(build.powerBuilderProgressCallback, percent, pathPower)
end

main.toastMessages = { "other toast" }
local ok, err = progress(10, false)
check("progress callback runs without error", ok, err)
local toast = main.toastMessages[2]
check("progress toast is in Japanese", toast and not toast:find("Building") and toast:find("10%%") ~= nil, toast)

ok, err = progress(60, true)
check("later progress (report paths) runs without error", ok, err)
check("later progress replaces the same toast", #main.toastMessages == 2 and main.toastMessages[2]:find("60%%") ~= nil, table.concat(main.toastMessages, " | "))

ok, err = pcall(build.powerBuilderCallback)
check("completion callback runs without error", ok, err)
check("completion removes the queued progress toast", #main.toastMessages == 1 and main.toastMessages[1] == "other toast", table.concat(main.toastMessages, " | "))

os.exit(fails == 0 and 0 or 1)
