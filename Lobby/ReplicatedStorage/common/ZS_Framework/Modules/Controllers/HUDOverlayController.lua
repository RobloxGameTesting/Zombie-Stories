local UserInputService = game:GetService("UserInputService")
local Players = game:GetService("Players")

local common = game.ReplicatedStorage.common
local HUDOverlay = script:WaitForChild("HUDOverlay")
local ModalButton = HUDOverlay:WaitForChild("ModalButton")
local Scoreboard = HUDOverlay:WaitForChild("Scoreboard")
local ScrollingFrame = Scoreboard:WaitForChild("ScrollingFrame")
local FrameworkEvent = Players.LocalPlayer:WaitForChild("PlayerScripts"):WaitForChild("FrameworkEvent")
local net = game.ReplicatedStorage.common:WaitForChild("Remotes"):WaitForChild("Net")
local CameraController = require(game:GetService("ReplicatedStorage").common.ZS_Framework.Modules.Controllers.CameraController)

local isArcade = workspace:GetAttribute("IsArcade") or false
workspace:GetAttributeChangedSignal("IsArcade"):Connect(function()
	isArcade = workspace:GetAttribute("IsArcade") or false
end)

local Icon = require(common.Icon)
local PlayerRoles = require(common.ZS_Shared.Data.PlayerRoles)

local isVisible = false
local v = true
local hudOverlayToggleMode = true
local valuesByKey = {}
local result

HUDOverlay.Parent = game.Players.LocalPlayer:WaitForChild("PlayerGui")

local HUDOverlayController = {}

function HUDOverlayController:SetVisible(visible: boolean)
	if not v then
		isVisible = false
		HUDOverlay.Enabled = false
		ModalButton.Modal = false
		CameraController:SetMouseUnlocked("Leaderboard", false)
		CameraController:MouseIconEnabled("Leaderboard", false)
		return
	end

	isVisible = visible
	HUDOverlay.Enabled = visible
	ModalButton.Modal = visible

	CameraController:SetMouseUnlocked("Leaderboard", visible)
	CameraController:MouseIconEnabled("Leaderboard", visible)
end

function HUDOverlayController:SetEnabled(enabled: boolean)
	v = enabled
	if result then
		result:setEnabled(enabled)
	end
	if not enabled then
		HUDOverlayController:SetVisible(false)
	end
end

function HUDOverlayController:IsVisible()
	return isVisible
end

result = Icon.new()
	:setImage(2246486837)
	:bindEvent("selected", function(_)
		HUDOverlayController:SetVisible(true)
	end)
	:bindEvent("deselected", function()
		HUDOverlayController:SetVisible(false)
	end)

FrameworkEvent.Event:Connect(function(kind, _, p)
	if kind == "SettingsUpdated" and p and type(p) == "table" and p.HUDOverlayToggleMode ~= nil then
		hudOverlayToggleMode = p.HUDOverlayToggleMode
	end
end)

local images = {
	Assault = "rbxassetid://4458718282",
	Medic = "rbxassetid://2706886795",
	Sniper = "rbxassetid://4458692655",
	Support = "rbxassetid://2706886028",
	Unknown = "rbxassetid://4458718282",
	Arcade = "rbxassetid://112766246588072",
}

local function countPlayerListItems()
	local sum = 0
	for _, frame in pairs(ScrollingFrame:GetChildren()) do
		if frame:IsA("Frame") then
			sum += frame.Visible and 1 or 0
		end
	end
	return sum
end

local function ShiftLeaderboard()
	for _, value in pairs(valuesByKey) do
		local paddedFrame = value.UI.PaddedFrame
		value.UI.LayoutOrder = -math.floor(value.Score) - 2
		paddedFrame.Header.ClassLevelLabel.Text = value.Level
		paddedFrame.Stats.ScoreLabel.Text = string.format("%.0f", value.Score)
		paddedFrame.Stats.KillsLabel.Text = value.Kills
		paddedFrame.Stats.DownsLabel.Text = value.Downs
		paddedFrame.Header.ClassIcon.Image = images[value.Class]
	end
	local sum = countPlayerListItems()
	local clamped = math.min(sum, 6)

	ScrollingFrame.Size = UDim2.new(1, 0, clamped * 0.1, 0)
	ScrollingFrame.CanvasSize = UDim2.new(0, 0, sum * 0.1, 0)

	Scoreboard.Header.Position = UDim2.new(0, 0, (6 - clamped) * 0.0491666666666667 + 0.225, 0)
end

