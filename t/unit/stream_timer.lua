-- Run from the repository root with luajit t/unit/stream_timer.lua
package.path = "lib/?.lua;" .. package.path
for _, name in ipairs({"config", "iputils", "captcha", "flag", "utils", "ban",
                       "challenge", "url", "metrics", "live", "stream"}) do
  package.loaded["plugins.crowdsec." .. name] = {}
end
package.loaded["resty.http"] = {}
package.loaded.cjson = {}
local cs = require "crowdsec"
local stream = package.loaded["plugins.crowdsec.stream"]
stream.cache = {get = function() end}
local function zero() return 0 end
local callback, failure
ngx = {
  log = function() end,
  worker = {id = zero, exiting = function() return false end},
  timer = {running_count = zero, pending_count = zero, at = function(_, fn)
    if failure then return nil, failure end
    callback = fn
    return true
  end},
}
for i = 1, 20 do
  local name, value = debug.getupvalue(cs.SetupStream, i)
  if name == "runtime" then
    value.conf = {API_URL = "http://localhost", UPDATE_FREQUENCY = 5}
    break
  end
end
cs.SetupStream()
local reason = "process exiting"
stream.stream_query_api = function() failure = reason end
callback(false)
assert(failure == reason)
reason = "too many pending timers"
local ok, err = pcall(callback, false)
assert(not ok and err:find(reason, 1, true))
