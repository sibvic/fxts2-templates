Timeframe = {};
function Timeframe:Period()
    local bar_size = instance.source:barSize();
    if bar_size == "t1" then
        return "t";
    elseif string.sub(bar_size, 1, 1) == "m" then
        local minutes = tonumber(string.sub(bar_size, 2));
        return tostring(minutes * 60);
    elseif string.sub(bar_size, 1, 1) == "H" then
        local minutes = 60 * tonumber(string.sub(bar_size, 2));
        return tostring(minutes * 60);
    elseif string.sub(bar_size, 1, 1) == "D" then
        return "D";
    elseif string.sub(bar_size, 1, 1) == "W" then
        return "D";
    elseif string.sub(bar_size, 1, 1) == "M" then
        return "M";
    end
    return "0";
end
function Timeframe:IsIntraday()
    local bar_size = instance.source:barSize();
    if bar_size == "t1" then
        return true;
    elseif string.sub(bar_size, 1, 1) == "m" then
        return true;
    elseif string.sub(bar_size, 1, 1) == "H" then
        return true;
    end
    return false;
end
function Timeframe:Interval()
    local bar_size = instance.source:barSize();
    if bar_size == "t1" then
        return "0";
    elseif string.sub(bar_size, 1, 1) == "m" then
        return tonumber(string.sub(bar_size, 2));
    elseif string.sub(bar_size, 1, 1) == "H" then
        return tonumber(string.sub(bar_size, 2));
    elseif string.sub(bar_size, 1, 1) == "D" then
        return "1";
    elseif string.sub(bar_size, 1, 1) == "W" then
        return "1";
    elseif string.sub(bar_size, 1, 1) == "M" then
        return "1";
    end
    return "0";
end
function Timeframe:InSeconds(timeframe, source)
    if timeframe == nil then
        return nil;
    elseif timeframe == "t" then
        return 1;
    end
    local suffix = string.sub(timeframe, -1);
    if suffix == "S" then
        return tonumber(string.sub(timeframe, 1, -2));
    elseif suffix == "D" then
        if timeframe == "D" then
            return 86400;
        end
        return tonumber(string.sub(timeframe, 1, -2)) * 86400;
    elseif suffix == "W" then
        if timeframe == "W" then
            return 604800;
        end
        return tonumber(string.sub(timeframe, 1, -2)) * 604800;
    elseif suffix == "M" then
        if timeframe == "M" then
            return 86400 * 30;
        end
        return tonumber(string.sub(timeframe, 1, -2)) * 86400 * 30;
    elseif suffix == "H" then
        return tonumber(string.sub(timeframe, 1, -2)) * 3600;
    end
    local minutes = tonumber(timeframe);
    if minutes == nil then
        return nil;
    end
    return minutes * 60;
end
function Timeframe:FromSeconds(seconds)
    if seconds == nil or seconds <= 0 then
        return nil;
    end
    seconds = math.floor(seconds);
    if seconds % 2592000 == 0 then
        return string.format("%.0f", seconds / 2592000) .. "M";
    elseif seconds % 604800 == 0 then
        return string.format("%.0f", seconds / 604800) .. "W";
    elseif seconds % 86400 == 0 then
        return string.format("%.0f", seconds / 86400) .. "D";
    elseif seconds % 60 == 0 then
        return string.format("%.0f", seconds / 60);
    end
    return string.format("%.0f", seconds) .. "S";
end
function Timeframe:GetBarSize(timeframe)
    if timeframe == "M" or timeframe == "1M" then
        return "M1";
    elseif timeframe == "W" or timeframe == "1W" then
        return "W1";
    elseif timeframe == "D" or timeframe == "1D" then
        return "D1";
    elseif timeframe == "t" then
        return "t1";
    end
    local minutes = tonumber(timeframe);
    if minutes == nil and timeframe ~= nil then
        local suffix = string.sub(timeframe, -1);
        local count = tonumber(string.sub(timeframe, 1, -2));
        if suffix == "H" and count ~= nil then
            minutes = count * 60;
        elseif suffix == "D" and count ~= nil and count > 0 then
            -- FromSeconds emits "2D"; FXTS2 has D1 not D2. Change() applies the multiplier.
            return "D1";
        elseif suffix == "W" and count ~= nil and count > 0 then
            return "W1";
        elseif suffix == "M" and count ~= nil and count > 0 then
            return "M1";
        end
    end
    if minutes == 1 then
        return "m1";
    elseif minutes == 5 then
        return "m5";
    elseif minutes == 15 then
        return "m15";
    elseif minutes == 30 then
        return "m30";
    elseif minutes == 60 then
        return "h1";
    elseif minutes == 120 then
        return "h2";
    elseif minutes == 180 then
        return "h3";
    elseif minutes == 240 then
        return "h4";
    elseif minutes == 360 then
        return "h6";
    elseif minutes == 480 then
        return "h8";
    end
    return nil;
end
function Timeframe:Change(timeframe, source, period)
    if period <= 0 then
        return false;
    end
    local barSize = Timeframe:GetBarSize(timeframe);
    if barSize == nil then
        return false;
    end
    tradingWeekOffset = core.host:execute("getTradingWeekOffset");
    tradingDayOffset = core.host:execute("getTradingDayOffset");
    local currentDate = core.getcandle(barSize, source:date(period), tradingDayOffset, tradingWeekOffset);
    local prevDate = core.getcandle(barSize, source:date(period - 1), tradingDayOffset, tradingWeekOffset);
    local seconds = Timeframe:InSeconds(timeframe);
    -- source:date is OLE days; bucket multi-day/week/month strings ("2D", "2W") by day count.
    if seconds ~= nil and seconds > 86400 then
        local days = seconds / 86400;
        return math.floor(currentDate / days) ~= math.floor(prevDate / days);
    end
    return currentDate ~= prevDate;
end