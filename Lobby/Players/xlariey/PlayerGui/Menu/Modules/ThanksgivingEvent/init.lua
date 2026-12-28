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

local HalloweenEvent = script.Parent.HalloweenEvent
local Parts = require(HalloweenEvent.Parts)
local ClaimFx = require(HalloweenEvent.ClaimFx)
local Clock = require(HalloweenEvent.Clock)
local View = require(HalloweenEvent.View)

local Dims = require(script.Dims)
local Palette = require(script.Palette)
local View2 = require(script.View)
local Floors = require(script.Floors)
local Shop = require(script.Shop)
local TestHook = require(script.TestHook)

local peek = Fusion.peek

local ThanksgivingEvent = {}

local durations = { 0.25, 0.5, 1, 2 }

local list = { { "Floors", "FLOORS" }, { "Shop", "SHOP" } }

local Content = Theme.ZIndex.Content

local LocalPlayer = Players.LocalPlayer
local v
local event
local scope
local flag = false
local v2 = {}
local value
local count = 0
local count2 = 0
local v3 = { Closers = {} }

local testHook

function ThanksgivingEvent.IsActive(): boolean
	local event = EventData.GetEvent("THANKSGIVING2026")
	return event ~= nil
		and table.find(EventData.GetActiveEventIds(), "THANKSGIVING2026") ~= nil
		and Clock.Now() <= event.EndTimestamp
end

local function snapshot()
	local data = v and v.Data or {}
	return {
		Row = View2.Row(data, event),
		ZBucks = data.Progression and data.Progression.ZBucks or 0,
	}
end

local function refreshSnapshot() -- 5 equivalent calls inferred from this helper
	v2.PlayerData:set(snapshot())
end

local function apply(p)
	local data = v.Data
	data.EventFloors = p.EventFloors or {}
	if p.Progression and data.Progression and p.Progression.ZBucks ~= nil then
		data.Progression.ZBucks = p.Progression.ZBucks
	end
	refreshSnapshot() -- inferred equivalent call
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
		v3.Gui.Name = "ThanksgivingEventTooltip"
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

local function current() -- 2 equivalent calls inferred from this helper
	local playerData = peek(v2.PlayerData)
	return { Row = playerData.Row, ZBucks = playerData.ZBucks }
end

local function reconcile(kind: string, id, callback, callback2, callback3) -- 1 equivalent call inferred from this helper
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
				actionConfirmed = View2.ActionConfirmed(kind, id, current2, current()) -- inferred equivalent call
				if actionConfirmed then
					break
				end
			end
		end
		if callback2 then
			callback2(actionConfirmed)
		end
		if actionConfirmed then
			callback3(current2)
		elseif value then
			toast(value, "Error")
		else
			toast(
				kind == "TG26Claim" and "Claim not confirmed, try again" or "Purchase not confirmed, try again",
				"Error"
			)
		end
		value = nil

		task.wait(math.max(0, event.RateLimitSeconds - (os.clock() - startTime)))
		v2.Pending:set(false)
	end)
end

local function flash(id)
	count2 += 1
	local thisCount = count2
	v2.FlashId:set(id)
	UIKit.UISounds.Error()
	task.delay(1.5, function()
		if count2 == thisCount then
			v2.FlashId:set(nil)
		end
	end)
end

local function buyOffer(p)
	if peek(v2.Pending) or not peek(v2.Loaded) then
		return
	end
	local entry = p.Entry
	local zBucks = tonumber(peek(v2.PlayerData).ZBucks) or 0
	if zBucks < entry.Price then
		flash(entry.Id)
		return
	end
	local item = ItemData.List[entry.ItemId]
	v.Shop.HandleItemClick({
		Type = "TG26ZBucks",
		Currency = "ZBucks",
		Name = item and item.Name or entry.ItemId,
		ItemId = entry.ItemId,
		Slot = p.Index,
		Price = entry.Price,
		OnSubmitted = function()
			reconcile("TG26Buy", p.Index, nil, nil, function() -- inferred equivalent call
				toast("PURCHASE COMPLETE", "Success")
			end)
		end,
	})
end

local function buyBundle(p)
	if not peek(v2.Loaded) or not p then
		return
	end
	p.Type = "LimitedBundle"
	v.Shop.HandleItemClick(p)
end

