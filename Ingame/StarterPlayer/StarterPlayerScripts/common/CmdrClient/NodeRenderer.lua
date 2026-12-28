local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

local NodeRenderer = {}

local colors = {
	Link = Color3.fromRGB(90, 160, 255),
	Node = Color3.fromRGB(80, 255, 120),
	Unfit = Color3.fromRGB(255, 70, 50),
	Patch = Color3.fromRGB(255, 60, 255),
}

local LocalPlayer = Players.LocalPlayer
local currentZsNodeViz
local currentZsNodeVizLabels
local renderSteppedConnection

local function isFiniteNumber(value): boolean -- 3 equivalent calls inferred from this helper
	return type(value) == "number" and value == value and math.abs(value) ~= math.huge
end

function NodeRenderer.Clear()
	if renderSteppedConnection then
		renderSteppedConnection:Disconnect()
		renderSteppedConnection = nil
	end
	if currentZsNodeViz then
		currentZsNodeViz:Destroy()
		currentZsNodeViz = nil
	end
	if currentZsNodeVizLabels then
		currentZsNodeVizLabels:Destroy()
		currentZsNodeVizLabels = nil
	end
end

local function newLineBatch(parent, adornee, color: Color3) -- 4 equivalent calls inferred from this helper
	local wireframeHandleAdornment
	local count = 0
	return function(a: Vector3, b: Vector3)
		if not wireframeHandleAdornment or count >= 4000 then
			wireframeHandleAdornment = Instance.new("WireframeHandleAdornment")
			wireframeHandleAdornment.Adornee = adornee
			wireframeHandleAdornment.AlwaysOnTop = true
			wireframeHandleAdornment.Thickness = 2
			wireframeHandleAdornment.Transparency = 0.2
			wireframeHandleAdornment.Color3 = color
			wireframeHandleAdornment.AdornCullingMode = Enum.AdornCullingMode.Never
			wireframeHandleAdornment.Parent = parent
			count = 0
		end
		wireframeHandleAdornment:AddLine(a, b)
		count += 1
	end
end

local function isValid(data): boolean
	if type(data) ~= "table" or type(data.Positions) ~= "table" or type(data.Ids) ~= "table" then
		return false
	end
	if type(data.Flags) ~= "table" or type(data.Links) ~= "table" then
		return false
	end
	local len = #data.Ids
	if len > 6000 or #data.Positions ~= len * 3 or #data.Flags ~= len then
		return false
	end
	if #data.Links % 2 ~= 0 or #data.Links > 60000 then
		return false
	end
	for _, position in data.Positions do
		if not isFiniteNumber(position) then -- inferred equivalent call
			return false
		end
	end

	for _, id in data.Ids do
		if type(id) ~= "string" then
			return false
		end
	end
	for _, flag in data.Flags do
		if not isFiniteNumber(flag) then -- inferred equivalent call
			return false
		end
	end

	for _, link in data.Links do
		if not isFiniteNumber(link) or link < 1 or link > len or link % 1 ~= 0 then -- inferred equivalent call
			return false
		end
	end
	return true
end

