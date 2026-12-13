-- Run from the repository root with luajit t/unit/ipv6.lua
package.path = "lib/?.lua;" .. package.path
local iputils = require "plugins.crowdsec.iputils"
local a = assert(iputils.parseIPAddress("2001:db8::1"))
local b = assert(iputils.parseIPAddress("2001:db8::2"))
assert(a.uint32[0] == 1 and b.uint32[0] == 2)
assert(not iputils.parseIPAddress("2001:db8:::1"))
assert(not iputils.parseIPAddress("::1\0suffix"))

-- Simulate FreeBSD's family number and libc's unsupported-family error.
local ffi = require "ffi"
package.loaded.ffi = {
    cdef = function() end,
    new = ffi.new,
    C = {inet_pton = function(family, ip, addr)
        if family ~= 28 then return -1 end
        if ip == "::1" then return 1 end
        return -1
    end},
}
local bsd = dofile("lib/plugins/crowdsec/iputils.lua")
assert(bsd.parseIPAddress("::1"))
assert(not bsd.parseIPAddress("invalid"))
