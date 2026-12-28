local RunService = game:GetService("RunService")
local HttpService = game:GetService("HttpService")

return function(priority, callback)
	assert(type(priority) == "number", "Bad priority")
	assert(type(callback) == "function", "Bad callback")

	local name = HttpService:GenerateGUID(false) .. "_onRenderStepFrame"
	local flag = false

	RunService:BindToRenderStep(name, priority, function()
		if not flag then
			RunService:UnbindFromRenderStep(name)
			callback()
		end
	end)

	return function()
		if not flag then
			RunService:UnbindFromRenderStep(name)
			flag = true
		end
	end
end