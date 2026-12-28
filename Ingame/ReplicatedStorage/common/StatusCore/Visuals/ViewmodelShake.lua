local RunService = game:GetService("RunService")

local ViewmodelShake = {}

local dict = {}
local maxValue = 0
local sum = 0
local v = math.random() * 100
local renderSteppedConnection
local viewmodel

local WeaponController

local function currentWeapon() -- 1 equivalent call inferred from this helper
	if WeaponController == nil then
		local success, WeaponController2 = pcall(
			require,
			game.ReplicatedStorage.common.ZS_Framework.Modules.Controllers.WeaponController
		)
		WeaponController = if success then WeaponController2 else false
	end
	return WeaponController and WeaponController:GetCurrentWeapon()
end

local function setOffset(viewmodel2, cframe: CFrame?) -- 2 equivalent calls inferred from this helper
	if viewmodel and viewmodel ~= viewmodel2 and viewmodel.Offsets then
		viewmodel:RemoveOffset("StatusShake")
	end
	viewmodel = if cframe then viewmodel2 else nil
	if viewmodel2 and viewmodel2.Offsets then
		if cframe then
			viewmodel2:ApplyOffset("StatusShake", cframe)
		else
			viewmodel2:RemoveOffset("StatusShake")
		end
	end
end

local function stop() -- 1 equivalent call inferred from this helper
	if renderSteppedConnection then
		renderSteppedConnection:Disconnect()
		renderSteppedConnection = nil
	end
	sum = 0
	setOffset(nil) -- inferred equivalent call
end

local function step(dt: number)
	local currentWeapon2 = currentWeapon() -- inferred equivalent call
	local product = maxValue * (currentWeapon2 and currentWeapon2.Aiming and 0.35 or 1)
	sum += (product - sum) * math.min(dt * 10, 1)

	if maxValue == 0 and sum < 0.01 then
		stop() -- inferred equivalent call
		return
	end

	local viewmodel = currentWeapon2 and currentWeapon2.Viewmodel
	if not viewmodel or not viewmodel.Model then
		setOffset(nil) -- inferred equivalent call
		return
	end

	local x = os.clock() * 22
	local v2 = sum * 0.02 * 2
	local v3 = sum * 0.020943951023931952 * 2
	setOffset(
		viewmodel,
		CFrame.new(math.noise(x, v) * v2, math.noise(x, v + 10) * v2, 0) * CFrame.Angles(
			math.noise(x, v + 20) * v3,
			math.noise(x, v + 30) * v3,
			math.noise(x, v + 40) * v3
		)
	)
end

function ViewmodelShake.set(key: string, value: number)
	if RunService:IsServer() then
		return
	end
	dict[key] = if value > 0 then math.clamp(value, 0, 1) else nil
	maxValue = 0
	for _, value2 in dict do
		maxValue = math.max(maxValue, value2)
	end
	if maxValue > 0 and not renderSteppedConnection then
		renderSteppedConnection = RunService.RenderStepped:Connect(step)
	end
end

return ViewmodelShake