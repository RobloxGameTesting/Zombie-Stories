local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")
local common = ReplicatedStorage.common
local Fusion = require(ReplicatedStorage.Packages.Fusion)
local EventRewardPath = require(common.ZS_Shared.EventRewardPath)
local ItemData = require(common.ItemData)
local CrateHandler = require(common.CrateHandler)
local Charm = require(common.SharedResources.Attachments.AttachmentProperties.Charm)
local PathView = require(script.Parent.PathView)
local View = require(script.Parent.View)
local peek = Fusion.peek
local PathController = {}

function PathController.Create(scope, p, data, p2)
	local v = { Focus = scope:Value(nil), Hover = scope:Value(nil), Rewards = {} }
	local currentValue
	local rewardPath = p and p.RewardPath
	if not rewardPath then
		return v
	end
	local dict = {}
	for _, v2 in Charm do
		dict[v2.ID] = v2
	end
	for _, node in rewardPath.Nodes do
		local reward = node.Reward
		local v2 = reward.CrateRarity and CrateHandler.Get(rewardPath.CrateByRarity[reward.CrateRarity])
		v.Rewards[node.Id] = PathView.Reward(node, ItemData.List, v2, dict[reward.CharmItemId])
	end
	v.Owned = scope:Computed(function(use)
		local row = use(data.Row)
		local owned = row.Path and row.Path.Owned or {}
		local claiming = use(data.Claiming)
		if claiming and claiming.Kind == "Path" and owned[claiming.Id] and not use(data.ClaimLanded) then
			owned = table.clone(owned)
			owned[claiming.Id] = nil
		end
		return owned
	end)
	function v.Status(callback, p3)
		return PathView.Status(EventRewardPath, p, callback(v.Owned), p3.Id, {
			ZBucks = callback(data.PlayerData).ZBucks,
			Snowflakes = callback(data.Row).Balance,
		})
	end
	function v.TileKey(callback, p)
		local result = callback(data.Claiming)
		if result and result.Kind == "Path" and result.Id == p.Id then
			return "Press"
		end
		local status, v2 = v.Status(callback, p)
		return v2 > 0 and "Short" or status
	end
	function v.Panel(callback)
		local result = callback(v.Focus)
		local v2 = result and EventRewardPath.Get(p, result)
		if not v2 then
			return nil
		end
		local status, v3 = v.Status(callback, v2)
		return PathView.Panel(v2, v.Rewards[result], status, v3), v2, v3
	end
	local function visible(callback) -- 4 equivalent calls inferred from this helper
		return callback(data.Open) and callback(data.Tab) == "Path"
	end
	function v.SetHover(hover, hover2): boolean
		if hover2 and (not visible(peek) or UserInputService:GetLastInputType() == Enum.UserInputType.Touch) then -- inferred equivalent call
			return false
		end
		local hover3 = peek(v.Hover)
		if hover3 == hover and hover2 then
			return true
		end
		if not hover2 and hover3 ~= hover then
			return false
		end
		if hover3 and v.Tooltips and v.Tooltips[hover3] then
			v.Tooltips[hover3](false)
		end
		v.Hover:set(if hover2 then hover else nil)
		if hover2 and v.Tooltips and v.Tooltips[hover] then
			v.Tooltips[hover](true)
		end
		return true
	end
	function v.Select(key, flag)
		if key and not v.Rewards[key] then
			return false, "Unknown path tile."
		end
		local hover = peek(v.Hover)
		if hover and hover ~= key then
			v.SetHover(hover, false)
		end
		v.Focus:set(key)
		if flag and v.Scroll then
			v.Scroll()
		end
		return true
	end
	function v.Press(kind: string, p3)
		if not visible(peek) then -- inferred equivalent call
			return false
		end
		if kind == "TilePrice" or kind == "Tile" then
			if not p3 or not v.Select(p3) then
				return false
			end
			if kind == "Tile" or UserInputService:GetLastInputType() == Enum.UserInputType.Touch then
				return true
			end
		elseif kind ~= "Unlock" and kind ~= "Challenges" then
			return false
		end
		local panel, v2, v3 = v.Panel(peek)
		if not panel then
			return false
		end
		if kind == "Challenges" then
			if panel.Challenges then
				return v.Context.SelectTab("Challenges")
			end
			return false
		end
		if not panel.Action or peek(data.Pending) or peek(data.Claiming) or not peek(data.Loaded) then
			return false
		end
		if v3 > 0 then
			if kind == "Unlock" and v2.Currency == "ZBucks" then
				v.Context.OpenZBucksShop()
			end
			return false
		end
		local function balance() -- 3 equivalent calls inferred from this helper
			if v2.Currency == "Snowflakes" then
				return peek(data.Row).Balance or 0
			end
			return peek(data.PlayerData).ZBucks or 0
		end
		p2.Shop.HandleItemClick({
			Type = "HW26Candy",
			Currency = v2.Currency,
			Price = v2.Cost,
			Balance = balance(), -- inferred equivalent call
			Name = panel.Name,
			ConfirmText = PathView.Confirm(v2, panel.Name),
			Submit = function()
				if currentValue or peek(data.Pending) or peek(data.Claiming) or not visible(peek) then -- inferred equivalent call
					return
				end
				local zBucks = v2.Reward.ZBucks
				local entry = {
					Kind = "Path",
					Id = v2.Id,
					Spend = true,
					LandText = if zBucks
						then "+" .. View.FormatInteger(zBucks) .. " Z$"
						else v2.Kind == "gate" and "GATE OPEN" or "UNLOCKED",

					Reward = { Kind = v2.Currency, Text = View.FormatInteger(v2.Cost) },

					Gain = if zBucks
						then { Kind = "ZBucks", Amount = zBucks, Before = peek(data.PlayerData).ZBucks or 0 }
						else nil,
				}

				local v4 = { Entry = entry, Before = balance(), Currency = v2.Currency } -- inferred equivalent call
				currentValue = v4
				data.Pending:set(true)
				v.Context.ClaimFx.press(entry, v4.Before)
				common.Remotes.Net:FireServer("XmasPathUnlock", v2.Id)
				task.delay(5, function()
					if currentValue ~= v4 then
						return
					end
					currentValue = nil
					data.Pending:set(false)
					local result = v.Context.Reconcile(function(p4)
						local row = View.Row(p4, p)
						return row.Path and row.Path.Owned and row.Path.Owned[v2.Id]
					end)
					local row = peek(data.Row)
					if result or row.Path and row.Path.Owned and row.Path.Owned[v2.Id] then
						v.Context.ClaimFx.play(entry, v4.Before, balance()) -- inferred equivalent call
					else
						v.Context.ClaimFx.fail(entry)
						v.Context.Toast("Something went wrong. Try again.", "Error")
					end
				end)
			end,
		})
		return true
	end
	function v.Result(data2)
		if not currentValue or data2.DevSync or data2.NodeId and data2.NodeId ~= currentValue.Entry.Id then
			return
		end
		local currentValue2 = currentValue
		currentValue = nil
		if data2.Code == "Ok" then
			v.Context.ClaimFx.play(currentValue2.Entry, currentValue2.Before, data2[currentValue2.Currency])
		else
			v.Context.ClaimFx.fail(currentValue2.Entry)
			v.Context.Toast(data2.Reason, "Error")
		end
		task.delay(rewardPath.RateLimitSeconds, function()
			data.Pending:set(false)
		end)
	end
	local state = scope:Computed(visible)
	scope:Observer(state):onChange(function()
		if peek(state) then
			if v.Scroll then
				task.defer(v.Scroll)
			end
		elseif peek(v.Hover) then
			v.SetHover(peek(v.Hover), false)
		end
	end)
	local scopeState = scope:Computed(function(use): boolean
		if visible(use) then -- inferred equivalent call
			local panel = v.Panel(use)
			return panel ~= nil and panel.Challenges == true
		end
		return false
	end)
	scope:Observer(scopeState):onChange(function()
		if v.Context then
			v.Context.SetTabGlow("Challenges", peek(scopeState))
		end
	end)
	return v
end
return PathController