-- Run from the repository root with luajit t/unit/appsec_metrics.lua
package.path = "lib/?.lua;" .. package.path
for _, name in ipairs({"config", "captcha", "utils", "ban", "challenge",
                       "url", "metrics", "live", "stream"}) do
  package.loaded["plugins.crowdsec." .. name] = {}
end
package.loaded["resty.http"] = {}
package.loaded.cjson = {}
local cache = {get = function() end, delete = function() end}
ngx = {var = {}, shared = {crowdsec_cache = cache}, log = function() end, exit = function() end}
local cs = require "crowdsec"
local conf = {ENABLED = "true", APPSEC_ENABLED = true, ALWAYS_SEND_TO_APPSEC = true}
for i = 1, 20 do
  local name, value = debug.getupvalue(cs.Allow, i)
  if name == "runtime" then
    value.conf, value.cache, value.fallback = conf, cache, "ban"
    break
  end
end
local drops = {}
require("plugins.crowdsec.metrics").increment = function(_, key, count, labels)
  assert(key == "dropped" and count == 1 and labels.origin == "appsec")
  table.insert(drops, labels.ip_type)
end
require("plugins.crowdsec.utils").table_len = function() return 0 end
require("plugins.crowdsec.ban").apply = function() end
cs.allowIp = function() return true end
cs.AppSecCheck = function() return false, "ban", 403 end
cs.Allow("192.0.2.1")
cs.Allow("2001:db8::1")
assert(drops[1] == "ipv4" and drops[2] == "ipv6")
cs.allowIp = function() return false, "ban" end
cs.Allow("192.0.2.1")
cs.allowIp = function() return true end
cs.AppSecCheck = function() return true, "allow", 200 end
cs.Allow("192.0.2.1")
assert(#drops == 2)
