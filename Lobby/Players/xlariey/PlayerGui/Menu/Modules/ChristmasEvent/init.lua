local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local GuiService = game:GetService("GuiService")
local UserInputService = game:GetService("UserInputService")
local Fusion = require(ReplicatedStorage.Packages.Fusion)
local fusion_utils = require(ReplicatedStorage.common.fusion_utils)
local Theme = require(ReplicatedStorage.common.ZS_Framework.UI.Theme)
local UIKit = require(ReplicatedStorage.common.ZS_Framework.UI.UIKit)
local Parts = require(script.Parent.HalloweenEvent.Parts)
local Clock = require(script.Parent.HalloweenEvent.Clock)
local ItemData = require(ReplicatedStorage.common.ItemData)
local ShopView = require(script.ShopView)
local Theme2 = require(script.Theme)
local Schedule = require(script.Schedule)
local View = require(script.View)
local Dims = require(script.Dims)
local Helpers = require(script.Helpers)
local ClaimFx = require(script.ClaimFx)
local Reconcile = require(script.Reconcile)
local RollController = require(script.RollController)
local RollReveal = require(script.RollReveal)
local IntroCutscene = require(script.IntroCutscene)
local Sounds = require(script.Sounds)
local DevHook = require(script.DevHook)

local byTab = {
	Roll = require(script.Tabs.Roll),
	Naughty = require(script.Tabs.Naughty),
	Challenges = require(script.Tabs.Challenges),
	Bundles = require(script.Tabs.Bundles),
}
local peek = Fusion.peek

local ChristmasEvent = {}
local player, scope, Debug, screenGui
local dict = {}
local v = { Closers = {} }
local count = 0
local count2 = 0
local count3 = 0
local count4 = 0
local onClosed
local count5 = 0
local count6 = 0
local v2
local flag = false

local function liftTooltip(flag) -- 1 equivalent call inferred from this helper
	local itemInfo = player.UI.ItemInfo
	if not itemInfo then
		return
	end
	if not flag then
		for _, v3 in v.Moved or {} do
			if v3.Parent == v.Gui then
				v3.Parent = v.Home
			end
		end
		v.Moved, v.Home = nil, nil
		return
	end
	local parent = itemInfo.Parent
	local screenGui = parent and parent:FindFirstAncestorWhichIsA("ScreenGui")
	if not screenGui then
		return
	end
	if not v.Gui then
		v.Gui = Instance.new("ScreenGui")
		v.Gui.Name = "ChristmasEventTooltip"
		v.Gui.ResetOnSpawn = false
		v.Gui.DisplayOrder = 26
		v.Gui.Parent = player.PlayerGui
	end
	v.Gui.IgnoreGuiInset = screenGui.IgnoreGuiInset
	v.Gui.ScreenInsets = screenGui.ScreenInsets
	v.Gui.ZIndexBehavior = screenGui.ZIndexBehavior
	local moved = { itemInfo, parent:FindFirstChild("ItemInfoTags") }
	v.Home = parent
	v.Moved = moved
	for _, v3 in v.Moved do
		v3.Parent = v.Gui
	end
end

local function toast(text, p)
	count2 += 1
	local thisCount = count2
	dict.Toast:set({ Text = text, Kind = p })
	if Debug then
		Debug.Log("Toast", { Text = text, Style = p })
	end
	task.delay(3, function()
		if thisCount == count2 then
			dict.Toast:set({ Text = "" })
		end
	end)
end

function ChristmasEvent.UpdatePlayerData()
	if not scope then
		return
	end
	local data = player.Data
	dict.Row:set(table.clone(View.Row(data, Schedule.Config())))
	dict.InventoryVersion:set(peek(dict.InventoryVersion) + 1)
	dict.PlayerData:set({
		ZBucks = data.Progression and data.Progression.ZBucks or 0,
		Stats = data.Stats,
		Quests = data.Quests,
		EventCurrency = data.EventCurrency,
	})
end

local function wallets() -- 2 equivalent calls inferred from this helper
	local data = player.Data
	local dataStoreKey = (Schedule.Config() or {}).DataStoreKey or Schedule.Id
	return data.EventCurrency and data.EventCurrency[dataStoreKey], data.Progression and data.Progression.ZBucks
