function Init()
    indicator:name("PineScript MACD");
    indicator:description("PineScript version of MACD");
    indicator:requiredSource(core.Tick);
    indicator:type(core.Oscillator);

    indicator.parameters:addInteger("fastlen", "Fast Length", "", 12, 1, 10000);
    indicator.parameters:addInteger("slowlen", "Slow Length", "", 26, 1, 10000);
    indicator.parameters:addInteger("siglen", "Signal Length", "", 9, 1, 10000);

    indicator.parameters:addColor("macd_color", "MACD Color", "", core.colors().Blue);
    indicator.parameters:addInteger("macd_width", "MACD Width", "", 1, 1, 5);
    indicator.parameters:addInteger("macd_style", "MACD Style", "", core.LINE_SOLID);
    indicator.parameters:setFlag("macd_style", core.FLAG_LINE_STYLE);
    indicator.parameters:addColor("signal_color", "Signal Color", "", core.colors().Red);
    indicator.parameters:addInteger("signal_width", "Signal Width", "", 1, 1, 5);
    indicator.parameters:addInteger("signal_style", "Signal Style", "", core.LINE_SOLID);
    indicator.parameters:setFlag("signal_style", core.FLAG_LINE_STYLE);
    indicator.parameters:addColor("hist_color", "Histogram Color", "", core.colors().Gray);
    indicator.parameters:addInteger("hist_width", "Histogram Width", "", 1, 1, 5);
    indicator.parameters:addInteger("hist_style", "Histogram Style", "", core.LINE_SOLID);
    indicator.parameters:setFlag("hist_style", core.FLAG_LINE_STYLE);
end

local source;
local fastlen;
local slowlen;
local siglen;
local k;
local macdFirst;
local fastEma;
local slowEma;
local MACD;
local SIGNAL;
local HIST;

function Prepare(nameOnly)
    source = instance.source;
    fastlen = instance.parameters.fastlen;
    slowlen = instance.parameters.slowlen;
    siglen = instance.parameters.siglen;
    local name = string.format("%s(%s, %d, %d, %d)", profile:id(), source:name(), fastlen, slowlen, siglen);
    instance:name(name);
    if nameOnly then
        return;
    end

    k = 2.0 / (siglen + 1.0);
    fastEma = core.indicators:create("EMA", source, fastlen);
    slowEma = core.indicators:create("EMA", source, slowlen);
    macdFirst = math.max(fastEma.DATA:first(), slowEma.DATA:first());

    MACD = instance:addStream("MACD", core.Line, name .. ".MACD", "MACD", instance.parameters.macd_color, macdFirst);
    MACD:setWidth(instance.parameters.macd_width);
    MACD:setStyle(instance.parameters.macd_style);
    SIGNAL = instance:addStream("SIGNAL", core.Line, name .. ".SIGNAL", "SIGNAL", instance.parameters.signal_color, macdFirst);
    SIGNAL:setWidth(instance.parameters.signal_width);
    SIGNAL:setStyle(instance.parameters.signal_style);
    HIST = instance:addStream("HIST", core.Line, name .. ".HIST", "HIST", instance.parameters.hist_color, macdFirst);
    HIST:setWidth(instance.parameters.hist_width);
    HIST:setStyle(instance.parameters.hist_style);
end

function Update(period, mode)
    fastEma:update(mode);
    slowEma:update(mode);
    if period < macdFirst or not fastEma.DATA:hasData(period) or not slowEma.DATA:hasData(period) then
        return;
    end

    local macdValue = fastEma.DATA[period] - slowEma.DATA[period];
    MACD[period] = macdValue;
    if period > macdFirst and SIGNAL:hasData(period - 1) then
        SIGNAL[period] = k * macdValue + (1.0 - k) * SIGNAL[period - 1];
    else
        SIGNAL[period] = macdValue;
    end
    HIST[period] = MACD[period] - SIGNAL[period];
end
