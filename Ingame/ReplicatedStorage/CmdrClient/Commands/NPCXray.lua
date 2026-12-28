local common = game.ReplicatedStorage.common
local RunService = game:GetService("RunService")
local NPCRegistry = require(common.NPCRegistry)

local flag = false
local guiObjects = {}

local npcXray = Instance.new("ScreenGui")
npcXray.Name = "NPCXray"
npcXray.IgnoreGuiInset = true
npcXray.ResetOnSpawn = false

local frame = Instance.new("Frame")
frame.BackgroundTransparency = 1

local uiStroke = Instance.new("UIStroke", frame)
uiStroke.Color = Color3.new(0, 1, 0)
uiStroke.Thickness = 1
uiStroke.LineJoinMode = Enum.LineJoinMode.Round

local uidLabel = Instance.new("TextLabel", frame)
uidLabel.Name = "UIDLabel"
uidLabel.Position = UDim2.new(0.5, 0, 0.5, 0)
uidLabel.Size = UDim2.new(1, 0, 1, 0)
uidLabel.BackgroundTransparency = 1
uidLabel.Text = "123"
uidLabel.TextColor3 = Color3.new(0, 1, 0)
uidLabel.FontFace = Font.new("SourceSansPro", Enum.FontWeight.Bold)
uidLabel.AnchorPoint = Vector2.new(0.5, 0.5)

local function setupXray(p) -- 2 equivalent calls inferred from this helper
	local clone = frame:Clone()
	local uidLabel = clone:WaitForChild("UIDLabel")
	uidLabel.Text = p.UID
	clone.Parent = npcXray
	guiObjects[p] = { clone, uidLabel }
end

local function updateXrays()
	for k, guiObject in guiObjects do
		if k.Model then
			local guiObject2 = guiObject[1]
			local guiObject3 = guiObject[2]

			local cframe, size = k.Model:GetBoundingBox()

			local flag = false
			local x, y, x2, y2, z
			for i = -1, 1, 2 do
				for j = -1, 1, 2 do
					for i2 = -1, 1, 2 do
						local cframe2 = cframe * CFrame.new(
							i * 0.5 * size.X,
							j * 0.5 * size.Y,
							i2 * 0.5 * size.Z
						)
						local viewportPoint = workspace.CurrentCamera:WorldToViewportPoint(cframe2.Position)
						if viewportPoint.Z < 0 then
							flag = true
						end
						if x then
							x = math.max(x, viewportPoint.X)
							y = math.max(y, viewportPoint.Y)
							x2 = math.min(x2, viewportPoint.X)
							y2 = math.min(y2, viewportPoint.Y)
							z = viewportPoint.Z
						else
							x = viewportPoint.X
							y = viewportPoint.Y
							x2 = viewportPoint.X
							y2 = viewportPoint.Y
						end
					end
				end
			end

			guiObject2.Visible = not flag

			guiObject2.Position = UDim2.new(0, x2, 0, y2)
			guiObject2.Size = UDim2.new(0, x - x2, 0, y - y2)

			guiObject3.TextSize = 700 / z
		end
	end
end

if RunService:IsClient() then
	npcXray.Parent = game.Players.LocalPlayer.PlayerGui

	for _, nPC in NPCRegistry:GetAllNPCs() do
		setupXray(nPC) -- inferred equivalent call
	end

	NPCRegistry.NPCAdded:Connect(function(p)
		setupXray(p) -- inferred equivalent call
	end)

	NPCRegistry.NPCRemoved:Connect(function(key)
		local instance = guiObjects[key][1]
		if instance then
			guiObjects[key] = nil
			instance:Destroy()
		end
	end)
end

return {
	Name = "npcxray",
	Aliases = { "nx" },
	Description = "Highlights all NPCs and shows debug info.",
	Group = "Debug",
	Args = {},

	ClientRun = function(_): string
		flag = not flag

		if flag then
			RunService:BindToRenderStep("NPCXray", Enum.RenderPriority.Input.Value - 1, updateXrays)
		else
			RunService:UnbindFromRenderStep("NPCXray")
			for _, guiObject in guiObjects do
				guiObject[1].Visible = false
			end
		end

		return string.format("NPC Xray %s", flag and "enabled" or "disabled")
	end,
}