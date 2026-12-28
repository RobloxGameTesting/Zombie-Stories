local loaded = require(script.Parent.loader).load(script)

local ThrottledFunction = loaded("ThrottledFunction")

local function throttle(value, callback, p)
	assert(type(value) == "number", "timeoutInSeconds is not a number")
	assert(type(callback) == "function", "func is not a function")

	local throttledFunction = ThrottledFunction.new(value, callback, p)

	return function(...)
		throttledFunction:Call(...)
	end
end

return throttle