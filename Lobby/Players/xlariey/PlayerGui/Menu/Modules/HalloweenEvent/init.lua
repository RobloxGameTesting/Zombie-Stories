local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TextService = game:GetService("TextService")
local UserInputService = game:GetService("UserInputService")

local Fusion = require(ReplicatedStorage.Packages.Fusion)
local fusion_utils = require(ReplicatedStorage.common.fusion_utils)
local Theme = require(ReplicatedStorage.common.ZS_Framework.UI.Theme)
local UIKit = require(ReplicatedStorage.common.ZS_Framework.UI.UIKit)
local EventData = require(ReplicatedStorage.common.ZS_Shared.EventData)
local ItemData = require(ReplicatedStorage.common.ItemData)
local LimitedBundles = require(ReplicatedStorage.common.ZS_Shared.Data.LimitedBundles)

local Art = require(script.Art)
local Dims = require(script.Dims)
local Palette = require(script.Palette)
local Parts = require(script.Parts)
local View = require(script.View)
local Clock = require(script.Clock)
local Shop = require(script.Shop)
local Challenges = require(script.Challenges)
local Rank = require(script.Rank)
local ClaimFx = require(script.ClaimFx)
local TestHook = require(script.TestHook)
local EventTheme = require(script.EventTheme)

local peek = Fusion.peek

local HalloweenEvent = {}

local EVENT_IDS = EventTheme.EVENT_IDS
local durations = { 0.25, 0.5, 1, 2 }

local LocalPlayer = Players.LocalPlayer
local v
local event
local scope
local flag = false

local innerScope
local id
local fn
local v2 = {}
local value
local count = 0
local count2 = 0

local v3 = { Closers = {} }

local testHook

HalloweenEvent.ActiveEventId = EventTheme.ActiveEventId

function HalloweenEvent.IsActive()
	return event ~= nil and EventTheme.IsOpen(event.Id)
end

local function snapshot()
	local data = v and v.Data or {}
	return {
		Stats = data.Stats,
		Quests = data.Quests,
		EventCurrency = data.EventCurrency,
		ZBucks = data.Progression and data.Progression.ZBucks or 0,
	}
end

local function refreshSnapshot()
	local data = v and v.Data or {}
	v2.Row:set(table.clone(View.Row(data, event)))
	v2.PlayerData:set(snapshot())
end

local function apply(data)
	local data2 = v.Data
	data2.EventCurrency = data.EventCurrency or {}
	data2.Quests = data.Quests or data2.Quests
	if data.Stats and data2.Stats then
		data2.Stats.UniqueAwards = data.Stats.UniqueAwards or {}
	end
	if data.Progression and data2.Progression and data.Progression.ZBucks ~= nil then
		data2.Progression.ZBucks = data.Progression.ZBucks
	end
	refreshSnapshot()
end

local function toast(text, level)
	count += 1
	local thisCount = count
	v2.Toast:set({ Text = text or "", Kind = level })
	if testHook then
		testHook.Log("Toast", { Text = text or "", Style = level })
	end
	task.delay(3, function()
		if count == thisCount then
			v2.Toast:set({ Text = "" })
		end
	end)
end

local function liftTooltip(flag) -- 1 equivalent call inferred from this helper
	local itemInfo = v.UI and v.UI.ItemInfo
	if not itemInfo then
		return
	end
	if not flag then
		if v3.Home then
			for _, v4 in v3.Moved do
				if v4.Parent == v3.Gui then
					v4.Parent = v3.Home
				end
			end
		end
		v3.Home, v3.Moved = nil, nil
		return
	end
	local parent = itemInfo.Parent
	local screenGui = parent and parent:FindFirstAncestorWhichIsA("ScreenGui")
	if not screenGui or v3.Gui and parent == v3.Gui then
		return
	end
	if not v3.Gui then
		v3.Gui = Instance.new("ScreenGui")
		v3.Gui.Name = "HalloweenEventTooltip"
		v3.Gui.ResetOnSpawn = false
		v3.Gui.DisplayOrder = 26
		v3.Gui.Parent = LocalPlayer:WaitForChild("PlayerGui")
	end
	v3.Gui.IgnoreGuiInset = screenGui.IgnoreGuiInset
	v3.Gui.ScreenInsets = screenGui.ScreenInsets
	v3.Gui.ZIndexBehavior = screenGui.ZIndexBehavior
	v3.Home = parent
	v3.Moved = { itemInfo, parent:FindFirstChild("ItemInfoTags") }
	for _, v4 in v3.Moved do
		v4.Parent = v3.Gui
	end
end

local function flash(slot, text)
	count2 += 1
	local thisCount = count2
	v2.FlashSlot:set(slot)
	UIKit.UISounds.Error()
	if testHook then
		testHook.Log("FlashStart", { Slot = slot, Text = text })
		testHook.Log("Sound", { Name = "UISounds.Error", SoundId = UIKit.UISounds.ErrorSound.SoundId })
	end
	task.delay(1.5, function()
		if count2 == thisCount then
			v2.FlashSlot:set(nil)
			if testHook then
				testHook.Log("FlashEnd", { Slot = slot })
			end
		end
	end)
end

local function current() -- 4 equivalent calls inferred from this helper
	return { Row = peek(v2.Row), Data = peek(v2.PlayerData) }
end

local function reconcile(p, p2, callback, callback2, callback3) -- 1 equivalent call inferred from this helper
	v2.Pending:set(true)
	value = nil
	local current2 = current() -- inferred equivalent call
	local startTime = os.clock()
	if callback then
		callback()
	end
	task.spawn(function()
		local actionConfirmed = false
		for _, duration in ipairs(durations) do
			task.wait(duration)
			if value then
				break
			end
			local fetched = v.Fetch()
			if fetched then
				apply(fetched)
				actionConfirmed = View.ActionConfirmed(event, p, p2, current2, current(), Clock.Now()) -- inferred equivalent call
				if actionConfirmed then
					break
				end
			end
		end
		if callback2 then
			callback2()
		end
		if actionConfirmed then
			callback3(current2)
		elseif value then
			toast(value, "Error")
		else
			toast("Something went wrong. Try again.", "Error")
		end
		value = nil

		task.wait(math.max(0, event.Shop.RateLimitSeconds - (os.clock() - startTime)))
		v2.Pending:set(false)
	end)
end

local function buyOffer(data)
	if peek(v2.Pending) or not peek(v2.Loaded) then
		return
	end
	local offerInfo = View.OfferInfo(data, ItemData.List[data.ItemId])
	local offer = View.Offer(event, data, peek(v2.Row), peek(v2.PlayerData).ZBucks)
	v.Shop.HandleItemClick({
		Type = "HW26Candy",
		EventId = event.Id,
		Currency = data.Currency,
		Name = offerInfo.Name,
		ItemId = data.ItemId,
		Slot = data.Slot,
		Price = offer.Price,
		Balance = offer.Balance,
		ConfirmText = View.ConfirmText(offerInfo.Name, offer, event.CurrencyName),
		OnInsufficient = function()
			if offer.ZBucks then
				HalloweenEvent.Close()
			else
				flash(data.Slot, View.NeedMoreText(offer.Need))
			end
		end,

		OnSubmitted = function()
			reconcile("HW26Buy", data.Slot, nil, nil, function() -- inferred equivalent call
				toast("PURCHASE COMPLETE", "Success")
			end)
		end,
	})
