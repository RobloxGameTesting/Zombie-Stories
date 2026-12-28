local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Fusion = require(ReplicatedStorage.Packages.Fusion)
local UIKit = require(ReplicatedStorage.common.ZS_Framework.UI.UIKit)
local View = require(script.Parent.View)
local Schedule = require(script.Parent.Schedule)
local TestHook = require(script.Parent.Parent.HalloweenEvent.TestHook)
local LobbyEventCard = require(script.Parent.Parent.LobbyEventCard)
local RollReveal = require(script.Parent.RollReveal)
local IntroCutscene = require(script.Parent.IntroCutscene)
local peek = Fusion.peek
local DevHook = {}

function DevHook.HelperSheet(scope, data, p)
	return scope:Computed(function(use, scope)
		if not use(p) then
			return nil
		end
		local children = {}
		local xOffset = if data.Compact then 104 else 132
		for i, v in { "ZBucks", "Snowflake", "Short", "Grey", "Loading" } do
			table.insert(
				children,
				data.Helpers.PriceTag(scope, v, if v == "Short" then 60 else 150, {
					Position = UDim2.fromOffset(12 + (i - 1) * (xOffset + 8), 12),
					Size = UDim2.fromOffset(xOffset, 34),
					SlotLabels = data.SlotLabels,
				})
			)
		end

		for i, v in { "Locked", "Affordable", "Short", "Open" } do
			table.insert(
				children,
				data.Helpers.GateTile(scope, v, {
					Name = v .. "Gate",
					Position = UDim2.fromOffset(12 + (i - 1) * 82, 64),
					Side = if data.Compact then 44 else 72,
					SlotLabels = data.SlotLabels,
				})
			)
		end

		table.insert(
			children,
			data.Helpers.FrostedFrame(scope, {
				Name = "FrostedSample",
				Position = UDim2.fromOffset(345, 64),
				Size = UDim2.fromOffset(180, 60),
				SlotLabels = data.SlotLabels,
			})
		)

		return UIKit.Card({
			scope = scope,
			Name = "HelperSheet",
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.55),
			Size = UDim2.fromOffset(xOffset * 5 + 24 + 32, 154),
			ZIndex = 19,
			Children = children,
		})
	end)
end

local function bind(parent, name, dict) -- 2 equivalent calls inferred from this helper
	local bindableFunction = Instance.new("BindableFunction")
	bindableFunction.Name = name
	function bindableFunction.OnInvoke(key, ...)
		local fn = dict[key]
		if not fn then
			return false, "Unknown Christmas window action."
		end
		return fn(...)
	end
	bindableFunction.Parent = parent
end

local function rect(guiObject) -- 9 equivalent calls inferred from this helper
	return { Position = guiObject.AbsolutePosition, Size = guiObject.AbsoluteSize }
end

local function placeholderOverflow(descendant, placeholder)
	local scrollingFrame = descendant:FindFirstAncestorWhichIsA("ScrollingFrame")
	local v = if scrollingFrame then scrollingFrame.AbsolutePosition else Vector2.new(-math.huge, -math.huge)
	local v2 = if scrollingFrame then v + scrollingFrame.AbsoluteSize else Vector2.new(math.huge, math.huge)
	local max = descendant.AbsolutePosition:Max(v)
	local min = (descendant.AbsolutePosition + descendant.AbsoluteSize):Min(v2)
	local v3 = 0

	local function visit(canvasGroup, depth, p)
		local absoluteSize = canvasGroup.AbsoluteSize
		local position = canvasGroup.AbsolutePosition + absoluteSize * 0.5
		local absoluteRotation = math.rad(canvasGroup.AbsoluteRotation)
		local cos = math.abs(math.cos(absoluteRotation))
		local sin = math.abs(math.sin(absoluteRotation))
		local v = Vector2.new(cos * absoluteSize.X + sin * absoluteSize.Y, sin * absoluteSize.X + cos * absoluteSize.Y)
			* 0.5
		local vector, position2 = position - v, position + v
		if absoluteRotation == 0 then
			vector = vector:Max(depth)
			position2 = position2:Min(p)
		end
		if position2.X > vector.X and position2.Y > vector.Y then
			v3 = math.max(v3, max.X - vector.X, max.Y - vector.Y, position2.X - min.X, position2.Y - min.Y)
		end
		if canvasGroup:IsA("CanvasGroup") then
			return
		end
		if canvasGroup.ClipsDescendants and absoluteRotation == 0 then
			depth = vector
			p = position2
		end
		for _, guiObject in canvasGroup:GetChildren() do
			if guiObject:IsA("GuiObject") and guiObject.Visible then
				visit(guiObject, depth, p)
			end
		end
	end

	visit(placeholder, v, v2)
	return v3
