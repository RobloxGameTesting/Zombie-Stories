local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")
local SaintNickRig = {}

local list = { "RootJoint", "Neck", "Right Shoulder", "Left Shoulder", "Right Hip", "Left Hip" }

local names = { Head = "Neck" }
local states = {}
local steppedConnection

local function rot(value: number?, value2: number?, value3: number?): CFrame -- 16 equivalent calls inferred from this helper
	return CFrame.Angles(math.rad(value or 0), math.rad(value2 or 0), math.rad(value3 or 0))
end

local function smooth(p, p2, p3): number -- 11 equivalent calls inferred from this helper
	local clamped = math.clamp((p3 - p) / (p2 - p), 0, 1)
	return clamped * clamped * (3 - clamped * 2)
end

local clips = {}

local function raised(degrees, degrees2)
	local v = math.rad(degrees2)
	local y = (1 - math.cos(math.rad(degrees))) * 0.2
	return CFrame.new(math.sin(math.max(0, v)) * 0.5, y, 0) * CFrame.Angles(0, 0, -v) * rot(degrees) -- inferred equivalent call
end

clips.Greet = {
	Length = 2.9,
	Pose = function(p: number)
		local product = smooth(0, 0.14, p) * (1 - smooth(0.14, 0.34, p)) -- inferred equivalent call
		local product2 = smooth(0.12, 0.5, p) * (1 - smooth(2.4, 2.85, p)) -- inferred equivalent call
		local product3 = smooth(0.34, 0.5, p) * (1 - smooth(0.5, 0.72, p)) -- inferred equivalent call
		local product4 = smooth(0.42, 0.7, p) * (1 - smooth(2.1, 2.45, p)) -- inferred equivalent call

		local product5 = math.sin((p - 0.42) * 9.5) * product4
		local product6 = math.sin(p * 17) * 1.6 * product2
		return {
			RootJoint = rot(-3 * product2 + 2 * product + product6, nil, (2 - 1.5 * product5) * product2), -- inferred equivalent call
			Neck = rot(4 * product2 - product6, nil, (-5 + 2 * product5) * product2), -- inferred equivalent call
			["Right Shoulder"] = raised(168 * product2 - 14 * product + 7 * product3, (20 + 15 * product5) * product2),
			["Left Shoulder"] = rot(9 * product2 - product6 * 2, nil, -7 * product2), -- inferred equivalent call
		}
	end,
}

clips.Toss = {
	Length = 1.6,
	Pose = function(p)
		local smoothed = smooth(0, 0.42, p) -- inferred equivalent call
		local smoothed2 = smooth(0.52, 0.78, p) -- inferred equivalent call
		local remaining = 1 - smooth(1.15, 1.6, p) -- inferred equivalent call
		local value = (205 * smoothed - 165 * smoothed2) * remaining
		return {
			RootJoint = rot((9 * smoothed - 24 * smoothed2) * remaining, (16 * smoothed - 34 * smoothed2) * remaining), -- inferred equivalent call
			Neck = rot((-10 * smoothed + 14 * smoothed2) * remaining, (-14 * smoothed + 26 * smoothed2) * remaining), -- inferred equivalent call
			["Right Shoulder"] = rot(value, nil, 12 * smoothed * remaining), -- inferred equivalent call
			["Left Shoulder"] = rot((-18 * smoothed + 30 * smoothed2) * remaining, nil, -14 * smoothed * remaining), -- inferred equivalent call
			["Right Hip"] = rot(-14 * smoothed2 * remaining), -- inferred equivalent call
			["Left Hip"] = rot(18 * smoothed2 * remaining), -- inferred equivalent call
		}
	end,
}

clips.Ride = {
	Length = math.huge,
	Pose = function(x)
		local sin = math.sin(x * 7)
		return {
			RootJoint = rot(sin * 1.5 + -4), -- inferred equivalent call
			Neck = rot(4 - sin), -- inferred equivalent call
			["Right Shoulder"] = rot(sin * 7 + 62, nil, -8), -- inferred equivalent call
			["Left Shoulder"] = rot(62 - sin * 7, nil, 8), -- inferred equivalent call
			["Right Hip"] = rot(82, nil, 6), -- inferred equivalent call
			["Left Hip"] = rot(82, nil, -6), -- inferred equivalent call
		}
	end,
}

local function joints(instance)
	local motor6DsByName = {}
	for _, motor6D in instance:GetDescendants() do
		if motor6D:IsA("Motor6D") then
			local name = names[motor6D.Name] or motor6D.Name
			if table.find(list, name) then
				motor6DsByName[name] = motor6D
			end
		end
	end
	return motor6DsByName
end

local function step()
	local now = os.clock()
	for k, state in states do
		local v = if state.Clock then state.Clock() else now - state.Start
		local remaining = if state.StopAt then 1 - (now - state.StopAt) / 0.18 else 1
		if not k.Parent or v >= state.Clip.Length or remaining <= 0 then
			states[k] = nil
			for _, joint in state.Joints do
				joint.Transform = CFrame.identity
			end
		else
			local alpha = math.min(remaining, v / 0.18, (state.Clip.Length - v) / 0.18)
			local identities = state.Clip.Pose(v)
			for k2, joint in state.Joints do
				local identity = identities[k2] or CFrame.identity
				local rotation = joint.C0.Rotation
				joint.Transform = joint.Transform:Lerp(rotation:Inverse() * identity * rotation, alpha)
			end
		end
	end
	if next(states) == nil then
		steppedConnection:Disconnect()
		steppedConnection = nil
	end
end

function SaintNickRig.Find(): Instance?
	local importantNPCLocations = Workspace:FindFirstChild("ImportantNPCLocations")
	return importantNPCLocations and importantNPCLocations:FindFirstChild("SaintNick")
end

function SaintNickRig.Play(key, key2, clock)
	local clip = clips[key2]
	if not clip or not key then
		return function() end
	end
	local state = { Clip = clip, Start = os.clock(), Clock = clock, Joints = joints(key) }
	states[key] = state
	if not steppedConnection then
		steppedConnection = RunService.Stepped:Connect(step)
	end
	return function()
		state.StopAt = state.StopAt or os.clock()
	end
end

SaintNickRig.Clips = clips
return SaintNickRig