end

local function buyBundle(p) -- 1 equivalent call inferred from this helper
	if not peek(v2.Loaded) or not p then
		return
	end
	p.Type = "LimitedBundle"
	v.Shop.HandleItemClick(p)
end

local function contribute(p)
	local contribution = View.Contribution(event, peek(v2.Row))
	if peek(v2.Pending) or not peek(v2.Loaded) or contribution.Max then
		return
	end

	if View.Balance(peek(v2.Row)) < p then
		return
	end
	reconcile(
		"HW26Contribute",
		p,
		function()
			ReplicatedStorage.common.Remotes.Net:FireServer("EventContribute", event.Id, p)
		end,
		nil,
		function(p)
			local rank = View.Rank(peek(v2.Row), event)
			if View.Rank(p.Row, event) < rank then
				v2.JustRanked:set(rank)
				toast(View.RankReachedToast(event, rank), "Success")
				task.delay(3, function()
					if peek(v2.JustRanked) == rank then
						v2.JustRanked:set(nil)
					end
				end)
			end
		end
	)
end

local function balanceOf(target) -- 1 equivalent call inferred from this helper
	if target == "Candy" then
		return View.Balance(peek(v2.Row))
	elseif target == "ZBucks" then
		return tonumber(peek(v2.PlayerData).ZBucks) or 0
	end
	return nil
end

local function claim(data)
	if peek(v2.Pending) or not peek(v2.Loaded) or data.Button.State ~= "Claim" then
		return
	end
	local v = { Kind = data.Kind, Id = data.Id }
	local target = ClaimFx.Target(data.Reward)
	local balance = balanceOf(target) -- inferred equivalent call
	local current2 = current() -- inferred equivalent call
	v2.ClaimFx.press(data, balance)
	reconcile("HW26Claim", v, function()
		ReplicatedStorage.common.Remotes.Net:FireServer("EventClaim", event.Id, data.Kind, data.Id)
	end, function()
		if not View.ActionConfirmed(event, "HW26Claim", v, current2, current(), Clock.Now()) then -- inferred equivalent call
			v2.ClaimFx.fail(data)
		end
	end, function()
		v2.ClaimFx.play(data, balance, balanceOf(target))
	end)
end

local function selectTab(p) -- 2 equivalent calls inferred from this helper
	if p ~= peek(v2.Tab) and v2.ClaimFx then
		v2.ClaimFx.cancel()
	end
	v2.Tab:set(p)
end

local function tabButton(scope, dims, p, text, layoutOrder)
	return UIKit.CategoryButton({
		scope = scope,
		Name = p .. "Tab",
		LayoutOrder = layoutOrder,
		Size = UDim2.fromOffset(dims.TabW, dims.TabH),
		Text = text,
		TextMaxSize = dims.TabSize,
		Selected = scope:Computed(function(use)
			return use(v2.Tab) == p
		end),
		AccentColor3 = Palette.Accent,
		SelectedBackgroundColor3 = Color3.new(1, 1, 1),
		SelectedBackgroundTransparency = 0,
		UnselectedBackgroundColor3 = Color3.new(1, 1, 1),
		UnselectedBackgroundTransparency = 0,
		SelectedStrokeColor3 = Palette.Accent,
		UnselectedStrokeColor3 = Palette.TabBorder,
		SelectedTextColor3 = Color3.new(1, 1, 1),
		UnselectedTextColor3 = Color3.new(1, 1, 1),
		GradientColor = scope:Computed(function(use)
			return if use(v2.Tab) == p then Palette.SelectedTabFill else Palette.ButtonGradient
		end),
		ZIndex = Theme.ZIndex.Header + 2,
		OnClick = function()
			selectTab(p) -- inferred equivalent call
		end,
	})
end

local function textWidth(text, fontSize, font) -- 4 equivalent calls inferred from this helper
	return TextService:GetTextSize(text, fontSize, font, Vector2.new(10000, 10000)).X
end

local function pillWidth(dims, currentText) -- 2 equivalent calls inferred from this helper
	return dims.PillPadL
		+ dims.PillIcon
		+ 6
		+ textWidth(currentText, dims.PillSize, Theme.Menu.Fonts.Button) -- inferred equivalent call
		+ dims.PillPadR
		+ 2
end

local function zbucksScale(p) -- 2 equivalent calls inferred from this helper
	return p.PillH / 38
end

local function zbucksWidth(dims, text) -- 2 equivalent calls inferred from this helper
	return (10 + textWidth(text, 18, Theme.Menu.Fonts.Button) + 6 + 24 + 5 + 2) * zbucksScale(dims) -- inferred equivalent call
end

local function zbucksFormat(value) -- 3 equivalent calls inferred from this helper
	return function(p)
		return View.ZBucksText(p, value) .. " Z$"
	end
end

local function balancePill(scope, dims, props)
	return Parts.Inset(scope, {
		Name = props.Name,
		LayoutOrder = props.LayoutOrder,
		Size = UDim2.fromOffset(0, dims.PillH),
		AutomaticSize = Enum.AutomaticSize.X,
		BackgroundColor3 = Color3.new(1, 1, 1),
		Gradient = Palette.ButtonGradient,
		Corner = dims.PillH,
		ZIndex = Theme.ZIndex.Header + 2,
		Children = {
			Parts.Stroke(scope, props.StrokeColor3, 1),
			Parts.List(scope, { Padding = 6 }),
			scope:New("UIPadding")({
				PaddingLeft = UDim.new(0, dims.PillPadL),
				PaddingRight = UDim.new(0, dims.PillPadR),
			}),
			props.Icon,
			Parts.Text(scope, {
				Name = "Amount",
				LayoutOrder = 2,
				Text = props.Text,
				TextSize = dims.PillSize,
				TextColor3 = props.TextColor3,
				ZIndex = Theme.ZIndex.Header + 3,
			}),
		},
	})
end

