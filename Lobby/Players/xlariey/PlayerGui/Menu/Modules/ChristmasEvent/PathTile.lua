local common = game:GetService("ReplicatedStorage").common
local TextService = game:GetService("TextService")
local UIKit = require(common.ZS_Framework.UI.UIKit)
local ItemData = require(common.ItemData)
local Parts = require(script.Parent.Parent.HalloweenEvent.Parts)
local Art = require(script.Parent.Parent.HalloweenEvent.Art)
local CharmPreview = require(script.Parent.Parent.CharmPreview)
local PathView = require(script.Parent.PathView)
local Colors = require(script.Parent.Theme).Colors
local PathTile = {}
local udim = UDim2.fromScale(1, 1)

function PathTile.Hit(scope, parent, name, fn)
	return scope:New("TextButton")({
		Name = name,
		Parent = parent,
		Size = udim,
		BackgroundTransparency = 1,
		Text = "",
		ZIndex = 15,
		[scope.OnEvent("Activated")] = fn,
	})
end

local function charmPreview(scope, name)
	local viewportFrame = scope:New("ViewportFrame")({
		Size = udim,
		BackgroundTransparency = 1,
		Ambient = Color3.fromRGB(185, 185, 185),
	})
	CharmPreview.Paint(viewportFrame, name)
	return viewportFrame
end

function PathTile.Art(scope, data, data2, reward, p)
	local stock = ItemData.RarityColors[reward.Rarity] or ItemData.RarityColors.Stock
	local v
	if data2.Reward.ItemId and ItemData.List[data2.Reward.ItemId] then
		v = scope:New("ViewportFrame")({ Size = udim, BackgroundTransparency = 1 })
		Parts.ItemPreview(data.UI, data2.Reward.ItemId, v)
	elseif reward.Kind == "Charm" then
		v = charmPreview(scope, reward.Name)
	elseif reward.Image and reward.Image ~= "" then
		v = scope:New("ImageLabel")({
			Size = udim,
			BackgroundTransparency = 1,
			Image = reward.Image,
			ScaleType = Enum.ScaleType.Fit,
		})
	end

	return UIKit.Card({
		scope = scope,
		Name = "Reward",
		Size = p.Size or udim,
		Position = p.Position,
		BackgroundColor3 = Color3.new(1, 1, 1),
		GradientColor = ColorSequence.new(stock.Back, stock.Dark),
		CornerRadius = UDim.new(0, 4),
		StrokeColor3 = stock.Main,
		StrokeThickness = 2,
		Children = {
			scope:New("Frame")({
				Name = "Preview",
				Position = UDim2.fromOffset(2, 2),
				Size = UDim2.new(1, -4, 1, -4),
				BackgroundTransparency = 1,
				[scope.Children] = { v },
			}),
		},
	})
end

local function price(scope, data, data2, isShort)
	local compact = data.Compact
	local yOffset = if compact then 12 else 18
	local instance = data.Helpers.PriceTag(scope, data2.Currency == "ZBucks" and "ZBucks" or "Snowflake", data2.Cost, {
		Name = "Cost",
		Position = UDim2.new(0, 2, 1, -yOffset - 2),
		Size = UDim2.new(1, -4, 0, yOffset),
		SlotLabels = data.SlotLabels,
	})
	instance.ZIndex = 8
	local snowflakeIcon = instance:FindFirstChild("SnowflakeIcon")
	if snowflakeIcon then
		local v = if compact then 9 else 13
		snowflakeIcon.Size = UDim2.fromOffset(v, v)
		snowflakeIcon.Position = UDim2.new(0, 1, 0.5, -v / 2)
		instance.Label.Position = UDim2.fromOffset(v + 1, 0)
		instance.Label.Size = UDim2.new(1, -v - 2, 1, 0)
	end
	instance.Label.TextColor3 = if isShort then Colors.Short elseif snowflakeIcon then Colors.Ice else Colors.ZText
	if compact then
		local label = instance.Label
		local sum = data.Dims.Tile + instance.Size.X.Offset + label.Size.X.Offset
		label.TextSize = 8
		for i = 10, 9, -1 do
			local textSize = TextService:GetTextSize(label.Text, i, label.Font, Vector2.new(1000, 1000))
			if textSize.X <= sum - 2 and textSize.Y <= yOffset - 1 then
				label.TextSize = i
				break
			end
		end
	else
		instance.Label.TextScaled = true
		scope:New("UITextSizeConstraint")({ Parent = instance.Label, MinTextSize = 8, MaxTextSize = 13 })
	end
	return instance
