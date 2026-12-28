local ChunkReceiver = {}

local v = {
	Players = game:GetService("Players"),
	ReplicatedStorage = game:GetService("ReplicatedStorage"),
}

local sharedResources = v.ReplicatedStorage.common:WaitForChild("SharedResources")

local localPlayer = v.Players.LocalPlayer
local playerGui = localPlayer:WaitForChild("PlayerGui")

local replicationTarget = playerGui:WaitForChild("ReplicationTarget")

local client = require("@game/ReplicatedStorage/common/RedEvents/NPC/ChunkReceived"):Client()

require(game.ReplicatedStorage.common:WaitForChild("HUDService"))

local done

local function HandleReplication(child)
	local numberOfDescendants = child:WaitForChild("NumberOfDescendants", 30)
	if not numberOfDescendants then
		warn("[ChunkReceiver] Timed out waiting for NumberOfDescendants on: " .. child.Name)
		child:Destroy()
		return
	end
	local value = numberOfDescendants.Value

	local startTime = workspace:GetServerTimeNow()
	while value > #child:GetDescendants() do
		child.DescendantAdded:Wait()
		if workspace:GetServerTimeNow() - startTime > 30 then
			warn(
				"[ChunkReceiver] Timed out waiting for descendants on: " .. child.Name .. " (got "
					.. #child:GetDescendants() .. "/" .. value .. ")"
			)
			child:Destroy()
			return
		end
	end

	local function isJoint(instance): boolean
		return instance:IsA("Weld") or instance:IsA("Motor6D")
	end

	for _, model in child:QueryDescendants("Model") do
		local thePrimaryPart = model:WaitForChild("ThePrimaryPart", 30)
		if not thePrimaryPart then
			warn("[ChunkReceiver] Timed out waiting for ThePrimaryPart on model: " .. model.Name)
			child:Destroy()
			return
		end
		model.PrimaryPart = thePrimaryPart.Value
		thePrimaryPart:Destroy()
	end
	for _, instance in child:QueryDescendants("Weld, Motor6D") do
		if instance.Name ~= "NULL" and instance.Name ~= "Grip" and (instance.Part0 == nil or instance.Part1 == nil) then
			local startTime2 = workspace:GetServerTimeNow()
			while instance.Part1 == nil or instance.Part0 == nil do
				task.wait()
				if workspace:GetServerTimeNow() - startTime2 > 30 then
					warn("[ChunkReceiver] Timed out waiting for joint parts on: " .. instance:GetFullName())
					child:Destroy()
					return
				end
			end
		end
	end

	local clone = child:Clone()

	local toParent = clone:WaitForChild("ToParent", 30)
	if not toParent then
		warn("[ChunkReceiver] Timed out waiting for ToParent on clone: " .. clone.Name)
		clone:Destroy()
		return
	end

	local value2 = toParent.Value

	toParent:Destroy()

	clone.Parent = value2

	client:Fire(child)
end

function ChunkReceiver.Main()
	if done then return end
	done = true

	local children = replicationTarget:GetChildren()

	for _, child in pairs(children) do
		HandleReplication(child)
	end

	replicationTarget.ChildAdded:Connect(HandleReplication)
end

return ChunkReceiver