local function popSlot(scope, p, layoutOrder, instance, udim)
	local size = scope:Value(udim)
	local uiScale = scope:New("UIScale")({ Name = "Pop" })
	local function measure()
		local vector = instance.AbsoluteSize / math.max(peek(v2.Scale), 0.01)
		if uiScale.Scale == 1 and vector.X > 0 then
			size:set(UDim2.fromOffset(math.ceil(vector.X), math.ceil(vector.Y)))
		end
	end
	table.insert(scope, instance:GetPropertyChangedSignal("AbsoluteSize"):Connect(measure))
	table.insert(scope, uiScale:GetPropertyChangedSignal("Scale"):Connect(measure))
	return scope:New("Frame")({
		Name = p .. "Slot",
		LayoutOrder = layoutOrder,
		Size = size,
		BackgroundTransparency = 1,
		ZIndex = Theme.ZIndex.Header + 2,
		[scope.Children] = {
			scope:New("Frame")({
				Name = "Pop",
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.fromScale(0.5, 0.5),
				Size = UDim2.fromScale(1, 1),
				BackgroundTransparency = 1,
				ZIndex = Theme.ZIndex.Header + 2,
				[scope.Children] = { uiScale, instance },
			}),
		},
	}), uiScale
end

local v4 = { Stroke = 2, Radius = 8, Recess = 5, PadX = 22 }
local function eventRowHeight(p) -- 4 equivalent calls inferred from this helper
	return if v2.ShowEventRow then p.TabH + v4.Stroke else 0
end

local function topRounded(scope, props)
	return scope:New("Frame")({
		Name = props.Name,
		Position = props.Position,
		Size = props.Size,
		BackgroundColor3 = props.Color,
		BorderSizePixel = 0,
		ZIndex = props.ZIndex,
		[scope.Children] = {
			scope:New("UICorner")({ CornerRadius = UDim.new(0, props.Radius) }),
			scope:New("Frame")({
				Name = "SquareBottom",
				Position = UDim2.fromScale(0, 0.5),
				Size = UDim2.fromScale(1, 0.5),
				BackgroundColor3 = props.Color,
				BorderSizePixel = 0,
				ZIndex = props.ZIndex,
			}),
		},
	})
end

local function eventTab(scope, dims, name, layoutOrder)
	local text = EventTheme.ShortName(EventData.GetEvent(name))
	local flag = name == event.Id
	local value = scope:Value(false)
	local recess = if flag then 0 else v4.Recess

	local stroke = if flag then 0 else v4.Stroke
	local color = if flag then Palette.Border else Palette.Border:Lerp(Color3.new(), 0.25)
	local scopeColor = scope:Computed(function(use)
		if flag then
			return Palette.HeaderBand
		end
		return Palette.Panel:Lerp(Color3.new(), if use(value) then 0.1 else 0.3)
	end)
	local topRounded2 = topRounded(scope, {
		Name = "Fill",
		Position = UDim2.fromOffset(v4.Stroke, recess + v4.Stroke),
		Size = UDim2.new(1, -2 * v4.Stroke, 1, -(recess + v4.Stroke + stroke)),
		Color = scopeColor,
		Radius = v4.Radius - v4.Stroke,
		ZIndex = 2,
	})
	local frames = {
		topRounded(scope, {
			Name = "Edge",
			Position = UDim2.fromOffset(0, recess),
			Size = UDim2.new(1, 0, 1, -(recess + stroke)),
			Color = color,
			Radius = v4.Radius,
			ZIndex = 1,
		}),
		topRounded2,
		scope:New("TextLabel")({
			Name = "Label",
			Position = UDim2.fromOffset(0, recess),
			Size = UDim2.new(1, 0, 1, -(recess + stroke)),
			BackgroundTransparency = 1,
			Text = text,
			Font = Theme.Menu.Fonts.Button,
			TextSize = dims.TabSize,
			TextColor3 = scope:Computed(function(use)
				return if flag or use(value) then Color3.new(1, 1, 1) else Palette.Muted
			end),
			ZIndex = 4,
		}),
	}
	if flag then
		table.insert(
			frames,
			scope:New("Frame")({
				Name = "Accent",
				Position = UDim2.fromOffset(v4.Stroke + v4.Radius / 2, v4.Stroke),
				Size = UDim2.new(1, -2 * v4.Stroke - v4.Radius, 0, 3),
				BackgroundColor3 = Palette.Accent,
				BorderSizePixel = 0,
				ZIndex = 3,
				[scope.Children] = { scope:New("UICorner")({ CornerRadius = UDim.new(0, 2) }) },
			})
		)
	end

	return scope:New("TextButton")({
		Name = name,
		LayoutOrder = layoutOrder,
		Size = UDim2.fromOffset(
			math.max(dims.TabW, textWidth(text, dims.TabSize, Theme.Menu.Fonts.Button) + 2 * v4.PadX), -- inferred equivalent call
			eventRowHeight(dims) -- inferred equivalent call
		),

		BackgroundTransparency = 1,
		AutoButtonColor = false,
		Text = "",
		ZIndex = 1,
		[scope.OnEvent("MouseEnter")] = function()
			value:set(true)
		end,
		[scope.OnEvent("MouseLeave")] = function()
			value:set(false)
		end,
		[scope.OnEvent("Activated")] = function()
			if not flag then
				fn(name)
			end
		end,
		[scope.Children] = frames,
	})
end

local function eventRow(scope, dims)
	local list = {
		scope:New("UIScale")({ Scale = v2.Scale }),

		Parts.List(scope, { Padding = dims.TabGap }),
		scope:New("UIPadding")({ PaddingLeft = UDim.new(0, dims.PadL + (dims == Dims.Phone and 2 or 3)) }),
	}
	for i, eventId in ipairs(EventTheme.OpenEventIds()) do
		table.insert(list, eventTab(scope, dims, eventId, i))
	end
	local yOffset = eventRowHeight(dims) -- inferred equivalent call
	return scope:New("Frame")({
		Name = "EventTabs",
		AnchorPoint = Vector2.new(0.5, 1),
		Position = scope:Computed(function(use)
			return UDim2.new(0.5, 0, 0.5, (yOffset - dims.Window.Y) / 2 * use(v2.Scale))
		end),
		Size = UDim2.fromOffset(dims.Window.X, yOffset),
		BackgroundTransparency = 1,

		ZIndex = Theme.ZIndex.Content + 1,
		[scope.Children] = list,
	})
end