end

local function apply(data, scope, zBucks, p)
	local data2 = player.Data
	local dataStoreKey = (Schedule.Config() or {}).DataStoreKey or Schedule.Id
	local eventCurrency = data2.EventCurrency or {}
	if eventCurrency[dataStoreKey] == scope then
		eventCurrency[dataStoreKey] = (data.EventCurrency or {})[dataStoreKey]
		data2.EventCurrency = eventCurrency
	end
	data2.Stats = data2.Stats or {}
	data2.Stats.UniqueAwards = data2.Stats.UniqueAwards or {}
	local uniqueAwards = data.Stats and data.Stats.UniqueAwards
	data2.Stats.UniqueAwards[dataStoreKey] = uniqueAwards and uniqueAwards[dataStoreKey]

	if
		p == count6
		and data.Progression
		and data.Progression.ZBucks ~= nil
		and data2.Progression
		and data2.Progression.ZBucks == zBucks
	then
		data2.Progression.ZBucks = data.Progression.ZBucks
	end
	ChristmasEvent.UpdatePlayerData()
end

function ChristmasEvent.OnPathResult(data)
	if not scope or not dict.Path or type(data) ~= "table" then
		return
	end
	count4 += 1
	local config = Schedule.Config()
	local data2 = player.Data
	if not config or not config.RewardPath then
		return
	end
	if data.Owned or data.Snowflakes ~= nil then
		data2.EventCurrency = data2.EventCurrency or {}
		local clone = table.clone(View.Row(data2, config))
		if data.Owned then
			clone.Path = { Owned = data.Owned }
		end
		if data.Snowflakes ~= nil then
			clone.Balance = data.Snowflakes
		end
		data2.EventCurrency[config.DataStoreKey] = clone
	end
	if data.ZBucks ~= nil then
		count6 += 1
		data2.Progression = data2.Progression or {}
		data2.Progression.ZBucks = data.ZBucks
	end
	ChristmasEvent.UpdatePlayerData()
	dict.Path.Result(data)
end

function ChristmasEvent.Refresh(): boolean
	if not ChristmasEvent.IsOpen() then
		return false
	end
	if peek(dict.Pending) then
		flag = true
		return false
	end
	count5 += 1
	local thisCount, thisCount2, v = count5, count, count6
	local v3, zBucks = wallets() -- inferred equivalent call

	local thisCount3 = count4
	local fetched = player.Fetch()
	if thisCount2 ~= count or thisCount ~= count5 then
		return false
	end
	if fetched then
		if thisCount3 == count4 then
			apply(fetched, v3, zBucks, v)
		end
		dict.DataLoaded:set(true)
	else
		toast("Could not refresh your balances.", "Error")
	end
	return fetched ~= nil
end

local function reconcile(p, p2)
	if peek(dict.Pending) then
		return false
	end
	count5 += 1
	dict.Pending:set(true)
	v2 = nil
	local startTime = os.clock()
	local v = count6
	local v3, zBucks = wallets() -- inferred equivalent call

	local thisCount = count4
	local function fetch()
		local fetched = player.Fetch()
		return if thisCount == count4 then fetched else player.Data
	end
	local success, result = pcall(function()
		local v4, data = Reconcile.Run(task.wait, fetch, p, function()
			return v2 ~= nil
		end)
		if data then
			if thisCount == count4 then
				apply(data, v3, zBucks, v)
			end
			dict.DataLoaded:set(true)
		end
		return v4
	end)
	local v4 = v2
	local duration = (p2 and p2.HoldSeconds or 0) - (os.clock() - startTime)
	if duration > 0 then
		task.delay(duration, function()
			dict.Pending:set(false)
		end)
	else
		dict.Pending:set(false)
	end
	return success and result, v4
end

local function flash(slot, p)
	count3 += 1
	local thisCount = count3
	dict.FlashSlot:set(slot)
	UIKit.UISounds.Error()
	if Debug then
		Debug.Log("FlashStart", { Slot = slot, Text = ShopView.NeedMoreText(p) })
	end
	task.delay(1.5, function()
		if thisCount == count3 then
			dict.FlashSlot:set(nil)
		end
	end)
