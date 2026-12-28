local parentModule = require(script.Parent)

local function CreateScriptableCamera()
	local scriptableCamera = parentModule()

	function scriptableCamera:Update() end

	return scriptableCamera
end

return CreateScriptableCamera