-- Guarantees: switching the locale while a build is open re-translates that build's own tree nodes
-- (untouched, variant-switched and attribute-switched) from their current names and lines, and switching back to en clears them.
io.stdout:setvbuf("no")
package.path = "../runtime/lua/?.lua;../runtime/lua/?/init.lua;" .. package.path
ResetViewport = function() end
dofile("HeadlessWrapper.lua")
local fails = 0
local function check(name, cond, detail)
	if cond then print("PASS", name) else fails = fails + 1; print("FAIL", name, detail or "") end
end
local function strip(text)
	return ((text or ""):gsub("%^x%x%x%x%x%x%x", ""):gsub("%^%d", ""))
end
i18n.setLocale("en")
newBuild()
local spec = build.spec
local viewer = build.treeTab.viewer
local tooltip = new("Tooltip"):Tooltip()
local function tooltipLines(node)
	tooltip:Clear()
	viewer:AddNodeTooltip(tooltip, node, build, 0)
	local t = {}
	for _, l in ipairs(tooltip.lines) do t[#t + 1] = strip(l.text) end
	return t
end
local function startsAny(lines, expected)
	for _, l in ipairs(lines) do
		if l:find(expected, 1, true) == 1 then return true end
	end
end
local function jaName(dn)
	return i18n.lookup("passiveNames", dn:match("^(.-)%s*$"))
end
local variantId, variantOpt
for id, node in pairs(spec.nodes) do
	if node.isMultipleChoiceVariant and node.options and #node.options >= 2 then
		variantId, variantOpt = id, node.options[2]
		break
	end
end
spec:SwitchVariantNode(variantId, variantOpt.effectId)
local attrId
for id, node in pairs(spec.nodes) do
	if node.isAttribute and node.options then attrId = id break end
end
spec:SwitchAttributeNode(attrId, 2)
local attrDn = spec.nodes[attrId].dn
i18n.setLocale("ja")
local wrongTitles = {}
for id, node in pairs(spec.nodes) do
	if node.dn and (node.dn_display or node.dn) ~= (jaName(node.dn) or node.dn) then
		wrongTitles[#wrongTitles + 1] = node.dn .. " shown as " .. tostring(node.dn_display)
	end
end
check("en -> ja: every open-build node title is its own ja name", #wrongTitles == 0, #wrongTitles .. " wrong, first: " .. tostring(wrongTitles[1]))
local vLines = tooltipLines(spec.nodes[variantId])
check("en -> ja: switched variant tooltip title is the option's ja name", vLines[1] == (jaName(variantOpt.dn) or variantOpt.dn), tostring(vLines[1]))
local staleLines = {}
for _, line in ipairs(variantOpt.sd) do
	if not startsAny(vLines, i18n.translateModLine(line)) then staleLines[#staleLines + 1] = line end
end
check("en -> ja: switched variant tooltip lines are the option's ja lines", #staleLines == 0, tostring(staleLines[1]))
local aLines = tooltipLines(spec.nodes[attrId])
check("en -> ja: switched attribute tooltip title is ja", aLines[1] == (jaName(attrDn) or attrDn) and aLines[1] ~= attrDn, tostring(aLines[1]))
i18n.setLocale("en")
local leftJa = {}
for _, node in pairs(spec.nodes) do
	if node.dn_display or node.sd_display then leftJa[#leftJa + 1] = tostring(node.dn) end
end
check("ja -> en: no open-build node keeps a ja title or lines", #leftJa == 0, #leftJa .. " left, first: " .. tostring(leftJa[1]))
i18n.setLocale("ja")
newBuild()
i18n.setLocale("en")
local leftFromJaBuild = 0
for _, node in pairs(build.spec.nodes) do
	if node.dn_display or node.sd_display then leftFromJaBuild = leftFromJaBuild + 1 end
end
check("build opened in ja -> en: no node keeps a ja title or lines", leftFromJaBuild == 0, leftFromJaBuild .. " left")
os.exit(fails == 0 and 0 or 1)
