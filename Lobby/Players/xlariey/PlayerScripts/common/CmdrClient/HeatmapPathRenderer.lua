local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

local HeatmapColor = require(script.Parent.HeatmapColor)

local HeatmapPathRenderer = {}

local LocalPlayer = Players.LocalPlayer
local currentZsHeatmapPathViz
local count = 0
local id
local list = {}
local count2 = 0
local meta

local function isFiniteNumber(value): boolean -- 4 equivalent calls inferred from this helper
	return type(value) == "number" and value == value and math.abs(value) ~= math.huge
end

local function destroyVisualization() -- 1 equivalent call inferred from this helper
	if currentZsHeatmapPathViz then
		currentZsHeatmapPathViz:Destroy()
		currentZsHeatmapPathViz = nil
	end
	local currentCamera = workspace.CurrentCamera
	local ZS_HeatmapPathViz = currentCamera and currentCamera:FindFirstChild("ZS_HeatmapPathViz")
	if ZS_HeatmapPathViz then
		ZS_HeatmapPathViz:Destroy()
	end
end

function HeatmapPathRenderer.Clear()
	count += 1
	id = nil
	list = {}
	count2 = 0
	meta = nil
	destroyVisualization() -- inferred equivalent call
end

local function newAdornment(parent, adornee) -- 1 equivalent call inferred from this helper
	local pathLines = Instance.new("WireframeHandleAdornment")
	pathLines.Name = "PathLines"
	pathLines.Adornee = adornee
	pathLines.AlwaysOnTop = false
	pathLines.Thickness = 2
	pathLines.Transparency = 0.15
	pathLines.AdornCullingMode = Enum.AdornCullingMode.Never
	pathLines.Parent = parent
	return pathLines
end

local function readPaths(item)
	if type(item) ~= "table" or type(item.Data) ~= "table" then
		return {}
	end
	local vectors = {}
	local data = item.Data
	local sum = 1
	while sum <= #data do
		local count = tonumber(data[sum])
		sum += 1
		if not count or count ~= math.floor(count) or count < 2 or count > 240 then
			return {}
		end
		local vectors2 = table.create(count)
		for i = 1, count do
			local x, value, z = data[sum], data[sum + 1], data[sum + 2]
			sum += 3

			if not isFiniteNumber(x) or not isFiniteNumber(value) or not isFiniteNumber(z) then -- inferred equivalent call
				return {}
			end

			vectors2[i] = Vector3.new(x, value + 0.5, z)
		end
		table.insert(vectors, vectors2)
	end
	return vectors
end

local function buildVisualization(list, p, p2: number)
	local currentCamera = workspace.CurrentCamera
	if not currentCamera or p2 ~= count or type(p) ~= "table" then
		return
	end
	local color = p.Color
	if color ~= "route" and color ~= "flat" and color ~= "density" then
		return
	end
	local maxDensity = tonumber(p.MaxDensity)
	if not isFiniteNumber(maxDensity) or maxDensity < 1 then -- inferred equivalent call
		maxDensity = 1
	end

	local zsHeatmapPathViz = Instance.new("Folder")
	zsHeatmapPathViz.Name = "ZS_HeatmapPathViz"
	zsHeatmapPathViz.Archivable = false
	zsHeatmapPathViz.Parent = currentCamera
	currentZsHeatmapPathViz = zsHeatmapPathViz

	local pathAnchor = Instance.new("Part")
	pathAnchor.Name = "PathAnchor"
	pathAnchor.Anchored = true
	pathAnchor.CanCollide = false
	pathAnchor.CanQuery = false
	pathAnchor.CanTouch = false
	pathAnchor.Transparency = 1
	pathAnchor.Size = Vector3.new(0.05, 0.05, 0.05)
	pathAnchor.CFrame = CFrame.new()
	pathAnchor.Archivable = false
	pathAnchor.Parent = zsHeatmapPathViz

	local adornment
	local sum = 4000
	local sum2 = 0
	local function takeAdornment(count: number) -- 2 equivalent calls inferred from this helper
		if not adornment or sum + count > 4000 then
			adornment = newAdornment(zsHeatmapPathViz, pathAnchor) -- inferred equivalent call
			sum = 0
		end
		return adornment
	end

	for i = 1, #list do
		local item = list[i]
		local paths = readPaths(item)
		local hues = if type(item.Hues) == "table" then item.Hues else {}
		local dens = if type(item.Dens) == "table" then item.Dens else {}
		local sum3 = 1
		for k, path in paths do
			if p2 ~= count or not zsHeatmapPathViz.Parent then
				zsHeatmapPathViz:Destroy()
				return
			end
			if sum2 >= 40000 then
				return
			end
			local count3 = #path - 1
			if sum2 + count3 > 40000 then
				break
			end

			if color == "density" then
				for j = 1, count3 do
					local den = tonumber(dens[sum3 + j - 1]) or 1
					local den2 = tonumber(dens[sum3 + j]) or den
					local color2 = HeatmapColor.ForValue(math.max(den, den2), 1, maxDensity)
					local adornment2 = takeAdornment(1) -- inferred equivalent call

					adornment2.Color3 = color2
					adornment2:AddLine(path[j], path[j + 1])
					sum += 1
					sum2 += 1
					if sum2 % 500 == 0 then
						RunService.Heartbeat:Wait()
					end
				end
				sum3 += #path
			else
				local adornment2 = takeAdornment(count3) -- inferred equivalent call
				if color == "route" then
					adornment2.Color3 = Color3.fromHSV(math.clamp(tonumber(hues[k]) or 0, 0, 255) / 255, 0.85, 1)
				else
					adornment2.Color3 = Color3.fromRGB(0, 255, 255)
				end
				adornment2:AddPath(path, false)
				sum += count3
				sum2 += count3
				if count3 > sum2 % 500 then
					RunService.Heartbeat:Wait()
				end
			end
		end
	end
end

function HeatmapPathRenderer.Handle(data)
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
		HeatmapPathRenderer.Clear()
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

LocalPlayer.CharacterAdded:Connect(HeatmapPathRenderer.Clear)
workspace:GetPropertyChangedSignal("CurrentCamera"):Connect(HeatmapPathRenderer.Clear)

return HeatmapPathRenderer