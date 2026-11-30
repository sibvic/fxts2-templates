Array = {};
function Array:Enum(array)
    if array == nil then
        return {};
    end
    return array:ToEnum();
end
function Array:Clear(array)
    if array == nil then
        return;
    end
    array:Clear();
end
function Array:Copy(array)
    if array == nil then
        return;
    end
    return array:Copy();
end
function Array:Concat(id1, id2)
    if id1 == nil then
        return id2;
    end
    if id2 == nil then
        return id1;
    end
    local count = id2:Size();
    for i = 0, count - 1 do
        id1:Push(id2:Get(i));
    end
    return id1;
end
function Array:Sort(array, ascending)
    if array == nil then
        return;
    end
    return array:Sort(ascending);
end
function Array:Get(array, index)
    if array == nil then
        return;
    end
    return array:Get(index);
end
function Array:Join(array, separator)
    if array == nil then
        return;
    end
    return array:Join(separator);
end
function Array:Reverse(array)
    if array == nil then
        return;
    end
    return array:Reverse();
end
function Array:Remove(array, index)
    if array == nil then
        return;
    end
    return array:Remove(index);
end
function Array:Sum(array)
    if array == nil or array:Size() == 0 then
        return;
    end
    local sum = array:Get(0);
    for i = 1, array:Size() - 1 do
        local v = array:Get(i);
        if (sum == nil) then
            sum = v;
        elseif (v ~= nil) then
            sum = sum + v;
        end
    end
    return sum;
end
function Array:Avg(array)
    if array == nil or array:Size() == 0 then
        return;
    end
    return Array:Sum(array) / array:Size();
end
function Array:Max(array)
    if array == nil or array:Size() == 0 then
        return;
    end
    local maxVal = array:Get(0);
    for i = 1, array:Size() - 1 do
        local val = array:Get(i);
        if maxVal == nil or (val ~= nil and maxVal < val) then
            maxVal = val;
        end
    end
    return maxVal;
end
function Array:Min(array)
    if array == nil or array:Size() == 0 then
        return;
    end
    local minVal = array:Get(0);
    for i = 1, array:Size() - 1 do
        local val = array:Get(i);
        if minVal == nil or (val ~= nil and minVal > val) then
            minVal = val;
        end
    end
    return minVal;
end
function Array:Pop(array)
    if array == nil or array:Size() == 0 then
        return nil;
    end
    return array:Pop();
end
function Array:Set(array, index, value)
    if array == nil then
        return;
    end
    array:Set(index, value);
end
function Array:Fill(array, value, from, to)
    if array == nil then
        return;
    end
    array:Fill(value, from, to);
end
function Array:IndexOf(array, value)
    if array == nil then
        return -1;
    end
    return array:IndexOf(value);
end
function Array:Includes(array, value)
    if array == nil then
        return nil;
    end
    return array:Includes(value);
end
function Array:Median(array)
    if array == nil then
        return nil;
    end
    return array:Median();
end
function Array:PercentileLinearInterpolation(array, percentage)
    if array == nil or percentage == nil then
        return nil;
    end
    local size = array:Size();
    if size == nil or size == 0 then
        return nil;
    end
    local items = {};
    local count = 0;
    for i = 0, size - 1 do
        local value = array:Get(i);
        if value ~= nil then
            count = count + 1;
            items[count] = value;
        end
    end
    if count == 0 then
        return nil;
    end
    table.sort(items);
    if count == 1 or percentage <= 0 then
        return items[1];
    end
    if percentage >= 100 then
        return items[count];
    end
    local rank = (percentage / 100.0) * (count - 1);
    local lower = math.floor(rank);
    local upper = math.ceil(rank);
    if lower < 0 then
        lower = 0;
    end
    if upper > count - 1 then
        upper = count - 1;
    end
    if lower == upper then
        return items[lower + 1];
    end
    local weight = rank - lower;
    return items[lower + 1] + weight * (items[upper + 1] - items[lower + 1]);
end
function Array:First(array, value)
    if array == nil then
        return nil;
    end
    return array:First(value);
end
function Array:Last(array, value)
    if array == nil then
        return nil;
    end
    return array:Last(value);
end
function Array:Stdev(array)
    if array == nil or array:Size() == 0 then
        return nil;
    end
    return array:Stdev();
