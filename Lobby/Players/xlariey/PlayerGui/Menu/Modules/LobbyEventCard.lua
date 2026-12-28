local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Theme = require(ReplicatedStorage.common.ZS_Framework.UI.Theme)
local UIKit = require(ReplicatedStorage.common.ZS_Framework.UI.UIKit)
local EventData = require(ReplicatedStorage.common.ZS_Shared.EventData)

local View = require(script.Parent.HalloweenEvent.View)
local Clock = require(script.Parent.HalloweenEvent.Clock)
local EventTheme = require(script.Parent.HalloweenEvent.EventTheme)

local Schedule = require(script.Parent.ChristmasEvent.Schedule)
local Art = require(script.Parent.ChristmasEvent.Art)
local Fusion = require(ReplicatedStorage.Packages.Fusion)

local LobbyEventCard = {}
local id
local slotLabels
local currentSlotLabels = false

function LobbyEventCard.CurrentEventId()
	return id
end

function LobbyEventCard.SetSlotLabels(slotLabels2)
	currentSlotLabels = slotLabels2
	if slotLabels then
		slotLabels:set(slotLabels2)
	end
end

LobbyEventCard.ActiveEventId = EventTheme.ActiveEventId

function LobbyEventCard.Build(scope, p)
	local visible = scope:Value(false)
	local scopeVisible = scope:Value(false)
	slotLabels = scope:Value(currentSlotLabels)
	local image = scope:Value(EventTheme.CardImage(nil))
	local text = scope:Value("")
	local textColor = scope:Value(Theme.Menu.Accent)
	local running = true
	table.insert(scope, function()
		running = false
	end)
	task.spawn(function()
		while running do
			local now = Clock.Now()
			local activeEventId = EventTheme.ActiveEventId()
			local event = activeEventId and EventData.GetEvent(activeEventId)
			visible:set(event ~= nil and View.Phase(event, now) ~= "Closed")
			if event then
				image:set(EventTheme.CardImage(event))
				text:set(View.CardTimer(event, now))
				textColor:set(if View.IsUrgent(event, now) then Theme.Colors.CloseButton else Theme.Menu.Accent)
			end
			local currentVisible = Fusion.peek(visible)
			local cardState = Schedule.CardState(now)
			local active = not currentVisible and cardState.Active
			scopeVisible:set(active)
			id = if currentVisible then activeEventId elseif active then Schedule.Id else nil
			if active then
				text:set(cardState.Timer)
				textColor:set(if cardState.Urgent then Theme.Colors.CloseButton else Theme.Menu.Accent)
			end
			task.wait(1)
		end
	end)

	local visible2 = scope:Computed(function(use)
		return (use(visible) or use(scopeVisible)) and not (p.Hidden ~= nil and use(p.Hidden))
	end)

	LobbyEventCard.Visible = visible2
	return scope:New("Frame")({
		Name = "EventAnchor",
		LayoutOrder = 2,
		Size = UDim2.fromOffset(180, 156),
		BackgroundTransparency = 1,
		Visible = visible2,
		ZIndex = Theme.ZIndex.Content,
		[scope.Children] = {
			UIKit.Card({
				scope = scope,
				Name = "Event",
				Size = UDim2.fromScale(1, 1),
				ClipsDescendants = true,
				BackgroundTransparency = 1,
				StrokeTransparency = 1,
				Shade = false,
				HoverScale = 1.025,
				OnClick = function()
					if type(p.OnEvent) == "function" then
						p.OnEvent()
					end
				end,
				Children = {
					Art.ImageSlot(scope, "EventCardArt", {
						Name = "ChristmasArtwork",
						AnchorPoint = Vector2.new(0.5, 0),
						Position = UDim2.new(0.5, 0, 0, 24),
						Size = UDim2.fromOffset(168, 106),
						Width = 168,
						Height = 106,
						SlotLabels = slotLabels,
						Visible = scopeVisible,
						ZIndex = Theme.ZIndex.Content + 1,
					}),
					scope:New("ImageLabel")({
						Visible = visible,
						Name = "Artwork",
						AnchorPoint = Vector2.new(0.5, 0),
						Position = UDim2.new(0.5, 0, 0, 24),
						Size = UDim2.fromOffset(168, 106),
						BackgroundTransparency = 1,
						Image = image,
						ScaleType = Enum.ScaleType.Fit,
						ZIndex = Theme.ZIndex.Content + 1,
					}),
					scope:New("TextLabel")({
						Name = "Title",
						Position = UDim2.fromOffset(12, 8),
						Size = UDim2.new(1, -24, 0, 26),
						BackgroundTransparency = 1,
						Text = scope:Computed(function(use)
							return use(scopeVisible) and "CHRISTMAS" or "EVENT"
						end),
						Font = Theme.Menu.Fonts.Title,
						TextColor3 = Theme.Menu.Text,
						TextSize = 17,
						TextXAlignment = Enum.TextXAlignment.Center,
						ZIndex = Theme.ZIndex.Content + 6,
						[scope.Children] = {
							scope:New("UIStroke")({ Color = Theme.Menu.HeaderStroke, Thickness = 2 }),
						},
					}),
					scope:New("TextLabel")({
						Name = "Countdown",
						Position = UDim2.fromOffset(12, 130),
						Size = UDim2.new(1, -24, 0, 20),
						BackgroundTransparency = 1,
						Text = text,
						Font = Theme.Menu.Fonts.Button,
						TextColor3 = textColor,
						TextSize = 13,
						TextScaled = true,
						TextXAlignment = Enum.TextXAlignment.Center,
						ZIndex = Theme.ZIndex.Content + 6,
						[scope.Children] = {
							scope:New("UITextSizeConstraint")({ MinTextSize = 6, MaxTextSize = 13 }),
							scope:New("UIStroke")({ Color = Theme.Menu.HeaderStroke, Thickness = 2 }),
						},
					}),
				},
			}),
		},
	})
end

return LobbyEventCard