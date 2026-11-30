Session = {};

function Session:IsFirstBarRegular(source, period)
    if period <= 0 then
        return false;
    end
    tradingWeekOffset = core.host:execute("getTradingWeekOffset");
    tradingDayOffset = core.host:execute("getTradingDayOffset");
    local currentDate = core.getcandle("D1", source:date(period), tradingDayOffset, tradingWeekOffset);
    local prevDate = core.getcandle("D1", source:date(period - 1), tradingDayOffset, tradingWeekOffset);
    return currentDate ~= prevDate;
end
function Session:IsLastBarRegular(source, period)
    if period <= 0 then
        return false;
    end
    tradingWeekOffset = core.host:execute("getTradingWeekOffset");
    tradingDayOffset = core.host:execute("getTradingDayOffset");
    local _, dayEnd = core.getcandle("D1", source:date(period), tradingDayOffset, tradingWeekOffset);
    local _, barEnd = core.getcandle(source:barSize(), source:date(period), tradingDayOffset, tradingWeekOffset);
    return dayEnd == barEnd;
end
-- Chart bars exist only while the instrument is quoting. There is no separate pre/post session.
function Session:IsMarket(source, period)
    return true;
end
function Session:IsPreMarket(source, period)
    return false;
end
function Session:IsPostMarket(source, period)
    return false;
end
function Session:IsFirstBar(source, period)
    return Session:IsFirstBarRegular(source, period);
end
function Session:IsLastBar(source, period)
    return Session:IsLastBarRegular(source, period);
end