local function header(scope, dims, compact)
	local text = scope:Computed(function(use)
		return View.HeaderTimer(event, use(v2.Now))
	end)
	local children = {
		Parts.List(scope, { Padding = dims.TabGap, HorizontalAlignment = Enum.HorizontalAlignment.Center }),
		scope:New("UIPadding")({
			PaddingLeft = UDim.new(0, if compact then 2 else 3),
			PaddingRight = UDim.new(0, if compact then 2 else 3),
		}),
	}
	local list = EventTheme.Tabs(event)
	for i, item in ipairs(list) do
		table.insert(children, tabButton(scope, dims, item[1], item[2], i))
	end
	local sum = #list * dims.TabW + (#list - 1) * dims.TabGap + (compact and 2 or 3) * 2
	local yOffset = dims.TabH + (compact and 2 or 3) * 2

	local scopeText = scope:Computed(function(use)
		local shownCandy = use(v2.ShownCandy)
		if use(v2.Loaded) then
			return (View.FormatInteger(if shownCandy ~= nil then shownCandy else View.Balance(use(v2.Row))))
		end
		return "LOADING"
	end)

	local value = scope:Value(Vector2.zero)
	local value2 = scope:Value(Vector2.zero)
	local computed = scope:Computed(function(use)
		local scale = math.max(use(v2.Scale), 0.01)
		local text = View.PerkChip(event, View.Rank(use(v2.Row), event))

		local v
		if not compact and use(v2.Tab) == "Shop" and text then
			v = textWidth(text, dims.ChipSize, Theme.Menu.Fonts.Button) + 22 -- inferred equivalent call
		else
			v = 0
		end

		local playerData = use(v2.PlayerData)
		local zBucks = playerData.ZBucks
		local sum2 = use(value).X / scale + dims.HeaderGap + sum
		local x = dims.Window.X - dims.PadL - dims.PadR - sum2 - dims.CloseSize - 2 * dims.HeaderGap
		return View.HeaderFit(
			x,
			dims.HeaderGap,
			pillWidth(dims, use(scopeText)), -- inferred equivalent call
			zbucksWidth(dims, zbucksFormat(false)(zBucks)), -- inferred equivalent call
			v
		)
	end)
	local scopeComputed = scope:Computed(function(use)
		return use(computed).ShortZ
	end)

	local size = scope:Computed(function(use): UDim2
		local scale = math.max(use(v2.Scale), 0.01)
		local x = dims.Window.X
			- dims.PadL
			- dims.PadR
			- use(value).X / scale
			- use(value2).X / scale
			- 2 * dims.HeaderGap
		return UDim2.fromOffset(math.max(sum, math.floor(x)), yOffset)
	end)
	local close = UIKit.CloseButton({
		scope = scope,
		Size = UDim2.fromOffset(dims.CloseSize, dims.CloseSize),
		ZIndex = Theme.ZIndex.Header + 4,
		TextSize = if compact then 18 else 20,
		OnClick = function()
			HalloweenEvent.Close()
		end,
	})
	close.Name = "Close"
	close.LayoutOrder = 4
	local icon = Art.Candy(scope, {
		LayoutOrder = 1,
		Size = UDim2.fromOffset(dims.PillIcon, dims.PillIcon),
		ZIndex = Theme.ZIndex.Header + 3,
	})
	local instance = balancePill(scope, dims, {
		Name = "CandyBalance",
		LayoutOrder = 2,
		StrokeColor3 = Palette.CandyStroke,
		Icon = icon,
		Text = scopeText,
		TextColor3 = scope:Computed(function(use)
			return if use(v2.Loaded) then Color3.new(1, 1, 1) else Palette.Muted
		end),
	})
	local udim = UDim2.fromOffset(pillWidth(dims, peek(scopeText)), dims.PillH) -- inferred equivalent call
	local v5, uiScale = popSlot(scope, "Candy", 2, instance, udim)
	v2.ClaimFx.mountPill("Candy", uiScale, instance:FindFirstChildOfClass("UIStroke"), icon)
	return scope:New("Frame")({
		Name = "Header",
		Size = UDim2.new(1, 0, 0, dims.HeaderH),
		BackgroundColor3 = Palette.HeaderBand,
		BorderSizePixel = 0,
		ZIndex = Theme.ZIndex.Header,
		[scope.Children] = {
			scope:New("UIGradient")({
				Rotation = 90,
				Transparency = NumberSequence.new(0, 0.65),
			}),
			scope:New("Frame")({
				Name = "Line",
				AnchorPoint = Vector2.new(0, 1),
				Position = UDim2.fromScale(0, 1),
				Size = UDim2.new(1, 0, 0, 2),
				BackgroundColor3 = Palette.HeaderLine,
				BackgroundTransparency = Palette.HeaderLineTransparency,
				BorderSizePixel = 0,
				ZIndex = Theme.ZIndex.Header + 1,
			}),
			scope:New("Frame")({
				Name = "Left",
				Position = UDim2.fromOffset(dims.PadL, 0),
				Size = UDim2.new(0, 0, 1, 0),
				AutomaticSize = Enum.AutomaticSize.X,
				BackgroundTransparency = 1,
				ZIndex = Theme.ZIndex.Header + 1,
				[scope.Children] = {
					Parts.List(scope, { Padding = dims.HeaderGap }),
					scope:New("Frame")({
						Name = "TitleStack",
						LayoutOrder = 1,
						Size = UDim2.fromOffset(0, dims.HeaderH),
						AutomaticSize = Enum.AutomaticSize.X,
						BackgroundTransparency = 1,
						ZIndex = Theme.ZIndex.Header + 1,
						[scope.Out("AbsoluteSize")] = value,
						[scope.Children] = {
							Parts.List(scope, {
								Direction =
									if compact then Enum.FillDirection.Vertical else Enum.FillDirection.Horizontal,
								VerticalAlignment = Enum.VerticalAlignment.Center,
								Padding = if compact then 3 else 10,
							}),
							Parts.Text(scope, {
								Name = "Title",
								LayoutOrder = 1,
								Text = string.upper(event.Title),
								Font = Theme.Menu.Fonts.Title,
								TextSize = dims.TitleSize,
								Outline = 2,
								ZIndex = Theme.ZIndex.Header + 2,
							}),
							Parts.Chip(scope, {
								Name = "Timer",
								LayoutOrder = 2,
								Height = dims.ChipH,
								Text = text,
								TextSize = dims.ChipSize,
								PadX = 8,
								TextColor3 = scope:Computed(function(use)
									if View.IsUrgent(event, use(v2.Now)) then
										return Palette.Error
									end
									return Palette.Accent
								end),
								StrokeColor3 = Palette.Border,
								ZIndex = Theme.ZIndex.Header + 2,
							}),
						},
					}),
					Parts.Inset(scope, {
						Name = "Tabs",
						LayoutOrder = 2,
						Size = size,
						StrokeColor3 = Palette.Border,
						StrokeThickness = 1,
						ZIndex = Theme.ZIndex.Header + 1,
						Children = children,
					}),
				},
			}),
			scope:New("Frame")({
				Name = "Right",
				AnchorPoint = Vector2.new(1, 0),
				Position = UDim2.new(1, -dims.PadR, 0, 0),
				Size = UDim2.new(0, 0, 1, 0),
				AutomaticSize = Enum.AutomaticSize.X,
				BackgroundTransparency = 1,
				ZIndex = Theme.ZIndex.Header + 1,
				[scope.Out("AbsoluteSize")] = value2,
				[scope.Children] = {
					Parts.List(scope, {
						HorizontalAlignment = Enum.HorizontalAlignment.Right,
						Padding = dims.HeaderGap,
					}),
					Parts.Chip(scope, {
						Name = "Perk",
						LayoutOrder = 1,
						Height = dims.ChipH,
						Visible = scope:Computed(function(use)
							return use(computed).Perk
						end),
						Text = scope:Computed(function(use)
							return View.PerkChip(event, View.Rank(use(v2.Row), event)) or ""
						end),
						TextSize = dims.ChipSize,
						TextColor3 = Palette.SecondaryText,
						StrokeColor3 = Palette.Secondary,
						ZIndex = Theme.ZIndex.Header + 2,
					}),
					v5,
					scope:Computed(function(use, scope)
						local result = use(scopeComputed)
						local instance = UIKit.Currency({
							scope = scope,
							Name = "ZBucksBalance",
							LayoutOrder = 3,
							Size = UDim2.fromOffset(0, 38),
							Scale = zbucksScale(dims), -- inferred equivalent call
							ZIndex = Theme.ZIndex.Header + 2,
							Amount = scope:Computed(function(use)
								local zBucks = tonumber(use(v2.PlayerData).ZBucks) or 0
								local shownZBucks = use(v2.ShownZBucks)
								return if shownZBucks ~= nil then shownZBucks else zBucks
							end),
							Format = zbucksFormat(result), -- inferred equivalent call
							ShowPlus = true,
							PaddingLeft = 10,
							PaddingRight = 5,
							StrokeColor3 = Theme.Menu.NavigationColors.Play.Accent,

							OnClick = function()
								if _G.MenuDebounce == true or not v.OnShopZBucks then
									return
								end
								HalloweenEvent.Close()
								v.OnShopZBucks()
							end,
						})
						local xOffset = zbucksWidth(dims, zbucksFormat(result)(peek(v2.PlayerData).ZBucks)) -- inferred equivalent call
						local v6, uiScale = popSlot(scope, "ZBucks", 3, instance, UDim2.fromOffset(xOffset, dims.PillH))
						local uiStroke = instance:FindFirstChildOfClass("UIStroke")
						v2.ClaimFx.mountPill("ZBucks", uiScale, uiStroke, instance:FindFirstChild("Amount"))
						return v6
					end),
					close,
				},
			}),
		},
	})