end

local function buy(p)
	if peek(dict.Pending) or not peek(dict.Loaded) then
		return
	end
	local config = Schedule.Config()
	local offer = ShopView.Offer(config, p, peek(dict.Row), true, nil)
	local name = ItemData.List[p.ItemId].Name
	player.Shop.HandleItemClick({
		Type = "HW26Candy",
		BuyRemote = "XmasBuy",
		Currency = "Snowflakes",
		Slot = p.Slot,
		Name = name,
		ItemId = p.ItemId,
		Price = offer.Price,
		Balance = offer.Balance,
		ConfirmText = ShopView.ConfirmText(name, offer),
		OnInsufficient = function(p2)
			flash(p.Slot, p2)
		end,
		OnSubmitted = function()
			local thisCount = count
			local boughtCount = ShopView.BoughtCount(peek(dict.Row).Bought, p.Slot)
			v2 = nil
			dict.PendingSlot:set(p.Slot)
			task.spawn(function()
				local success, result, v = pcall(reconcile, function(p2)
					return ShopView.BoughtCount(View.Row(p2, config).Bought, p.Slot) > boughtCount
				end, { HoldSeconds = config.Shop.RateLimitSeconds })
				dict.PendingSlot:set(nil)
				if thisCount == count and (not success or not result) then
					toast(v or "Something went wrong. Try again.", "Error")
				end
			end)
		end,
	})
end

function ChristmasEvent.OpenLoadout()
	ChristmasEvent.Close()
	player.OnOpenLoadout()
end

function ChristmasEvent.HasPopupBanner(): boolean
	return Theme2.Image("PopupBanner") ~= nil
end

function ChristmasEvent.PopupBanner(p)
	local height = if peek(dict.Compact) then 54 else 62
	return Helpers.ImageSlot(p, "PopupBanner", {
		Size = UDim2.new(1, 0, 0, height),
		Width = 520,
		Height = height,
		SlotLabels = dict.SlotLabels,
	})
end

local function selectTab(tab): boolean
	local tab2 = View.ParseTab(tab)
	if not tab2 then
		return false
	end
	if tab2 ~= peek(dict.Tab) then
		if dict.ClaimFx then
			dict.ClaimFx.cancel()
		end
		for k in v.Closers do
			k()
		end
		dict.Selected:set(nil)
		dict.Tab:set(tab2)
	end
	return true
end

