local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

local HeatmapColor = require(script.Parent.HeatmapColor)

local HeatmapRenderer = {}

local LocalPlayer = Players.LocalPlayer
local currentZsHeatmapViz
local count = 0
local id
local list = {}
local count2 = 0
local meta

local heatmapVoxel = Instance.new("Part")
heatmapVoxel.Name = "HeatmapVoxel"
heatmapVoxel.Anchored = true
heatmapVoxel.CanCollide = false
heatmapVoxel.CanQuery = false
heatmapVoxel.CanTouch = false
heatmapVoxel.CastShadow = false
heatmapVoxel.Locked = true
heatmapVoxel.Archivable = true
heatmapVoxel.Material = Enum.Material.Neon
heatmapVoxel.TopSurface = Enum.SurfaceType.Smooth
heatmapVoxel.BottomSurface = Enum.SurfaceType.Smooth

local function isFiniteNumber(value): boolean -- 8 equivalent calls inferred from this helper
	return type(value) == "number" and value == value and math.abs(value) ~= math.huge
end

local function destroyVisualization() -- 1 equivalent call inferred from this helper
	if currentZsHeatmapViz then
		currentZsHeatmapViz:Destroy()
		currentZsHeatmapViz = nil
	end

	local currentCamera = workspace.CurrentCamera
	local ZS_HeatmapViz = currentCamera and currentCamera:FindFirstChild("ZS_HeatmapViz")
	if ZS_HeatmapViz then
		ZS_HeatmapViz:Destroy()
	end
end

function HeatmapRenderer.Clear()
	count += 1
	id = nil
	list = {}
	count2 = 0
	meta = nil
	destroyVisualization() -- inferred equivalent call
end

local function colorForValue(value: number, min: number, max: number) -- 1 equivalent call inferred from this helper
	return HeatmapColor.ForValue(value, min, max)
end

local function buildVisualization(list, props, p: number)
	local currentCamera = workspace.CurrentCamera
	if not currentCamera or p ~= count then
		return
	end

	local cellXZ = tonumber(props.CellXZ)
	local cellY = tonumber(props.CellY)
	local min = tonumber(props.Min)
	local max = tonumber(props.Max)
	if
		not isFiniteNumber(cellXZ) -- inferred equivalent call
		or not isFiniteNumber(cellY) -- inferred equivalent call
		or not isFiniteNumber(min) -- inferred equivalent call
		or not isFiniteNumber(max) -- inferred equivalent call
		or cellXZ <= 0
		or cellY <= 0
	then
		return
	end

	if tonumber(props.Count) == 0 then
		return
	end

	local zsHeatmapViz = Instance.new("Folder")
	zsHeatmapViz.Name = "ZS_HeatmapViz"
	zsHeatmapViz.Archivable = false
	zsHeatmapViz.Parent = currentCamera
	currentZsHeatmapViz = zsHeatmapViz

	local count3 = 0
	for i = 1, #list do
		local item = list[i]
		local data = item and item.Data
		if type(data) == "table" then
			for j = 1, #data - 3, 4 do
				if p ~= count or not zsHeatmapViz.Parent then
					zsHeatmapViz:Destroy()
					return
				end

				local value = data[j]
				local value2 = data[j + 1]
				local value3 = data[j + 2]
				local value4 = data[j + 3]
				if
					not isFiniteNumber(value) -- inferred equivalent call
					or not isFiniteNumber(value2) -- inferred equivalent call
					or not isFiniteNumber(value3) -- inferred equivalent call
					or not isFiniteNumber(value4) -- inferred equivalent call
					or value4 < 0
				then
					continue
				end

				local color, transparency = colorForValue(value4, min, max) -- inferred equivalent call
				local heatmapVoxelClone = heatmapVoxel:Clone()
				heatmapVoxelClone.Name = item.Seat and "SeatVoxel" or "MoveVoxel"
				heatmapVoxelClone.Archivable = false
				heatmapVoxelClone.Size = Vector3.new(cellXZ * 0.9, cellY * 0.9, cellXZ * 0.9)
				heatmapVoxelClone.CFrame = CFrame.new(
					(value + 0.5) * cellXZ,
					(value2 + 0.5) * cellY,
					(value3 + 0.5) * cellXZ
				)
				heatmapVoxelClone.Color = color
				if item.Seat and props.Layer == "both" then
					heatmapVoxelClone.Material = Enum.Material.SmoothPlastic
					heatmapVoxelClone.Transparency = math.min(transparency + 0.1, 0.9)
				else
					heatmapVoxelClone.Transparency = transparency
				end
				heatmapVoxelClone.Parent = zsHeatmapViz

				count3 += 1
				if count3 % 250 == 0 then
					RunService.Heartbeat:Wait()
				end
			end
		end
	end
end

function HeatmapRenderer.Handle(data)
	if type(data) ~= "table" or type(data.Id) ~= "string" then
		return
	end

	local seq = tonumber(data.Seq)
	local total = tonumber(data.Total)
	if not seq or not total or seq < 1 or total < seq or total > 100 then
		return
	end

	if seq == 1 then
		if type(data.Meta) ~= "table" then
			return
		end
		HeatmapRenderer.Clear()
		id = data.Id
		meta = data.Meta
	elseif data.Id ~= id then
		return
	end

	if data.Id ~= id or list[seq] then
		return
	end
	list[seq] = data
	count2 += 1

	if count2 ~= total then
		return
	end
	for i = 1, total do
		if not list[i] then
			return
		end
	end

	local v = list
	local previousMeta = meta
	local v2 = count
	list = {}
	count2 = 0
	meta = nil
	task.spawn(buildVisualization, v, previousMeta, v2)
end

LocalPlayer.CharacterAdded:Connect(HeatmapRenderer.Clear)
workspace:GetPropertyChangedSignal("CurrentCamera"):Connect(HeatmapRenderer.Clear)

return HeatmapRenderer