local codexbar = "@codexbarPath@"
local minuteMs = 60000
local intervals = { claude = 5 * minuteMs, codex = minuteMs }
local rateLimitDelayMs = 15 * minuteMs
local cachePath = noctalia.pluginDataDir() .. "/usage.json"
local saved = noctalia.json.decode(noctalia.readFile(cachePath) or "{}")
local records = type(saved) == "table" and saved or {}
local refreshing = false

local function selectedProvider()
    return noctalia.getConfig("provider") == "claude" and "claude" or "codex"
end

local function quotaWindow(window)
    if type(window) ~= "table" or type(window.usedPercent) ~= "number" then
        return nil
    end

    return {
        usedPercent = window.usedPercent,
        resetsAt = window.resetsAt,
        resetDescription = window.resetDescription,
    }
end

local function refresh(manual)
    local provider = selectedProvider()
    local previous = records[provider] or {}
    local canRefreshEarly = manual and provider == "codex" and not previous.rateLimited
    if refreshing or (not canRefreshEarly and (previous.retryAtMs or 0) > noctalia.nowMs()) then
        return
    end

    local function finish(result)
        refreshing = false

        local data = noctalia.json.decode(result.stdout or "")
        local item = type(data) == "table" and (data[1] or data) or {}
        local usage = type(item.usage) == "table" and item.usage or {}
        local primary = quotaWindow(usage.primary)
        local secondary = quotaWindow(usage.secondary)
        local now = noctalia.nowMs()
        local record = {
            sample = previous.sample,
            retryAtMs = now + intervals[provider],
        }

        if result.exitCode == 0 and item.error == nil and (primary ~= nil or secondary ~= nil) then
            record.sample = { primary = primary, secondary = secondary, updatedAtMs = now }
        else
            local message = type(item.error) == "table" and item.error.message or result.stderr or ""
            record.rateLimited = string.find(string.lower(message), "rate.limit") ~= nil
                or string.find(message, "429", 1, true) ~= nil
            if record.rateLimited then
                record.retryAtMs = now + rateLimitDelayMs
            end
            record.error = record.rateLimited and "Usage API rate limited" or "Could not fetch usage"
        end

        records[provider] = record
        noctalia.state.set(provider, record)
        noctalia.writeFile(cachePath, noctalia.json.encode(records))

        if provider ~= selectedProvider() then
            refresh(false)
        end
    end

    refreshing = true
    local accepted = noctalia.runAsync(
        { codexbar, "usage", "--provider", provider, "--source", "oauth", "--format", "json" },
        finish,
        30000
    )
    if not accepted then
        finish({ exitCode = 1 })
    end
end

for provider in pairs(intervals) do
    noctalia.state.set(provider, records[provider])
end

noctalia.state.watch("refreshRequestedAt", function()
    refresh(true)
end)
noctalia.setUpdateInterval(minuteMs)

function update()
    refresh(false)
end

function onConfigChanged()
    refresh(false)
end
