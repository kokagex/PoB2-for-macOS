local outDir = ... or "../tmp/i18n-untranslated"
io.stdout:setvbuf("no")
package.path = "../runtime/lua/?.lua;../runtime/lua/?/init.lua;" .. package.path
ResetViewport = function() end
dofile("HeadlessWrapper.lua")

i18n.init("ja")
local M = dofile("../scripts/i18n/untranslated.lua")
local out = M.collect(main:LoadTree(latestTreeVersion))

os.execute('mkdir -p "' .. outDir .. '"')
local function writeLines(name, lines)
	local f = assert(io.open(outDir .. "/" .. name, "w"))
	for _, line in ipairs(lines) do
		f:write((line:gsub("\n", "\\n")), "\n")
	end
	f:close()
end

print(string.format("tree %s / locale ja / out %s", latestTreeVersion, outDir))
for _, name in ipairs(M.categories) do
	local missed = M.sortedKeys(out[name].missed)
	writeLines(name .. ".txt", missed)
	print(string.format("%-12s 未訳 %5d / %5d", name, #missed, out[name].total))
end
writeLines("skipped_uniques.txt", out.skippedUniques)
print(string.format("%-12s 読めない %d", "uniques", #out.skippedUniques))
local templates = M.missedTemplates(out)
writeLines("mod_templates_miss.txt", templates)
print(string.format("%-12s 未訳の型 %d (%s/mod_templates_miss.txt)", "mods", #templates, outDir))
