-- Guarantees: every fixed English screen name that BuildDisplayStats.lua, ItemsTab.lua baseSlots and
-- Data.lua's item-type table feed to i18n.lookup has a Japanese entry in the table the screen reads.
io.stdout:setvbuf("no")
package.path = "../runtime/lua/?.lua;../runtime/lua/?/init.lua;" .. package.path
ResetViewport = function() end
dofile("HeadlessWrapper.lua")
i18n.init("ja")
local function readAll(p) local f = assert(io.open(p, "rb")) local s = f:read("*a") f:close() return s end
local missing = {}
local function need(section, key, src)
	if i18n.lookup(section, key) == nil then missing[#missing + 1] = section .. " | " .. key .. " | " .. src end
end
local bds = readAll("Modules/BuildDisplayStats.lua")
for label in bds:gmatch('label = "([^"]+)"') do need("statCompare.labels", label, "BuildDisplayStats.lua") end
local its = readAll("Classes/ItemsTab.lua")
local slots = its:match("local baseSlots = {([^}]+)}")
for slot in slots:gmatch('"([^"]+)"') do need("items.slots", slot, "ItemsTab.lua baseSlots") end
local data = readAll("Modules/Data.lua")
for tname in data:gmatch('%["([^"]+)"%] = LoadModule%("Data/Mod[A-Za-z]+"%)') do need("items.typeNames", tname, "Data.lua") end
table.sort(missing)
for _, m in ipairs(missing) do print("MISSING", m) end
print((#missing == 0 and "PASS" or "FAIL"), "untranslated fixed screen names", #missing)
os.exit(#missing == 0 and 0 or 1)
