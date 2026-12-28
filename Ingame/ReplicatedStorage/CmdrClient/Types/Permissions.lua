local cmdrShared = game.ReplicatedStorage.common:WaitForChild("CmdrShared")
local PermissionsHandler = require(cmdrShared:WaitForChild("PermissionsHandler"))

return function(registry)
	registry:RegisterHook("BeforeRun", function(context)
		if not PermissionsHandler:CanRunContext(context) then
			return "You don't have permission to run this command"
		end
	end)
end