end

local function toastLabel(scope, dims)
	return Parts.Chip(scope, {
		Name = "Toast",
		AnchorPoint = Vector2.new(0.5, 1),
		Position = UDim2.new(0.5, 0, 1, -dims.ToastBottom),
		Height = dims.ToastH,
		PadX = 18,
		Visible = scope:Computed(function(use)
			return use(v2.Toast).Text ~= ""
		end),
		Text = scope:Computed(function(use)
			return use(v2.Toast).Text
		end),
		TextSize = dims.ToastSize,
		TextColor3 = scope:Computed(function(use)
			return if use(v2.Toast).Kind == "Success" then Theme.Menu.Positive else Color3.new(1, 1, 1)
		end),

		StrokeColor3 = scope:Computed(function(use)
			local kind = use(v2.Toast).Kind
			if kind == "Error" then
				return Palette.Error
			elseif kind == "Success" then
				return Theme.Menu.AccentSoft
			end
			return Palette.Accent
		end),
		StrokeThickness = 2,
		ZIndex = Theme.ZIndex.Tooltip,
	})
end

local function window(scope, compact)
	local dims = if compact then Dims.Phone else Dims.Desktop
	local v5 = {
		Config = event,
		Dims = dims,
		Compact = compact,
		Data = v.Data,
		UI = v.UI or {},
		TooltipClosers = v3.Closers,
		Row = v2.Row,
		PlayerData = v2.PlayerData,
		Loaded = v2.Loaded,
		Pending = v2.Pending,
		Now = v2.Now,
		Phase = v2.Phase,
		Open = v2.Open,
		Tab = v2.Tab,
		Scale = v2.Scale,
		InteractionEnabled = v2.InteractionEnabled,
		FlashSlot = v2.FlashSlot,
		JustRanked = v2.JustRanked,
		Claiming = v2.Claiming,
		ClaimLanded = v2.ClaimLanded,
		ClaimFx = v2.ClaimFx,
		OnBuy = buyOffer,
		OnBundle = buyBundle,
		OnContribute = contribute,
		OnClaim = claim,
		Toast = toast,
		Debug = testHook,
	}

	local function page(p, p2, contentPadding, children)
		return UIKit.ScrollList({
			scope = scope,
			Name = p .. "Page",
			Position = UDim2.fromOffset(dims.PageL - p2, dims.PageT - p2),
			Size = UDim2.new(1, -2 * (dims.PageL - p2), 1, -(dims.PageT - p2) - (dims.PageB - p2)),
			Visible = scope:Computed(function(use)
				return use(v2.Tab) == p
			end),
			Padding = UDim.new(0, dims.Gap),
			ContentPadding = contentPadding,
			Scale = v2.Scale,
			ScrollBarThickness = dims.ScrollW,
			ScrollBarImageColor3 = Palette.ScrollThumb,
			ZIndex = Theme.ZIndex.Content,
			Children = children,
		})
	end

	local frame = scope:New("Frame")({
		Name = "ClaimFxLayer",
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		Active = false,
		ZIndex = Theme.ZIndex.Modal,
	})
	v2.ClaimFx.mountLayer(frame)

	local set = {}
	for _, v6 in ipairs(EventTheme.Tabs(event)) do
		set[v6[1]] = true
	end
	local children = {
		scope:New("UIScale")({ Scale = v2.Scale }),
		header(scope, dims, compact),
	}
	if set.Shop then
		table.insert(children, page("Shop", 0, dims.ShopScrollPad, Shop.Build(scope, v5)))
	end
	if set.Challenges then
		table.insert(children, page("Challenges", 0, dims.ScrollPad, Challenges.Build(scope, v5)))
	end
	if set.Rank then
		table.insert(
			children,
			if compact then page("Rank", 0, dims.ScrollPad, Rank.Build(scope, v5)) else page("Rank", 3, 3, Rank.Build(scope, v5))
		)
	end

	table.insert(children, frame)
	table.insert(children, toastLabel(scope, dims))
	v2.Card = UIKit.Card({
		scope = scope,
		Name = "EventWindow",
		AnchorPoint = Vector2.new(0.5, 0.5),

		Position = scope:Computed(function(use)
			return UDim2.new(0.5, 0, 0.5, eventRowHeight(dims) / 2 * use(v2.Scale)) -- inferred equivalent call
		end),
		Size = UDim2.fromOffset(dims.Window.X, dims.Window.Y),
		BackgroundColor3 = Palette.Panel,
		StrokeColor3 = Palette.Border,
		StrokeThickness = 2,
		ClipsDescendants = true,
		ZIndex = Theme.ZIndex.Content,
		Children = children,
	})
	if v2.ShowEventRow then
		return { v2.Card, eventRow(scope, dims) }
	end
	return v2.Card
end

