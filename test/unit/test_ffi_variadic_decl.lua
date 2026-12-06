-- Guarantees: every libc function that is variadic in C (fcntl, open, ioctl, printf family ...) is declared with
-- "..." in the ffi.cdef blocks the app ships. On arm64 macOS the variadic arguments go on the stack, and LuaJIT
-- only places them there for functions declared with "..." (lj_ccall.c: LJ_TARGET_OSX && isva), so a fixed-argument
-- declaration makes the callee read garbage on Apple Silicon while still working on Intel.
require("test_helpers")

local VARIADIC_LIBC = {
    fcntl = true, open = true, openat = true, ioctl = true, printf = true, fprintf = true,
    sprintf = true, snprintf = true, syslog = true, execl = true, execlp = true, ptrace = true,
    sysctl = true, prctl = true, semctl = true, msgctl = true, shmctl = true,
}

local FILES = { "LaunchServer.lua", "pob2_launch.lua" }

local function declarations(path)
    local f = assert(io.open(path, "r"))
    local src = f:read("*a")
    f:close()
    local decls = {}
    for block in src:gmatch("ffi%.cdef%s*%[%[(.-)%]%]") do
        for stmt in block:gmatch("[^;\n]+") do
            local name, params = stmt:match("([%w_]+)%s*(%b())")
            if name and VARIADIC_LIBC[name] then
                decls[#decls + 1] = { name = name, params = params, path = path }
            end
        end
    end
    return decls
end

describe("ffi.cdef declarations of variadic libc functions", function()
    for _, path in ipairs(FILES) do
        it(path .. " declares variadic libc functions with ...", function()
            for _, d in ipairs(declarations(path)) do
                assert.is_truthy(d.params:find("%.%.%.", 1, false),
                    d.path .. ": " .. d.name .. d.params .. " is variadic in C but declared with fixed arguments")
            end
        end)
    end

    it("the parser finds the fcntl declaration in LaunchServer.lua", function()
        local names = {}
        for _, d in ipairs(declarations("LaunchServer.lua")) do names[d.name] = true end
        assert.is_true(names.fcntl)
    end)
end)
