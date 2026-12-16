-- Guarantees: no class or module assigns a global that is not listed here, so an upstream merge that drops a
-- `local x = 0` line and keeps `x = x + 1` fails here instead of failing silently in the app.
require("test_helpers")

local allowed = {
	["src/Classes/CompareTab.lua"] = "GetCursorPos",
	["src/Classes/CompareTradeHelpers.lua"] = "findStat",
	["src/Classes/EditControl.lua"] = "_edit_debug _edit_debug_file caretY",
	["src/Classes/GemSelectControl.lua"] = "addThisGem colorA colorS sx",
	["src/Classes/ImportTab.lua"] = "charClass charLeague charLvl charName charSelectLeague classColor FindMatchingStandardLeague HexToChar UrlDecode",
	["src/Classes/Item.lua"] = "exclude",
	["src/Classes/PassiveSpec.lua"] = "idx major_version minor_version tree_versions",
	["src/Classes/PassiveTreeView.lua"] = "checkUnlockConstraints",
	["src/Classes/TreeTab.lua"] = "pendingSubScriptId",
	["src/Modules/BuildSiteTools.lua"] = "buildSites",
	["src/Modules/CalcFormat.lua"] = "formatCalcStr formatCalcVal",
	["src/Modules/CalcOffence.lua"] = "baseSpeed calcSkillCooldown calcSkillDuration",
	["src/Modules/CalcPerform.lua"] = "curseSlots",
	["src/Modules/CalcSetup.lua"] = "wipeEnv",
	["src/Modules/CalcTools.lua"] = "calcLib",
	["src/Modules/Calcs.lua"] = "_",
	["src/Modules/Data.lua"] = "data",
	["src/Modules/DataLegionLookUpTableHelper.lua"] = "jewelData tempIndList",
	["src/Modules/ItemTools.lua"] = "itemLib",
	["src/Modules/ModParser.lua"] = "foo",
	["src/Modules/ModTools.lua"] = "modLib",
	["src/Modules/PantheonTools.lua"] = "pantheon",
}
local sharedLibraries = { ["src/Modules/Common.lua"] = true, ["src/Modules/Main.lua"] = true }

local function lines(command)
	local pipe = assert(io.popen(command))
	local out = { }
	for line in pipe:lines() do
		table.insert(out, line)
	end
	pipe:close()
	return out
end

local function strayGlobals(path, allowedNames)
	local known, stray = { }, { }
	for name in (allowedNames or ""):gmatch("%S+") do
		known[name] = true
	end
	local bytecode = lines("env -u LUA_PATH -u LUA_CPATH luajit -bl '" .. path .. "'")
	assert(#bytecode > 0, "no bytecode listing for " .. path)
	for _, line in ipairs(bytecode) do
		local name = line:match('GSET .*; "(.-)"')
		if name and not known[name] then
			known[name] = true
			table.insert(stray, path .. ": " .. name)
		end
	end
	return stray
end

describe("stray globals", function()
	it("finds an assignment whose local declaration was dropped", function()
		local path = os.tmpname()
		local file = assert(io.open(path, "w"))
		file:write("return function() total = total + 1 end")
		file:close()
		local stray = strayGlobals(path)
		os.remove(path)
		assert.are.same({ path .. ": total" }, stray)
	end)

	it("no class or module assigns an unlisted global", function()
		local paths = lines("find src/Classes src/Modules -name '*.lua'")
		assert.is_true(#paths > 100)
		local stray = { }
		for _, path in ipairs(paths) do
			if not sharedLibraries[path] then
				for _, entry in ipairs(strayGlobals(path, allowed[path])) do
					table.insert(stray, entry)
				end
			end
		end
		table.sort(stray)
		assert.are.same({ }, stray)
	end)
end)
