local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local common = ReplicatedStorage.common
local Fusion = require(ReplicatedStorage.Packages.Fusion)
local EventRoll = require(common.ZS_Shared.EventRoll)
local ItemData = require(common.ItemData)
local CrateHandler = require(common.CrateHandler)
local Charm = require(common.SharedResources.Attachments.AttachmentProperties.Charm)
local RollReveal = require(script.Parent.RollReveal)
local RollTimeline = require(script.Parent.RollTimeline)
local RollView = require(script.Parent.RollView)
local Sounds = require(script.Parent.Sounds)
local View = require(script.Parent.View)
local Colors = require(script.Parent.Theme).Colors
local peek = Fusion.peek

local list = { "Stock", "Unique", "Rare", "Exclusive", "Outfit" }
local RollController = {}

local dict = {}
for _, v in Charm do
	dict[v.ID] = v
end

function RollController.Describe(data)
	local item = data.ItemId and ItemData.List[data.ItemId]
	local v = data.CharmItemId and dict[data.CharmItemId]
	local rarity = if item then item.Rarity else v and "Exclusive" or nil
	local stock = ItemData.RarityColors[rarity or "Stock"] or ItemData.RarityColors.Stock
	return {
		Key = RollView.Key(data),
		Tier = data.Tier,
		ItemId = data.ItemId,
		Outfit = item ~= nil and item.Slot == "Outfit",
		Item = item,
		CharmName = v and v.Alias,
		CharmModel = v and RollController.CharmModel(data.CharmItemId),
		ZBucks = data.ZBucks,
		Odds = RollView.Percent(data.Weight, EventRoll.Total),
		Name = RollView.Name(data, ItemData.List, dict),
		Rarity = rarity,
		Colors = stock,
		Color = if data.ZBucks then Colors.ZText else stock.Main,
	}
end

function RollController.Glows(prize, pulses)
	local result = {}
	local index = table.find(list, prize.Rarity)
	for i = 1, pulses do
		result[i] =
			if index then ItemData.RarityColors[list[RollTimeline.GlowStep(i, pulses, index)]].Main else prize.Color
	end
	return result
end

function RollController.CharmModel(charmItemId)
	for k, v in Charm do
		if v.ID == charmItemId then
			return k
		end
	end
	return nil
end

function RollController.OwnsCharm(playerData, key): boolean
	local entry = dict[key]
	local uniqueAwards = playerData.Stats and playerData.Stats.UniqueAwards
	return entry ~= nil and uniqueAwards ~= nil and uniqueAwards[entry.EntitlementKey] ~= nil
end