local function startLabels(vectors, ids)
	local zsNodeVizLabels = Instance.new("ScreenGui")
	zsNodeVizLabels.Name = "ZS_NodeVizLabels"
	zsNodeVizLabels.ResetOnSpawn = false
	zsNodeVizLabels.IgnoreGuiInset = true
	zsNodeVizLabels.Parent = LocalPlayer:WaitForChild("PlayerGui")
	currentZsNodeVizLabels = zsNodeVizLabels

	local textLabels = {}
	for i = 1, 24 do
		local textLabel = Instance.new("TextLabel")
		textLabel.BackgroundTransparency = 1
		textLabel.AnchorPoint = Vector2.new(0.5, 1)
		textLabel.Size = UDim2.fromOffset(200, 14)
		textLabel.TextSize = 12
		textLabel.Font = Enum.Font.Code
		textLabel.TextColor3 = Color3.new(1, 1, 1)
		textLabel.TextStrokeTransparency = 0
		textLabel.Visible = false
		textLabel.Parent = zsNodeVizLabels
		textLabels[i] = textLabel
	end

	local elapsed = 0
	renderSteppedConnection = RunService.RenderStepped:Connect(function(dt: number)
		elapsed += dt
		if elapsed < 0.1 then
			return
		end
		elapsed = 0
		local currentCamera = workspace.CurrentCamera
		if not currentCamera then
			return
		end
		local position = currentCamera.CFrame.Position
		local list = {}
		for index, vector in vectors do
			local distance = (vector - position).Magnitude
			if distance <= 30 then
				table.insert(list, { Index = index, Distance = distance })
			end
		end
		table.sort(list, function(a, b)
			return a.Distance < b.Distance
		end)
		for k, textLabel in textLabels do
			local item = list[k]
			local viewportPoint, onScreen
			if item then
				viewportPoint, onScreen = currentCamera:WorldToViewportPoint(vectors[item.Index])
			end
			if item and onScreen then
				textLabel.Text = ids[item.Index]
				textLabel.Position = UDim2.fromOffset(viewportPoint.X, viewportPoint.Y)
				textLabel.Visible = true
			else
				textLabel.Visible = false
			end
		end
	end)
end

function NodeRenderer.Handle(data)
	NodeRenderer.Clear()
	if not isValid(data) then
		warn("[NodeRenderer] Ignored a malformed node payload")
		return
	end

	local zsNodeViz = Instance.new("Folder")
	zsNodeViz.Name = "ZS_NodeViz"
	zsNodeViz.Archivable = false
	zsNodeViz.Parent = workspace
	currentZsNodeViz = zsNodeViz

	local nodeAnchor = Instance.new("Part")
	nodeAnchor.Name = "NodeAnchor"
	nodeAnchor.Anchored = true
	nodeAnchor.CanCollide = false
	nodeAnchor.CanQuery = false
	nodeAnchor.CanTouch = false
	nodeAnchor.Transparency = 1
	nodeAnchor.Size = Vector3.new(0.05, 0.05, 0.05)
	nodeAnchor.CFrame = CFrame.new()
	nodeAnchor.Archivable = false
	nodeAnchor.Parent = zsNodeViz

	local lineBatch = newLineBatch(zsNodeViz, nodeAnchor, colors.Link) -- inferred equivalent call
	local lineBatch2 = newLineBatch(zsNodeViz, nodeAnchor, colors.Node) -- inferred equivalent call
	local lineBatch3 = newLineBatch(zsNodeViz, nodeAnchor, colors.Unfit) -- inferred equivalent call
	local lineBatch4 = newLineBatch(zsNodeViz, nodeAnchor, colors.Patch) -- inferred equivalent call

	local vectors = table.create(#data.Ids)
	for i = 1, #data.Ids do
		local v = (i - 1) * 3
		vectors[i] = Vector3.new(data.Positions[v + 1], data.Positions[v + 2] + 0.3, data.Positions[v + 3])
	end

	local links = data.Links
	for i = 1, #links, 2 do
		lineBatch(vectors[links[i]], vectors[links[i + 1]])
	end
	for k, vector in vectors do
		local flag = data.Flags[k]

		local currentLineBatch = lineBatch2
		if bit32.band(flag, 2) ~= 0 then
			currentLineBatch = lineBatch4
		elseif bit32.band(flag, 1) ~= 0 then
			currentLineBatch = lineBatch3
		end
		currentLineBatch(vector - Vector3.new(0.6, 0, 0), vector + Vector3.new(0.6, 0, 0))
		currentLineBatch(vector - Vector3.new(0, 0.6, 0), vector + Vector3.new(0, 0.6, 0))
		currentLineBatch(vector - Vector3.new(0, 0, 0.6), vector + Vector3.new(0, 0, 0.6))
	end

	startLabels(vectors, data.Ids)
end

return NodeRenderer