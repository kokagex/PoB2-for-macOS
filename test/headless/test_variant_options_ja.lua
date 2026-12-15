-- Guarantees: in ja, the node tooltip of a multiple-choice variant node (1_0 tree, upstream #2793)
-- shows the option header and every option name in Japanese, and skips only the option that has the node's own name.
io.stdout:setvbuf("no")
package.path = "../runtime/lua/?.lua;../runtime/lua/?/init.lua;" .. package.path
ResetViewport = function() end
dofile("HeadlessWrapper.lua")
local fails = 0
local function check(name, cond, detail)
	if cond then print("PASS", name) else fails = fails + 1; print("FAIL", name, detail or "") end
end
i18n.setLocale("ja")
newBuild()
local viewer = build.treeTab.viewer
local tooltip = new("Tooltip"):Tooltip()
local variantNodes, englishLines, headerMisses, sameNameShown = 0, {}, 0, 0
for _, node in pairs(build.spec.nodes) do
	if node.isMultipleChoiceVariant and node.sd then
		variantNodes = variantNodes + 1
		tooltip:Clear()
		viewer:AddNodeTooltip(tooltip, node, build, 0)
		local header = false
		local optionLines = {}
		for _, l in ipairs(tooltip.lines) do
			local t = (l.text or ""):gsub("%^x%x%x%x%x%x%x", ""):gsub("%^%d", "")
			if t == i18n.t("tree.tooltip.variantOptionsHeader") then header = true end
			if t == "Available node options are:" then englishLines[#englishLines + 1] = t end
			if header then optionLines[t] = true end
		end
		if not header then headerMisses = headerMisses + 1 end
		for i, line in ipairs(node.sd) do
			if node.mods[i] and node.mods[i].isVariantName then
				local shown = node.sd_display and node.sd_display[i]
				if not shown or shown == line then englishLines[#englishLines + 1] = node.dn .. ": " .. line end
				if line == node.dn and optionLines[shown or line] then sameNameShown = sameNameShown + 1 end
			end
		end
	end
end
local function strip(text)
	return ((text or ""):gsub("%^x%x%x%x%x%x%x", ""):gsub("%^%d", ""))
end
local switches, staleAfterSwitch = 0, {}
for id, node in pairs(build.spec.nodes) do
	if node.isMultipleChoiceVariant and node.options then
		for _, opt in ipairs(node.options) do
			build.spec:SwitchVariantNode(id, opt.effectId)
			switches = switches + 1
			tooltip:Clear()
			viewer:AddNodeTooltip(tooltip, build.spec.nodes[id], build, 0)
			local function shown(expected)
				for _, l in ipairs(tooltip.lines) do
					if strip(l.text):find(expected, 1, true) == 1 then return true end
				end
			end
			local title = i18n.lookup("passiveNames", opt.dn) or opt.dn
			if not shown(title) then staleAfterSwitch[#staleAfterSwitch + 1] = node.dn .. " -> " .. opt.dn .. ": title" end
			for _, line in ipairs(opt.sd) do
				if not shown(i18n.translateModLine(line)) then staleAfterSwitch[#staleAfterSwitch + 1] = node.dn .. " -> " .. opt.dn .. ": " .. line end
			end
		end
	end
end
check("1_0 tree has multiple-choice variant nodes", variantNodes > 0, variantNodes)
check("after switching to an option, the tooltip shows that option's ja name and lines", switches > 0 and #staleAfterSwitch == 0, switches .. " switches, " .. #staleAfterSwitch .. " stale, first: " .. tostring(staleAfterSwitch[1]))
check("every variant tooltip has the ja option header", headerMisses == 0, headerMisses)
check("no option name or header left in English", #englishLines == 0, #englishLines .. " first: " .. tostring(englishLines[1]))
check("option with the node's own name is not repeated", sameNameShown == 0, sameNameShown)
os.exit(fails == 0 and 0 or 1)
