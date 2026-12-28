-- 3 of 3 functions are the same as in fusion 0.4.0-dev1 (dphfox/Fusion, MIT) and take their names from there

local RunService = game:GetService("RunService")
local HttpService = game:GetService("HttpService")

local Package = script.Parent
local External = require(Package.External)

local RobloxExternal = {}

RobloxExternal.policies = { allowWebLinks = RunService:IsStudio() }

function RobloxExternal.doTaskImmediate(callback)
	task.spawn(callback)
end

function RobloxExternal.doTaskDeferred(callback)
	task.defer(callback)
end

function RobloxExternal.logErrorNonFatal(p: string)
	task.spawn(error, p, 0)
end

RobloxExternal.logWarn = warn

local function performUpdateStep()
	External.performUpdateStep(os.clock())
end

local stopSchedulerFunc
function RobloxExternal.startScheduler()
	if stopSchedulerFunc ~= nil then
		return
	end
	if RunService:IsClient() then
		local id = "FusionUpdateStep_" .. HttpService:GenerateGUID()
		RunService:BindToRenderStep(
			id,
			Enum.RenderPriority.First.Value,
			performUpdateStep
		)
		stopSchedulerFunc = function()
			RunService:UnbindFromRenderStep(id)
		end
	else
		local connection = RunService.Heartbeat:Connect(performUpdateStep)
		stopSchedulerFunc = function()
			connection:Disconnect()
		end
	end
end

function RobloxExternal.stopScheduler()
	if stopSchedulerFunc ~= nil then
		stopSchedulerFunc()
		stopSchedulerFunc = nil
	end
end

return RobloxExternal