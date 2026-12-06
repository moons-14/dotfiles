local providers = {
    codex = { label = "Codex", usagePage = "https://chatgpt.com/settings/usage" },
    claude = { label = "Claude", usagePage = "https://claude.ai/settings/usage" },
}

local function selectedProvider()
    return noctalia.getConfig("provider") == "claude" and "claude" or "codex"
end

local function percent(value)
    if type(value) ~= "number" then
        return "—"
    end
    return tostring(math.floor(value + 0.5)) .. "%"
end

local function oneDecimal(value)
    local tenths = math.floor(value * 10 + 0.5)
    return tostring(math.floor(tenths / 10)) .. "." .. tostring(tenths % 10)
end

local function unixSeconds(isoTime)
    if type(isoTime) ~= "string" then
        return nil
    end

    local year, month, day, hour, minute, second = string.match(
        isoTime,
        "^(%d%d%d%d)%-(%d%d)%-(%d%d)T(%d%d):(%d%d):(%d%d)"
    )
    if year == nil then
        return nil
    end

    year = tonumber(year)
    month = tonumber(month)
    day = tonumber(day)
    hour = tonumber(hour)
    minute = tonumber(minute)
    second = tonumber(second)

    if month <= 2 then
        year = year - 1
        month = month + 12
    end

    local era = math.floor(year / 400)
    local yearOfEra = year - era * 400
    local dayOfYear = math.floor((153 * (month - 3) + 2) / 5) + day - 1
    local dayOfEra = yearOfEra * 365 + math.floor(yearOfEra / 4) - math.floor(yearOfEra / 100) + dayOfYear
    local daysSinceEpoch = era * 146097 + dayOfEra - 719468

    return daysSinceEpoch * 86400 + hour * 3600 + minute * 60 + second
end

local function resetRemaining(resetsAt, resetDescription)
    local resetSeconds = unixSeconds(resetsAt)
    if resetSeconds == nil then
        return resetDescription or "—"
    end

    local remaining = math.max(0, resetSeconds - math.floor(noctalia.nowMs() / 1000))
    local days = math.floor(remaining / 86400)
    if days > 0 then
        return tostring(days) .. "d" .. oneDecimal((remaining - days * 86400) / 3600) .. "h"
    end

    return oneDecimal(remaining / 3600) .. "h"
end

local function render()
    local provider = selectedProvider()
    local label = providers[provider].label
    local record = noctalia.state.get(provider) or {}
    local sample = record.sample
    local now = noctalia.nowMs()
    local status
    if record.error ~= nil then
        local retryMinutes = math.max(0, math.ceil((record.retryAtMs - now) / 60000))
        status = record.error .. " · next retry in " .. tostring(retryMinutes) .. " min"
    end

    if sample == nil then
        local state = record.rateLimited and "rate limited" or (status and "unavailable" or "loading")
        barWidget.setGlyph(status and "alert-circle" or "ai")
        barWidget.setText(label .. ": " .. state)
        barWidget.setTooltip(status or "Waiting for " .. label .. " usage")
        return
    end

    local primary = sample.primary or {}
    local secondary = sample.secondary or {}
    local primaryReset = resetRemaining(primary.resetsAt, primary.resetDescription)
    local secondaryReset = resetRemaining(secondary.resetsAt, secondary.resetDescription)

    barWidget.setGlyph("ai")
    barWidget.setText(
        (status and "~" or "")
            .. "5h:"
            .. percent(primary.usedPercent)
            .. " - 7d:"
            .. percent(secondary.usedPercent)
    )
    local tooltip = {
        { "5-hour usage", percent(primary.usedPercent) .. " · resets in " .. primaryReset },
        { "Weekly usage", percent(secondary.usedPercent) .. " · resets in " .. secondaryReset },
        { "Click", "Open " .. label .. " usage settings" },
    }

    if status ~= nil then
        local ageMinutes = math.max(0, math.floor((now - sample.updatedAtMs) / 60000))
        table.insert(tooltip, 3, { "Status", status .. " · last reading " .. tostring(ageMinutes) .. " min ago" })
    end

    barWidget.setTooltip(tooltip)
end

noctalia.state.watch("claude", render)
noctalia.state.watch("codex", render)
noctalia.setUpdateInterval(60000)

function update()
    render()
end

function onClick()
    noctalia.runAsync({ "xdg-open", providers[selectedProvider()].usagePage })
end

function onRightClick()
    noctalia.state.set("refreshRequestedAt", noctalia.nowMs())
end

function onConfigChanged()
    render()
end