local function build()
	flag = true
	id = event.Id
	EventTheme.Apply(event)
	innerScope = scope:innerScope()

	local scope2 = innerScope
	local viewport = fusion_utils.useViewport()
	local value = scope2:Value(Vector2.zero)
	local function viewportSize(use) -- 2 equivalent calls inferred from this helper
		local vector = use(value)
		if vector.X <= 0 or vector.Y <= 0 then
			vector = use(viewport)
		end
		return vector
	end
	v2.Compact = scope2:Computed(function(use)
		local forceCompact = use(v2.ForceCompact)
		if forceCompact ~= nil then
			return forceCompact
		end
		local vector = viewportSize(use) -- inferred equivalent call
		return UserInputService.TouchEnabled and vector.X > 0 and math.min(vector.X, vector.Y) < 600
	end)

	v2.ShowEventRow = #EventTheme.OpenEventIds() >= 2

	v2.Scale = scope2:Computed(function(use): number
		local vector = viewportSize(use) -- inferred equivalent call
		local v = if use(v2.Compact) then Dims.Phone else Dims.Desktop
		local window2 = v.Window
		if vector.X <= 0 or vector.Y <= 0 then
			return 1
		end
		return math.min(1, vector.X * 0.96 / window2.X, vector.Y * 0.94 / (window2.Y + eventRowHeight(v))) -- inferred equivalent call
	end)
	v2.InteractionEnabled = scope2:Computed(function(use)
		return not use(v2.Pending)
	end)
	v2.ClaimFx = ClaimFx.Create(scope2, {
		Claiming = v2.Claiming,
		ShownCandy = v2.ShownCandy,
		ShownZBucks = v2.ShownZBucks,
		ClaimLanded = v2.ClaimLanded,
		Pending = v2.Pending,
		Open = v2.Open,
		Tab = v2.Tab,
		Dims = function()
			return if peek(v2.Compact) then Dims.Phone else Dims.Desktop
		end,
		OnLand = function()
			toast("REWARD CLAIMED", "Success")
		end,
		Debug = testHook,
	})

	scope2:New("ScreenGui")({
		Name = "HalloweenEventUI",
		Parent = LocalPlayer:WaitForChild("PlayerGui"),
		ResetOnSpawn = false,
		IgnoreGuiInset = false,
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling,

		DisplayOrder = 14,
		Enabled = v2.Open,
		[scope2.Out("AbsoluteSize")] = value,
		[scope2.Children] = scope2:Computed(function(use, scope)
			return window(scope, use(v2.Compact))
		end),
	})
	table.insert(
		scope2,
		UserInputService.InputBegan:Connect(function(input)
			if input.KeyCode == Enum.KeyCode.Escape and peek(v2.Open) then
				HalloweenEvent.Close()
			end
		end)
	)
end

local function selectEvent(id2)
	if event and event.Id == id2 then
		return
	end
	event = assert(EventData.GetEvent(id2), "Event config missing: " .. tostring(id2))
	if flag and id ~= id2 then
		innerScope:doCleanup()
		innerScope, flag, id = nil, false, nil
		v2.Card = nil
	end
	refreshSnapshot()
end

fn = function(id): boolean
	if not event or event.Id == id or peek(v2.Pending) or not EventTheme.IsOpen(id) then
		return false
	end
	if v2.ClaimFx then
		v2.ClaimFx.cancel()
	end
	for k in v3.Closers do
		k()
	end
	selectEvent(id)
	build()
	v2.Tab:set(EventTheme.Tabs(event)[1][1])
	v2.Now:set(Clock.Now())
	return true
end

