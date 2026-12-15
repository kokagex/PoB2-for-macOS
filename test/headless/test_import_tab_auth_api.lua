-- Guarantees: the Import tab's "Authorize with Path of Exile" button uses the shared main.api (the only PoEAPI instance) without raising, enters AUTHWAIT, and the redirect result picked up by the main frame poll moves the tab to GETACCOUNTNAME on success or back to AUTHENTICATION on failure
io.stdout:setvbuf("no")
package.path = "../runtime/lua/?.lua;../runtime/lua/?/init.lua;" .. package.path
ResetViewport = function() end
dofile("HeadlessWrapper.lua")
local fails = 0
local function check(name, cond, detail)
	if cond then print("PASS", name) else fails = fails + 1; print("FAIL", name, tostring(detail or "")) end
end
newBuild()
local tab = build.importTab
check("main.api is a PoEAPI instance", type(main.api) == "table" and type(main.api.FetchAuthToken) == "function")

local realDofile = dofile
local pollResult
local fakeMod = {
	StartServer = function() return { port = 1 } end,
	Poll = function() return pollResult end,
	Finish = function() end,
}
dofile = function(name)
	if name == "LaunchServer.lua" then return fakeMod end
	return realDofile(name)
end
OpenURL = function() end
main.api.BeginAuth = function() return "http://stub" end
main.api.CompleteAuth = function(api) api.authToken = "token" return true end
local downloads = 0
tab.DownloadCharacterList = function() downloads = downloads + 1 end
tab.SaveApiSettings = function() end

tab.charImportMode = "AUTHENTICATION"
local ok, err = pcall(tab.controls.authenticateButton.onClick)
check("authorize button click does not raise", ok, err)
check("authorize button click enters AUTHWAIT", tab.charImportMode == "AUTHWAIT", tab.charImportMode)

pollResult = { err = "denied" }
main:OnFrame()
check("denied redirect returns the tab to AUTHENTICATION", tab.charImportMode == "AUTHENTICATION", tab.charImportMode)

pollResult = nil
local ok2, err2 = pcall(tab.controls.authenticateButton.onClick)
check("authorize again after a failure does not raise", ok2, err2)
local ok3, err3 = pcall(tab.controls.authenticateButton.onClick)
check("authorize click while waiting restarts auth", ok3 and tab.charImportMode == "AUTHWAIT", tostring(err3) .. " / " .. tab.charImportMode)

pollResult = { code = "c", state = "s" }
main:OnFrame()
check("successful redirect moves the tab to GETACCOUNTNAME", tab.charImportMode == "GETACCOUNTNAME", tab.charImportMode)
check("successful redirect downloads the character list", downloads == 1, downloads)
main.api:CancelAuth()
dofile = realDofile
os.exit(fails == 0 and 0 or 1)
