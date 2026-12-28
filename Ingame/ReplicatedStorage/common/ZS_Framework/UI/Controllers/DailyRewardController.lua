local GuiService = game:GetService("GuiService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")

local Fusion = require(ReplicatedStorage.Packages.Fusion)
local peek = Fusion.peek
local fusion_utils = require(ReplicatedStorage.common.fusion_utils)
local UIKit = require(ReplicatedStorage.common.ZS_Framework.UI.UIKit)
local Theme = require(ReplicatedStorage.common.ZS_Framework.UI.Theme)
local PopupQueue = require(ReplicatedStorage.common.ZS_Framework.UI.PopupQueue)
local NotifyController = require(ReplicatedStorage.common.ZS_Framework.UI.Controllers.NotifyController)

local DailyRewardController = {}

local done = false
local v
local fn
local bindableEvent = Instance.new("BindableEvent")
local LocalPlayer = Players.LocalPlayer
local PlayerGui = LocalPlayer:WaitForChild("PlayerGui")
local count = 0

local function formatCountdown(currentState): string -- 1 equivalent call inferred from this helper
	local seconds = math.max(0, math.floor(tonumber(currentState) or 0))
	return string.format("%02d:%02d:%02d", math.floor(seconds / 3600), math.floor(seconds % 3600 / 60), seconds % 60)
end

local function scheduleRolloverCheck(p)
	count += 1
	local thisCount = count
	local secondsUntilNext = math.max(0, math.floor(tonumber(p.SecondsUntilNext) or 0))
	if p.Claimable ~= true or secondsUntilNext <= 0 then
		return
	end
	task.delay(secondsUntilNext, function()
		if thisCount ~= count then
			return
		end
		pcall(function()
			ReplicatedStorage.common.Remotes.DataRemote:InvokeServer("CheckDaily")
		end)
	end)
end

local function makeTile(outerScope, data, dayIndex, reward)
	local scope = outerScope:innerScope()
	local flag = dayIndex == data.DayIndex
	local visible = dayIndex <= (data.CompletedDays or 0)
	local claimable = flag and data.Claimable == true
	local sum = (data.Week - 1) * 7 + dayIndex

	local strokeColor
	if flag then
		strokeColor = Theme.Menu.Accent
	elseif data.DayIndex < dayIndex then
		strokeColor = Theme.Menu.BorderUnselected
	else
		strokeColor = Theme.Menu.Border
	end

	local amount = reward.Kind == "Crate" and tonumber(reward.Amount) or 1

	return UIKit.Card({
		scope = scope,
		Name = "Day" .. dayIndex,
		Size = UDim2.fromOffset(108, 148),
		BackgroundColor3 = if flag then Theme.Menu.Selected else Theme.Menu.Panel,
		StrokeColor3 = strokeColor,
		StrokeThickness = if flag then Theme.Stroke.Thick else Theme.Stroke.Medium,
		StrokeTransparency = 0,
		ZIndex = Theme.ZIndex.Modal + 2,
		Children = {
			scope:New("UIScale")({ Scale = if flag then 1.08 else 1 }),
			scope:New("TextLabel")({
				Name = "DayLabel",
				Position = UDim2.fromOffset(4, 6),
				Size = UDim2.new(1, -8, 0, 18),
				BackgroundTransparency = 1,
				Text = flag and "TODAY" or "DAY " .. sum,
				Font = Theme.Menu.Fonts.Header,
				TextColor3 = if flag then Theme.Menu.Accent else Theme.Menu.TextMuted,
				TextSize = 13,
				ZIndex = Theme.ZIndex.Modal + 3,
			}),
			scope:New("ImageLabel")({
				Name = "RewardImage",
				AnchorPoint = Vector2.new(0.5, 0),
				Position = UDim2.new(0.5, 0, 0, 28),
				Size = UDim2.fromOffset(72, 72),
				BackgroundTransparency = 1,
				Image = reward.ImageId or "",
				ScaleType = Enum.ScaleType.Fit,
				ZIndex = Theme.ZIndex.Modal + 3,
				[scope.Children] = {
					if amount > 1 then UIKit.Badge({
						scope = scope,
						Name = "QuantityBadge",
						Text = "x" .. amount,
						AnchorPoint = Vector2.new(1, 1),
						Position = UDim2.new(1, 6, 1, 2),
						Size = UDim2.fromOffset(32, 22),
						ZIndex = Theme.ZIndex.Modal + 4,
						BackgroundColor3 = Theme.Menu.Accent,
						TextSize = 14,
					}) else nil,
				},
			}),

			scope:New("TextLabel")({
				Name = "RewardLabel",
				AnchorPoint = Vector2.new(0.5, 1),
				Position = UDim2.new(0.5, 0, 1, -7),
				Size = UDim2.new(1, -8, 0, 28),
				BackgroundTransparency = 1,
				Text = reward.Label or "",
				Font = Enum.Font.GothamBlack,
				TextColor3 = if reward.Kind == "Crate" then Theme.Menu.AccentCyan else Theme.Colors.ZBucksTitle,
				TextScaled = true,
				TextWrapped = true,
				ZIndex = Theme.ZIndex.Modal + 3,
				[scope.Children] = {
					scope:New("UITextSizeConstraint")({
						MinTextSize = 8,
						MaxTextSize = if reward.Kind == "Crate" then 12 else 16,
					}),
				},
			}),
			scope:New("Frame")({
				Name = "Claimed",
				Size = UDim2.fromScale(1, 1),
				BackgroundColor3 = Color3.new(0, 0, 0),
				BackgroundTransparency = 0.55,
				Visible = visible,
				ZIndex = Theme.ZIndex.Modal + 6,
				[scope.Children] = {
					scope:New("ImageLabel")({
						Name = "CheckmarkDay" .. dayIndex,
						AnchorPoint = Vector2.new(0.5, 0.5),
						Position = UDim2.fromScale(0.5, 0.5),
						Size = UDim2.fromOffset(52, 52),
						BackgroundTransparency = 1,
						Image = "rbxassetid://1154620824",
						ImageColor3 = Theme.Menu.Positive,
						ImageTransparency = if claimable then 1 else 0,
						ZIndex = Theme.ZIndex.Modal + 7,
						[scope.Children] = {
							scope:New("UIScale")({ Name = "ClaimScale", Scale = 1 }),
						},
					}),
				},
			}),
		},
	})
