-- Guarantees: searching the passive tree does not depend on the HeadlessWrapper-only global `build`
-- (the app never sets it), including for nodes that have a variantRequirement (1_0 tree).
io.stdout:setvbuf("no")
package.path = "../runtime/lua/?.lua;../runtime/lua/?/init.lua;" .. package.path
ResetViewport = function() end
dofile("HeadlessWrapper.lua")
local fails = 0
local function check(name, cond, detail)
	if cond then print("PASS", name) else fails = fails + 1; print("FAIL", name, detail or "") end
end
newBuild()
local b = build
local viewer = b.treeTab.viewer
local variantNode
for _, node in pairs(b.spec.tree.nodes) do
	if node.variantRequirement and node.dn then variantNode = node break end
end
check("tree has a node with variantRequirement", variantNode ~= nil, b.spec.treeVersion)
viewer.searchParams = { "a" }
build = nil
local ok, err = pcall(viewer.DoesNodeMatchSearchParams, viewer, b, variantNode)
build = b
check("DoesNodeMatchSearchParams on variant node, global build = nil", ok, err)
viewer.searchStr = "a"
viewer.searchStrCached = nil
build = nil
local ok2, err2 = pcall(viewer.Draw, viewer, b, { x = 0, y = 0, width = 1000, height = 800 }, {})
build = b
check("full tree Draw with a search string, global build = nil", ok2, err2)
os.exit(fails == 0 and 0 or 1)
