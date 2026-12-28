return setmetatable({}, {
	__index = function(self, key: string)
		return function(value: number?): TweenInfo
			return TweenInfo.new(value or 0, Enum.EasingStyle[key])
		end
	end,
})