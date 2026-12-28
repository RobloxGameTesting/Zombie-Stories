local Ignore = workspace:WaitForChild("Ignore")

local dict = {}
local _ = CFrame.new()

local v
local v2 = {}

local currentActiveViewmodel

local cframe = CFrame.new(0.588401794, -0.546500206, -4.0329895)

local PointRotationUtil = {}

function PointRotationUtil.NewWeapon(p)
	v = p

	if p and p.Model then
		dict[p] = dict[p] or {}
	end

	if p then
		v2 = dict[p] or {}
	end
end

function PointRotationUtil.SetActiveViewmodel(activeViewmodel)
	currentActiveViewmodel = activeViewmodel
	if activeViewmodel then
		dict[activeViewmodel] = dict[activeViewmodel] or {}
	end
end

function PointRotationUtil.GetViewmodelRotations(key)
	return dict[key] or {}
end

function PointRotationUtil.UpdateRotation(key, p: CFrame?, p2, p3)
	if currentActiveViewmodel then
		dict[currentActiveViewmodel] = dict[currentActiveViewmodel] or {}
		dict[currentActiveViewmodel][key] = { p or cframe, p2, p3 }
	else
		v2[key] = { p or cframe, p2, p3 }
	end
end

function PointRotationUtil.UpdateGlobalRotation(key, p: CFrame?, p2, p3)
	v2[key] = { p or cframe, p2, p3 }
end

function PointRotationUtil.GetRotation(key)
	if currentActiveViewmodel and dict[currentActiveViewmodel] then
		local entry = dict[currentActiveViewmodel][key]
		return entry and entry[2] or CFrame.new()
	end
	return v2[key] and v2[key][2] or CFrame.new()
end

local function null(x): boolean
	return x <= 0.0001 and x >= -0.0001
end

function PointRotationUtil.Update(_, model, flag, p, p2, p3, key)
	local v3 = key or v
	local v4
	local flag2 = false

	if key and dict[key] then
		v4 = dict[key]

		flag2 = true
	else
		if (v and v.Model) ~= model then
			return
		end
		v4 = v2
	end

	if not v3 or not v4 then
		return
	end

	local function ProcessRotation(key, list, dict)
		local barrel = v3.Barrel
		local aimpart = v3.Aimpart
		local aimOffset = v3.Config.AimOffset or CFrame.new()
		local item = list[3]
		if list[1] then
			local v
			if list[1] == "Barrel" then
				v = barrel
			elseif list[1] == "Aimpart" then
				v = aimpart
			else
				v = list[1]
			end

			if v then
				local v5 = if typeof(v) == "Instance" and v.Parent then v.CFrame else p2 * v

				if flag and not item and aimpart then
					v5 = v5:Lerp(aimpart.CFrame * aimOffset * p3, p.Position)
				end
				local localCFrame = v5:toObjectSpace(model.PrimaryPart.CFrame)
				v5 *= list[2]
				local cframe = v5:toWorldSpace(localCFrame)
				if (cframe.p - CFrame.new().Position).Magnitude < 0.001 then
					local axis, angle, v6 = cframe:ToAxisAngle()
					if math.abs(axis) < 0.001 and math.abs(angle) < 0.001 and math.abs(v6) < 0.001 then
						cframe = CFrame.new()
					end
				end
				model.PrimaryPart.CFrame = cframe
			else
				table.clear(dict[key])
				dict[key] = nil
			end
		else
			table.clear(dict[key])
			dict[key] = nil
		end
	end

	for k, list in v4 do
		ProcessRotation(k, list, v4)
	end

	if flag2 then
		for k, list in v2 do
			if not v4[k] then
				ProcessRotation(k, list, v2)
			end
		end
	end
end

return PointRotationUtil