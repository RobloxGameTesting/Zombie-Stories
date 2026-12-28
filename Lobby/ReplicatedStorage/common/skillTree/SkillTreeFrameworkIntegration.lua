local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local GamepadService = game:GetService("GamepadService")

local function new()
	local localPlayer = Players.LocalPlayer
	local _playerScripts = localPlayer:WaitForChild("PlayerScripts")
	local controllers = game:GetService("ReplicatedStorage").common.ZS_Framework.Modules.Controllers
	local CameraController = require(controllers.CameraController)
	local WeaponController = require(controllers.WeaponController)
	local LocalPlayerController = require(controllers.LocalPlayerController)

	local functions = {}

	function functions:onOpen()
		CameraController:SetEnabled(false)
		CameraController:SetMouseUnlocked("Skilltree", true)
		WeaponController:ForceUnequip(nil)
		WeaponController:DisableSwapping()
		LocalPlayerController:SetMovementEnabled(false)
		if UserInputService:GetGamepadConnected(Enum.UserInputType.Gamepad1) then
			GamepadService:EnableGamepadCursor(nil)
		end
	end

	function functions:onClose()
		LocalPlayerController:SetMovementEnabled(true)
		WeaponController:DisableSwapping(false)
		CameraController:SetEnabled(true)
		CameraController:SetMouseUnlocked("Skilltree", false)
	end

	return functions
end

return { new = new }