function RollController.Create(scope, data, player)
	local localPlayer = Players.LocalPlayer
	local net = common.Remotes.Net
	local random = Random.new()

	local v = { Roll = EventRoll, Rolling = scope:Value(false), TurningIn = scope:Value(nil) }
	local currentValue, currentValue2

	local function readRestricted(): boolean -- 2 equivalent calls inferred from this helper
		return localPlayer:GetAttribute("PaidRandomItemsRestricted") ~= false
			or localPlayer:GetAttribute("XmasTestRestricted") == true
	end
	v.Restricted = scope:Value(readRestricted()) -- inferred equivalent call
	for _, attributeName in { "PaidRandomItemsRestricted", "XmasTestRestricted" } do
		table.insert(
			scope,
			localPlayer:GetAttributeChangedSignal(attributeName):Connect(function()
				v.Restricted:set(readRestricted()) -- inferred equivalent call
			end)
		)
	end

	v.Points = scope:Computed(function(use)
		return use(data.Row).NaughtyPoints or 0
	end)
	v.Effective = scope:Computed(function(use)
		return EventRoll.EffectivePoints(use(v.Points), use(v.Restricted))
	end)
	v.Dry = scope:Computed(function(use)
		return use(data.Row).DryRolls or 0
	end)

	local function odds(use, dry) -- 1 equivalent call inferred from this helper
		local playerData = use(data.PlayerData)
		return EventRoll.Odds(use(v.Effective), function(p)
			return RollController.OwnsCharm(playerData, p)
		end, dry)
	end
	v.Odds = scope:Computed(function(use)
		return odds(use, use(v.Dry))
	end)
	v.GuaranteeText = scope:Computed(function(use)
		return RollView.GuaranteeText(EventRoll.RollsLeft(use(v.Dry)))
	end)

	local computed = scope:Computed(function(use)
		return use(data.Row).NaughtyStep or 0
	end)
	v.Wanted = scope:Computed(function(use)
		return EventRoll.Naughty(use(computed), CrateHandler)
	end)

	local function applyReceipt(data)
		local config = v.Context and v.Context.Config
		if not config or data.Snowflakes == nil then
			return
		end
		local data2 = player.Data
		data2.EventCurrency = data2.EventCurrency or {}
		local clone = table.clone(View.Row(data2, config))
		clone.Balance, clone.NaughtyPoints, clone.NaughtyStep = data.Snowflakes, data.NaughtyPoints, data.NaughtyStep
		clone.DryRolls = data.DryRolls
		data2.EventCurrency[config.DataStoreKey] = clone
		if data.ZBucks ~= nil and data2.Progression then
			data2.Progression.ZBucks = data.ZBucks
		end
		if data.CharmKey then
			data2.Stats = data2.Stats or {}
			data2.Stats.UniqueAwards = data2.Stats.UniqueAwards or {}
			data2.Stats.UniqueAwards[data.CharmKey] = data2.Stats.UniqueAwards[data.CharmKey] or true
		end
		v.OnReceipt()
	end

	local function button(peek) -- 1 equivalent call inferred from this helper
		return RollView.Button(peek(data.Loaded), peek(v.Rolling), peek(data.Row).Balance or 0, EventRoll.Cost)
	end
	v.Button = scope:Computed(button)

	local function send(): boolean
		if button(peek).State ~= "Ready" or peek(data.Pending) then -- inferred equivalent call
			return false
		end
		local v2 = {}
		currentValue = v2
		v.Rolling:set(true)
		data.Pending:set(true)
		net:FireServer("XmasRoll")
		task.delay(10, function()
			if currentValue ~= v2 then
				return
			end
			currentValue = nil
			v.Rolling:set(false)
			data.Pending:set(false)
			RollReveal.Stop()
			data.Revealing:set(false)

			v.Context.Toast("Saint Nick is slow today. Check your balance before you roll again.", "Error")
			v.Context.Refresh()
		end)
		return true
	end

	local function reveal(data2)
		local prize = RollController.Describe(data2.Prize)
		local note = data2.Guaranteed and "GUARANTEED PRIZE" or nil
		local fillers = {}

		for _, data3 in RollView.Fillers(odds(peek), data2.Prize, 6, random) do -- inferred equivalent call
			table.insert(fillers, RollController.Describe(data3))
		end
		local pulses = RollTimeline.Pulses(data2.Prize)
		data.Revealing:set(true)
		RollReveal.Play({
			Pulses = pulses,
			Glows = RollController.Glows(prize, pulses),
			Prize = prize,
			Note = note,
			Fillers = fillers,
			PlayerGui = player.PlayerGui,
			Button = v.Button,
			Guarantee = v.GuaranteeText,
			Cost = EventRoll.Cost,
			OnAgain = send,
			OnBack = function()
				data.Revealing:set(false)
			end,
		})
	end

	v.Press = send

	function v.OnRoll(data2)
		if type(data2) ~= "table" or not v.Context then
			return
		end
		local flag = currentValue ~= nil
		currentValue = nil
		if flag then
			v.Rolling:set(false)
			data.Pending:set(false)
		end
		applyReceipt(data2)
		if data2.Code ~= "Ok" then
			if flag or data2.Forced then
				RollReveal.Stop()
				data.Revealing:set(false)
				v.Context.Toast(data2.Reason or "Something went wrong. Try again.", "Error")
			end
		elseif v.CanReveal() and (flag or data2.Forced) then
			reveal(data2)
		else
			v.Announce(RollController.Describe(data2.Prize))
		end
	end

	function v.TurnIn(p): boolean
		local copy = RollView.Copy(player.Data, p.ItemId)
		if copy.State ~= "Ready" or peek(v.Restricted) or peek(data.Pending) or not peek(data.Loaded) then
			return false
		end
		local v2 = { ItemId = p.ItemId }
		currentValue2 = v2
		v.TurningIn:set(p.ItemId)
		data.Pending:set(true)
		net:FireServer("XmasTurnIn", copy.Guid, p.ItemId)
		task.delay(10, function()
			if currentValue2 == v2 then
				currentValue2 = nil
				v.TurningIn:set(nil)
				data.Pending:set(false)
				v.Context.Toast("Something went wrong. Try again.", "Error")
				v.Context.Refresh()
			end
		end)
		return true
	end

	function v.OnTurnIn(data2)
		if type(data2) ~= "table" then
			return
		end
		local flag = currentValue2 ~= nil
		currentValue2 = nil
		if flag then
			v.TurningIn:set(nil)
			data.Pending:set(false)
		end
		applyReceipt(data2)
		if not v.Context then
			return
		end
		if data2.Code == "Ok" then
			Sounds.Play("Bells")
		elseif flag then
			v.Context.Toast(data2.Reason or "Something went wrong. Try again.", "Error")
		end
	end

	table.insert(scope, function()
		RollReveal.Stop()
	end)
	return v
end

return RollController