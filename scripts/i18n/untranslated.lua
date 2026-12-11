local M = {}

M.categories = { "nodeNames", "nodeStats", "itemMods", "uniqueNames", "uniqueMods", "baseNames", "baseImplicits" }
M.modCategories = { "nodeStats", "itemMods", "uniqueMods", "baseImplicits" }

local function hasLatin(s)
	return s:find("%a") ~= nil
end

function M.modLineMissed(line)
	return hasLatin(line) and i18n.translateModLine(line) == line
end

local function newCategory()
	return { total = 0, seen = {}, missed = {} }
end

local function record(cat, key, missed)
	if not key or cat.seen[key] then
		return
	end
	cat.seen[key] = true
	cat.total = cat.total + 1
	if missed then
		cat.missed[key] = true
	end
end

local function collectTree(out, tree)
	tree:ApplyDisplayTranslations()
	for _, node in pairs(tree.nodes) do
		if node.dn and hasLatin(node.dn) then
			record(out.nodeNames, node.dn:match("^(.-)%s*$"), not node.dn_display)
		end
		for i, line in ipairs(node.sd or {}) do
			if hasLatin(line) then
				local shown = node.sd_display and node.sd_display[i]
				record(out.nodeStats, line, not shown or shown == line)
			end
		end
	end
end

local function collectItemMods(out)
	for _, mods in pairs(data.itemMods) do
		for _, mod in pairs(mods) do
			if type(mod) == "table" then
				for _, line in ipairs(mod) do
					if type(line) == "string" and hasLatin(line) then
						record(out.itemMods, line, M.modLineMissed(line))
					end
				end
			end
		end
	end
end

local function collectUniques(out)
	for _, typeList in pairs(data.uniques) do
		for _, raw in pairs(typeList) do
			local ok, item = pcall(function() return new("Item"):Item(raw, "UNIQUE", true) end)
			if not (ok and item and item.base) then
				out.skippedUniques[#out.skippedUniques + 1] = raw:match("^[^\n]*")
			else
				record(out.uniqueNames, item.title, not i18n.lookup("uniqueNames", item.title))
				for _, list in ipairs({ item.implicitModLines, item.explicitModLines, item.enchantModLines, item.runeModLines }) do
					for _, modLine in ipairs(list or {}) do
						if hasLatin(modLine.line) then
							record(out.uniqueMods, modLine.line, M.modLineMissed(modLine.line))
						end
					end
				end
			end
		end
	end
end

local function collectBases(out)
	for _, base in pairs(data.itemBases) do
		local clean = base.name:gsub(" %(.+%)", "")
		record(out.baseNames, clean, not i18n.lookup("baseNames", clean))
		for raw in (base.implicit or ""):gmatch("[^\n]+") do
			local line = raw:gsub("^{[^}]*}", "")
			if hasLatin(line) then
				record(out.baseImplicits, line, M.modLineMissed(line))
			end
		end
	end
end

function M.collect(tree)
	local out = { skippedUniques = {} }
	for _, name in ipairs(M.categories) do
		out[name] = newCategory()
	end
	collectTree(out, tree)
	collectItemMods(out)
	collectUniques(out)
	collectBases(out)
	return out
end

function M.sortedKeys(set)
	local list = {}
	for key in pairs(set) do
		list[#list + 1] = key
	end
	table.sort(list)
	return list
end

function M.missedTemplates(out)
	local set = {}
	for _, name in ipairs(M.modCategories) do
		for line in pairs(out[name].missed) do
			set[(i18n.modLineTemplate(line))] = true
		end
	end
	return M.sortedKeys(set)
end

return M