local function header(scope, Context)
	local dims = Context.Dims
	local headerLayout = View.HeaderLayout(dims)
	local compact = Context.Compact
	local window = Schedule.Window()
	local close = UIKit.CloseButton({
		scope = scope,
		AnchorPoint = Vector2.zero,
		Position = UDim2.fromOffset(headerLayout.Close, (dims.HeaderH - 44) / 2),
		Size = UDim2.fromOffset(44, 44),
		ZIndex = 8,
		OnClick = ChristmasEvent.Close,
	})
	close.Name = "Close"
	local imageSlot = Helpers.ImageSlot
	local xOffset = if compact then 124 else 225
	local list = {
		imageSlot(scope, "HeaderBanner", {
			Width = dims.Window.X,
			Height = dims.HeaderH,
			SlotLabels = dict.SlotLabels,
			TagPosition = UDim2.fromOffset(dims.Window.X * 0.54, dims.HeaderH + 2),
		}),
		imageSlot(scope, "HeaderSnowCap", {
			Size = UDim2.new(1, 0, 0, dims.CapH),
			Width = dims.Window.X,
			Height = dims.CapH,
			SlotLabels = dict.SlotLabels,
			ZIndex = 2,
			TagPosition = UDim2.fromOffset(dims.Window.X * 0.27, dims.HeaderH + 2),
		}),
		imageSlot(scope, "StringLights", {
			Size = UDim2.new(1, 0, 0, dims.LightsH),
			Position = UDim2.fromOffset(0, dims.HeaderH - dims.LightsH * 0.55),
			Width = dims.Window.X,
			Height = dims.LightsH,
			Pitch = dims.LightPitch,
			Twinkle = Context.Twinkle,
			SlotLabels = dict.SlotLabels,
			ZIndex = 3,
		}),
		Parts.Text(scope, {
			Name = "Title",
			Position = UDim2.fromOffset(dims.PageL, if compact then 6 else 14),
			Size = UDim2.fromOffset(xOffset, if compact then 18 else 30),
			Text = string.upper(window.Title),
			Font = Theme.Menu.Fonts.Title,
			MaxTextSize = dims.TitleSize,
			TextColor3 = Theme.Menu.Text,
			Outline = 1,
			ZIndex = 5,
		}),
		close,
	}
	local inset = Parts.Inset(scope, {
		Name = "TimerChip",
		Position = UDim2.fromOffset(if compact then dims.PageL else 250, if compact then 28 else 15),
		Size = UDim2.fromOffset(if compact then 124 else 182, if compact then 18 else 28),
		BackgroundColor3 = Theme.Menu.PanelInset,
		ZIndex = 4,
		Children = {
			Parts.Text(scope, {
				Name = "Timer",
				Position = UDim2.fromOffset(4, 0),
				Size = UDim2.new(1, -8, 1, 0),
				Text = scope:Computed(function(use)
					return View.HeaderTimer(window, use(dict.Now))
				end),
				MaxTextSize = if compact then 11 else 13,
				TextColor3 = Theme.Menu.Accent,
				TextXAlignment = Enum.TextXAlignment.Center,
				ZIndex = 5,
			}),
		},
	})
	table.insert(list, inset)
	for i, tab in View.Tabs do
		local selected = scope:Computed(function(use)
			return use(dict.Tab) == tab
		end)
		table.insert(
			list,
			UIKit.CategoryButton({
				scope = scope,
				Name = tab .. "Tab",
				Position = UDim2.fromOffset(
					dims.TabsX + (i - 1) * (dims.TabW + dims.TabGap),
					(dims.HeaderH - dims.TabH) / 2
				),
				Size = UDim2.fromOffset(dims.TabW, dims.TabH),
				Text = View.Labels[tab],
				TextMaxSize = dims.TabSize,
				Selected = selected,
				SelectedBackgroundColor3 = Color3.new(1, 1, 1),
				UnselectedBackgroundColor3 = Theme.Menu.PanelInset,
				UnselectedBackgroundTransparency = 0,
				GradientColor = scope:Computed(function(use)
					return if use(selected) then Theme.Menu.ButtonGradient else ColorSequence.new(Color3.new(1, 1, 1))
				end),
				UnselectedStrokeColor3 = scope:Computed(function(use)
					return if use(dict.Glow) == tab then Theme2.Colors.Ice else Theme.Menu.BorderUnselected
				end),
				UnselectedStrokeThickness = 1,
				ZIndex = 6,
				OnClick = function()
					selectTab(tab)
				end,
			})
		)
	end

	local tweenInfo = TweenInfo.new(0.35)
	local tween = scope:Tween(
		scope:Computed(function(use)
			return use(dict.Row).Balance or 0
		end),
		tweenInfo
	)
	local computed = scope:Computed(function(use)
		if not use(dict.Loaded) then
			return "LOADING"
		end
		return View.FormatInteger(use(dict.ShownCandy) or math.round(use(tween)))
	end)
	local instance, v = Helpers.BalancePill(scope, dims, computed, dict.SlotLabels)
	local v3, v4 = Helpers.PopSlot(
		scope,
		"Snowflakes",
		UDim2.fromOffset(headerLayout.Snowflakes, (dims.HeaderH - dims.PillH) / 2),
		UDim2.fromOffset(dims.PillW, dims.PillH),
		instance
	)
	dict.ClaimFx.mountPill("Snowflakes", v4, instance:FindFirstChildOfClass("UIStroke"), v)
	table.insert(list, v3)
	return scope:New("Frame")({
		Name = "Header",
		Size = UDim2.new(1, 0, 0, dims.HeaderH),
		BackgroundTransparency = 1,
		ZIndex = 5,
		[scope.Children] = list,
	})
end