local function CreateNewTemplate(p, options)
	if workspace:FindFirstChild("LoadingStatus") then
		if valuesByKey[p] then return end

		local clone = ScrollingFrame.Template:Clone()

		if not options then
			options = {}
		end

		valuesByKey[p] = {
			UI = clone,
			Level = options.Level or 0,
			Score = options.Score or 0,
			Kills = options.Kills or 0,
			Downs = options.Downs or 0,
			Class = "Assault",
		}

		local paddedFrame = clone:WaitForChild("PaddedFrame")

		local player = workspace.LoadingStatus.Players:WaitForChild(p.Name, 3)
		local class = player and player:WaitForChild("Class", 3)
		local level = player and player:WaitForChild("Level", 3)
		local function updateClassAndLevel() -- 1 equivalent call inferred from this helper
			if not valuesByKey[p] then return end
			valuesByKey[p].Class = if class then class.Value else "Assault"
			valuesByKey[p].Level = if level then level.Value else options.Level or 0
			paddedFrame.Header.ClassIcon.Image = images[valuesByKey[p].Class]
			ShiftLeaderboard()
		end
		updateClassAndLevel() -- inferred equivalent call
		if class then class.Changed:Connect(updateClassAndLevel) end
		if level then level.Changed:Connect(updateClassAndLevel) end

		clone.Visible = true
		clone.Name = p.Name

		local player2 = Players:FindFirstChild(p.Name)
		local name = if player2 then player2.DisplayName else p.Name
		local displayNameLabel = paddedFrame:WaitForChild("DisplayNameLabel")
		local roleIcon = displayNameLabel:FindFirstChild("RoleIcon")
		if not roleIcon then
			roleIcon = Instance.new("ImageLabel")
			roleIcon.Name = "RoleIcon"
			roleIcon.AnchorPoint = Vector2.new(0, 0.5)
			roleIcon.SizeConstraint = Enum.SizeConstraint.RelativeYY
			roleIcon.Size = UDim2.fromScale(0.8, 0.8)
			roleIcon.ScaleType = Enum.ScaleType.Fit
			roleIcon.BackgroundTransparency = 1
			roleIcon.ZIndex = displayNameLabel.ZIndex + 1
			roleIcon.Parent = displayNameLabel
		end

		local roleIconPadding = displayNameLabel:FindFirstChild("RoleIconPadding") or Instance.new("UIPadding")
		roleIconPadding.Name = "RoleIconPadding"
		roleIconPadding.Parent = displayNameLabel
		local function layoutRoleIcon()
			local v = displayNameLabel.AbsoluteSize.Y * 0.8
			local clamped = math.max(2, v * 0.25)
			roleIconPadding.PaddingRight = UDim.new(0, if roleIcon.Visible then v + clamped else 0)
			roleIcon.Position = UDim2.new(0, displayNameLabel.TextBounds.X + clamped, 0.5, 0)
		end
		displayNameLabel:GetPropertyChangedSignal("TextBounds"):Connect(layoutRoleIcon)
		displayNameLabel:GetPropertyChangedSignal("AbsoluteSize"):Connect(layoutRoleIcon)
		roleIcon:GetPropertyChangedSignal("Visible"):Connect(layoutRoleIcon)
		local function applyRole()
			local playerRole = PlayerRoles.Get(player2 and player2:GetAttribute("ZSRoleId"))
			local ui = playerRole.UI or PlayerRoles.Default
			local displayIcon = PlayerRoles.ResolveDisplayIcon(
				player2 and player2:GetAttribute("ZSRoleId"),
				player2 and player2:GetAttribute("ZSVerified") == true,
				player2 and player2:GetAttribute("ZSPremium") == true
			)
			displayNameLabel.TextColor3 = ui.Name
			roleIcon.Image = displayIcon and displayIcon.Image or ""
			if displayIcon and displayIcon.Tint == false then
				roleIcon.ImageColor3 = Color3.new(1, 1, 1)
			else
				roleIcon.ImageColor3 = displayIcon and displayIcon.Color or ui.Name
			end
			roleIcon.Visible = displayIcon ~= nil
			layoutRoleIcon()
		end

		paddedFrame.NameLabel.Text = "@" .. p.Name
		displayNameLabel.Text = name
		paddedFrame.Header.ClassIcon.Image = images[if class then class.Value else "Assault"]
		if player2 then
			paddedFrame.Header.HeadshotLabel.Image = "https://www.roblox.com/headshot-thumbnail/image?userId="
				.. player2.UserId .. "&width=420&height=420&format=png"
		else
			paddedFrame.Header.HeadshotLabel.Image = "rbxassetid://5650877971"
		end
		applyRole()
		if player2 then
			player2:GetAttributeChangedSignal("ZSRoleId"):Connect(applyRole)
			player2:GetAttributeChangedSignal("ZSVerified"):Connect(applyRole)
			player2:GetAttributeChangedSignal("ZSPremium"):Connect(applyRole)
		end

		clone.Parent = ScrollingFrame

		ShiftLeaderboard()
	end
end

local function UpdateStats(arg, arg2: string, arg3: number) -- 1 equivalent call inferred from this helper
	if valuesByKey[arg] then
		valuesByKey[arg][arg2] = arg3
		ShiftLeaderboard()
	else
		net:FireServer("GetLDB")
	end
end

net.OnClientEvent:Connect(function(kind: string, ...)
	local args = { ... }
	if kind == "UpdLDB" then
		UpdateStats(args[1], args[2], args[3]) -- inferred equivalent call
	elseif kind == "NewLDB" then
		CreateNewTemplate(args[1])
	elseif kind == "GetLDB" then
		for childName, options in args[1] do
			local player = game.Players:FindFirstChild(childName)
			if player then
				CreateNewTemplate(player, options)
			end
		end
	end
end)

net:FireServer("GetLDB")

game.Players.PlayerRemoving:Connect(function(player)
	if valuesByKey[player] then
		local ui = valuesByKey[player].UI
		ui.PaddedFrame.Left.Visible = true

		if isArcade then
			valuesByKey[player].UI:Destroy()
			valuesByKey[player] = nil
		else
			task.delay(180, function()
				if ui.PaddedFrame.Left.Visible then
					ui.Visible = false
				end
			end)
		end
	end
end)

game.Players.PlayerAdded:Connect(function(player)
	if valuesByKey[player] then
		local ui = valuesByKey[player].UI
		ui.PaddedFrame.Left.Visible = false
		ui.Visible = true
		ShiftLeaderboard()
	end
end)

ShiftLeaderboard()

return HUDOverlayController