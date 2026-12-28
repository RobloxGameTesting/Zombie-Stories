local CameraHandler = {}

local SpecialParts = workspace:WaitForChild("SpecialParts")
local CameraParts = SpecialParts:WaitForChild("CameraParts")

local TweenService = game:GetService("TweenService")

local flag = false
local tween

local function getBaseFov(menuZoom): number -- 3 equivalent calls inferred from this helper
	return if flag then 42 else tonumber(menuZoom) or 50
end

CameraHandler.CycleCamera = true
CameraHandler.cameraIndex = math.random(1, #CameraParts:GetChildren())
CameraHandler.CameraTween = TweenService:Create(
	workspace.CurrentCamera,
	TweenInfo.new(2, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
	{ CFrame = CFrame.new(0, 0, -3) }
)

function CameraHandler.WarmShot(cameraPart)
	if not workspace.StreamingEnabled or not cameraPart then
		return
	end
	local localPlayer = game:GetService("Players").LocalPlayer
	task.spawn(function()
		local success, result = pcall(localPlayer.RequestStreamAroundAsync, localPlayer, cameraPart.Position, 3)
		if not success then
			warn("[LobbyStreaming] Could not warm camera", result)
		end
	end)
end

function CameraHandler.PauseCycle()
	if CameraHandler.CycleCamera then
		CameraHandler.CycleCamera = false
	end
	if CameraHandler.CameraTween then
		CameraHandler.CameraTween:Pause()
	end
	if _G.NoLobby then
		script.Parent.Parent.UIElements.IconBackground.Visible = false
	end
end

function CameraHandler.SetMenuZoom(p, menuZoom)
	flag = p == true
	if tween then
		tween:Cancel()
	end
	tween = TweenService:Create(
		workspace.CurrentCamera,
		TweenInfo.new(0.35, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
		{ FieldOfView = getBaseFov(menuZoom) } -- inferred equivalent call
	)
	tween:Play()
end

function CameraHandler.Init(instance)
	local elapsed = 0
	local completed

	local flag = false

	local tweenInfo = TweenInfo.new(2, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
	local tweenInfo2 = TweenInfo.new(40, Enum.EasingStyle.Linear, Enum.EasingDirection.Out)

	local flag2 = false

	local camera = workspace:WaitForChild("Camera")
	if CameraHandler.CycleCamera then
		CameraHandler.WarmShot(CameraParts[CameraHandler.cameraIndex])
	end
	camera.FieldOfView = getBaseFov(nil) -- inferred equivalent call

	task.defer(function()
		while script.Parent do
			if _G.NoLobby then
				if CameraHandler.CycleCamera then
					script.Parent.Parent.UIElements.IconBackground.Visible = true
				end
				task.wait()
			else
				instance.Visible = CameraHandler.CycleCamera
				if CameraHandler.CycleCamera then
					if not flag2 then
						flag2 = true
						camera.FieldOfView = getBaseFov(nil) -- inferred equivalent call
						camera.CFrame = CameraParts[CameraHandler.cameraIndex].CFrame
						CameraHandler.CameraTween = TweenService:Create(camera, tweenInfo2, {
							CFrame = CameraParts[CameraHandler.cameraIndex].CFrame * CFrame.new(0, 0, -3),
						})
						CameraHandler.CameraTween:Play()
					end
				else
					flag2 = false
				end
				if completed then
					completed = false
					elapsed = 0
				else
					elapsed += task.wait()
				end

				if elapsed >= 30 and not flag then
					flag = true
					if CameraHandler.CycleCamera then
						CameraHandler.WarmShot(CameraParts[CameraHandler.cameraIndex % #CameraParts:GetChildren() + 1])
					end
					local tween = TweenService:Create(instance, tweenInfo, { BackgroundTransparency = 0 })
					local completedConnection
					completedConnection = tween.Completed:Connect(function()
						flag2 = false
						CameraHandler.CameraTween:Pause()
						CameraHandler.cameraIndex = CameraHandler.cameraIndex % #CameraParts:GetChildren() + 1
						completedConnection:Disconnect()
						completedConnection = nil
						flag = false
						completed = true
						tween:Cancel()
						tween = nil
						if CameraHandler.CycleCamera then
							local tween2 = TweenService:Create(instance, tweenInfo, { BackgroundTransparency = 1 })
							tween2:Play()
						else
							instance.BackgroundTransparency = 1
						end
					end)
					tween:Play()
				end
			end
		end
		instance.BackgroundTransparency = 1
	end)
end

return CameraHandler