local function window(scope, compact)
	local dims = if compact then Dims.Phone else Dims.Desktop
	local Context = {
		Config = Schedule.Config(),
		ChristmasUI = Theme2,
		Dims = dims,
		Compact = compact,
		Helpers = Helpers,
		Data = player.Data,
		UI = player.UI,
		Shop = player.Shop,
		Row = dict.Row,
		PlayerData = dict.PlayerData,
		Loaded = dict.Loaded,
		Pending = dict.Pending,
		Claiming = dict.Claiming,
		ClaimLanded = dict.ClaimLanded,
		DayOffset = dict.DayOffset,
		Now = dict.Now,
		Tab = dict.Tab,
		RollControl = dict.Roll,
		InventoryVersion = dict.InventoryVersion,
		Scale = dict.Scale,
		SlotLabels = dict.SlotLabels,
		ClaimFx = dict.ClaimFx,
		Buy = buy,
		FlashSlot = dict.FlashSlot,
		PendingSlot = dict.PendingSlot,
		Selected = dict.Selected,
		OpenLoadout = ChristmasEvent.OpenLoadout,
		Reconcile = reconcile,
		Refresh = ChristmasEvent.Refresh,
		Toast = toast,
		SelectTab = selectTab,
		SetTabGlow = function(p, tabGlow)
			dict.Glow:set(if tabGlow ~= false then p else nil)
		end,
		TooltipClosers = v.Closers,
		Debug = Debug,
		Twinkle = dict.Twinkle,
	}
	dict.Roll.Context = Context

	local frame = scope:New("Frame")({
		Name = "ClaimFxLayer",
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		ZIndex = 13,
	})
	dict.ClaimFx.mountLayer(frame)
	local children = { scope:New("UIScale")({ Scale = dict.Scale }), header(scope, Context), frame }
	for _, tab in View.Tabs do
		table.insert(
			children,
			scope:New("Frame")({
				Name = tab .. "Page",
				Position = UDim2.fromOffset(dims.PageL, dims.PageT),
				Size = UDim2.fromOffset(dims.PageW, dims.PageH),
				Visible = scope:Computed(function(use)
					return use(dict.Tab) == tab
				end),
				BackgroundTransparency = 1,
				ZIndex = 2,
				[scope.Children] = byTab[tab].Build(scope, Context),
			})
		)
	end

	table.insert(
		children,
		Parts.Chip(scope, {
			Name = "Toast",
			Text = scope:Computed(function(use)
				return use(dict.Toast).Text
			end),
			Visible = scope:Computed(function(use)
				return use(dict.Toast).Text ~= ""
			end),
			Height = if compact then 32 else 40,
			AnchorPoint = Vector2.new(0.5, 0),
			Position = UDim2.new(0.5, 0, 0, dims.PageT + 4),
			BackgroundColor3 = Theme.Menu.PanelInset,
			TextColor3 = scope:Computed(function(use)
				return if use(dict.Toast).Kind == "Error" then Theme2.Colors.Short else Theme.Menu.Text
			end),
			ZIndex = 16,
		})
	)

	if Debug then
		table.insert(children, DevHook.HelperSheet(scope, Context, dict.Sheet))
	end
	return Helpers.FrostedFrame(scope, {
		Name = "EventWindow",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromOffset(dims.Window.X, dims.Window.Y),
		Width = dims.Window.X,
		ClipsDescendants = true,
		SlotLabels = dict.SlotLabels,
		Children = children,
	})
end

local function build()
	dict.ClaimFx = ClaimFx.Create(scope, {
		Open = dict.Open,
		Tab = dict.Tab,
		Claiming = dict.Claiming,
		ShownCandy = dict.ShownCandy,
		ShownZBucks = dict.ShownZBucks,
		ShownGain = dict.ShownGain,
		ClaimLanded = dict.ClaimLanded,
		Pending = dict.Pending,
		Debug = Debug,
		Dims = function()
			return if peek(dict.Compact) then Dims.Phone else Dims.Desktop
		end,
		OnLand = function(p)
			if p.Spend and (not peek(dict.Open) or peek(dict.Tab) ~= "Path") then
				return
			end
			toast(p.LandText or "REWARD CLAIMED", "Success")
		end,
	})
	screenGui = scope:New("ScreenGui")({
		Name = "ChristmasEventUI",
		Parent = player.PlayerGui,
		DisplayOrder = 14,
		ResetOnSpawn = false,
		IgnoreGuiInset = false,
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling,

		Enabled = scope:Computed(function(use)
			return use(dict.Open) and not use(dict.Revealing)
		end),
		[scope.Out("AbsoluteSize")] = dict.GuiSize,
		[scope.Children] = scope:Computed(function(use, scope)
			return window(scope, use(dict.Compact))
		end),
	})
