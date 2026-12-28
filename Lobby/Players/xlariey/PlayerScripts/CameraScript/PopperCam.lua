local PopperCam = {}

local classNames = {
	"Humanoid",
	"VehicleSeat",
	"SkateboardPlatform",
}

local Players = game:GetService("Players")

local currentCamera
local cameraSubjectChangedConnection

local charactersByPlayer = {}
local connectedParts = {}

local v = 0
local lastDistance = 0
local found = false

local newCFrame = CFrame.new

local abs = math.abs

local function OnCameraSubjectChanged()
	connectedParts = {}

	local cameraSubject = currentCamera.CameraSubject
	if cameraSubject then
		found = false
		for _, className in pairs(classNames) do
			if cameraSubject:IsA(className) then
				found = true
				break
			end
		end

		if cameraSubject:IsA("VehicleSeat") then
			connectedParts = cameraSubject:GetConnectedParts(true)
		end
	end
end

local function OnCharacterAdded(player, character) -- 2 equivalent calls inferred from this helper
	charactersByPlayer[player] = character
end

local function OnPlayersChildAdded(player)
	if player:IsA("Player") then
		player.CharacterAdded:connect(function(character)
			OnCharacterAdded(player, character) -- inferred equivalent call
		end)
		if player.Character then
			OnCharacterAdded(player, player.Character) -- inferred equivalent call
		end
	end
end

local function OnPlayersChildRemoved(player)
	if player:IsA("Player") then
		charactersByPlayer[player] = nil
	end
end

local function OnWorkspaceChanged(kind: string) -- 1 equivalent call inferred from this helper
	if kind == "CurrentCamera" then
		local currentCamera2 = workspace.CurrentCamera
		if currentCamera2 then
			currentCamera = currentCamera2

			if cameraSubjectChangedConnection then
				cameraSubjectChangedConnection:disconnect()
			end

			cameraSubjectChangedConnection = currentCamera:GetPropertyChangedSignal("CameraSubject")
				:connect(OnCameraSubjectChanged)
			OnCameraSubjectChanged()
		end
	end
end

function PopperCam:Update(object)
	if found then
		local cframe = currentCamera.CFrame
		local p = currentCamera.Focus.p

		local list = {}
		for _, character in pairs(charactersByPlayer) do
			list[#list + 1] = character
		end
		for i = 1, #connectedParts do
			list[#list + 1] = connectedParts[i]
		end

		local largestCutoffDistance = currentCamera:GetLargestCutoffDistance(list)

		local distance = (cframe.p - p).Magnitude
		if abs(distance - lastDistance) > 0.001 then
			v = 0
		end

		local currentLargestCutoffDistance = largestCutoffDistance
		if currentLargestCutoffDistance < v then
			currentLargestCutoffDistance = v
		end

		if currentLargestCutoffDistance > 0 then
			currentCamera.CFrame = cframe + cframe.lookVector * currentLargestCutoffDistance
			v = currentLargestCutoffDistance - 0.3
			if v < 0 then
				v = 0
			end
		end

		lastDistance = distance

		if object and object:GetShiftLock() and not object:IsInFirstPerson() and object:GetCameraActualZoom() < 1 then
			local lastSubjectPosition = object.lastSubjectPosition
			if lastSubjectPosition then
				currentCamera.Focus = newCFrame(lastSubjectPosition)
				currentCamera.CFrame = newCFrame(
					lastSubjectPosition - 0.5 * object:GetCameraLook(),
					lastSubjectPosition
				)
			end
		end
	end
end

workspace.Changed:connect(OnWorkspaceChanged)
OnWorkspaceChanged("CurrentCamera") -- inferred equivalent call

Players.ChildRemoved:connect(OnPlayersChildRemoved)
Players.ChildAdded:connect(OnPlayersChildAdded)
for _, player in pairs(Players:GetPlayers()) do
	OnPlayersChildAdded(player)
end

return PopperCam