local function selectFloor(value) -- 2 equivalent calls inferred from this helper
	if type(value) == "number" and event.Floors[value] then
		v2.Selected:set(value)
	end
end

local function claim(data)
	if peek(v2.Pending) or not peek(v2.Loaded) or data.Button.State ~= "Claim" then
		return
	end
	local id = data.Id
	local target = ClaimFx.Target(data.Reward)

	local zBucks = if target == "ZBucks" then tonumber(peek(v2.PlayerData).ZBucks) or 0 else nil
	v2.ClaimFx.press(data, zBucks)
	reconcile("TG26Claim", id, function()
		ReplicatedStorage.common.Remotes.Net:FireServer("TG26Claim", id)
	end, function(flag)
		if not flag then
			v2.ClaimFx.fail(data)
		end
	end, function()
		local zBucks2 = if target == "ZBucks" then tonumber(peek(v2.PlayerData).ZBucks) or 0 else nil

		v2.ClaimFx.play(data, zBucks, zBucks2)
	end)
end

local function selectTab(p) -- 3 equivalent calls inferred from this helper
	if p ~= peek(v2.Tab) and v2.ClaimFx then
		v2.ClaimFx.cancel()
	end
	v2.Tab:set(p)
end

local function tabButton(scope, data, p, text, layoutOrder)
	return UIKit.CategoryButton({
		scope = scope,
		Name = p .. "Tab",
		LayoutOrder = layoutOrder,
		Size = UDim2.fromOffset(data.TabW, data.TabH),
		Text = text,
		TextMaxSize = data.TabSize,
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

local function textWidth(text, fontSize, font) -- 1 equivalent call inferred from this helper
	return TextService:GetTextSize(text, fontSize, font, Vector2.new(10000, 10000)).X
end

local function zbucksPill(scope, dims, p, layoutOrder)
	local scale = dims.PillH / 38
	local function format(zBucks) -- 1 equivalent call inferred from this helper
		return View.ZBucksText(zBucks, p) .. " Z$"
	end
	local function estimate(zBucks) -- 1 equivalent call inferred from this helper
		return (10 + textWidth(format(zBucks), 18, Theme.Menu.Fonts.Button) + 6 + 24 + 5 + 2) * scale -- inferred equivalent call
	end
	local size = scope:Value(UDim2.fromOffset(estimate(peek(v2.PlayerData).ZBucks), dims.PillH)) -- inferred equivalent call
	local uiScale = scope:New("UIScale")({ Name = "Pop" })
	local guiObject = UIKit.Currency({
		scope = scope,
		Name = "ZBucksBalance",
		Size = UDim2.fromOffset(0, 38),
		Scale = scale,
		ZIndex = Theme.ZIndex.Header + 2,
		Amount = scope:Computed(function(use)
			local zBucks = tonumber(use(v2.PlayerData).ZBucks) or 0
			local shownZBucks = use(v2.ShownZBucks)
			return if shownZBucks ~= nil then shownZBucks else zBucks
		end),
		Format = format,
		ShowPlus = true,
		PaddingLeft = 10,
		PaddingRight = 5,
		StrokeColor3 = Theme.Menu.NavigationColors.Play.Accent,

		OnClick = function()
			if _G.MenuDebounce == true or not v.OnShopZBucks then
				return
			end
			ThanksgivingEvent.Close()
			v.OnShopZBucks()
		end,
	})
	local function measure()
		local vector = guiObject.AbsoluteSize / math.max(peek(v2.Scale), 0.01)
		if uiScale.Scale == 1 and vector.X > 0 then
			size:set(UDim2.fromOffset(math.ceil(vector.X), math.ceil(vector.Y)))
		end
	end
	table.insert(scope, guiObject:GetPropertyChangedSignal("AbsoluteSize"):Connect(measure))
	table.insert(scope, uiScale:GetPropertyChangedSignal("Scale"):Connect(measure))
	local uiStroke = guiObject:FindFirstChildOfClass("UIStroke")
	v2.ClaimFx.mountPill("ZBucks", uiScale, uiStroke, guiObject:FindFirstChild("Amount"))
	return scope:New("Frame")({
		Name = "ZBucksSlot",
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
				[scope.Children] = { uiScale, guiObject },
			}),
		},
	})
end