end

function ChristmasEvent.Init(p)
	if scope then
		return
	end
	player = p
	player.PlayerGui = Players.LocalPlayer:WaitForChild("PlayerGui")
	scope = Fusion.scoped(Fusion, fusion_utils)
	dict.InventoryVersion = scope:Value(0)
	for _, key in { "Open", "Revealing", "DataLoaded", "Pending", "SlotLabels", "ClaimLanded", "Sheet" } do
		dict[key] = scope:Value(false)
	end

	for _, key in {
		"Selected",
		"PendingSlot",
		"FlashSlot",
		"ForceLoaded",
		"Glow",
		"ForceCompact",
		"Claiming",
		"ShownCandy",
		"ShownZBucks",
		"ShownGain",
	} do
		dict[key] = scope:Value(nil)
	end
	dict.Loaded = scope:Computed(function(use)
		local forceLoaded = use(dict.ForceLoaded)
		return if forceLoaded == nil then use(dict.DataLoaded) else forceLoaded
	end)
	dict.Row, dict.PlayerData = scope:Value({}), scope:Value({})
	dict.Tab, dict.Toast, dict.Now = scope:Value("Roll"), scope:Value({ Text = "" }), scope:Value(Clock.Now())
	dict.DayOffset = scope:Value(Schedule.DayOffset())
	dict.GuiSize = scope:Value(Vector2.zero)
	local viewport = fusion_utils.useViewport()
	local computed = scope:Computed(function(use)
		local guiSize = use(dict.GuiSize)
		return if guiSize.X > 0 and guiSize.Y > 0 then guiSize else use(viewport)
	end)
	dict.Compact = scope:Computed(function(use)
		local forceCompact = use(dict.ForceCompact)
		if forceCompact ~= nil then
			return forceCompact
		end
		local vector = use(computed)
		return UserInputService.TouchEnabled and math.min(vector.X, vector.Y) < 600
	end)
	dict.Scale = scope:Computed(function(use): number
		local vector = use(computed)
		local window2 = (if use(dict.Compact) then Dims.Phone else Dims.Desktop).Window
		if vector.X > 0 and vector.Y > 0 then
			return math.min(1, 0.96 * vector.X / window2.X, 0.94 * vector.Y / window2.Y)
		end
		return 1
	end)
	dict.LightAlpha = scope:Value(0)
	dict.Twinkle = scope:Tween(dict.LightAlpha, TweenInfo.new(0.85, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut))
	ChristmasEvent.UpdatePlayerData()
	table.insert(
		scope,
		scope:Observer(dict.Pending):onChange(function()
			if not peek(dict.Pending) and flag then
				flag = false
				task.defer(ChristmasEvent.Refresh)
			end
		end)
	)

	dict.Roll = RollController.Create(scope, dict, player)
	dict.Roll.OnReceipt = ChristmasEvent.UpdatePlayerData
	dict.Roll.CanReveal = ChristmasEvent.IsOpen
	function dict.Roll.Announce(p)
		local text = "SAINT NICK GAVE YOU " .. string.upper(p.Name)
		if ChristmasEvent.IsOpen() then
			toast(text, "Success")
		else
			player.ShowToast(text)
		end
	end
	IntroCutscene.Init(player)
	local remotes = ReplicatedStorage.common.Remotes
	table.insert(
		scope,
		remotes.NotifyRemote.OnClientEvent:Connect(function(value, kind)
			if kind == "Christmas Snowflakes" and peek(dict.Pending) then
				if type(value) == "string" and value ~= "" then
					v2 = value
				else
					v2 = peek(dict.PendingSlot) and "Purchase declined." or "Something went wrong. Try again."
				end
			end
		end)
	)

	table.insert(
		scope,
		remotes.Net.OnClientEvent:Connect(function(kind, p)
			if kind == "XmasRollResult" then
				if type(p) == "table" and p.Forced and not ChristmasEvent.IsOpen() then
					ChristmasEvent.Open("Roll", { Preview = true })
				end
				dict.Roll.OnRoll(p)
			elseif kind == "XmasTurnInResult" then
				dict.Roll.OnTurnIn(p)
			elseif kind == "UpdateZBucks" then
				count6 += 1
			elseif kind == "XmasRefresh" or kind == "EventCurrencyRefresh" and p == Schedule.Id then
				ChristmasEvent.Refresh()
			end
		end)
	)

	table.insert(
		scope,
		ReplicatedStorage:GetAttributeChangedSignal("EventDayOffset_" .. Schedule.Id):Connect(function()
			dict.DayOffset:set(Schedule.DayOffset())
			ChristmasEvent.Refresh()
		end)
	)

	Debug = DevHook.Attach(player.PlayerGui, ChristmasEvent, dict, selectTab, player.UI, player.Shop)

	table.insert(
		scope,
		UserInputService.InputBegan:Connect(function(input)
			if input.KeyCode == Enum.KeyCode.Escape and ChristmasEvent.IsOpen() then
				ChristmasEvent.Close()
			end
		end)
	)
