-- run: cd src && luajit ../test/headless/test_support_slot_gem_list.lua   (needs: eval "$(luarocks --lua-version 5.1 path)", </dev/null)
-- Guarantees: a slot that can only take a support gem lists no active gems, while slots that can take one
-- (first slot, groups without an active gem, meta gem groups) still do, and cancelling never deletes a set gem.
io.stdout:setvbuf("no")
package.path = "../runtime/lua/?.lua;../runtime/lua/?/init.lua;" .. package.path
ResetViewport = function() end
dofile("HeadlessWrapper.lua")

local fails = 0
local function check(name, cond, detail)
	if cond then print("PASS", name) else fails = fails + 1; print("FAIL", name, detail or "") end
end

newBuild()
local skillsTab = build.skillsTab
local gemByName = { }
for _, gemData in pairs(build.data.gems) do
	gemByName[gemData.name] = gemData
end

local function showGroup(names, enabled)
	local group = { label = "", enabled = enabled ~= false, gemList = { } }
	for _, name in ipairs(names) do
		local gemData = assert(gemByName[name], name)
		table.insert(group.gemList, { nameSpec = gemData.name, level = 1, quality = 0, count = 1, enabled = true, enableGlobal1 = true, enableGlobal2 = true, gemId = gemData.id })
	end
	table.insert(skillsTab.socketGroupList, group)
	skillsTab:ProcessSocketGroup(group)
	skillsTab:SetDisplayGroup(group)
	build.buildFlag = true
	runCallback("OnFrame")
	return group
end

local function countListed(slot)
	local active, support, names = 0, 0, { }
	for _, gemId in ipairs(slot.list) do
		local gemData = slot.gems[gemId]
		if gemData then
			names[gemData.name] = true
			if gemData.grantedEffect.support then support = support + 1 else active = active + 1 end
		end
	end
	return active, support, names
end

local function open(index)
	local slot = skillsTab.gemSlots[index].nameSpec
	slot.sortGemsBy = nil
	slot:OnFocusGained()
	return slot
end

for _, enabled in ipairs({ true, false }) do
	showGroup({ "Eviscerate", "Heavy Swing" }, enabled)
	local slot = open(3)
	local active, support = countListed(slot)
	check("support slot lists only supports, group enabled=" .. tostring(enabled), active == 0 and support > 0, active .. " active, " .. support .. " support")
	slot:BuildList("vulnerability")
	active = countListed(slot)
	check("name search in a support slot finds no active gem, group enabled=" .. tostring(enabled), active == 0, active .. " active")
	slot:BuildList("curse")
	active = countListed(slot)
	check("tag search in a support slot finds no active gem, group enabled=" .. tostring(enabled), active == 0, active .. " active")
	slot:CancelSelection()
end

showGroup({ })
check("first slot of an empty group lists active gems", countListed(open(1)) > 0)

showGroup({ "Eviscerate", "Heavy Swing" })
check("first slot of a filled group lists active gems", countListed(open(1)) > 1)

showGroup({ "Heavy Swing" })
check("group without an active gem lists active gems", countListed(open(2)) > 0)

showGroup({ "Cast on Critical", "Comet" })
check("slot after a meta gem lists active gems", countListed(open(2)) > 1)
check("later slot of a meta gem group lists active gems", countListed(open(3)) > 0)

showGroup({ "Reflection" })
local _, _, reflectionNames = countListed(open(2))
check("slot after Reflection lists sword skills", reflectionNames["Eviscerate"])

showGroup({ "Eviscerate", "Heavy Swing" })
local slot = skillsTab.gemSlots[3].nameSpec
slot.sortGemsBy = "grants_active_skill"
slot:OnFocusGained()
check("the A button still lists active gems in a support slot", countListed(slot) > 0)
slot.sortGemsBy = nil

local group = showGroup({ "Eviscerate", "Comet", "Heavy Swing" })
slot = open(2)
local active, _, names = countListed(slot)
check("a second active gem already in the slot stays listed alone", active == 1 and names["Comet"], active .. " active")
slot:CancelSelection()
check("cancelling keeps the second active gem", #group.gemList == 3 and group.gemList[2].gemData == gemByName["Comet"], #group.gemList .. " gems")

slot = open(2)
slot:SetText("Heavy", true)
slot:CancelSelection()
check("typing a support name and cancelling restores the second active gem", #group.gemList == 3 and group.gemList[2].gemData == gemByName["Comet"], #group.gemList .. " gems, slot 2 = " .. tostring(group.gemList[2] and group.gemList[2].nameSpec))

local removedNames = { }
for _, id in ipairs(build.data.removedSupports) do
	local grantedEffect = build.data.skills[id]
	check("removed support " .. id .. " is marked legacy", grantedEffect and grantedEffect.legacy)
	for _, gemData in pairs(build.data.gems) do
		if gemData.grantedEffectId == id then removedNames[gemData.name] = true end
	end
end
local removedCount = 0
for _ in pairs(removedNames) do removedCount = removedCount + 1 end
check("all 72 supports removed in 1.0 have a gem", #build.data.removedSupports == 72 and removedCount == 72, removedCount .. " gems")
check("Bleed IV, which 1.0 notes say can no longer be obtained, is removed", removedNames["Bleed IV"])

local function listedRemoved(showLegacy)
	skillsTab.showLegacyGems = showLegacy
	showGroup({ "Eviscerate" })
	local _, _, listed = countListed(open(2))
	local count = 0
	for name in pairs(removedNames) do
		if listed[name] then count = count + 1 end
	end
	return count, listed
end
local hidden, listed = listedRemoved(false)
check("supports removed in 1.0 are not listed", hidden == 0 and listed["Heft"], hidden .. " listed")
check("supports removed in 1.0 come back with legacy gems shown", listedRemoved(true) == removedCount)
skillsTab.showLegacyGems = false

for _, name in ipairs({ "Ferocity", "Lasting Ground", "Heft" }) do
	for _, how in ipairs({ "CancelSelection", "OnFocusLost" }) do
		local group = showGroup({ "Eviscerate", name })
		slot = open(2)
		slot.dropped = true
		slot[how](slot)
		check("a hidden legacy support already in the slot survives " .. how .. ": " .. name, #group.gemList == 2 and group.gemList[2].gemData == gemByName[name], #group.gemList .. " gems")
	end
end

os.exit(fails == 0 and 0 or 1)
