-- run: cd src && luajit ../test/headless/test_launch_server_nonblock.lua
-- Guarantees the OAuth listener never blocks the frame loop: on arm64 a variadic C function
-- declared with fixed arguments gets its third argument from the wrong place.
local ffi = require("ffi")
ffi.cdef[[ int pob_test_fcntl(int fd, int cmd, ...) __asm__("fcntl"); ]]

local fails = 0
local function check(name, cond, detail)
	if cond then print("PASS", name) else fails = fails + 1; print("FAIL", name, detail or "") end
end

local LaunchServer = dofile("../LaunchServer.lua")
local server = assert(LaunchServer.StartServer())
local F_GETFL, O_NONBLOCK = 3, 0x0004
local flags = ffi.C.pob_test_fcntl(server.listen_fd, F_GETFL, ffi.new("int", 0))
check("listen socket is non-blocking", flags ~= -1 and bit.band(flags, O_NONBLOCK) ~= 0, ("flags=%d"):format(flags))

if fails == 0 then
	local result, err = LaunchServer.Poll(server)
	check("Poll with no client returns nothing", result == nil and err == nil, tostring(err))
end
LaunchServer.Close(server)

os.exit(fails == 0 and 0 or 1)
