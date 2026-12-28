local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Fusion = require(ReplicatedStorage.Packages.Fusion)
local ui = ReplicatedStorage.common.ZS_Framework.UI
local UIKit = require(ui.UIKit)
local Theme = require(ui.Theme)
local Package = script.Parent.Parent
local Challenges = require(Package.Parent.HalloweenEvent.Challenges)
local Parts = require(Package.Parent.HalloweenEvent.Parts)
local ChallengeView = require(Package.ChallengeView)
local Art = require(Package.Art)
local View = require(Package.View)
local net = ReplicatedStorage.common.Remotes.Net
local peek = Fusion.peek

local Challenges2 = {}

local function timerIcon(scope, corner, backgroundColor)
	local halfCorner = math.floor(corner / 2)
	local yOffset = math.max(3, math.floor(corner / 3))
	local function clockHand(name, xOffset, yOffset, xOffset2, yOffset2)
		return scope:New("Frame")({
			Name = name,
			Position = UDim2.fromOffset(xOffset, yOffset),
			Size = UDim2.fromOffset(xOffset2, yOffset2),
			BackgroundColor3 = backgroundColor,
			BorderSizePixel = 0,
			ZIndex = 2,
		})
	end
	return Parts.Inset(scope, {
		Name = "Icon",
		LayoutOrder = 1,
		Size = UDim2.fromOffset(corner, corner),
		BackgroundColor3 = backgroundColor,
		Corner = corner,
		Children = {
			Parts.Inset(scope, {
				Name = "Face",
				Position = UDim2.fromOffset(2, 2),
				Size = UDim2.new(1, -4, 1, -4),
				BackgroundColor3 = Theme.Menu.PanelInset,
				Corner = corner,
				ZIndex = 1,
			}),
			clockHand("Minute", halfCorner - 1, halfCorner - yOffset + 1, 2, yOffset),
			clockHand("Hour", halfCorner - 1, halfCorner - 1, yOffset + 1, 2),
		},
	})
end

function Challenges2.Build(scope, p)
	local clone = table.clone(p)
	local dims, config = clone.Dims, clone.Config
	local function slot(scope, className, state)
		state.SlotLabels = clone.SlotLabels
		if clone.ChristmasUI.Image(className) then
			return clone.Helpers.ImageSlot(scope, className, state)
		end
		local frame = scope:New("Frame")({
			Name = className,
			Size = state.Size or UDim2.fromScale(1, 1),
			LayoutOrder = state.LayoutOrder or 0,
			BackgroundTransparency = 1,
			[scope.Children] = {
				scope:New("Frame")({ Name = "Placeholder", Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1 }),
				Parts.Chip(scope, {
					Name = "SlotTag",
					Text = "SLOT ChristmasUI.Images." .. className,
					Height = 14,
					TextSize = 10,
					PadX = 3,
					Position = UDim2.fromOffset(2, 1),
					BackgroundColor3 = clone.ChristmasUI.Colors.Slot,
					TextColor3 = clone.ChristmasUI.Colors.SlotText,
					Visible = clone.SlotLabels,
					ZIndex = 30,
				}),
			},
		})
		frame:SetAttribute("ChristmasSlot", className)
		frame:SetAttribute("Filled", false)
		return frame
	end
	local challengesBackground = slot(scope, "ChallengesBackground", {
		Width = dims.PageW,
		Height = dims.PageH,
	})
	if not config then
		return { challengesBackground }
	end
	clone.Palette = clone.ChristmasUI.ChallengePalette(Theme.Menu)
	clone.Art = Art
	clone.RowStyle = {
		LockImage = View.GateStyle("Locked").Image,
		TimerIcon = timerIcon,
		Divider = function(scope)
			local parent = slot(scope, "SectionDivider", { LayoutOrder = 3, Size = UDim2.fromOffset(0, 4), Height = 4 })
			scope:New("UIFlexItem")({ FlexMode = Enum.UIFlexMode.Fill, Parent = parent })
			return parent
		end,
	}

	function clone.OnClaim(data): boolean
		if peek(clone.Pending) or peek(clone.Claiming) or not peek(clone.Loaded) or data.Button.State ~= "Claim" then
			return false
		end
		local balance = peek(clone.Row).Balance or 0
		clone.ClaimFx.press(data, balance)
		net:FireServer("XmasClaim", data.Kind, data.Id)
		task.spawn(function()
			local success, result, v = pcall(clone.Reconcile, function(p)
				return ChallengeView.IsClaimed(p, data)
			end, { HoldSeconds = config.Shop.RateLimitSeconds })
			if not peek(clone.Claiming) then
				return
			end
			if success and result then
				clone.ClaimFx.play(data, balance, peek(clone.Row).Balance or 0)
			else
				clone.ClaimFx.fail(data)
				clone.Toast(v or "Something went wrong. Try again.", "Error")
				clone.Refresh()
			end
		end)
		return true
	end

	local computed = scope:Computed(function(use)
		return math.floor(use(clone.Now) / config.SecondsPerDay) + use(clone.DayOffset)
	end)
	local scopeComputed = scope:Computed(function(use)
		return ChallengeView.ResetText(config, use(clone.Now))
	end)
	local computed2 = scope:Computed(function(use, scope)
		if not use(clone.SlotLabels) and not clone.ChristmasUI.Image("ChallengesBanner") then
			return nil
		end
		return slot(scope, "ChallengesBanner", {
			LayoutOrder = 0,
			Size = UDim2.new(1, 0, 0, dims.BannerH),
			Width = dims.PageW - 2 * dims.Gap,
			Height = dims.BannerH,
		})
	end)
	local computed3 = scope:Computed(function(use, scope)
		local playerData = use(clone.PlayerData)
		local claiming = use(clone.Claiming)

		use(computed)
		local now = peek(clone.Now)
		local dayOffset = peek(clone.DayOffset)
		local dailyRows = ChallengeView.DailyRows(config, playerData, now, dayOffset)
		local eventRows = ChallengeView.EventRows(config, playerData, now, dayOffset)
		local result = {}
		local function header(a, b) -- 2 equivalent calls inferred from this helper
			table.insert(result, Challenges.SectionHeader(scope, dims, a, b, clone.Palette.Ice, #result + 1, clone))
		end
		local function addRows(items)
			for _, item in items do
				table.insert(result, Challenges.Row(scope, clone, item, #result + 1, claiming))
			end
		end
		header("DAILY", scopeComputed) -- inferred equivalent call
		if ChallengeView.AllDailiesClaimed(dailyRows, claiming) then
			table.insert(result, Challenges.EmptyState(scope, dims, #result + 1, clone))
		else
			addRows(dailyRows)
		end
		header("EVENT") -- inferred equivalent call
		addRows(eventRows)
		return result
	end)
	return {
		challengesBackground,
		UIKit.ScrollList({
			scope = scope,
			Name = "ChallengeList",
			Padding = UDim.new(0, dims.Gap),
			ContentPadding = dims.Gap,
			CanvasPadding = 0,
			Scale = clone.Scale,
			ScrollBarThickness = dims.ScrollW,
			ScrollBarImageColor3 = Theme.Menu.Border,
			ZIndex = Theme.ZIndex.Content,
			Children = { computed2, computed3 },
		}),
	}
end

return Challenges2