end
function Array:New(size, initialValue)
    local newArray = {};
    newArray.arr = {};
    if size ~= nil then
        newArray.size = size;
        for i = 1, size, 1 do
            newArray.arr[i] = initialValue;
        end
    else
        newArray.size = 0;
    end
    function newArray:ToEnum() return self.arr end
    function newArray:Push(item) self.size = self.size + 1; self.arr[#self.arr + 1] = item; return self; end
    function newArray:Get(index)
        if index == nil then 
            return nil; 
        end 
        if index < 0 then
            return self.arr[self:Size() + index]; 
        end
        return self.arr[index + 1]; 
    end
    function newArray:Set(index, value) self.arr[index + 1] = value; end
    function newArray:Max() return Array:Max(self); end
    function newArray:Min() return Array:Min(self); end
    function newArray:Size() return self.size; end
    function newArray:Clear()
        self.arr = {};
        self.size = 0;
    end
    function newArray:Pop()
        local lastVal = self.arr[self.size];
        table.remove(self.arr, self.size);
        self.size = self.size - 1;
        return lastVal;
    end
    function newArray:Fill(value, from, to)
        if to == nil then
            to = self.size - 1;
        end
        for i = from, to, 1 do
            self.arr[i + 1] = value;
        end
    end
    function newArray:IndexOf(value)
        for i, v in ipairs(self.arr) do
            if v == value then
                return i;
            end
        end
        return -1;
    end
    function newArray:Includes(value)
        for i, v in ipairs(self.arr) do
            if v == value then
                return true;
            end
        end
        return false;
    end
    function newArray:Sort(ascending)
        if ascending then
            table.sort(self.arr, function(a, b)
                return a < b;
            end);
        else
            table.sort(self.arr, function(a, b)
                return a > b;
            end);
        end
    end
    function newArray:Sum()
        local sum = 0;
        for i, v in ipairs(self.arr) do
            sum = sum + v;
        end
        return sum;
    end
    function newArray:Median()
        local items = {};
        for i, v in ipairs(self.arr) do
            items[i] = v;
        end
        table.sort(items);
        local center = self.size / 2;
        if self.size % 2 == 1 then
            return items[center];
        else
            return (items[center] + items[center + 1]) / 2;
        end
    end
    function newArray:Stdev()
        local avg = Array:Avg(self);
        local sum = 0;
        for i, v in ipairs(self.arr) do
            sum = sum + (v - avg)^2;
        end
        return math.sqrt(sum / self.size);
    end
    function newArray:First()
        if self.size == 0 then
            return;
        end
        return self.arr[1];
    end
    function newArray:Last()
        if self.size == 0 then
            return;
        end
        return self.arr[self.size];
    end
    function newArray:Copy()
        local arrayCopy = Array:New(self.size, nil);
        for i = 1, self.size, 1 do
            arrayCopy.arr[i] = self.arr[i];
        end
        return arrayCopy;
    end
    function newArray:Reverse()
        local half = math.floor(self.size / 2);
        for i = 1, half, 1 do
            local swapped = self.arr[self.size - i + 1];
            self.arr[self.size - i + 1] = self.arr[i];
            self.arr[i] = swapped;
        end
    end
    function newArray:Unshift(value)
        local nextValue = value;
        for i = 1, self.size, 1 do
            local current = self.arr[i];
            self.arr[i] = nextValue;
            nextValue = current;
        end
        self.arr[self.size + 1] = nextValue;
        self.size = self.size + 1;
    end
    function newArray:Join(separator)
        if self.size == 0 then
            return "";
        end
        local str = tostring(self.arr[1]);
        for i = 2, self.size, 1 do
            if self.arr[i] ~= nil then
                str = str .. separator .. tostring(self.arr[i]);
            end
        end
        return str;
    end
    function newArray:Shift()
        local value = self.arr[1];
        table.remove(self.arr, 1);
        self.size = self.size - 1;
        return value;
    end
    function newArray:Remove(index)
        local value = self.arr[index];
        table.remove(self.arr, index);
        self.size = self.size - 1;
        return value;
    end
    function newArray:Slice(from, to)
        local slice = {};
        slice.Parent = self;
        slice.From = from;
        slice.To = to;
        function slice:Get(index)
            return self.Parent:Get(index + self.From);
        end
        function slice:Size()
            return self.To - self.From;
        end
        function slice:Max()
            return Array:Max(self);
        end
        function slice:Min()
            return Array:Min(self);
        end
        function slice:ToEnum()
            local arrCopy = {};
            for i = 0, self:Size() - 1, 1 do
                arrCopy[#arrCopy + 1] = self:Get(i);
            end
            return arrCopy;
        end
        return slice;
    end
    return newArray;
end
function Array:NewLine(size, initialValue)
    return Array:New(size, initialValue);
end
function Array:NewInt(size, initialValue)
    return Array:New(size, initialValue);
end
function Array:NewFloat(size, initialValue)
    return Array:New(size, initialValue);
end
function Array:NewLabel(size, initialValue)
    return Array:New(size, initialValue);
end
function Array:NewString(size, initialValue)
    return Array:New(size, initialValue);
end
function Array:NewBox(size, initialValue)
    return Array:New(size, initialValue);
end
function Array:NewBool(size, initialValue)
    return Array:New(size, initialValue);
end
function Array:NewColor(size, initialValue)
    return Array:New(size, initialValue);
end
function Array:Size(arr)
    if arr == nil then
        return nil;
    end
    return arr:Size();
end
function Array:Push(arr, val)
    if arr == nil then
        return nil;
    end
    return arr:Push(val);
end
function Array:SortIndices(arr, order)
    local n = Array:Size(arr)
    local idx = {}
    for i = 0, n - 1 do
        idx[#idx + 1] = i
    end
    table.sort(idx, function(ia, ib)
        local va = Array:Get(arr, ia)
        local vb = Array:Get(arr, ib)
        if order == "descending" then
            return va > vb
        end
        return va < vb
    end)
    local out = Array:New(n, 0)
    for i = 1, n do
        Array:Set(out, i - 1, idx[i])
    end
    return out
end