local function testApi()
	local function handler(request, p) -- 7 equivalent calls inferred from this helper
		return assert(testHook.Get(request, p), string.format("HW26TestHook: no %s %s yet", request, tostring(p)))
	end
	local function prompt() -- 2 equivalent calls inferred from this helper
		return assert(v.Shop.DebugPrompt, "HW26TestHook: LobbyShop prompt seam missing")
	end
	local function lobbyPrompt() -- 4 equivalent calls inferred from this helper
		return require(script.Parent.LobbyPromptModal)
	end
	return {
		OpenMainShop = function(p)
			v.Shop.OpenShop(p)
		end,
		CloseMainShop = function()
			v.Shop.CloseShop()
		end,

		HudClick = function()
			HalloweenEvent.HudClick()
			return HalloweenEvent.IsOpen()
		end,

		Close = function()
			HalloweenEvent.Close()
			return HalloweenEvent.IsOpen()
		end,

		SwitchEvent = function(id)
			fn(id)
			return event.Id
		end,

		SelectTab = function(p)
			local v = false
			for _, v5 in ipairs(EventTheme.Tabs(event)) do
				v = v or v5[1] == p
			end
			assert(v, "HW26TestHook: bad tab")
			selectTab(p) -- inferred equivalent call
			return peek(v2.Tab)
		end,
		PressBundle = function()
			buyBundle(LimitedBundles.GetByBundleId(event.FeaturedBundleId)) -- inferred equivalent call
		end,

		PressTile = function(p)
			handler("Tile", p).Press() -- inferred equivalent call
		end,

		HoverTile = function(p, p2): boolean
			local hover = handler("Tile", p).Hover -- inferred equivalent call
			if hover then
				hover(p2 ~= false)
			end
			return hover ~= nil
		end,

		HoverBundle = function(p, p2): boolean
			local hover = handler("Bundle", p).Hover -- inferred equivalent call
			if hover then
				hover(p2 ~= false)
			end
			return hover ~= nil
		end,

		HoverReward = function(p, p2): boolean
			local hover = (testHook.Get("RewardHover", p) or {}).Hover
			if hover then
				hover(p2 ~= false)
			end
			return hover ~= nil
		end,

		HoverRankOutfit = function(p): boolean
			local hover = (testHook.Get("RankOutfit", 1) or {}).Hover
			if hover then
				hover(p ~= false)
			end
			return hover ~= nil
		end,

		Contribute = function(p)
			local contribute2 = handler("Contribute", p) -- inferred equivalent call
			if contribute2.Press then
				contribute2.Press()
				return contribute2.Amount
			end
			return nil
		end,

		PressPrompt = function(key)
			local result = prompt() -- inferred equivalent call
			assert(result.Buttons[key], "HW26TestHook: no prompt button " .. tostring(key))()
			return peek(result.Open)
		end,
		ReadPrompt = function()
			local result = prompt() -- inferred equivalent call
			local purchaseConfirmation = result.Screen and result.Screen:FindFirstChild("PurchaseConfirmation", true)
			local body = purchaseConfirmation and purchaseConfirmation:FindFirstChild("Body", true)
			return {
				Open = peek(result.Open),
				Text = peek(result.Text),
				BodyText = body and body.Text,
				ContentText = body and body.ContentText,
				RichText = body and body.RichText,
			}
		end,

		ReadLobbyPrompt = function()
			local debugPrompt = lobbyPrompt().DebugPrompt -- inferred equivalent call
			local buttons = {}
			for button in debugPrompt and debugPrompt.Buttons or {} do
				table.insert(buttons, button)
			end
			table.sort(buttons)
			return {
				Open = debugPrompt ~= nil,
				Name = debugPrompt and debugPrompt.Name,
				Text = debugPrompt and debugPrompt.Text,
				Buttons = buttons,
				Sound = debugPrompt and debugPrompt.Sound,
			}
		end,

		PressLobbyPrompt = function(key): boolean
			local debugPrompt = assert(lobbyPrompt().DebugPrompt, "HW26TestHook: no lobby prompt open") -- inferred equivalent call
			assert(debugPrompt.Buttons[key], "HW26TestHook: no lobby prompt button " .. tostring(key))()
			return lobbyPrompt().DebugPrompt ~= nil -- inferred equivalent call
		end,
		Tooltip = function()
			local itemInfo = v.UI and v.UI.ItemInfo
			local nameLabel = itemInfo and itemInfo:FindFirstChild("NameLabel", true)
			local innerFrame = itemInfo and itemInfo:FindFirstChild("InnerFrame")
			local screenGui = itemInfo and itemInfo:FindFirstAncestorWhichIsA("ScreenGui")
			return {
				ItemId = testHook.TooltipItemId,
				Name = nameLabel and nameLabel.Text,
				Visible = itemInfo and itemInfo.Visible,
				InnerY = innerFrame and innerFrame.Position.Y.Scale,
				Parent = itemInfo and itemInfo.Parent and itemInfo.Parent:GetFullName(),
				DisplayOrder = screenGui and screenGui.DisplayOrder,
				LiftedChildren = if v3.Gui then #v3.Gui:GetChildren() else 0,
			}
		end,

		RankFx = function()
			return handler("RankFx", "Capstone")() -- inferred equivalent call
		end,
		RankBar = function()
			return handler("RankFx", "Bar")() -- inferred equivalent call
		end,

		PressClaim = function(p)
			local press = handler("Claim", p).Press -- inferred equivalent call
			assert(press, "HW26TestHook: Claim " .. tostring(p) .. " is not claimable")
			press()
			return peek(v2.Pending)
		end,

		ReadRow = function(p)
			local child = v2.Card and v2.Card:FindFirstChild("Goal_" .. tostring(p), true)
			if not child then
				return { Present = false }
			end
			local claimedOverlay = child:FindFirstChild("ClaimedOverlay")
			local check = child:FindFirstChild("Check")
			local childClaim = child:FindFirstChild("Claim", true)
			local label = childClaim and childClaim:FindFirstChild("Label")
			local stamp = check and check:FindFirstChild("Stamp")
			local glyph = check and check:FindFirstChild("Glyph")

			local vector = glyph
				and glyph.AbsolutePosition + glyph.AbsoluteSize / 2 - check.AbsolutePosition - check.AbsoluteSize / 2
			return {
				Present = true,
				Size = { child.AbsoluteSize.X, child.AbsoluteSize.Y },
				OverlayVisible = claimedOverlay and claimedOverlay.Visible,
				OverlayTransparency = claimedOverlay and claimedOverlay.BackgroundTransparency,
				OverlaySize = claimedOverlay and { claimedOverlay.AbsoluteSize.X, claimedOverlay.AbsoluteSize.Y },
				CheckVisible = check and check.Visible,
				CheckSize = check and { check.AbsoluteSize.X, check.AbsoluteSize.Y },
				CheckStamp = stamp and stamp.Scale,
				CheckClass = check and check.ClassName,
				CheckImage = glyph and glyph.Image,
				CheckImageColor = glyph and {
					math.round(glyph.ImageColor3.R * 255),
					math.round(glyph.ImageColor3.G * 255),
					math.round(glyph.ImageColor3.B * 255),
				},
				CheckGlyphSize = glyph and { glyph.AbsoluteSize.X, glyph.AbsoluteSize.Y },
				CheckGlyphCenterOffset = vector and { vector.X, vector.Y },
				CheckGlyphTransparency = glyph and glyph.ImageTransparency,
				Button = childClaim ~= nil and childClaim.Visible,
				ButtonText = label and label.Text,
			}
		end,

		ReadPills = function()
			local candyBalance = v2.Card and v2.Card:FindFirstChild("CandyBalance", true)
			local zBucksBalance = v2.Card and v2.Card:FindFirstChild("ZBucksBalance", true)
			local amount = candyBalance and candyBalance:FindFirstChild("Amount")
			local zBucksBalanceAmount = zBucksBalance and zBucksBalance:FindFirstChild("Amount")
			return {
				Candy = amount and amount.Text,
				ZBucks = zBucksBalanceAmount and zBucksBalanceAmount.Text,
				ShownCandy = peek(v2.ShownCandy),
				ShownZBucks = peek(v2.ShownZBucks),
			}
		end,

		ReadRankRow = function()
			local function xy(vector) -- 5 equivalent calls inferred from this helper
				return { vector.X, vector.Y }
			end
			local tileRankCols = math.min((if peek(v2.Compact) then Dims.Phone else Dims.Desktop).TileRankCols, 9)
			local rankRow = {}
			for i = 1, 9 do
				local child = v2.Card and v2.Card:FindFirstChild("Rank" .. i, true)
				local name = child and child:FindFirstChild("Name", true)
				local rewards = child and child:FindFirstChild("Rewards", true)
				if child then
					local v = {
						Row = (i - 1) // tileRankCols + 1,
						Col = (i - 1) % tileRankCols + 1,
						TileX = child.AbsolutePosition.X,
						TileY = child.AbsolutePosition.Y,
						TileSize = xy(child.AbsoluteSize), -- inferred equivalent call
						NameX = name and name.AbsolutePosition.X,
						NameY = name and name.AbsolutePosition.Y,
						Rewards = {},
					}
					for _, guiObject in rewards and rewards:GetChildren() or {} do
						if guiObject:IsA("GuiObject") then
							local texts = {}
							for _, label in guiObject:GetDescendants() do
								if label:IsA("TextLabel") then
									table.insert(texts, {
										Name = label.Name,
										Text = label.Text,
										TextFits = label.TextFits,
										TextBounds = xy(label.TextBounds), -- inferred equivalent call
										AbsSize = xy(label.AbsoluteSize), -- inferred equivalent call
									})
								end
							end
							table.insert(v.Rewards, {
								Name = guiObject.Name,
								AbsPos = xy(guiObject.AbsolutePosition), -- inferred equivalent call
								AbsSize = xy(guiObject.AbsoluteSize), -- inferred equivalent call
								Texts = texts,
							})
						end
					end
					rankRow[i] = v
				end
			end
			return rankRow
		end,

		ReadDailyCap = function()
			local dailyCap = v2.Card and v2.Card:FindFirstChild("DailyCap", true)
			local label = dailyCap and dailyCap:FindFirstChild("Label")
			local lock = dailyCap and dailyCap:FindFirstChild("Lock")
			local dailyCap2 = View.DailyCap(event, peek(v2.Row), Clock.Now())
			return {
				Visible = HalloweenEvent.IsOpen() and peek(v2.Tab) == "Rank" and dailyCap ~= nil and dailyCap.Visible,
				Text = label and label.Text,
				Count = dailyCap2.Count,
				Cap = dailyCap2.Cap,
				ResetIn = dailyCap2.ResetIn,
				Locked = dailyCap2.Locked,
				LockVisible = lock ~= nil and lock.Visible,
				AbsolutePosition = dailyCap and { dailyCap.AbsolutePosition.X, dailyCap.AbsolutePosition.Y },
				AbsoluteSize = dailyCap and { dailyCap.AbsoluteSize.X, dailyCap.AbsoluteSize.Y },
				TextFits = label and label.TextFits,
			}
		end,

		ForceCompact = function(p)
			v2.ForceCompact:set(if p ~= nil then p == true else nil)
			return v2.Compact and peek(v2.Compact)
		end,
		PreviewTime = function(preview)
			Clock.SetPreview(preview)
			v2.Now:set(Clock.Now())
		end,
		State = function()
			local now = Clock.Now()
			local row = peek(v2.Row)
			return {
				Open = HalloweenEvent.IsOpen(),
				Phase = View.Phase(event, now),
				Urgent = View.IsUrgent(event, now),
				HeaderTimer = View.HeaderTimer(event, now),
				CardTimer = View.CardTimer(event, now),
				Tab = peek(v2.Tab),
				Loaded = peek(v2.Loaded),
				Pending = peek(v2.Pending),
				Compact = v2.Compact and peek(v2.Compact),
				Scale = v2.Scale and peek(v2.Scale),
				Toast = peek(v2.Toast).Text,
				Claiming = peek(v2.Claiming) and peek(v2.Claiming).Id,
				FlashSlot = peek(v2.FlashSlot),
				Rank = View.Rank(row, event),
				Balance = View.Balance(row),
				ZBucks = peek(v2.PlayerData).ZBucks,
				TouchEnabled = UserInputService.TouchEnabled,
				LastInput = UserInputService:GetLastInputType().Name,

				LobbyPrompt = lobbyPrompt().DebugPrompt ~= nil, -- inferred equivalent call
				PromptActive = _G.PromptActive == true,
				MenuDebounce = _G.MenuDebounce == true,
			}
		end,
		Log = function(p)
			return testHook.Entries(p)
		end,
		ClearLog = function()
			testHook.Clear()
		end,
	}
