Str = {};
function Str:NewVar(value)
    local var = {};
    var.items = {};
    var.items[0] = value;
    function var:Get(period)
        if period < 0 then
            return nil;
        end
        return self.items[period];
    end
    function var:Set(period, value)
        self.items[period] = value;
    end
    return var;
end
function Str:Clear()
end
function Str:doFormat(pattern, values)
    local tokens = core.parseCsv(pattern, ",");
    local value = values[tonumber(tokens[0])];
    if value == nil then
        return "";
    end
    if tokens[1] == "number" then
        if tokens[2] == "percent" then
            return tostring(math.floor(value + 0.5)) .. "%";
        end
        if tokens[2] ~= nil and tokens[2] ~= "" then
            return Str:ToString(value, tokens[2]);
        end
    end
    return tostring(value);
end
function Str:Format(pattern, value0, value1, value2, value3, value4, value5, value6, value7, value8, value9)
    local values = {};
    values[0] = value0;
    values[1] = value1;
    values[2] = value2;
    values[3] = value3;
    values[4] = value4;
    values[5] = value5;
    values[6] = value6;
    values[7] = value7;
    values[8] = value8;
    values[9] = value9;

    local tokens = core.parseCsv(pattern, "{");
    local result = "";
    for i, token in ipairs(tokens) do
        local subtokens, c = core.parseCsv(token, "}");
        if c == 1 then
            result = result .. token;
        else
            result = result .. Str:doFormat(subtokens[0], values) .. subtokens[1];
        end
    end
    return result;
end
function Str:ToString(value, pattern)
    if value == nil then
        return "";
    end
    if pattern == nil then
        return tostring(value);
    end
    if pattern == "percent" then
        return win32.formatNumber(value, false, 2);
    end
    if pattern == "mintick" then
        return win32.formatNumber(value, false, instance.source:getDisplayPrecision());
    end
    if pattern == "volume" then
        return win32.formatNumber(value, false, 0);
    end
    if pattern == "$" then
        return "$" .. win32.formatNumber(value, false, 2);
    end
    local luaPattern = "";
    local waitNumber = false;
    local afterDot = false;
    local digits = 0;
    for i = 1, #pattern do
        local char = string.sub(pattern, i, i);
        if not waitNumber then
            if char == "#" then
                waitNumber = true;
                afterDot = false;
                luaPattern = luaPattern .. "%";
            else
                luaPattern = luaPattern .. char;
            end
        else
            if char == "." then
                luaPattern = luaPattern .. ".";
                afterDot = true;
            elseif char == "#" or (afterDot and char == "0") then
                digits = digits + 1;
            else
                luaPattern = luaPattern .. digits .. "f";
                waitNumber = false;
                afterDot = false;
                digits = 0;
            end
        end
    end
    if waitNumber then
        luaPattern = luaPattern .. digits .. "f";
        waitNumber = false;
        digits = 0;
    end
    
    return string.format(luaPattern, value);
end
function Str:Length(str)
    if str == nil then
        return 0;
    end
    return string.len(str);
end
function Str:Repeat(str, count)
    if str == nil or count == nil or count < 0 then
        return nil;
    end
    return string.rep(str, count);
end
function Str:ReplaceAll(str, from, to)
    if str == nil then
        return nil;
    end
    return string.gsub(str, from, to);
end
function Str:Replace(str, from, to, occurrence)
    if str == nil then
        return nil;
    end
    occurrence = occurrence or 0;
    if occurrence < 0 or from == nil or from == "" then
        return str;
    end
    to = to or "";
    local searchFrom = 1;
    local pos = nil;
    for i = 0, occurrence do
        pos = string.find(str, from, searchFrom, true);
        if pos == nil then
            return str;
        end
        searchFrom = pos + 1;
    end
    return string.sub(str, 1, pos - 1) .. to .. string.sub(str, pos + #from);
end
function Str:Upper(str)
    if str == nil then
        return nil;
    end
    return string.upper(str);
end
function Str:Lower(str)
    if str == nil then
        return nil;
    end
    return string.lower(str);
end
function Str:Substring(str, begin_pos, end_pos)
    if str == nil or begin_pos == nil then
        return nil;
    end
    if begin_pos < 0 then
        begin_pos = 0;
    end
    if end_pos == nil then
        return string.sub(str, begin_pos + 1);
    end
    if end_pos < 0 then
        end_pos = 0;
    end
    return string.sub(str, begin_pos + 1, end_pos);
end
function Str:StartsWith(str, item)
    if str == nil then
        return nil;
    end
    return string.find(str, item) == 1;
end
function Str:Split(str, separator)
    if str == nil then
        return nil;
    end
    local items, c = core.parseCsv(str, separator);
    local arr = Array:NewString(0);
    for i = 0, c - 1 do
        arr:Push(items[i]);
    end
    return arr;
end
function SafeSetString(str, period, value)
    if str == nil then
        return;
    end
    str:Set(period, value);
end
function SafeGetString(str, period)
    if str == nil then
        return;
    end
    return str:Get(period);
end