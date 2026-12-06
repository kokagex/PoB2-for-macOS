-- Guarantees: after pob2_launch.lua sets the module search paths, the shipped luajit looks only inside the .app,
-- never in the /usr/local or /opt/homebrew defaults that LuaJIT bakes into its binary.
require("test_helpers")

local function paths_after_launch_setup()
    local f = assert(io.open("pob2_launch.lua", "r"))
    local src = f:read("*a")
    f:close()
    local block = assert(src:match("%-%- Add Path of Building paths to package%.path\n(.-)\nprint%(\"✓ Lua package paths configured\"%)"))
    local script = os.tmpname()
    local out = assert(io.open(script, "w"))
    out:write(block, "\nio.write(package.path, '\\n', package.cpath)")
    out:close()
    local p = assert(io.popen("env -u LUA_PATH -u LUA_CPATH package/MacOS/luajit " .. script .. " 2>&1"))
    local result = p:read("*a")
    p:close()
    os.remove(script)
    return result
end

describe("module search paths set by pob2_launch.lua", function()
    it("point only inside the app", function()
        local value = paths_after_launch_setup()
        assert.is_truthy(value:find("./runtime/lua/?.so", 1, true), value)
        assert.is_truthy(value:find("./src/?.lua", 1, true), value)
        assert.is_nil(value:find("/usr/local", 1, true), value)
        assert.is_nil(value:find("/opt/homebrew", 1, true), value)
        assert.is_nil(value:find(".luarocks", 1, true), value)
    end)
end)