end

function HalloweenEvent.Init(p)
	if scope then
		return
	end
	v = p

	event = assert(EventData.GetEvent(HalloweenEvent.ActiveEventId() or EVENT_IDS[1]), "Event config missing")
	scope = Fusion.scoped(Fusion, fusion_utils)
	v2.Open = scope:Value(false)
	v2.Tab = scope:Value("Shop")
	v2.Row = scope:Value({})
	v2.PlayerData = scope:Value({})
	v2.Loaded = scope:Value(false)
	v2.Pending = scope:Value(false)
	v2.Now = scope:Value(Clock.Now())
	v2.Phase = scope:Computed(function(use)
		return View.Phase(event, use(v2.Now))
	end)
	v2.Toast = scope:Value({ Text = "" })
	v2.FlashSlot = scope:Value(nil)
	v2.JustRanked = scope:Value(nil)

	v2.Claiming = scope:Value(nil)
	v2.ShownCandy = scope:Value(nil)
	v2.ShownZBucks = scope:Value(nil)
	v2.ClaimLanded = scope:Value(false)
	v2.ForceCompact = scope:Value(nil)
	refreshSnapshot()
	testHook = TestHook.Create(RunService:IsStudio())
	if testHook then
		HalloweenEvent.Debug = testApi()
		testHook.Expose(LocalPlayer:WaitForChild("PlayerGui"), HalloweenEvent.Debug)
	end
	table.insert(
		scope,
		ReplicatedStorage.common.Remotes.NotifyRemote.OnClientEvent:Connect(function(value2, p)
			if p == EventTheme.NotifyHeader(event) and peek(v2.Pending) then
				value = if type(value2) == "string" and value2 ~= "" then value2 else "Purchase declined."
			end
		end)
	)
end

function HalloweenEvent.Open(): boolean
	if not scope or peek(v2.Open) then
		return false
	end
	local id2 = HalloweenEvent.ActiveEventId()
	if not id2 then
		return false
	end
	selectEvent(id2)

	if flag and v2.ShowEventRow ~= (#EventTheme.OpenEventIds() >= 2) then
		innerScope:doCleanup()
		innerScope, flag, id = nil, false, nil
		v2.Card = nil
	end
	if not flag then
		build()
	end
	v2.Tab:set(EventTheme.Tabs(event)[1][1])
	v2.Now:set(Clock.Now())
	if not peek(v2.Pending) then
		v2.Loaded:set(false)
	end
	v2.Open:set(true)
	liftTooltip(true)
	if v.OnOpened then
		v.OnOpened()
	end
	task.spawn(function()
		while peek(v2.Open) do
			v2.Now:set(Clock.Now())
			if not HalloweenEvent.IsActive() or peek(v2.Phase) == "Closed" then
				local id = HalloweenEvent.ActiveEventId()
				if not id or not fn(id) then
					HalloweenEvent.Close()
					return
				end
			end
			task.wait(1)
		end
	end)
	task.spawn(function()
		local fetched = v.Fetch()
		if fetched and not peek(v2.Pending) then
			apply(fetched)
		elseif not fetched then
			refreshSnapshot()
			toast(
				"Could not refresh your " .. string.lower(event.CurrencyName) .. ". Showing your last known balance.",
				"Error"
			)
		end
		v2.Loaded:set(true)
	end)
	return true
end

function HalloweenEvent.Close()
	if not scope or not peek(v2.Open) then
		return
	end

	if v2.ClaimFx then
		v2.ClaimFx.cancel()
	end
	v2.Open:set(false)
	for k in v3.Closers do
		k()
	end
	liftTooltip(false) -- inferred equivalent call
	if v.OnClosed then
		v.OnClosed()
	end
end

function HalloweenEvent.HudClick()
	if _G.MenuDebounce ~= true then
		HalloweenEvent.Toggle()
	end
end

function HalloweenEvent.Toggle()
	if HalloweenEvent.IsOpen() then
		HalloweenEvent.Close()
	else
		HalloweenEvent.Open()
	end
end

function HalloweenEvent.IsOpen(): boolean
	return scope ~= nil and peek(v2.Open) == true
end

function HalloweenEvent.UpdatePlayerData()
	if scope then
		refreshSnapshot()
	end
end

return HalloweenEvent