end

local function buildRewardLayout(scope, data, flag, visible)
	local tiles = {}
	for i, reward in ipairs(data.Rewards or {}) do
		table.insert(tiles, makeTile(scope, data, i, reward))
	end
	return scope:New("Frame")({
		Name = flag and "RewardGrid" or "RewardStrip",
		Size = scope:Computed(function(use)
			return UDim2.new(1, 0, 0, if use(visible) then (if flag then 326 else 168) else 0)
		end),
		BackgroundTransparency = 1,
		Visible = visible,
		[scope.Children] = {
			scope:New(flag and "UIGridLayout" or "UIListLayout")({
				CellSize = if flag then UDim2.fromOffset(108, 148) else nil,
				CellPadding = if flag then UDim2.fromOffset(10, 10) else nil,
				FillDirection = if flag then Enum.FillDirection.Horizontal else Enum.FillDirection.Horizontal,
				HorizontalAlignment = Enum.HorizontalAlignment.Center,
				VerticalAlignment = Enum.VerticalAlignment.Center,
				SortOrder = Enum.SortOrder.LayoutOrder,
				Padding = if flag then nil else UDim.new(0, 10),
			}),
			table.unpack(tiles),
		},
	})
end

local function show(data)
	local scope = Fusion.scoped(Fusion, fusion_utils)
	local open = scope:Value(true)
	local done = false
	local done2 = false
	local state = scope:Value(math.max(0, math.floor(tonumber(data.SecondsUntilNext) or 0)))
	local viewport = fusion_utils.useViewport()
	local scopeState = scope:Computed(function(use)
		return use(viewport).X < 620
	end)
	local panelScale = scope:Computed(function(use): number
		local currentViewport = use(viewport)
		if use(scopeState) then
			return math.min(1, currentViewport.X / 480, currentViewport.Y / 600)
		end
		return math.min(1, currentViewport.X / 1000, currentViewport.Y / 600)
	end)
	local value = scope:Value(UserInputService.GamepadEnabled)
	local selectedObject = if UserInputService.GamepadEnabled then GuiService.SelectedObject else nil
	table.insert(
		scope,
		UserInputService:GetPropertyChangedSignal("GamepadEnabled"):Connect(function()
			value:set(UserInputService.GamepadEnabled)
		end)
	)

	local screenGui = scope:New("ScreenGui")({
		Name = "Notify",
		ResetOnSpawn = false,
		IgnoreGuiInset = true,
		DisplayOrder = 10,
		ZIndexBehavior = Enum.ZIndexBehavior.Global,
		Parent = PlayerGui,
	})
	local claimable = data.Claimable == true
	local computed = scope:Computed(function(use)
		return use(value) and "Ⓐ  " or ""
	end)
	local text = scope:Computed(function(use)
		return (if claimable then use(computed) else "") .. (claimable and "CLAIM" or "BEAT A GAME TO CLAIM")
	end)
	local scopeText = scope:Computed(function(use)
		return use(computed) .. "CLOSE"
	end)

	local function close()
		done = true
		open:set(false)
	end
	fn = close
	task.spawn(function()
		while peek(open) and peek(state) > 0 do
			task.wait(1)
			state:set(math.max(0, peek(state) - 1))
		end
	end)
	UIKit.Modal({
		scope = scope,
		Parent = screenGui,
		Name = "DailyRewardModal",
		Open = open,
		DefaultOpen = true,
		PanelScale = panelScale,
		Size = scope:Computed(function(use)
			return UDim2.fromOffset(if use(scopeState) then 480 else 860, 0)
		end),
		HorizontalPadding = 8,
		Title = "DAILY REWARD — DAY " .. tostring(data.AbsoluteDay or data.DayIndex),
		TitleTextSize = 26,
		Text = "Log in every day for a bigger reward. Day 7 is a free Mythical crate.",
		BodyTextSize = 16,
		TextColor = Theme.Menu.TextMuted,
		ButtonHeight = 44,
		ButtonSound = UIKit.UISounds.ClickSound,
		Children = {
			scope:New("Frame")({
				Name = "DailyContent",
				Size = scope:Computed(function(use)
					return UDim2.new(1, 0, 0, if use(scopeState) then 352 else 194)
				end),
				BackgroundTransparency = 1,
				[scope.Children] = {
					scope:New("UIListLayout")({
						FillDirection = Enum.FillDirection.Vertical,
						HorizontalAlignment = Enum.HorizontalAlignment.Center,
						SortOrder = Enum.SortOrder.LayoutOrder,
						Padding = UDim.new(0, 8),
					}),
					buildRewardLayout(
						scope,
						data,
						false,
						scope:Computed(function(use)
							return not use(scopeState)
						end)
					),
					buildRewardLayout(scope, data, true, scopeState),
					scope:New("TextLabel")({
						Name = "NextReward",
						LayoutOrder = 4,
						Size = UDim2.new(1, 0, 0, 18),
						BackgroundTransparency = 1,
						Text = scope:Computed(function(use)
							return "NEXT REWARD IN " .. formatCountdown(use(state)) -- inferred equivalent call
						end),
						Font = Theme.Menu.Fonts.Body,
						TextColor3 = Theme.Menu.TextMuted,
						TextSize = 14,
					}),
				},
			}),
		},
		Buttons = {
			{
				Text = text,
				Disabled = not claimable,
				KeepOpen = true,
				Width = if claimable then 220 else 270,
				Color = Theme.Menu.Positive,
				TextColor = Theme.Menu.Text,
				StrokeColor = Theme.Menu.NavigationColors.Play.Accent,
				BackgroundColor = Theme.Menu.NavigationColors.Play.Fill,
				GradientColor = Theme.Menu.NavigationColors.Play.Gradient,
				OnClick = function()
					if not claimable or done2 then
						return
					end
					done2 = true
					UIKit.UISounds.Reward()
					local childName = peek(scopeState) and "RewardGrid" or "RewardStrip"
					local child = screenGui:FindFirstChild(childName, true)

					local child2 = child and child:FindFirstChild("CheckmarkDay" .. tostring(data.DayIndex), true)
					if child2 then
						child2.ImageTransparency = 1
						local claimScale = child2:FindFirstChild("ClaimScale")
						if claimScale then
							claimScale.Scale = 4
							TweenService:Create(claimScale, TweenInfo.new(0.35, Enum.EasingStyle.Back), {
								Scale = 1,
							}):Play()
						end
						TweenService:Create(child2, TweenInfo.new(0.25), { ImageTransparency = 0 }):Play()
					end
					task.delay(0.9, close)
				end,
			},
			if not claimable then {
				Text = scopeText,
				Width = 120,
				Color = Theme.Colors.CloseButton,
				TextColor = Theme.Menu.Text,
				StrokeColor = Theme.Menu.NavigationColors.Cancel.Accent,
				BackgroundColor = Theme.Menu.NavigationColors.Cancel.Fill,
				GradientColor = Theme.Menu.NavigationColors.Cancel.Gradient,
				OnClick = close,
			} else nil,
		},
	})

	local button = screenGui:FindFirstChild(claimable and "Button1" or "Button2", true)
	if UserInputService.GamepadEnabled and button and button:IsA("GuiButton") then
		GuiService.SelectedObject = button
	end
	while not done and peek(open) do
		task.wait()
	end
	task.wait(0.2)
	if UserInputService.GamepadEnabled and GuiService.SelectedObject == button then
		GuiService.SelectedObject = if selectedObject and selectedObject.Parent then selectedObject else nil
	end
	fn = nil
	scope:doCleanup()
end

local function worker()
	while true do
		bindableEvent.Event:Wait()
		while v do
			local v2 = v
			v = nil
			if workspace:GetAttribute("PlaceType") == "Lobby" then
				NotifyController.WaitUntilIdle()
				PopupQueue.Enter(PopupQueue.Priority.DailyReward)
				if not v then
					local success, result = pcall(show, v2)
					if not success then
						warn("[DailyRewardController] " .. tostring(result))
					end
				end
				PopupQueue.Leave()
			end
		end
	end
end

function DailyRewardController.Start()
	if done then
		return
	end
	done = true
	ReplicatedStorage.common.Remotes:WaitForChild("DailyRewardRemote").OnClientEvent:Connect(function(p)
		if type(p) ~= "table" then
			return
		end
		scheduleRolloverCheck(p)
		if p.ShowPopup then
			v = p
			if fn then
				fn()
			end
			bindableEvent:Fire()
		end
	end)
	task.spawn(worker)
end

return DailyRewardController