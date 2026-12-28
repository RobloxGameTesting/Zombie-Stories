local MeleeCaster = {}

local function lerp(min_dist, max_dist, t) -- 1 equivalent call inferred from this helper
	return min_dist * (1 - t) + max_dist * t
end

local CurrentCamera = workspace.CurrentCamera

local RaycastUtil = require(script.Parent.Parent.Parent.Parent.Parent:WaitForChild("Utils"):WaitForChild("RaycastUtil"))
local LocalPlayerController = require("../../../LocalPlayerController")

function MeleeCaster:StartCast(options, object, state)
	local v = options
	local raysbeforedelay = options.raysbeforedelay or 4
	local num_rays = options.num_rays or raysbeforedelay * 5
	local delaytime = options.delaytime or 0
	local max_dist = options.max_dist or 9
	local min_dist = options.min_dist or 7
	local direction = options.direction or 1
	local degrees = (options.yaw or 70) * direction
	local degrees2 = (options.pitch or 0) * direction
	local num_times = options.num_times or 1
	local multi_data = options.multi_data

	local count = 0

	state.TimesHitEnemy.IgnoreTable = {}

	local ignoreTable = state.TimesHitEnemy.IgnoreTable

	local castId = state.CastId
	local v2 = 1
	if not state.DoingHeavy and state.SwingRPMScaling then
		local config = state.Config
		local swingStart = state.DoingHeavy and config.HeavySwingStart or config.SwingStart
		local swingEnd = state.DoingHeavy and config.HeavySwingEnd or config.SwingEnd
		local delayPerShot = state.DoingHeavy and config.HeavyDelayPerShot or config.DelayPerShot

		local delayPerShot2 = if delayPerShot == 0 then 1 else delayPerShot
		v2 = delayPerShot2 / (swingStart + swingEnd)
	end

	local head = game.Players.LocalPlayer.Character.Head

	for i = 1, num_times do
		if multi_data then
			options = setmetatable(multi_data[i], v)
			raysbeforedelay = options.raysbeforedelay or 4
			num_rays = options.num_rays or raysbeforedelay * 5
			delaytime = options.delaytime or 0
			max_dist = options.max_dist or 9
			min_dist = options.min_dist or 7
			direction = options.direction or 1
			degrees = (options.yaw or 70) * direction
			degrees2 = (options.pitch or 0) * direction
			local _num_times = options.num_times
		end

		for j = 1, num_rays do
			if not state or not state.IsEquipped or state.CastId ~= castId then
				break
			end

			local ratio = j * math.rad(degrees) / num_rays
			local ratio2 = j * math.rad(degrees2) / num_rays

			local ry = ratio - math.rad(degrees / 2)
			local rx = ratio2 - math.rad(degrees2 / 2)

			local z = lerp( -- inferred equivalent call
				min_dist,
				max_dist,
				(j - 1) / (num_rays / 2 - 1) * (num_rays - j) / (num_rays - num_rays / 2)
			)

			local cframe
			if LocalPlayerController.ThirdPerson then
				cframe = CFrame.lookAt(head.Position, head.Position + RaycastUtil.GetCenterDirection())
			else
				cframe = CurrentCamera.CFrame
			end
			local position = cframe.Position

			local product = cframe.LookVector * Vector3.new(1, 0, 1)
			if (options.flat or v.flat) and product.Magnitude > 0.01 then
				cframe = CFrame.lookAt(position, position + product)
			end

			local product2 = (cframe * CFrame.Angles(rx, ry, 0)).LookVector.Unit * z

			local standardCast
			while true do
				standardCast = RaycastUtil.StandardCast(
					position,
					product2,
					if #ignoreTable > 0 then ignoreTable else nil
				)

				if not standardCast or not string.find(standardCast.Instance.Name, "HITBOX_ARMOR") then
					break
				end
				local parent = standardCast.Instance.Parent
				if not (state.Config.Penetration >= (parent:GetAttribute("ArmorLevel") or 1)) then
					break
				end

				table.insert(ignoreTable, parent)
			end

			local part
			if workspace:GetAttribute("DebugMelee") then
				part = Instance.new("Part")
				part.Anchored = true
				part.CanCollide = false
				part.CanQuery = false
				part.CastShadow = false
				part.BrickColor = not standardCast and BrickColor.new("New Yeller") or BrickColor.new("Really red")
				part.Material = Enum.Material.ForceField
				part.Size = Vector3.new(0.2, 0.2, z)
				part.CFrame = CFrame.new(position - Vector3.yAxis, position + product2) * CFrame.new(0, 0, -z / 2)
				game.Debris:AddItem(part, 3)
				part.Parent = workspace.Ignore
			end

			if standardCast then
				object:Fire(position, standardCast, state, part)
			end

			count += 1

			if raysbeforedelay <= count then
				count = 0

				task.wait(delaytime * v2 / (state.MeleeSwingSpeed or 1))
			end
		end
		state.TimesHitEnemy = {}
		direction *= -1
		degrees *= direction
		degrees2 *= direction
	end
end

return MeleeCaster