local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local StarterGui = game:GetService("StarterGui")
local Workspace = game:GetService("Workspace")
local Package = script.Parent.Parent
local LobbyWorldCharacterHider = require(Package.LobbyWorldCharacterHider)
local Stage = {}
local count = 0

local nameSet = {
	StaminaUI = true,
	TopbarStandard = true,
	TopbarStandardClipped = true,
	TopbarCentered = true,
	TopbarCenteredClipped = true,
}

function Stage.Take(props)
	count += 1
	local name = "XmasStage" .. count
	local currentCamera = Workspace.CurrentCamera
	local v = {
		Type = currentCamera.CameraType,
		Subject = currentCamera.CameraSubject,
		CFrame = currentCamera.CFrame,
		FieldOfView = currentCamera.FieldOfView,
	}
	local screenGuiSet = {}
	local flag = false
	local topbarEnabled

	local LobbyMenuAmbience = require(Package.LobbyMenuAmbience)
	LobbyMenuAmbience.SetSuppressed(name, true)

	local function hideScreens()
		for _, screenGui in Players.LocalPlayer.PlayerGui:GetChildren() do
			local v = nameSet[screenGui.Name] or props.HideUI and not table.find(props.Keep or {}, screenGui)
			if v and screenGui:IsA("ScreenGui") and screenGui.Enabled then
				screenGuiSet[screenGui] = true
				screenGui.Enabled = false
			end
		end
	end
	hideScreens()
	if props.HideUI then
		pcall(function()
			topbarEnabled = StarterGui:GetCore("TopbarEnabled")
			StarterGui:SetCore("TopbarEnabled", false)
		end)
	end

	if props.HidePlayers then
		LobbyWorldCharacterHider.SetHidden(name, true)
	end

	local elapsed = 0
	RunService:BindToRenderStep(name, Enum.RenderPriority.Last.Value, function(dt)
		elapsed += dt
		local currentCamera = Workspace.CurrentCamera
		hideScreens()
		local cframe, fieldOfView = props.Step(dt, elapsed)
		if flag or not cframe then
			return
		end
		currentCamera.CameraType = Enum.CameraType.Scriptable
		currentCamera.CFrame = cframe
		currentCamera.FieldOfView = fieldOfView or 60
	end)

	return function()
		if flag then
			return
		end
		flag = true
		RunService:UnbindFromRenderStep(name)
		LobbyWorldCharacterHider.SetHidden(name, false)
		for k in screenGuiSet do
			k.Enabled = true
		end
		if topbarEnabled ~= nil then
			pcall(StarterGui.SetCore, StarterGui, "TopbarEnabled", topbarEnabled)
		end
		LobbyMenuAmbience.SetSuppressed(name, false)
		local currentCamera = Workspace.CurrentCamera
		local cameraSubject = v.Subject
		if not cameraSubject or not cameraSubject.Parent then
			local character = Players.LocalPlayer.Character
			cameraSubject = character and character:FindFirstChildOfClass("Humanoid")
		end
		currentCamera.CameraSubject = cameraSubject
		currentCamera.CameraType = v.Type
		currentCamera.CFrame = v.CFrame
		currentCamera.FieldOfView = v.FieldOfView
	end
end

return Stage