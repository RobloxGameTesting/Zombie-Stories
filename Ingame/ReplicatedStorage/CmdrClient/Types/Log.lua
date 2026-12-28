return function(registry)
	local RunService = game:GetService("RunService")

	if RunService:IsClient() then
		registry:RegisterHook("AfterRun", function(_) end)
		return
	end

	local ServerScriptService = game:GetService("ServerScriptService")
	local ReplicatedStorage = game:GetService("ReplicatedStorage")

	local cmdrShared = ReplicatedStorage.common:WaitForChild("CmdrShared")

	local PermissionsHandler = require(cmdrShared:WaitForChild("PermissionsHandler"))
	local LoggingService = require(ServerScriptService.common.ZS_Server.Services.LoggingService)

	registry:RegisterHook("AfterRun", function(context)
		if not PermissionsHandler:CanRun(context.Executor, context.Name) then
			return
		end

		LoggingService.LogCommand(context)
	end)
end