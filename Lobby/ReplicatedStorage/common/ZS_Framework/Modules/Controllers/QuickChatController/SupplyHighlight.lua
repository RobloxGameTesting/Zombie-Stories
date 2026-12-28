local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")

local SupplyHighlight = {}

local color = Color3.fromRGB(0, 249, 133)

local LocalPlayer = Players.LocalPlayer
local connections = {}
local connection
local thread

local function release(key)
	local connection = connections[key]
	if not connection then
		return
	end
	connections[key] = nil
	for _, connection2 in connection do
		if typeof(connection2) == "RBXScriptConnection" then
			connection2:Disconnect()
		else
			connection2:Destroy()
		end
	end
end

local function track(parent, callback)
	if connections[parent] or not parent:IsDescendantOf(workspace) then
		return
	end
	if (parent:GetAttribute("Uses") or 0) <= 0 then
		return
	end

	local supplyHighlight = Instance.new("Highlight")
	supplyHighlight.Name = "SupplyHighlight"
	supplyHighlight.OutlineColor = color
	supplyHighlight.FillColor = color
	supplyHighlight.FillTransparency = 0.7
	supplyHighlight.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
	supplyHighlight.Parent = parent

	connections[parent] = {
		supplyHighlight,
		callback(parent:GetPivot().Position + Vector3.new(0, 3, 0)),
		parent:GetAttributeChangedSignal("Uses"):Connect(function()
			if parent:GetAttribute("LastUsedBy") == LocalPlayer.UserId then
				SupplyHighlight.Clear()
			elseif (parent:GetAttribute("Uses") or 0) <= 0 then
				release(parent)
			end
		end),
		parent.Destroying:Connect(function()
			release(parent)
		end),
	}
end

function SupplyHighlight.Show(tag: string, duration: number, callback)
	SupplyHighlight.Clear()

	for _, instance in CollectionService:GetTagged(tag) do
		track(instance, callback)
	end
	connection = CollectionService:GetInstanceAddedSignal(tag):Connect(function(instance)
		track(instance, callback)
	end)

	thread = task.delay(duration, function()
		thread = nil
		SupplyHighlight.Clear()
	end)
end

function SupplyHighlight.Clear()
	if thread then
		task.cancel(thread)
		thread = nil
	end
	if connection then
		connection:Disconnect()
		connection = nil
	end
	for k in connections do
		release(k)
	end
end

return SupplyHighlight