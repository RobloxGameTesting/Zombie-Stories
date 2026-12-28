local loaded = require(script.Parent.loader).load(script)

local Promise = loaded("Promise")

return function(duration)
	return Promise.new(function(resolve, _)
		task.delay(duration, function()
			resolve()
		end)
	end)
end