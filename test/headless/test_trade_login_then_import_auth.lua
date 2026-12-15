-- Guarantees: a trade-side login (callback-style FetchAuthToken) that is still waiting does not block the Import tab authorize button: the new auth replaces it and the trade login is told it is not authenticated; the callback also fires when the redirect result arrives through the main frame poll
io.stdout:setvbuf("no")
package.path = "../runtime/lua/?.lua;../runtime/lua/?/init.lua;" .. package.path
ResetViewport = function() end
dofile("HeadlessWrapper.lua")
local fails = 0
local function check(name, cond, detail)
	if cond then print("PASS", name) else fails = fails + 1; print("FAIL", name, tostring(detail or "")) end
end
newBuild()

local realDofile = dofile
local opened = 0
local finished = {}
local fakeMod = {
	StartServer = function() return { port = 1 } end,
	Poll = function() return nil end,
	Finish = function(_, ok, msg) finished[#finished + 1] = { ok = ok, msg = msg } end,
}
dofile = function(name)
	if name == "LaunchServer.lua" then return fakeMod end
	return realDofile(name)
end
OpenURL = function() opened = opened + 1 end
main.api.BeginAuth = function() return "http://stub" end

local tq = build.itemsTab.tradeQuery
local okP, errP = pcall(tq.PriceItem, tq)
check("TradeQuery:PriceItem builds the trade pane", okP, errP)
local loginButton = tq.controls and tq.controls.poesessidButton
check("trade login button exists", loginButton ~= nil)
if not loginButton then os.exit(1) end

main.api.authToken = nil
local okC, errC = pcall(loginButton.onClick)
check("trade login click does not raise", okC, errC)
check("trade login click started the auth server", main.api.authServer ~= nil)

local tab = build.importTab
tab.charImportMode = "AUTHENTICATION"
local okI, errI = pcall(tab.controls.authenticateButton.onClick)
check("import authorize click does not raise", okI, errI)
check("import authorize click after trade login enters AUTHWAIT", tab.charImportMode == "AUTHWAIT", tab.charImportMode .. " / " .. tostring(tab.charImportStatus))
check("replaced trade login shows not authenticated", type(tq.loginStatus) == "string" and tq.loginStatus:find("Not authenticated", 1, true) ~= nil, tq.loginStatus)
main.api:CancelAuth()
local called = 0
fakeMod.Poll = function() return { err = "denied" } end
local okF = main.api:FetchAuthToken(function() called = called + 1 end)
check("FetchAuthToken with callback starts auth after CancelAuth", okF == true, okF)
main:OnFrame()
check("FetchAuthToken callback is called once the redirect result arrives through the main frame poll", called == 1, called)
main.api:CancelAuth()
main.api.authToken = nil
fakeMod.Poll = function() return nil end
tab.charImportMode = "AUTHENTICATION"
tab.controls.authenticateButton.onClick()
loginButton.onClick()
check("import auth replaced by a trade login leaves AUTHWAIT", tab.charImportMode ~= "AUTHWAIT", tab.charImportMode)
main.api:CancelAuth()
dofile = realDofile
os.exit(fails == 0 and 0 or 1)
