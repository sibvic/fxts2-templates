function CreateStochastic(source, high, low, length)
    local stoch = {};
    stoch.Source = source;
    stoch.High = high;
    stoch.Low = low;
    stoch.Length = length;
    function stoch:get(period)
        if period == nil or self.Length == nil or self.Length < 1 then
            return nil;
        end
        local from = period - self.Length + 1;
        if from < self.Source:first() or from < self.High:first() or from < self.Low:first() then
            return nil;
        end
        local lowest = mathex.min(self.Low, core.rangeTo(period, self.Length));
        local highest = mathex.max(self.High, core.rangeTo(period, self.Length));
        local src = self.Source:tick(period);
        if lowest == nil or highest == nil or src == nil then
            return nil;
        end
        if highest == lowest then
            return 100;
        end
        return 100 * (src - lowest) / (highest - lowest);
    end
    return stoch;
end