end

function PathTile.Build(scope, data, data2, vector)
	local path, dims = data.Path, data.Dims
	local id, tile = data2.Id, dims.Tile
	local tooltip = Parts.HoverTooltip(scope, data, data2.Reward.ItemId)
	path.Tooltips[id] = tooltip
	local computed = scope:Computed(function(use)
		return path.TileKey(use, data2)
	end)
	local scopeComputed = scope:Computed(function(use)
		return use(path.Hover) == id or use(path.Focus) == id
	end)
	return scope:Computed(function(use, scope)
		local result = use(computed)
		local isOwned, isShort, isLocked = result == "Owned", result == "Short", result == "Locked"
		local isGate = data2.Kind == "gate"

		local parent = if isGate
			then data.Helpers.GateTile(
				scope,
				isOwned and "Open" or isLocked and "Locked" or isShort and "Short" or "Affordable",
				{
					Name = "Row",
					Side = tile,
					SlotLabels = data.SlotLabels,
				}
			)
			else UIKit.Card({
				scope = scope,
				Name = "Row",
				Size = udim,
				BackgroundColor3 = if isOwned then Colors.TileOwned
					elseif isLocked then Colors.TileLocked
					else Colors.Night,
				StrokeThickness = if isOwned then 3 else 2,
				StrokeColor3 = scope:Computed(function(use)
					if use(scopeComputed) then
						return Colors.Ice
					end
					return if isLocked then Colors.LinkLocked else Colors.Gold
				end),
			})
		local v = if data.Compact then 4 else 5
		local frame = scope:New("Frame")({
			Name = "RewardSlot",
			ZIndex = 3,
			Parent = parent,
			Position = UDim2.fromOffset(v, v),
			Size = UDim2.new(1, v * -2, 1, v * -2 - (isOwned and 0 or data.Compact and 14 or 20)),
			BackgroundTransparency = 1,
		})
		PathTile.Art(scope, data, data2, path.Rewards[id], {}).Parent = frame
		if isGate then
			local lockBadge = parent.Glyph
			lockBadge.Name = "LockBadge"
			lockBadge.AnchorPoint = Vector2.zero
			lockBadge.Position = UDim2.fromOffset(1, 1)
			lockBadge.Size = UDim2.fromScale(0.3, 0.3)
			lockBadge.ZIndex = 9
			lockBadge.Visible = not isOwned
		end
		local frame2 = scope:New("Frame")({
			Name = id,
			Size = UDim2.fromOffset(tile, tile),
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromOffset(vector.X + tile / 2, vector.Y + tile / 2),
			BackgroundTransparency = 1,
			ZIndex = scope:Computed(function(use)
				return if use(scopeComputed) then 6 else 4
			end),
			[scope.OnEvent("MouseEnter")] = function()
				path.SetHover(id, true)
			end,
			[scope.OnEvent("MouseLeave")] = function()
				path.SetHover(id, false)
			end,
			[scope.Children] = {
				parent,
				scope:New("UIScale")({
					Scale = scope:Computed(function(use)
						return if use(scopeComputed) then 1.07 else 1
					end),
				}),
				if isGate
					then Parts.Stroke(
						scope,
						Colors.Ice,
						3,
						scope:Computed(function(use)
							return if use(scopeComputed) then 0.25 else 1
						end)
					)
					else nil,

				Art.Check(scope, {
					Name = "Check",
					Plain = result ~= "Press",
					Visible = isOwned,
					Size = if result == "Press" then UDim2.fromScale(0.78, 0.78) else UDim2.fromScale(0.3, 0.3),
					AnchorPoint = if result == "Press" then Vector2.new(0.5, 0.5) else Vector2.new(1, 0),
					Position = if result == "Press" then UDim2.fromScale(0.5, 0.5) else UDim2.fromScale(1, 0),
					ZIndex = 10,
				}),
			},
		})
		frame2:SetAttribute("Status", isLocked and "Locked" or isOwned and "Owned" or "Next")
		PathTile.Hit(scope, frame2, "Select", function()
			if not path.SuppressTap() then
				path.Press("Tile", id)
			end
		end)
		if not isOwned then
			local claim = price(scope, data, data2, isShort)
			claim.Parent = frame2
			if result == "Press" then
				claim.Name = "Claim"
				scope:New("UIScale")({ Name = "Squash", Parent = claim })
			end
			if not data.Compact and not isLocked then
				claim.ZIndex = 16
				PathTile.Hit(scope, claim, "TilePrice", function()
					if not path.SuppressTap() then
						path.Press("TilePrice", id)
					end
				end)
			end
		end
		data.ClaimFx.mount(frame2, { Id = id, Kind = "Path" })
		return frame2
	end)
