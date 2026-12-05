-- run: cd src && luajit ../test/headless/test_jewel_radius_ring.lua   (needs: eval "$(luarocks --lua-version 5.1 path)", </dev/null)
io.stdout:setvbuf("no")
package.path = "../runtime/lua/?.lua;../runtime/lua/?/init.lua;" .. package.path
ResetViewport = function() end
dofile("HeadlessWrapper.lua")

local fails = 0
local function check(name, cond, detail)
	if cond then print("PASS", name) else fails = fails + 1; print("FAIL", name, detail or "") end
end

local SOCKET = 21984
newBuild()
local spec = build.spec
spec:AllocNode(spec.nodes[SOCKET])
local jewel = new("Item"):Item("Rarity: RARE\nTest Jewel\nTime-Lost Sapphire\nRadius: Medium\n")
build.itemsTab:AddItem(jewel)
build.itemsTab.sockets[SOCKET]:SetSelItemId(jewel.id)
build.itemsTab:PopulateSlots()
build.buildFlag = true
runCallback("OnFrame")

local viewer = build.treeTab.viewer
local viewPort = { x = 0, y = 0, width = 1000, height = 800 }
local outerRings, hoverRings = 0, 0
local origRotated = viewer.DrawImageRotated
viewer.DrawImageRotated = function(self, handle, ...)
	if handle == self.jewelShadedOuterRing then outerRings = outerRings + 1 end
	return origRotated(self, handle, ...)
end
local origDrawImage = DrawImage
DrawImage = function(handle, ...)
	if handle == viewer.ring then hoverRings = hoverRings + 1 end
	return origDrawImage(handle, ...)
end
local tooltipErrors = 0
local origConPrintf = ConPrintf
ConPrintf = function(fmt, ...)
	if tostring(fmt):find("Tooltip failed") then tooltipErrors = tooltipErrors + 1 end
	return origConPrintf(fmt, ...)
end

local function cursorOnSocket()
	local node = spec.nodes[SOCKET]
	local scale = math.min(viewPort.width, viewPort.height) / spec.tree.size * viewer.zoom
	return node.x * scale + viewer.zoomX + viewPort.x + viewPort.width / 2,
		node.y * scale + viewer.zoomY + viewPort.y + viewPort.height / 2
end

GetCursorPos = function() return -100, -100 end
viewer:Draw(build, viewPort, {})
check("allocated socket with a radius jewel draws its radius ring", outerRings > 0, "outer ring draws: " .. outerRings)

GetCursorPos = cursorOnSocket
viewer:Draw(build, viewPort, {})
check("hovering the socket previews the radius rings", viewer.hoverNode == spec.nodes[SOCKET] and hoverRings > 0,
	"hoverNode: " .. tostring(viewer.hoverNode and viewer.hoverNode.id) .. ", ring draws: " .. hoverRings)

viewer.compareSpec = spec
viewer.tooltip:Clear(true)
local ok, err = pcall(viewer.Draw, viewer, build, viewPort, {})
check("hovering the socket with a compared tree draws without errors", ok and tooltipErrors == 0,
	tostring(err) .. ", tooltip errors: " .. tooltipErrors)

os.exit(fails == 0 and 0 or 1)
