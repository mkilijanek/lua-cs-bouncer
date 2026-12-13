-- Run from the repository root with luajit t/unit/metrics.lua
package.path = "lib/?.lua;" .. package.path
for _, name in ipairs({"cjson", "resty.http", "plugins.crowdsec.utils", "plugins.crowdsec.osinfo"}) do
    package.loaded[name] = {}
end
local cache = {get = rawget, set = rawset}
ngx = {shared = {crowdsec_cache = cache}}
local metrics = require "plugins.crowdsec.metrics"
local first = "active_decisions/origin=cscli-import&ip_type=ipv4&"
local second = "active_decisions/origin=cscli-import&"
for _ = 1, 100 do
    metrics:add_to_metrics(first)
    metrics:add_to_metrics(second)
end
assert(cache.metrics_all == first .. "," .. second .. ",")
