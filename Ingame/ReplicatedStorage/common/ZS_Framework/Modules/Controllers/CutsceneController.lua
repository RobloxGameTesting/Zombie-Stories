local RunService = game:GetService("RunService")
local common = game.ReplicatedStorage.common
local parent = script.Parent
local redEvents = game.ReplicatedStorage.common.RedEvents

local CameraController = require(parent.CameraController)
local HUDController = require(parent.HUDController)
local Visibility = require(parent.HealthBarController.Visibility)
local WeaponController = require(parent.WeaponController)
local LocalPlayerController = require(parent.LocalPlayerController)

local CutsceneEvent = require(redEvents.General.CutsceneEvent)
local lastMode = "Cinematic"
local v = false
local head

local CutsceneController = {}

function CutsceneController:SetCutsceneMode(mode: string)
	if v and mode == "FirstPerson" and mode ~= lastMode then
		setupFirstPersonCutscene()
	end
	lastMode = mode
end

function CutsceneController:SetCutsceneEnabled(enabled: boolean)
	Visibility.SetCutscene("Controller", enabled)

	game.Players.LocalPlayer:SetAttribute("InCutscene", if enabled then true else nil)
	CameraController:SetEnabled(not enabled)
	WeaponController:SetWeaponsEnabled(not enabled)
	HUDController:SetVisible(not enabled)
	LocalPlayerController:SetMovementEnabled(not enabled)
	if lastMode == "FirstPerson" then
		if enabled then
			setupFirstPersonCutscene()
		else
			RunService:UnbindFromRenderStep("FirstPersonCutscene")
		end
	end
	v = enabled
end

function setupFirstPersonCutscene()
	RunService:BindToRenderStep("FirstPersonCutscene", Enum.RenderPriority.Camera.Value, function()
		if head then
			workspace.CurrentCamera.CFrame = head.CFrame
		end
	end)
end

CutsceneEvent:SetClientListener(function(data)
	if data then
		if data.Type == "SetCutsceneEnabled" then
			CutsceneController:SetCutsceneEnabled(data.Enabled)
		elseif data.Type == "SetCutsceneMode" then
			CutsceneController:SetCutsceneMode(data.Mode)
		end
	end
end)

local LocalPlayer = game.Players.LocalPlayer
local Character = LocalPlayer.Character
local function characterAdded(character) -- 1 equivalent call inferred from this helper
	head = character:WaitForChild("Head", 1000)
end
if Character then
	task.defer(function()
		characterAdded(Character) -- inferred equivalent call
	end)
end
LocalPlayer.CharacterAdded:Connect(characterAdded)

return CutsceneController