end

function DevHook.Attach(instance, data, data2, selectTab, p, p2)
	local function snapshot()
		return {
			Open = data.IsOpen(),
			Tab = peek(data2.Tab),
			Active = Schedule.IsActive(),
			Preview = Schedule.IsPreview(),
			Loaded = peek(data2.Loaded),
			Compact = peek(data2.Compact),
			Scale = peek(data2.Scale),
			SlotLabels = peek(data2.SlotLabels),
		}
	end
	bind(instance, "ChristmasEventControl", { -- inferred equivalent call
		State = snapshot,
		Open = function(p)
			local v, v2 = data.Open(p, { Preview = true })
			return v, v2 or "Christmas window open on " .. View.Labels[peek(data2.Tab)] .. "."
		end,
		Close = function(): (boolean, string)
			Schedule.SetPreview(false)
			data.Close()
			data2.SlotLabels:set(false)
			LobbyEventCard.SetSlotLabels(false)
			return true, "Christmas window closed."
		end,
		Slots = function(slotLabels)
			if type(slotLabels) ~= "boolean" then
				return false, "Use xmasslots on or off."
			end
			data2.SlotLabels:set(slotLabels)
			LobbyEventCard.SetSlotLabels(slotLabels)
			return true, slotLabels and "Christmas slot labels on." or "Christmas slot labels off."
		end,
	})
	local testHook = TestHook.Create(RunService:IsStudio())
	if not testHook then
		return nil
	end
	local function card(): Instance? -- 7 equivalent calls inferred from this helper
		local christmasEventUI = instance:FindFirstChild("ChristmasEventUI")
		return christmasEventUI and christmasEventUI:FindFirstChild("EventWindow")
	end
	local function readHeader()
		local guiObject = card() -- inferred equivalent call
		if not guiObject then
			return {}
		end
		local header = guiObject.Header
		local tabs = {}
		local tabRects = {}
		for _, tab in View.Tabs do
			local guiObject2 = header[tab .. "Tab"]
			table.insert(tabs, guiObject2.Label.Text)
			table.insert(tabRects, rect(guiObject2)) -- inferred equivalent call
		end
		return {
			Title = header.Title.Text,
			Timer = header.TimerChip.Timer.Text,
			Tabs = tabs,
			TabRects = tabRects,
			Window = rect(guiObject), -- inferred equivalent call
			Close = rect(header.Close), -- inferred equivalent call
			Snowflakes = rect(header.SnowflakesSlot), -- inferred equivalent call
		}
	end
	local function eventAnchor(): Instance? -- 2 equivalent calls inferred from this helper
		local fusionLobbyHUD = instance:FindFirstChild("FusionLobbyHUD")
		return fusionLobbyHUD and fusionLobbyHUD:FindFirstChild("EventAnchor", true)
	end
	local function readSlots(kind: string)
		local guiObject = if kind == "Card" then eventAnchor() else card() -- inferred equivalent call
		local slots = {}
		if not guiObject or not guiObject.Visible then
			return slots
		end
		for _, descendant in guiObject:GetDescendants() do
			local christmasSlot = descendant:GetAttribute("ChristmasSlot")
			if not christmasSlot then
				continue
			end
			local guiObject2 = descendant
			while guiObject2 ~= guiObject and guiObject2.Visible do
				guiObject2 = guiObject2.Parent
			end
			if guiObject2 ~= guiObject then
				continue
			end
			local placeholder = descendant:FindFirstChild("Placeholder") or descendant:FindFirstChild("Image")
			table.insert(slots, {
				Name = christmasSlot,
				Text = descendant.SlotTag.Text,
				Visible = descendant.SlotTag.Visible,
				Filled = descendant:GetAttribute("Filled"),
				AbsoluteSize = (placeholder or descendant).AbsoluteSize,
				Drawn = if placeholder then #placeholder:GetChildren() else 0,
				Placeholder = placeholder ~= nil and placeholder.Name == "Placeholder",
				Overflow = if placeholder and placeholder.Name == "Placeholder"
					then placeholderOverflow(descendant, placeholder)
					else 0,
			})
		end
		return slots
	end
	local function readCard()
		local eventAnchor2 = eventAnchor() -- inferred equivalent call
		if not eventAnchor2 then
			return { Visible = false }
		end
		local event = eventAnchor2.Event
		return {
			Visible = eventAnchor2.Visible,
			Event = LobbyEventCard.CurrentEventId(),
			Title = event.Title.Text,
			Countdown = event.Countdown.Text,
			ChristmasArtwork = event.ChristmasArtwork.Visible,
			Artwork = event.Artwork.Visible,
		}
	end
	local function readSheet()
		local instance = card() -- inferred equivalent call
		local helperSheet = instance and instance:FindFirstChild("HelperSheet")
		if not helperSheet then
			return { Visible = false }
		end
		local v = {
			Visible = true,
			Prices = {},
			Gates = {},
			Frost = helperSheet.FrostedSample:FindFirstChild("Frost") ~= nil,
		}
		for _, key in { "ZBucks", "Snowflake", "Short", "Grey", "Loading" } do
			local instance2 = helperSheet[key]
			v.Prices[key] = {
				Text = instance2.Label.Text,
				TextColor = instance2.Label.TextColor3,
				Stroke = instance2.UIStroke.Color,
				Icon = instance2:FindFirstChild("SnowflakeIcon") ~= nil,
				Bar = instance2:FindFirstChild("Bar") ~= nil,
			}
		end
		for _, v2 in { "Locked", "Affordable", "Short", "Open" } do
			local entry = helperSheet[v2 .. "Gate"]
			v.Gates[v2] = { Image = entry.Glyph.Image, Stroke = entry.UIStroke.Color }
		end
		return v
	end
	local function lobbyPrompt() -- 2 equivalent calls inferred from this helper
		return require(script.Parent.Parent.LobbyPromptModal).DebugPrompt
	end
	local function invoke(p, p3, key, ...)
		local result = testHook.Get(p, p3)
		return result and result[key](...)
	end

	local function readChallenges()
		local card2 = card() -- inferred equivalent call
		if not card2 then
			return {}
		end
		local challengesPage = card2.ChallengesPage
		local challengeList = challengesPage:FindFirstChild("ChallengeList")
		if not challengeList then
			return {}
		end
		local empty = challengeList:FindFirstChild("Empty")
		local rows = {}
		for _, child in challengeList:GetChildren() do
			local section = child:GetAttribute("Section")
			if not section then
				continue
			end
			local id = string.sub(child.Name, 6)
			local row = child.Row
			local claim = row.ClaimSlot:FindFirstChild("Claim")
			if not claim or not claim.Visible then
				claim = row.ClaimSlot.Status
			end
			local title = row.Middle.TitleRow.Title
			local count = row.Middle.ProgressLine.Count
			local amount = row.RewardSlot.Reward:FindFirstChild("Amount", true)
			local claim2 = testHook.Get("Claim", id)
			table.insert(rows, {
				Section = section,
				Id = id,
				Order = child.LayoutOrder,
				Title = title.Text,
				ButtonText = claim.Label.Text,
				ProgressText = count.Text,
				Fraction = child:GetAttribute("Fraction"),
				RewardText = amount.Text,
				Locked = child:GetAttribute("Locked"),
				Row = rect(child), -- inferred equivalent call
				Button = rect(claim), -- inferred equivalent call
				CanClaim = claim2 ~= nil
					and claim2.Press ~= nil
					and peek(data2.Loaded)
					and not peek(data2.Pending)
					and peek(data2.Claiming) == nil,
				TextFits = title.TextFits and count.TextFits and claim.Label.TextFits and amount.TextFits,
			})
		end
		table.sort(rows, function(a, b)
			return a.Order < b.Order
		end)
		return {
			Rows = rows,
			ResetText = challengeList.Header_DAILY.Reset.Label.Text,
			ResetIcon = rect(challengeList.Header_DAILY.Reset.Icon), -- inferred equivalent call
			ResetChip = rect(challengeList.Header_DAILY.Reset), -- inferred equivalent call
			Empty = { Visible = empty ~= nil, Text = empty and empty.Label.Text or "" },
			Page = rect(challengesPage), -- inferred equivalent call
			Canvas = {
				Position = challengeList.AbsolutePosition - challengeList.CanvasPosition,
				Size = challengeList.AbsoluteCanvasSize,
			},
		}
	end
	bind(instance, "XmasTestHook", { -- inferred equivalent call
		Roll = data2.Roll.Press,
		ReadReveal = RollReveal.Snapshot,
		SkipReveal = RollReveal.Skip,
		BackReveal = RollReveal.Back,
		ReadIntro = IntroCutscene.Snapshot,
		SkipIntro = IntroCutscene.Stop,
		ReadRoll = function()
			return {
				Points = peek(data2.Roll.Points),
				Effective = peek(data2.Roll.Effective),
				Restricted = peek(data2.Roll.Restricted),
				Odds = peek(data2.Roll.Odds),
				Dry = peek(data2.Roll.Dry),
				Guarantee = peek(data2.Roll.GuaranteeText),
				Button = peek(data2.Roll.Button),
			}
		end,
		ReadPrompt = function()
			local debugPrompt = p2.DebugPrompt
			local purchaseConfirmation = debugPrompt and debugPrompt.Screen:FindFirstChild("PurchaseConfirmation", true)
			local body = purchaseConfirmation and purchaseConfirmation:FindFirstChild("Body", true)
			return {
				Open = debugPrompt ~= nil and peek(debugPrompt.Open),
				Text = body and body.Text or debugPrompt and peek(debugPrompt.Text),
			}
		end,
		PressPrompt = function(key): boolean
			local debugPrompt = p2.DebugPrompt
			if not debugPrompt or not peek(debugPrompt.Open) or not debugPrompt.Buttons[key] then
				return false
			end
			debugPrompt.Buttons[key]()
			return true
		end,
		ReadShop = function()
			local shop = { Bundles = {} }
			for k in (Schedule.Config() or { Shop = { Bundles = {} } }).Shop.Bundles do
				table.insert(shop.Bundles, invoke("Bundle", k, "Read"))
			end
			return shop
		end,
		HoverBundle = function(a, b)
			return invoke("Bundle", a, "Hover", b)
		end,
		PressBundle = function(p)
			return invoke("Bundle", p, "Press")
		end,
		ReadConfirm = function()
			local debugPrompt = p2.DebugPrompt
			return {
				Open = debugPrompt ~= nil and peek(debugPrompt.Open),
				Text = debugPrompt and peek(debugPrompt.Text),
			}
		end,
		PressConfirm = function(key)
			local debugPrompt = p2.DebugPrompt
			if debugPrompt and peek(debugPrompt.Open) and debugPrompt.Buttons[key] then
				debugPrompt.Buttons[key]()
			end
		end,
		ReadLobbyPrompt = function()
			local debugPrompt = lobbyPrompt() -- inferred equivalent call
			return {
				Open = debugPrompt ~= nil,
				Text = debugPrompt and debugPrompt.Text,
				Banner = debugPrompt and debugPrompt.Banner,
			}
		end,
		PressLobbyPrompt = function(key)
			local debugPrompt = lobbyPrompt() -- inferred equivalent call
			if debugPrompt and debugPrompt.Buttons[key] then
				debugPrompt.Buttons[key]()
			end
		end,
		ForceLoaded = function(p)
			assert(p == nil or type(p) == "boolean")
			data2.ForceLoaded:set(p)
		end,
		State = snapshot,
		HudClick = data.HudClick,
		Close = data.Close,
		SelectTab = selectTab,
		ReadHeader = readHeader,
		ReadChallenges = readChallenges,
		Refresh = data.Refresh,
		Claim = function(value)
			if not data.IsOpen() or peek(data2.Tab) ~= "Challenges" then
				return false
			end
			local challengeList = card().ChallengesPage:FindFirstChild("ChallengeList") -- inferred equivalent call
			local claim = testHook.Get("Claim", value)
			return type(value) == "string"
				and challengeList ~= nil
				and challengeList:FindFirstChild("Goal_" .. value) ~= nil
				and claim ~= nil
				and claim.Press ~= nil
				and claim.Press()
				or false
		end,

		ReadPills = function()
			local header = card() and card().Header -- inferred equivalent call
			if not header then
				return {}
			end
			return { Snowflakes = header.SnowflakesSlot.Pop.SnowflakesBalance.Amount.Text }
		end,
		ReadSlots = readSlots,
		ReadCard = readCard,
		Tooltip = function()
			local itemInfo = p.ItemInfo
			local screenGui = itemInfo and itemInfo:FindFirstAncestorWhichIsA("ScreenGui")
			return {
				Visible = itemInfo and itemInfo.Visible,
				DisplayOrder = screenGui and screenGui.DisplayOrder,
				Parent = itemInfo and itemInfo.Parent:GetFullName(),
			}
		end,
		ForceCompact = function(p)
			data2.ForceCompact:set(p)
		end,
		HelperSheet = function(p)
			data2.Sheet:set(p == true)
		end,
		ReadHelperSheet = readSheet,
		Log = testHook.Entries,
	})
	return testHook
end
return DevHook