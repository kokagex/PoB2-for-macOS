-- run: cd src && luajit ../test/headless/test_quest_reward_repair.lua   (needs: eval "$(luarocks --lua-version 5.1 path)", </dev/null)
-- Guarantees: a build whose importer lost the quest rewards (broken boss faces recorded, every reward off)
-- loads with the rewards its level can have earned; with no such record, or with any reward on, nothing changes.
io.stdout:setvbuf("no")
package.path = "../runtime/lua/?.lua;../runtime/lua/?/init.lua;" .. package.path
ResetViewport = function() end
dofile("HeadlessWrapper.lua")

local fails = 0
local function check(name, cond, detail)
	if cond then print("PASS", name) else fails = fails + 1; print("FAIL", name, detail or "") end
end

local rewards = { }
for _, quest in ipairs(data.questRewards) do
	if quest.useConfig and quest.Stat then
		table.insert(rewards, "quest" .. quest.Description .. quest.Area .. quest.Info)
	end
end

local function escape(text)
	return (text:gsub("&", "&amp;"):gsub("'", "&apos;"))
end

local function spiritOf(level, brokenFaces, keptIndex)
	local lines = { }
	for index, var in ipairs(rewards) do
		if index ~= keptIndex then
			table.insert(lines, '<Input boolean="false" name="' .. escape(var) .. '"/>')
		end
	end
	if brokenFaces then
		table.insert(lines, '<Placeholder name="configBossFaceBroken" number="' .. brokenFaces .. '"/>')
	end
	loadBuildFromXML('<?xml version="1.0" encoding="UTF-8"?><PathOfBuilding2><Build level="' .. level
		.. '" targetVersion="0_1" className="Warrior" ascendClassName="None" viewMode="TREE"/><Config activeConfigSet="1"><ConfigSet id="1" title="Default">'
		.. table.concat(lines) .. '</ConfigSet></Config></PathOfBuilding2>', "quest")
	runCallback("OnFrame")
	return build.calcsTab.mainOutput.Spirit
end

check("endgame build with lost rewards gets all 100 Spirit", spiritOf(78, 63) == 100, tostring(build.calcsTab.mainOutput.Spirit))
check("level 12 build with lost rewards gets only the first 30 Spirit", spiritOf(12, 5) == 30, tostring(build.calcsTab.mainOutput.Spirit))
check("rewards off without an import record stay off", spiritOf(78, nil) == 1, tostring(build.calcsTab.mainOutput.Spirit))
check("rewards stay off when one of them is on", spiritOf(78, 63, 1) == 1, tostring(build.calcsTab.mainOutput.Spirit))

os.exit(fails == 0 and 0 or 1)
