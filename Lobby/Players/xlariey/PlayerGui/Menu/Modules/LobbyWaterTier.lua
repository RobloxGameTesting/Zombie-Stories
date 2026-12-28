local GuiService = game:GetService("GuiService")
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local LobbyWaterPolicy = require(script.Parent:WaitForChild("LobbyWaterPolicy"))

local LobbyWaterTier = {}

local LocalPlayer = Players.LocalPlayer
local Terrain = workspace.Terrain
local initialized = false
local waterPart
local localTransparencyModifier
local castShadow
local terrainCleared = LocalPlayer:GetAttribute("LobbyTerrainWaterCleared") == true
local fpsDowngraded = false
local count = 0
local connections = {}
local thread
local thread2
local flag = false
local flag2 = false

local function cancelThread(thread) -- 5 equivalent calls inferred from this helper
	if thread and coroutine.status(thread) ~= "dead" then
		task.cancel(thread)
	end
end

local function setPartHidden(partHidden) -- 6 equivalent calls inferred from this helper
	if not waterPart or not waterPart.Parent then
		return
	end
	waterPart.LocalTransparencyModifier = if partHidden then 1 else localTransparencyModifier
	waterPart.CastShadow = not partHidden and castShadow
end

local function resolveTarget()
	local resolved, v = LobbyWaterPolicy.Resolve({
		override = workspace:GetAttribute("LobbyWaterTierOverride"),
		qualityTiersEnabled = workspace:GetAttribute("LobbyQualityTiers") == true,
		requestedTier = LocalPlayer:GetAttribute("QualityTier"),
		touchEnabled = UserInputService.TouchEnabled,
		keyboardEnabled = UserInputService.KeyboardEnabled,
		tenFootInterface = GuiService:IsTenFootInterface(),
		consoleTier = "Medium",
		cpuLoad = LocalPlayer:GetAttribute("ClientCPULoad"),
	})
	if v and fpsDowngraded then
		return "Part", true
	end
	return resolved, v
end

local function waitForTerrain(p): boolean
	local endTime = os.clock() + 10
	repeat
		if not initialized or p ~= count then
			return false
		end
		if Terrain:CountCells() > 0 then
			return true
		end
		task.wait(0.1)
	until os.clock() >= endTime
	return Terrain:CountCells() > 0
end

local function clearTerrainWater() -- 2 equivalent calls inferred from this helper
	local success, result = pcall(function()
		Terrain:Clear()
	end)
	if not success and not flag2 then
		flag2 = true
		warn("[LobbyWaterTier] Could not clear terrain; keeping terrain water: " .. tostring(result))
	end
	return success
end

local function startReclearWatchdog() -- 1 equivalent call inferred from this helper
	cancelThread(thread) -- inferred equivalent call
	thread = task.spawn(function()
		for _ = 1, 20 do
			task.wait(0.5)
			if not initialized then
				return
			end
			if Terrain:CountCells() > 0 and not clearTerrainWater() then -- inferred equivalent call
				terrainCleared = false
				LocalPlayer:SetAttribute("LobbyTerrainWaterCleared", false)
				setPartHidden(true) -- inferred equivalent call
				return
			end
		end

		thread = nil
	end)
end

local function hideTerrainWater(p)
	setPartHidden(false) -- inferred equivalent call
	if terrainCleared then
		return
	end
	if not waitForTerrain(p) or p ~= count then
		return
	elseif clearTerrainWater() then -- inferred equivalent call
		terrainCleared = true
		LocalPlayer:SetAttribute("LobbyTerrainWaterCleared", true)
		startReclearWatchdog() -- inferred equivalent call
	else
		setPartHidden(true) -- inferred equivalent call
	end
end

local function showTerrainWater(p) -- 1 equivalent call inferred from this helper
	setPartHidden(false) -- inferred equivalent call

	if terrainCleared then
		return
	end

	if waitForTerrain(p) and p == count then
		setPartHidden(true) -- inferred equivalent call
	end
end

local fn

local function startFrameTimeConfirm() -- 1 equivalent call inferred from this helper
	if thread2 then
		return
	end
	thread2 = task.spawn(function()
		local frameConfirm = LobbyWaterPolicy.NewFrameConfirm(3, 30)
		while initialized do
			local target, v = resolveTarget()
			if target ~= "Terrain" or not v then
				thread2 = nil
				return
			end
			local sample, v2 = frameConfirm:Sample(RunService.RenderStepped:Wait())
			if sample then
				thread2 = nil
				if v2 then
					fpsDowngraded = true
					fn()
				end
				return
			end
		end
		thread2 = nil
	end)
end

local function apply(p)
	if not initialized or p ~= count or not waterPart then
		return
	end

	local target, v = resolveTarget()
	if target == "Part" then
		cancelThread(thread2) -- inferred equivalent call
		thread2 = nil
		hideTerrainWater(p)
	else
		showTerrainWater(p) -- inferred equivalent call

		if v and not terrainCleared then
			startFrameTimeConfirm() -- inferred equivalent call
		else
			cancelThread(thread2) -- inferred equivalent call
			thread2 = nil
		end
	end
end

fn = function()
	count += 1

	task.spawn(apply, count)
end

function LobbyWaterTier:_apply()
	fn()
end

function LobbyWaterTier:Init()
	if initialized then
		fn()
		return
	end
	initialized = true

	table.insert(connections, LocalPlayer:GetAttributeChangedSignal("QualityTier"):Connect(fn))
	table.insert(connections, LocalPlayer:GetAttributeChangedSignal("ClientCPULoad"):Connect(fn))
	table.insert(connections, workspace:GetAttributeChangedSignal("LobbyQualityTiers"):Connect(fn))
	table.insert(connections, workspace:GetAttributeChangedSignal("LobbyWaterTierOverride"):Connect(fn))

	task.spawn(function()
		local specialParts = workspace:WaitForChild("SpecialParts", 10)
		local water = specialParts and specialParts:WaitForChild("Water", 10)
		if not water or not water:IsA("BasePart") then
			if not flag then
				flag = true
				warn("[LobbyWaterTier] SpecialParts.Water is missing; keeping terrain water")
			end
			return
		end
		if not initialized then
			return
		end
		waterPart = water
		localTransparencyModifier = waterPart.LocalTransparencyModifier
		castShadow = waterPart.CastShadow
		fn()
	end)
end

function LobbyWaterTier:GetState()
	local target, automatic = resolveTarget()
	return {
		initialized = initialized,
		target = target,
		automatic = automatic,
		terrainCleared = terrainCleared,
		fpsDowngraded = fpsDowngraded,
		waterPart = waterPart,
	}
end

function LobbyWaterTier:Destroy()
	if not initialized then
		return
	end
	initialized = false
	count += 1
	for _, connection in connections do
		connection:Disconnect()
	end
	table.clear(connections)
	cancelThread(thread) -- inferred equivalent call
	cancelThread(thread2) -- inferred equivalent call
	thread = nil
	thread2 = nil
	setPartHidden(false) -- inferred equivalent call
end

return LobbyWaterTier