end

ChristmasEvent.IsActive = Schedule.IsActive

function ChristmasEvent.IsOpen()
	return scope ~= nil and peek(dict.Open)
end

function ChristmasEvent.Open(p, p2)
	local tab = View.ParseTab(p)
	if not scope or not tab then
		return false, "Use roll, naughty, challenges or bundles."
	end
	if p2 and p2.Preview then
		Schedule.SetPreview(true)
	end
	if not Schedule.IsPreview() and not Schedule.IsActive() then
		return false, "Christmas event is inactive."
	end
	if ChristmasEvent.IsOpen() then
		return selectTab(tab)
	end
	onClosed = p2 and p2.OnClosed
	player.CloseOthers()
	if not screenGui then
		build()
	end
	selectTab(tab)
	count += 1
	local thisCount = count
	dict.Now:set(Clock.Now())
	dict.DataLoaded:set(false)
	dict.Open:set(true)
	Sounds.Play("Bells")
	liftTooltip(true)
	player.OnOpened()
	task.spawn(function()
		while thisCount == count and ChristmasEvent.IsOpen() do
			local now = Clock.Now()
			dict.Now:set(now)
			if not Schedule.IsPreview() and not Schedule.IsActive(now) then
				ChristmasEvent.Close()
				return
			end
			local _, result = pcall(function()
				return GuiService.ReducedMotionEnabled
			end)
			dict.LightAlpha:set(if result == true or peek(dict.LightAlpha) > 0 then 0 else 0.42)
			task.wait(0.9)
		end
	end)
	task.spawn(ChristmasEvent.Refresh)
	return true
end

function ChristmasEvent.Close(): boolean
	if not ChristmasEvent.IsOpen() then
		return false
	end
	count += 1
	dict.ClaimFx.cancel()
	local result = RollReveal.Stop()
	dict.Open:set(false)
	dict.Revealing:set(false)
	if result then
		dict.Roll.Announce(result)
	end
	dict.Selected:set(nil)
	dict.FlashSlot:set(nil)
	dict.Sheet:set(false)
	dict.Glow:set(nil)
	dict.Toast:set({ Text = "" })
	for k in v.Closers do
		k()
	end
	liftTooltip(false) -- inferred equivalent call
	player.OnClosed()
	local onClosed2 = onClosed
	onClosed = nil
	if onClosed2 then
		onClosed2()
	end
	return true
end

function ChristmasEvent.Toggle()
	if ChristmasEvent.IsOpen() then
		return ChristmasEvent.Close()
	end
	return ChristmasEvent.Open("Roll")
end

function ChristmasEvent.HudClick()
	if _G.MenuDebounce == true then
		return false
	end
	if ChristmasEvent.IsOpen() then
		return ChristmasEvent.Close()
	end
	player.TravelToNick()
	return true
end

function ChristmasEvent.PlayIntro()
	if Schedule.IsActive() then
		task.spawn(Sounds.Preload)
	end
	IntroCutscene.Request()
end

return ChristmasEvent