end

function PathTile.Link(scope, data, p, list)
	local cell, cell2 = p.Cells[list[1]], p.Cells[list[2]]
	local tile = data.Dims.Tile
	local tileGap = data.Dims.TileGap
	local flag = cell.Y == cell2.Y
	local v = if data.Compact then 3 else 4
	return scope:New("Frame")({
		Name = "Link",
		BorderSizePixel = 0,
		ZIndex = 2,
		Position = UDim2.fromOffset(
			math.min(cell.X, cell2.X) + (if flag then tile else (tile - v) / 2),
			math.min(cell.Y, cell2.Y) + (if flag then (tile - v) / 2 else tile)
		),
		Size = UDim2.fromOffset(if flag then tileGap else v, if flag then v else tileGap),
		BackgroundColor3 = scope:Computed(function(use)
			return Colors[PathView.LinkColor(list, use(data.Path.Owned), data.Config.RewardPath.Hub)]
		end),
	})
end

function PathTile.Hub(scope, data, vector)
	local rewardPath = data.Config.RewardPath
	local computed = scope:Computed(function(use)
		return PathView.Counts(rewardPath, use(data.Path.Owned))
	end)
	return Parts.Inset(scope, {
		Name = "Hub",
		Position = UDim2.fromOffset(vector.X, vector.Y),
		Size = UDim2.fromOffset(data.Dims.Tile, data.Dims.Tile),
		Corner = data.Dims.Tile,
		Gradient = ColorSequence.new(Colors.TileOwned, Colors.Wine),
		BackgroundColor3 = Colors.Snow,
		StrokeThickness = 3,
		ZIndex = 4,
		StrokeColor3 = scope:Computed(function(use)
			return if use(computed) == #rewardPath.Nodes then Colors.Ice else Colors.Gold
		end),
		Children = {
			if not data.Compact
				then data.Helpers.ImageSlot(scope, "SnowflakeIcon", {
					Position = UDim2.new(0.5, -10, 0, 9),
					Size = UDim2.fromOffset(20, 20),
					SlotLabels = data.SlotLabels,
				})
				else nil,

			Parts.Text(scope, {
				Name = "Count",
				Size = udim,
				Position = UDim2.fromOffset(0, if data.Compact then 0 else 9),
				Text = scope:Computed(function(use)
					return use(computed) .. "/" .. #rewardPath.Nodes
				end),
				MaxTextSize = if data.Compact then 11 else 15,
				TextXAlignment = Enum.TextXAlignment.Center,
				Outline = 1,
			}),
		},
	})
end
return PathTile