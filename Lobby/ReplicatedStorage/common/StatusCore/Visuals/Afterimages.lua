local Afterimages = {}

local numberRange = NumberRange.new(1 / 30, 0.125)

local nameSet = { ["Left Arm"] = true, ["Right Arm"] = true }
local cframe = CFrame.new(0, -10000, 0)

local currentModel
local currentAfterimages
local list = {}
local flag = false
local ghosts = {}
local cframes = {}

local WeaponController, FakeArmUtil
local random = Random.new()

local function modules() -- 1 equivalent call inferred from this helper
	if WeaponController == nil then
		local zsFrameworkModules = game.ReplicatedStorage.common.ZS_Framework.Modules
		local success, WeaponController2 = pcall(require, zsFrameworkModules.Controllers.WeaponController)
		local success2, FakeArmUtil2 = pcall(require, zsFrameworkModules.Classes.Viewmodel.ViewmodelUtils.FakeArmUtil)
		WeaponController = if success then WeaponController2 else false
		FakeArmUtil = if success2 then FakeArmUtil2 else false
	end
end

local function destroy() -- 3 equivalent calls inferred from this helper
	if currentAfterimages then
		currentAfterimages:Destroy()
		currentAfterimages = nil
	end
	table.clear(list)
	currentModel = nil
	flag = false
end

local function cloneGhost(source)
	local clone = source:Clone()
	if not clone then
		return nil
	end
	for _, descendant in clone:GetDescendants() do
		if
			not descendant:IsA("DataModelMesh")
			and not descendant:IsA("SurfaceAppearance")
			and not descendant:IsA("Decal")
		then
			descendant:Destroy()
		end
	end

	clone.Anchored = true
	clone.CanCollide = false
	clone.CanQuery = false
	clone.CanTouch = false
	clone.CastShadow = false
	clone.LocalTransparencyModifier = 0
	clone.CFrame = cframe
	clone.Parent = currentAfterimages
	return clone
end

local function addFeature(sources, pivot)
	local v = { Sources = {}, Pivot = pivot, Copies = {}, NextPose = 0 }
	for i = 1, 5 do
		local copy = { Ghosts = {}, Offset = Vector3.zero, Roll = 0, Visible = false }
		for _, source in sources do
			local ghost = cloneGhost(source)
			if ghost then
				table.insert(copy.Ghosts, ghost)
				if i == 1 then
					table.insert(v.Sources, source)
				end
			end
		end
		table.insert(v.Copies, copy)
	end
	if #v.Sources > 0 then
		table.insert(list, v)
	end
end

local function build(model)
	destroy() -- inferred equivalent call
	currentModel = model
	local afterimages = Instance.new("Folder")
	afterimages.Name = "Afterimages"
	afterimages.Parent = workspace:FindFirstChild("Ignore") or workspace
	currentAfterimages = afterimages

	local parts = {}
	for _, part in model:GetDescendants() do
		if part:IsA("BasePart") and part.Transparency < 1 and not nameSet[part.Name] then
			table.insert(parts, part)
		end
	end
	local keyParts = model:FindFirstChild("KeyParts")
	local handle = keyParts and keyParts:FindFirstChild("Handle")
	addFeature(parts, if handle and handle:IsA("BasePart") then handle else nil)

	local arms = FakeArmUtil and FakeArmUtil.Arms
	if arms then
		for _, pivot in { arms.Left, arms.Right } do
			if pivot and pivot.Parent then
				addFeature({ pivot }, pivot)
			end
		end
	end
end

local function pose(item, value: number)
	local clamped = math.clamp(value, 0, 1)
	local max = math.max(1, math.ceil(clamped * 5))
	local integer = if random:NextNumber() < 0.7 then random:NextInteger(1, max) else 0
	for i, copy in item.Copies do
		copy.Visible = i <= integer
		if copy.Visible then
			local v = if random:NextNumber() < 0.15 then 0.6 else 0.12
			local v2 = if random:NextNumber() < 0.2 then math.rad(45) else math.rad(15)
			local angle = random:NextNumber(0, 2 * math.pi)
			local product = v * clamped * random:NextNumber(0.3, 1)
			copy.Offset = Vector3.new(math.cos(angle) * product, math.sin(angle) * product, i * -0.03)
			copy.Roll = v2 * random:NextNumber(-1, 1)
		end
	end
end

local function stagger(now: number)
	for _, item in list do
		item.NextPose = now + random:NextNumber(0, 0.1)
		for _, copy in item.Copies do
			copy.Visible = false
		end
	end
end

local function pivotOf(item) -- 1 equivalent call inferred from this helper
	if item.Pivot and item.Pivot.Parent then
		return item.Pivot.Position
	end
	local sum = Vector3.zero
	for _, source in item.Sources do
		sum += source.Position
	end
	return sum / #item.Sources
end

local function follow(flag: boolean)
	local currentCameraCFrame = workspace.CurrentCamera.CFrame
	table.clear(ghosts)
	table.clear(cframes)
	for _, item in list do
		local pivot = pivotOf(item) -- inferred equivalent call
		for _, copy in item.Copies do
			local cframe2
			if flag and copy.Visible then
				cframe2 = CFrame.new(pivot + currentCameraCFrame:VectorToWorldSpace(copy.Offset))
					* CFrame.fromAxisAngle(currentCameraCFrame.LookVector, copy.Roll)
					* CFrame.new(-pivot)
			end

			for k, ghost in copy.Ghosts do
				local source = item.Sources[k]

				local flag2 = cframe2 ~= nil and source.LocalTransparencyModifier < 1
				table.insert(ghosts, ghost)
				table.insert(cframes, if flag2 then cframe2 * source.CFrame else cframe)
			end
		end
	end
	workspace:BulkMoveTo(ghosts, cframes, Enum.BulkMoveMode.FireCFrameChanged)
end

local function hide() -- 2 equivalent calls inferred from this helper
	if flag then
		flag = false
		follow(false)
	end
end

function Afterimages.update(flag2: boolean, value: number)
	if not flag2 then
		hide() -- inferred equivalent call
		return
	end
	modules() -- inferred equivalent call
	local currentWeapon = WeaponController and WeaponController:GetCurrentWeapon()
	if not currentWeapon or not currentWeapon.Config.GlitchViewmodel then
		destroy() -- inferred equivalent call
		return
	end
	local model = currentWeapon.Viewmodel and currentWeapon.Viewmodel.Model
	if not model or not model:IsDescendantOf(workspace) then
		hide() -- inferred equivalent call
		return
	end
	if model ~= currentModel then
		build(model)
	end
	local now = os.clock()
	if not flag then
		flag = true
		stagger(now)
	end
	for _, item in list do
		if now >= item.NextPose then
			item.NextPose = now + random:NextNumber(numberRange.Min, numberRange.Max)
			pose(item, value)
		end
	end
	follow(true)
end

function Afterimages.clear()
	destroy() -- inferred equivalent call
end

return Afterimages