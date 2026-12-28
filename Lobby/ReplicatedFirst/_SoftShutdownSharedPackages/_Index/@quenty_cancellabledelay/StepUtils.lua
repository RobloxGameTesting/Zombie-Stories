local HttpService = game:GetService("HttpService")
local RunService = game:GetService("RunService")

local StepUtils = {}

function StepUtils.bindToRenderStep(callback)
	return StepUtils.bindToSignal(RunService.RenderStepped, callback)
end

function StepUtils.bindToSignal(renderStepped, callback)
	if typeof(renderStepped) ~= "RBXScriptSignal" then
		error("signal must be of type RBXScriptSignal")
	end
	if type(callback) ~= "function" then
		error(("update must be of type function, got %q"):format(type(callback)))
	end

	local connection
	local function disconnect() -- 1 equivalent call inferred from this helper
		if connection then
			connection:Disconnect()
			connection = nil
		end
	end

	return function(...)
		if connection and connection.Connected then
			return
		end

		if not callback(...) then
			return
		end

		if connection and connection.Connected then
			return
		end

		local args = { ... }

		connection = renderStepped:Connect(function()
			if not callback(unpack(args)) then
				disconnect() -- inferred equivalent call
			end
		end)
	end, disconnect
end

function StepUtils.onceAtRenderPriority(priority, func)
	assert(type(priority) == "number", "Bad priority")
	assert(type(func) == "function", "Bad func")

	local name = ("StepUtils.onceAtPriority_%s"):format(HttpService:GenerateGUID(false))

	local function cleanup() -- 1 equivalent call inferred from this helper
		RunService:UnbindFromRenderStep(name)
	end

	RunService:BindToRenderStep(name, priority, function()
		cleanup() -- inferred equivalent call
		func()
	end)

	return cleanup
end

function StepUtils.onceAtStepped(func)
	return StepUtils.onceAtEvent(RunService.Stepped, func)
end

function StepUtils.onceAtRenderStepped(func)
	return StepUtils.onceAtEvent(RunService.RenderStepped, func)
end

function StepUtils.onceAtEvent(stepped, func)
	assert(type(func) == "function", "Bad func")

	local connection
	local function cleanup() -- 1 equivalent call inferred from this helper
		if connection then
			connection:Disconnect()
			connection = nil
		end
	end

	connection = stepped:Connect(function(...)
		cleanup() -- inferred equivalent call
		func(...)
	end)

	return cleanup
end

return StepUtils