local function timerChip(scope, dims, p, layoutOrder)
	return Parts.Chip(scope, {
		Name = "Timer",
		LayoutOrder = layoutOrder,
		Height = dims.ChipH,
		Text = scope:Computed(function(use)
			return View2.Timer(event, use(v2.Now), p)
		end),
		TextSize = dims.ChipSize,
		PadX = 8,
		BackgroundColor3 = Palette.PanelInset,
		TextColor3 = scope:Computed(function(use)
			return if View2.IsUrgent(event, use(v2.Now)) then Palette.Error else Palette.Accent
		end),
		StrokeColor3 = Palette.Border,
		ZIndex = Theme.ZIndex.Header + 2,
	})
end

local function tabsHolder(scope, dims, layoutOrder)
	local children = {
		Parts.List(scope, { Padding = dims.TabGap }),
		scope:New("UIPadding")({
			PaddingLeft = UDim.new(0, 3),
			PaddingRight = UDim.new(0, 3),
		}),
	}
	for i, item in ipairs(list) do
		table.insert(children, tabButton(scope, dims, item[1], item[2], i))
	end
	return Parts.Inset(scope, {
		Name = "Tabs",
		LayoutOrder = layoutOrder,
		Size = UDim2.fromOffset(#list * dims.TabW + (#list - 1) * dims.TabGap + 6, dims.TabH + 6),
		BackgroundColor3 = Palette.PanelInset,
		StrokeColor3 = Palette.Border,
		StrokeThickness = 1,
		ZIndex = Theme.ZIndex.Header + 1,
		Children = children,
	})
end

local function closeButton(scope, dims, layoutOrder)
	local close = UIKit.CloseButton({
		scope = scope,
		Size = UDim2.fromOffset(dims.CloseSize, dims.CloseSize),
		ZIndex = Theme.ZIndex.Header + 4,
		TextSize = 20,
		OnClick = function()
			ThanksgivingEvent.Close()
		end,
	})
	close.Name = "Close"
	close.LayoutOrder = layoutOrder
	return close
end

local function desktopHeader(scope, dims)
	local header = event.Art and event.Art.Header
	return scope:New("Frame")({
		Name = "Header",
		Position = dims.Header.Position,
		Size = dims.Header.Size,
		BackgroundColor3 = Palette.HeaderBand,
		BorderSizePixel = 0,
		ZIndex = Theme.ZIndex.Header,
		[scope.Children] = {
			if header
				then scope:New("ImageLabel")({
					Name = "Art",
					Size = UDim2.fromScale(1, 1),
					BackgroundTransparency = 1,
					Image = header,
					ScaleType = Enum.ScaleType.Crop,
					ZIndex = Theme.ZIndex.Header,
				})
				else nil,

			scope:New("Frame")({
				Name = "Line",
				AnchorPoint = Vector2.new(0, 1),
				Position = UDim2.fromScale(0, 1),
				Size = UDim2.new(1, 0, 0, 2),
				BackgroundColor3 = Palette.Border,
				BorderSizePixel = 0,
				ZIndex = Theme.ZIndex.Header + 1,
			}),
			scope:New("Frame")({
				Name = "TitleStack",
				Position = UDim2.fromOffset(dims.HeaderPad, 0),
				Size = UDim2.new(0, 0, 1, 0),
				AutomaticSize = Enum.AutomaticSize.X,
				BackgroundTransparency = 1,
				ZIndex = Theme.ZIndex.Header + 1,
				[scope.Children] = {
					Parts.List(scope, {
						Direction = Enum.FillDirection.Vertical,
						VerticalAlignment = Enum.VerticalAlignment.Center,
						Padding = 6,
					}),
					Parts.Text(scope, {
						Name = "Title",
						LayoutOrder = 1,
						Text = string.upper(event.Title),
						Font = Theme.Menu.Fonts.Title,
						TextSize = dims.TitleSize,
						TextColor3 = Palette.HeaderText,
						Outline = 2,
						ZIndex = Theme.ZIndex.Header + 2,
					}),
					timerChip(scope, dims, false, 2),
				},
			}),
			scope:New("Frame")({
				Name = "Centre",
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.fromScale(0.5, 0.5),
				Size = UDim2.fromOffset(0, dims.TabH + 6),
				AutomaticSize = Enum.AutomaticSize.X,
				BackgroundTransparency = 1,
				ZIndex = Theme.ZIndex.Header + 1,
				[scope.Children] = {
					Parts.List(scope, {}),
					tabsHolder(scope, dims, 1),
				},
			}),
			scope:New("Frame")({
				Name = "Right",
				AnchorPoint = Vector2.new(1, 0),
				Position = UDim2.new(1, -dims.HeaderPad, 0, 0),
				Size = UDim2.new(0, 0, 1, 0),
				AutomaticSize = Enum.AutomaticSize.X,
				BackgroundTransparency = 1,
				ZIndex = Theme.ZIndex.Header + 1,
				[scope.Children] = {
					Parts.List(scope, { HorizontalAlignment = Enum.HorizontalAlignment.Right, Padding = 14 }),
					zbucksPill(scope, dims, false, 1),
					closeButton(scope, dims, 2),
				},
			}),
		},
	})
end

local function region(scope, dims, name, p, visible, children)
	local position = scope:Computed(function(use)
		return use(p).Position
	end)
	local size = scope:Computed(function(use)
		return use(p).Size
	end)
	if dims.Cards then
		return UIKit.Card({
			scope = scope,
			Name = name,
			Position = position,
			Size = size,
			Visible = visible,
			BackgroundColor3 = Palette.Panel,
			StrokeColor3 = Palette.Border,
			StrokeThickness = 2,
			ClipsDescendants = true,
			ZIndex = Content,
			Children = children,
		})
	end
	return scope:New("Frame")({
		Name = name,
		Position = position,
		Size = size,
		Visible = visible,
		BackgroundColor3 = Palette.PanelDeep,
		BackgroundTransparency = 0.15,
		ClipsDescendants = true,
		ZIndex = Content,
		[scope.Children] = {
			Parts.Corner(scope),
			Parts.Stroke(scope, Palette.Border, 1),
			children,
		},
	})
end

local function phoneHeader(scope, dims)
	return region(scope, dims, "Header", dims.Header, true, {
		scope:New("UIPadding")({
			PaddingLeft = UDim.new(0, dims.HeaderPad),
			PaddingRight = UDim.new(0, dims.HeaderPad),
		}),
		Parts.List(scope, { Padding = 6 }),
		tabsHolder(scope, dims, 1),
		timerChip(scope, dims, true, 2),
		zbucksPill(scope, dims, true, 3),
		closeButton(scope, dims, 4),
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
		BackgroundColor3 = Palette.PanelInset,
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
	local function onTab(p) -- 2 equivalent calls inferred from this helper
		return scope:Computed(function(use)
			return use(v2.Tab) == p
		end)
	end
	local v4 = {
		Config = event,
		Dims = dims,
		Compact = compact,
		Palette = Palette,
		Data = v.Data,
		UI = v.UI or {},
		TooltipClosers = v3.Closers,
		PlayerData = v2.PlayerData,
		Loaded = v2.Loaded,
		Pending = v2.Pending,
		Claiming = v2.Claiming,
		Selected = v2.Selected,
		Scale = v2.Scale,
		FlashId = v2.FlashId,
		InteractionEnabled = v2.InteractionEnabled,
		ClaimFx = v2.ClaimFx,
		OnClaim = claim,
		OnSelect = selectFloor,
		OnBuy = buyOffer,
		OnBundle = buyBundle,
		Debug = testHook,
	}
	local visible = onTab("Floors") -- inferred equivalent call
	function v4.Region(name, p, children)
		return region(scope, dims, name, p, visible, children)
	end
	local result = Floors.Build(scope, v4)
	v2.ScrollToCurrent = v4.ScrollToCurrent
	local visible2 = onTab("Shop") -- inferred equivalent call
	local shopBody = region(scope, dims, "ShopBody", dims.ShopBody, visible2, {
		UIKit.ScrollList({
			scope = scope,
			Name = "ShopPage",
			Size = UDim2.fromScale(1, 1),
			Padding = UDim.new(0, dims.Gap),
			ContentPadding = dims.ShopScrollPad,
			Scale = v2.Scale,
			ScrollBarThickness = dims.ScrollW,
			ScrollBarImageColor3 = Palette.ScrollThumb,
			ZIndex = Content + 1,
			Children = Shop.Build(scope, v4),
		}),
	})
	local side = if dims.ShopSide then Shop.BuildSide(scope, v4) else nil

	local frame = scope:New("Frame")({
		Name = "ClaimFxLayer",
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		Active = false,
		ZIndex = Theme.ZIndex.Modal,
	})
	v2.ClaimFx.mountLayer(frame)
	local children = {
		if compact then phoneHeader(scope, dims) else desktopHeader(scope, dims),
		result,
		shopBody,
		if side
			then region(scope, dims, "ShopSide", dims.ShopSide, visible2, {
				scope:New("UIPadding")({
					PaddingTop = UDim.new(0, 8),
					PaddingBottom = UDim.new(0, 8),
					PaddingLeft = UDim.new(0, 8),
					PaddingRight = UDim.new(0, 8),
				}),
				side,
			})
			else nil,

		frame,
		toastLabel(scope, dims),
	}
	if compact then
		v2.Card = scope:New("Frame")({
			Name = "EventWindow",
			Position = dims.Root.Position,
			Size = dims.Root.Size,
			BackgroundTransparency = 1,
			ClipsDescendants = true,
			ZIndex = Content,
			[scope.Children] = children,
		})
	else
		v2.Card = UIKit.Card({
			scope = scope,
			Name = "EventWindow",
			Position = dims.Root.Position,
			Size = dims.Root.Size,
			BackgroundColor3 = Palette.Panel,
			StrokeColor3 = Palette.Border,
			StrokeThickness = 2,
			ClipsDescendants = true,
			ZIndex = Content,
			Children = children,
		})
	end
	return scope:New("Frame")({
		Name = "Stage",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromOffset(dims.Stage.X, dims.Stage.Y),
		BackgroundTransparency = 1,
		ZIndex = Content,
		[scope.Children] = {
			scope:New("UIScale")({ Scale = v2.Scale }),
			v2.Card,
		},
	})
end

local function build()
	flag = true
	local viewport = fusion_utils.useViewport()
	local value = scope:Value(Vector2.zero)
	local function viewportSize(use) -- 2 equivalent calls inferred from this helper
		local vector = use(value)
		if vector.X <= 0 or vector.Y <= 0 then
			vector = use(viewport)
		end
		return vector
	end
	v2.Compact = scope:Computed(function(use)
		local forceCompact = use(v2.ForceCompact)
		if forceCompact ~= nil then
			return forceCompact
		end
		local vector = viewportSize(use) -- inferred equivalent call
		return UserInputService.TouchEnabled and vector.X > 0 and math.min(vector.X, vector.Y) < 600
	end)

	v2.Scale = scope:Computed(function(use): number
		local vector = viewportSize(use) -- inferred equivalent call
		local stage = (if use(v2.Compact) then Dims.Phone else Dims.Desktop).Stage
		if vector.X <= 0 or vector.Y <= 0 then
			return 1
		end
		return math.min(1, vector.X / stage.X, vector.Y / stage.Y)
	end)
	v2.InteractionEnabled = scope:Computed(function(use)
		return not use(v2.Pending)
	end)
	v2.ClaimFx = ClaimFx.Create(scope, {
		Claiming = v2.Claiming,
		ShownCandy = v2.ShownCandy,
		ShownZBucks = v2.ShownZBucks,
		ClaimLanded = v2.ClaimLanded,
		Pending = v2.Pending,
		Open = v2.Open,
		Tab = v2.Tab,
		ShownTab = "Floors",
		KeepButton = "CLAIMED",

		Palette = Palette,
		Dims = function()
			return if peek(v2.Compact) then Dims.Phone else Dims.Desktop
		end,
		OnLand = function() end,
		Debug = testHook,
	})
	scope:New("ScreenGui")({
		Name = "ThanksgivingEventUI",
		Parent = LocalPlayer:WaitForChild("PlayerGui"),
		ResetOnSpawn = false,

		IgnoreGuiInset = true,
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling,

		DisplayOrder = 14,
		Enabled = v2.Open,
		[scope.Out("AbsoluteSize")] = value,
		[scope.Children] = scope:Computed(function(use, scope)
			return window(scope, use(v2.Compact))
		end),
	})
	table.insert(
		scope,
		UserInputService.InputBegan:Connect(function(input)
			if not peek(v2.Open) then
				return
			end
			if input.KeyCode == Enum.KeyCode.Escape or input.KeyCode == Enum.KeyCode.ButtonB then
				ThanksgivingEvent.Close()
			elseif input.KeyCode == Enum.KeyCode.ButtonL1 or input.KeyCode == Enum.KeyCode.ButtonR1 then
				selectTab(peek(v2.Tab) == "Floors" and "Shop" or "Floors") -- inferred equivalent call
			end
		end)
	)
end

local function testApi()
	local function find(childName) -- 5 equivalent calls inferred from this helper
		return v2.Card and v2.Card:FindFirstChild(childName, true)
	end
	local function texts(instance)
		local result = {}
		for _, guiObject in instance and instance:GetDescendants() or {} do
			if (guiObject:IsA("TextLabel") or guiObject:IsA("TextButton")) and guiObject.Visible then
				table.insert(result, { Name = guiObject.Name, Text = guiObject.Text })
			end
		end
		return result
	end
	local function xy(vector) -- 9 equivalent calls inferred from this helper
		return { vector.X, vector.Y }
	end
	return {
		HudClick = function()
			ThanksgivingEvent.HudClick()
			return ThanksgivingEvent.IsOpen()
		end,
		Close = function()
			ThanksgivingEvent.Close()
			return ThanksgivingEvent.IsOpen()
		end,
		SelectTab = function(kind)
			assert(kind == "Floors" or kind == "Shop", "TG26TestHook: bad tab")
			selectTab(kind) -- inferred equivalent call
			return peek(v2.Tab)
		end,

		SelectFloor = function(p)
			local row = assert(testHook.Get("Row", p), "TG26TestHook: no row " .. tostring(p))
			row.Press()
			return peek(v2.Selected)
		end,

		PressClaim = function()
			local claim2 = assert(testHook.Get("Claim", peek(v2.Selected)), "TG26TestHook: no button")
			if not claim2.Press then
				return false
			end
			claim2.Press()
			return peek(v2.Pending)
		end,
		PressTile = function(p)
			assert(testHook.Get("Tile", p), "TG26TestHook: no tile " .. tostring(p)).Press()
		end,

		HoverTile = function(p, p2)
			local tile = assert(testHook.Get("Tile", p), "TG26TestHook: no tile " .. tostring(p))
			assert(tile.Hover, "TG26TestHook: tile has no hover " .. tostring(p))
			tile.Hover(p2 == true)
		end,

		ReadTooltip = function()
			local itemInfo = v.UI and v.UI.ItemInfo
			local innerFrame = itemInfo and itemInfo:FindFirstChild("InnerFrame")
			local TooltipGate = require(ReplicatedStorage.common.ZS_Framework.UI.TooltipGate)
			return {
				Present = itemInfo ~= nil,
				Visible = itemInfo ~= nil and itemInfo.Visible,
				InnerY = innerFrame and innerFrame.Position.Y.Scale,
				Shown = itemInfo ~= nil
					and itemInfo.Visible
					and innerFrame ~= nil
					and innerFrame.Position.Y.Scale > -0.5,
				Suppressed = TooltipGate.IsSuppressed(),
				PurchaseOpen = require(script.Parent.LobbyShop).IsPurchasePromptActive(),
			}
		end,

		CancelPurchase = function()
			local LobbyShop = require(script.Parent.LobbyShop)
			LobbyShop.ClearPurchaseLock()
			return LobbyShop.IsPurchasePromptActive()
		end,

		ReadChallengeList = function()
			local floorPanel = find("FloorPanel") -- inferred equivalent call
			local challenges = floorPanel and floorPanel:FindFirstChild("Challenges", true)
			if not challenges then
				return { Present = false }
			end
			local rows = {}
			for _, guiObject in challenges:GetChildren() do
				if guiObject:IsA("GuiObject") and string.find(guiObject.Name, "^Challenge_") then
					table.insert(rows, {
						Name = guiObject.Name,
						Position = xy(guiObject.AbsolutePosition), -- inferred equivalent call
						Size = xy(guiObject.AbsoluteSize), -- inferred equivalent call
						Right = guiObject.AbsolutePosition.X + guiObject.AbsoluteSize.X,
					})
				end
			end
			return {
				Present = true,
				Position = xy(challenges.AbsolutePosition), -- inferred equivalent call
				Size = xy(challenges.AbsoluteSize), -- inferred equivalent call
				WindowSize = xy(challenges.AbsoluteWindowSize), -- inferred equivalent call
				CanvasSize = xy(challenges.AbsoluteCanvasSize), -- inferred equivalent call
				ScrollBarThickness = challenges.ScrollBarThickness,
				VerticalScrollBarInset = challenges.VerticalScrollBarInset.Name,
				AutomaticCanvasSize = challenges.AutomaticCanvasSize.Name,
				ScrollingDirection = challenges.ScrollingDirection.Name,
				Rows = rows,
			}
		end,

		Refresh = function(): boolean
			local fetched = v.Fetch()
			if fetched then
				apply(fetched)
			end
			return fetched ~= nil
		end,
		ReadClaim = function()
			local claimCard = find("ClaimCard") -- inferred equivalent call
			local claim2 = claimCard and claimCard:FindFirstChild("Claim", true)
			local label = claim2 and claim2:FindFirstChild("Label")
			local frames = {}
			local rewardSlot = claimCard and claimCard:FindFirstChild("RewardSlot", true)
			for _, guiObject in rewardSlot and rewardSlot:GetChildren() or {} do
				if guiObject:IsA("GuiObject") and guiObject.Visible then
					table.insert(frames, { Name = guiObject.Name, Size = xy(guiObject.AbsoluteSize) }) -- inferred equivalent call
				end
			end
			local kicker = claimCard and claimCard:FindFirstChild("Kicker", true)
			local task = claimCard and claimCard:FindFirstChild("Task", true)
			return {
				Kicker = kicker and kicker.Text,
				Task = task and task.Text,
				Button = label and label.Text,
				ButtonActive = claim2 and claim2.Active,
				ButtonInteractable = claim2 and claim2.Interactable,
				Frames = frames,
				Texts = texts(claimCard),
			}
		end,
		ReadRows = function()
			local rows = {}
			for i = 1, #event.Floors do
				local instance = find("Floor_" .. i) -- inferred equivalent call
				local overlay = instance and instance:FindFirstChild("Overlay", true)
				local check = instance and instance:FindFirstChild("Check", true)
				local glyph = check and check:FindFirstChild("Glyph")
				local lockHolder = instance and instance:FindFirstChild("LockHolder", true)
				rows[i] = {
					Present = instance ~= nil,
					Overlay = overlay ~= nil and overlay.Visible,
					Check = check ~= nil and check.Visible,
					CheckImage = glyph and glyph.Image,
					Lock = lockHolder ~= nil and lockHolder.Visible,
				}
			end
			return rows
		end,
		ReadPanel = function()
			local floorPanel = find("FloorPanel") -- inferred equivalent call
			local challenges = floorPanel and floorPanel:FindFirstChild("Challenges", true)
			local challengeRows = 0
			for _, v in challenges and challenges:GetChildren() or {} do
				if string.find(v.Name, "^Challenge_") then
					challengeRows += 1
				end
			end
			local challengeBar = floorPanel and floorPanel:FindFirstChild("ChallengeBar", true)
			local text = challengeBar and challengeBar:FindFirstChild("Text", true)
			return { ChallengeRows = challengeRows, BarText = text and text.Text, Texts = texts(floorPanel) }
		end,
		ReadShop = function()
			local grid = find("Grid") -- inferred equivalent call
			local cells = {}
			for _, guiObject in grid and grid:GetChildren() or {} do
				if guiObject:IsA("GuiObject") then
					local price = guiObject:FindFirstChild("Price", true)
					if price and not price:IsA("TextLabel") then
						price = price:FindFirstChild("Label", true)
					end
					if price and not price:IsA("TextLabel") then
						price = nil
					end
					table.insert(cells, {
						Name = guiObject.Name,
						LayoutOrder = guiObject.LayoutOrder,
						PriceText = price and price.Text,
						PriceColor = price and { price.TextColor3.R, price.TextColor3.G, price.TextColor3.B },
					})
				end
			end
			table.sort(cells, function(a, b)
				return a.LayoutOrder < b.LayoutOrder
			end)
			return { Cells = cells }
		end,

		ReadTexts = function()
			return texts(v2.Card)
		end,
		ReadWindow = function()
			local card = v2.Card
			return {
				Open = ThanksgivingEvent.IsOpen(),
				Tab = peek(v2.Tab),
				Selected = peek(v2.Selected),
				Loaded = peek(v2.Loaded),
				Pending = peek(v2.Pending),
				Compact = v2.Compact and peek(v2.Compact),
				Scale = v2.Scale and peek(v2.Scale),
				Position = card and xy(card.AbsolutePosition), -- inferred equivalent call
				Size = card and xy(card.AbsoluteSize), -- inferred equivalent call
				Toast = peek(v2.Toast).Text,
			}
		end,
		ForceCompact = function(p)
			v2.ForceCompact:set(if p ~= nil then p == true else nil)
			return v2.Compact and peek(v2.Compact)
		end,
		Log = function(p)
			return testHook.Entries(p)
		end,
	}
end

function ThanksgivingEvent.Init(p)
	if scope then
		return
	end
	event = EventData.GetEvent("THANKSGIVING2026")
	if not event then
		warn("[TG26 UI] Thanksgiving 2026 config missing")
		return
	end
	v = p
	scope = Fusion.scoped(Fusion, fusion_utils)
	v2.Open = scope:Value(false)
	v2.Tab = scope:Value("Floors")
	v2.PlayerData = scope:Value({ Row = {}, ZBucks = 0 })
	v2.Loaded = scope:Value(false)
	v2.Pending = scope:Value(false)
	v2.Now = scope:Value(Clock.Now())
	v2.Toast = scope:Value({ Text = "" })
	v2.FlashId = scope:Value(nil)
	v2.Selected = scope:Value(1)

	v2.Claiming = scope:Value(nil)
	v2.ShownCandy = scope:Value(nil)
	v2.ShownZBucks = scope:Value(nil)
	v2.ClaimLanded = scope:Value(false)
	v2.ForceCompact = scope:Value(nil)
	refreshSnapshot() -- inferred equivalent call
	testHook = TestHook.Create(RunService:IsStudio())
	if testHook then
		ThanksgivingEvent.Debug = testApi()
		testHook.Expose(LocalPlayer:WaitForChild("PlayerGui"), ThanksgivingEvent.Debug)
	end
	table.insert(
		scope,
		ReplicatedStorage.common.Remotes.NotifyRemote.OnClientEvent:Connect(function(value2, kind)
			if kind == "Thanksgiving Floors" and peek(v2.Pending) then
				value = if type(value2) == "string" and value2 ~= "" then value2 else "Request declined"
			end
		end)
	)

	TestHook.AutoStage(event, ThanksgivingEvent.Open, ThanksgivingEvent.IsActive, ThanksgivingEvent.IsOpen)
end

function ThanksgivingEvent.Open(): boolean
	if not scope or peek(v2.Open) or not ThanksgivingEvent.IsActive() then
		return false
	end
	if not flag then
		build()
	end
	v2.Tab:set("Floors")
	v2.Now:set(Clock.Now())
	if not peek(v2.Pending) then
		v2.Loaded:set(false)
	end
	refreshSnapshot() -- inferred equivalent call
	selectFloor(math.min(View2.Rules.Current(peek(v2.PlayerData).Row, event), #event.Floors)) -- inferred equivalent call
	v2.Open:set(true)
	liftTooltip(true)
	if v.OnOpened then
		v.OnOpened()
	end
	task.spawn(function()
		while peek(v2.Open) do
			v2.Now:set(Clock.Now())
			if not ThanksgivingEvent.IsActive() then
				ThanksgivingEvent.Close()
				return
			end
			task.wait(1)
		end
	end)
	task.spawn(function()
		local fetched = v.Fetch()
		if fetched and not peek(v2.Pending) then
			apply(fetched)
		elseif not fetched then
			refreshSnapshot() -- inferred equivalent call
			toast("Could not refresh your floors, showing your last known progress", "Error")
		end
		selectFloor(math.min(View2.Rules.Current(peek(v2.PlayerData).Row, event), #event.Floors)) -- inferred equivalent call
		v2.Loaded:set(true)
		if v2.ScrollToCurrent then
			v2.ScrollToCurrent()
		end
	end)
	return true
end

function ThanksgivingEvent.Close()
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

function ThanksgivingEvent.HudClick()
	if _G.MenuDebounce ~= true then
		if ThanksgivingEvent.IsOpen() then
			ThanksgivingEvent.Close()
		else
			ThanksgivingEvent.Open()
		end
	end
end

function ThanksgivingEvent.IsOpen(): boolean
	return scope ~= nil and peek(v2.Open) == true
end

function ThanksgivingEvent.UpdatePlayerData()
	if scope then
		refreshSnapshot() -- inferred equivalent call
	end
end

return ThanksgivingEvent