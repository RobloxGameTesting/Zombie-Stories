local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")
local LocalPlayer = Players.LocalPlayer

local Fusion = require(ReplicatedStorage.Packages.Fusion)
local peek = Fusion.peek
local fusion_utils = require(ReplicatedStorage.common.fusion_utils)
local UIKit = require(ReplicatedStorage.common.ZS_Framework.UI.UIKit)
local Theme = require(ReplicatedStorage.common.ZS_Framework.UI.Theme)
local StoryData = require(ReplicatedStorage.common.StoryData)
local ModifierData = require(ReplicatedStorage.common.ZS_Shared.Data.ModifierData)
local LobbyNet = require(script.Parent.LobbyNet)
local LobbyUIFlags = require(script.Parent.LobbyUIFlags)
local LobbyHUDLayout = require(script.Parent.LobbyHUDLayout)
local LobbyPlayerInspectUI = require(script.Parent.LobbyPlayerInspectUI)
local ModifierUtil = require(ReplicatedStorage.common.ZS_Shared.Modifiers.ModifierUtil)

local list = { "Assault", "Medic", "Support", "Sniper" }
local images = {
	Assault = "rbxassetid://4458718282",
	Medic = "rbxassetid://2706886795",
	Support = "rbxassetid://2706886028",
	Sniper = "rbxassetid://4458692655",
}

local difIndexToName = LobbyNet.difIndexToName
local difficultyColors = {
	Easy = Theme.Menu.DifficultyColors[1],
	Medium = Theme.Menu.DifficultyColors[2],
	Hard = Theme.Menu.DifficultyColors[3],
	Nightmare = Theme.Menu.DifficultyColors[4],
}

local scope
local enabled
local state
local value
local text
local scopeText
local image
local text2
local backgroundColor
local scopeState
local value2
local state2
local state3
local state4
local value3
local value4
local value5
local text3
local value6
local text4
local text5
local state5
local value7
local value8

local vector2 = Vector2.new(1100, 600)
local vector2_2 = Vector2.new(590, 86)

local vector2_3 = Vector2.new(436, 92)

local v = {
	Background = LobbyPlayerInspectUI.Colors.Background,
	Border = LobbyPlayerInspectUI.Colors.Border,
	Amber = LobbyPlayerInspectUI.Colors.Amber,
	Cyan = LobbyPlayerInspectUI.Colors.Cyan,
	Green = LobbyPlayerInspectUI.Colors.Positive,
	White = LobbyPlayerInspectUI.Colors.Text,
}
local uiScale

local data
local data2
local flag = false

local done = false
local screenGui
local frame
local uiAspectRatioConstraint
local uiSizeConstraint
local mountedSurface
local currentStorySelectHandler

local QueueController = {}

local function headshotUrl(userId: number): string -- 1 equivalent call inferred from this helper
	return "https://www.roblox.com/headshot-thumbnail/image?userId=" .. userId .. "&width=420&height=420&format=png"
end

local function formatTime(gt: number?): string -- 1 equivalent call inferred from this helper
	local seconds = math.floor(tonumber(gt) or 0)
	local hours = math.floor(seconds / 3600)
	local minutes = math.floor(seconds % 3600 / 60)
	return string.format("%02d:%02d:%02d", hours, minutes, seconds % 60)
end

local function decodeModifiers(modifiers)
	local modifiers2 = {}
	local modifierSet = {}
	local function add(modifier) -- 2 equivalent calls inferred from this helper
		if type(modifier) == "string" and ModifierData[modifier] and not modifierSet[modifier] then
			modifierSet[modifier] = true
			table.insert(modifiers2, modifier)
		end
	end

	if type(modifiers) == "string" then
		for _, value in ipairs(string.split(modifiers, "_")) do
			add(value) -- inferred equivalent call
		end
	elseif type(modifiers) == "table" then
		for k, modifier in modifiers do
			add(if type(k) == "string" then k else modifier) -- inferred equivalent call
		end
	end

	table.sort(modifiers2)
	return modifiers2
end

function QueueController.SetData(data3, data4: boolean?)
	if not state or not data3 then
		return
	end

	if not flag then
		data = data3
		data2 = data4
	end

	local isParty = data3.IsParty == true
	state2:set(isParty)
	state3:set(isParty and LocalPlayer == data3.PartyLeader)

	local member = data3.Members and data3.Members[1]
	state4:set(
		not isParty
			and (LocalPlayer.UserId == (data3.HostUserId or 0) or member ~= nil and member.Player == LocalPlayer)
	)
	value4:set(data3.FriendsOnly == true)

	local list = {}
	local foundClass
	local name = ""
	for order, member2 in ipairs(data3.Members or {}) do
		local player = member2.Player
		if player then
			local isSelf = player == LocalPlayer
			local flag2 = player == data3.PartyLeader
			local class = member2.Class
			if isSelf then
				foundClass = class
			end

			local classLevelText
			if class then
				classLevelText = member2.hideLevels and "Lvl ??" or "Lvl " .. tostring(member2.ClassLevel or 0)
			end

			if flag2 or not isParty and order == 1 then
				name = player.Name
			end

			table.insert(list, {
				order = order,
				player = player,
				userId = player.UserId,
				name = player.Name,
				thumb = headshotUrl(player.UserId), -- inferred equivalent call
				class = class,
				classImage = class and images[class] or "rbxassetid://4436536648",
				classLevelText = classLevelText,
				isLeader = flag2,
				isHost = flag2 or not isParty and order == 1,
				isSelf = isSelf,
				borderColor = if isSelf then Theme.Menu.Positive else Theme.Menu.Border,
				gtText = member2.hideStats and "??:??:??" or formatTime(member2.GT), -- inferred equivalent call
				kText = member2.hideStats and "??" or tostring(member2.K or 0),
			})
		end
	end
	if list[#list] then
		list[#list].isLast = true
	end
	state:set(list)
	value2:set(foundClass)
	text4:set(name)
	text5:set(
		isParty and "PRIVATE LOBBY" or data3.FriendsOnly == true and "FRIENDS ONLY" or "PUBLIC LOBBY"
	)

	local v = isParty and data4 ~= true and data3.IsSoloLobby ~= true
	text3:set(if v then string.format("%d / ∞", #list) else string.format("%d / %d", #list, 6))

	local story = data3.Story
	local storyData = story and StoryData[story]
	local chapter = storyData and storyData.Chapters and storyData.Chapters[data3.Chapter]
	scopeState:set(storyData ~= nil and chapter ~= nil)

	if isParty then
		if data4 then
			value:set("SOLO GAME")
		elseif storyData and chapter then
			value:set("WAITING FOR HOST TO START")
		else
			value:set("HOST IS SELECTING A STORY")
		end
	else
		value:set(data3.Status or "")
	end
	if storyData and chapter then
		local name2 = difIndexToName[data3.Difficulty] or "Easy"
		text:set(string.upper(storyData.Name or story))
		scopeText:set(string.upper(chapter.Name or "Chapter"))
		image:set(chapter.Thumb or storyData.Thumb or "")
		text2:set(string.upper(name2))
		backgroundColor:set(difficultyColors[name2] or Theme.Menu.TextMuted)
	else
		text:set("SELECT STORY")
		scopeText:set(
			data3.NoStoryText or peek(state3) and "USE YOUR LOBBY CONTROLS" or "WAITING FOR PARTY LEADER"
		)
		image:set("")
		text2:set("")
		backgroundColor:set(Theme.Menu.TextMuted)
	end
	value5:set(decodeModifiers(data3.Modifiers))
end

function QueueController.SetPreview(story: string?, chapter: number?, difficulty: number?, modifiers)
	if not state then
		return
	end
	if story == nil and data then
		QueueController.ClearPreview()
		return
	end

	local clone
	if data then
		clone = table.clone(data)
	else
		clone = {
			IsParty = false,
			HostUserId = LocalPlayer.UserId,
			Status = "SELECTING STORY",
			NoStoryText = "CHOOSE A STORY",
			Members = {
				{ Player = LocalPlayer, Class = LocalPlayer:GetAttribute("LobbyActiveClass"), hideLevels = true },
			},
		}
	end

	clone.Story = story
	clone.Chapter = chapter
	clone.Difficulty = difficulty
	clone.Modifiers = modifiers

	flag = true
	QueueController.SetData(clone, data2)
	flag = false
end

function QueueController.ClearPreview()
	if data then
		QueueController.SetData(data, data2)
	end
end

function QueueController.SetStatus(value9: string)
	if not value then
		return
	end
	if peek(state2) then
		return
	end
	value:set(value9 or "")
end

function QueueController.Reset()
	if not state then
		return
	end
	data = nil
	data2 = nil
	state:set({})
	value:set("")
	text:set("")
	scopeText:set("")
	image:set("")
	text2:set("")
	backgroundColor:set(Theme.Menu.TextMuted)
	scopeState:set(false)
	value2:set(nil)
	state2:set(false)
	state3:set(false)
	state4:set(false)
	value4:set(false)
	value5:set({})
	text3:set("")
	text4:set("")
	text5:set("")
end

local function withDebounce(callback) -- 3 equivalent calls inferred from this helper
	if _G.MenuDebounce == true then
		return
	end
	_G.MenuDebounce = true
	callback()
	task.delay(1, function()
		_G.MenuDebounce = false
	end)
end

local function leaveNow() -- 1 equivalent call inferred from this helper
	withDebounce(function() -- inferred equivalent call
		LobbyNet.leaveQueue()

		task.delay(0.25, function()
			local queueStuff = workspace:FindFirstChild("QueueStuff")
			local people = queueStuff and queueStuff:FindFirstChild("People")
			if people then
				people:ClearAllChildren()
			end
		end)
		enabled:set(false)
	end)
end

local function onLeave()
	if (peek(state3) or peek(state4)) and #peek(state) > 1 then
		require(script.Parent.LobbyPromptModal).Show({
			Name = "DisbandLobbyPrompt",
			Title = "DISBAND LOBBY?",
			Text = "You are the host. Leaving will disband this lobby and remove everyone in it.",
			LeftText = "DISBAND",
			RightText = "STAY",
			OnLeft = leaveNow,
		})
		return
	end
	leaveNow() -- inferred equivalent call
end

local function onStart()
	withDebounce(function() -- inferred equivalent call
		if peek(state2) and peek(state3) and not peek(scopeState) and currentStorySelectHandler then
			currentStorySelectHandler()
		else
			LobbyNet.partyStartStory()
		end
	end)
end

local function displayText(scope, p)
	local stroke = p.Stroke
	p.Stroke = nil
	local dict = {
		BackgroundTransparency = 1,
		TextScaled = true,
		Font = Enum.Font.GothamBlack,
		TextColor3 = v.White,
		TextXAlignment = Enum.TextXAlignment.Left,
	}
	for k, v2 in p do
		dict[k] = v2
	end
	if stroke then
		dict[scope.Children] = {
			scope:New("UIStroke")({ Color = Color3.new(0, 0, 0), Thickness = stroke }),
		}
	end
	return scope:New("TextLabel")(dict)
end

local function modifierLayout(len: number): (number, number)
	if len <= 8 then
		local rounded = math.floor((vector2_2.X - (math.max(len, 1) - 1) * 8) / math.max(len, 1))
		return math.min(vector2_2.Y, rounded), len
	end
	local rounded = math.floor((vector2_2.Y - 8) / 2)
	local rounded2 = math.floor((vector2_2.X + 8) / (rounded + 8))
	local v = rounded2 * 2
	return rounded, if v < len then v - 1 else len
end

local function renderModifierTile(scope, data)
	local list = {
		scope:New("UICorner")({ CornerRadius = UDim.new(0.12, 0) }),
		scope:New("UIStroke")({ Color = v.Amber, Thickness = 3, Transparency = 0.3 }),
	}
	if data.icon then
		table.insert(
			list,
			scope:New("ImageLabel")({
				Size = UDim2.fromScale(0.86, 0.86),
				Position = UDim2.fromScale(0.5, 0.5),
				AnchorPoint = Vector2.new(0.5, 0.5),
				BackgroundTransparency = 1,
				Image = data.icon,
				ScaleType = Enum.ScaleType.Fit,
			})
		)
	end

	if data.stat ~= "" then
		table.insert(
			list,
			displayText(scope, {
				Text = data.stat,
				AnchorPoint = Vector2.new(0.5, if data.icon then 1 else 0.5),
				Position = UDim2.fromScale(0.5, if data.icon then 1 else 0.5),
				Size = UDim2.fromScale(1, if data.icon then 0.42 else 0.6),
				TextXAlignment = Enum.TextXAlignment.Center,
				Stroke = 3,
			})
		)
	end

	return scope:New("Frame")({
		Name = data.name,
		BackgroundColor3 = v.Background,
		BorderSizePixel = 0,
		LayoutOrder = data.order,
		[scope.Children] = list,
	})
end

local function squadLayout(len: number)
	if len <= 6 then
		return Vector2.new(64, 64), 10, 6
	end

	local maxValue, foundIndex = 0, 6
	for i = 6, 40 do
		local rounded = math.ceil(len / i)
		local rounded2 = math.floor(math.min(
			(vector2_3.X - (i - 1) * 6) / i,
			(vector2_3.Y - (rounded - 1) * 6) / rounded,
			64
		))

		if rounded2 > maxValue then
			maxValue = rounded2
			foundIndex = i
		end
	end
	return Vector2.new(maxValue, maxValue), 6, foundIndex
end

local function renderSquadSlot(scope, data)
	local member = data.member
	if data.grid then
		return scope:New("Frame")({
			Name = "Slot" .. tostring(data.order),
			LayoutOrder = data.order,
			BackgroundTransparency = 1,
			[scope.Children] = {
				UIKit.AvatarSlot({
					scope = scope,
					Size = UDim2.fromScale(1, 1),
					Thumb = member.thumb,
					CornerRadius = UDim.new(0.14, 0),
					BorderColor3 = if member.isHost then v.Amber else v.Border,
					BorderThickness = 2,
					IsLeader = member.isHost,
				}),
				scope:New("ImageLabel")({
					Name = "ClassBadge",
					AnchorPoint = Vector2.new(1, 1),
					Position = UDim2.fromScale(1, 1),
					Size = UDim2.fromScale(0.42, 0.42),
					BackgroundColor3 = v.Background,
					BackgroundTransparency = 0.15,
					BorderSizePixel = 0,
					Image = member.classImage,
					ZIndex = 5,
					[scope.Children] = { scope:New("UICorner")({ CornerRadius = UDim.new(0.3, 0) }) },
				}),
			},
		})
	end

	return UIKit.AvatarSlot({
		scope = scope,
		Name = "Slot" .. tostring(data.order),
		LayoutOrder = data.order,
		Size = UDim2.fromOffset(64, 64),
		Thumb = if member then member.thumb else "",
		CornerRadius = UDim.new(0, 10),
		BorderColor3 = if member and member.isHost then v.Amber else v.Border,
		BorderThickness = if member then 3 else 2,
		BackgroundTransparency = if member then 0 else 0.5,
		StrokeTransparency = if member then 0 else 0.6,
		IsLeader = member ~= false and member.isHost,
	})
end

local function buildDisplay()
	local computed = scope:Computed(function(use)
		local names = if LobbyUIFlags.StoryModifiers then use(value5) else {}
		local _, count = modifierLayout(#names)
		local result = {}
		for i = 1, count do
			local name = names[i]
			table.insert(result, {
				order = i,
				name = name,
				icon = ModifierUtil.GetModifierIcon(name),
				stat = ModifierUtil.GetModifierStatText(name) or "",
			})
		end
		if count < #names then
			table.insert(result, { order = count + 1, name = "More", stat = "+" .. tostring(#names - count) })
		end
		return result
	end)

	local scopeComputed = scope:Computed(function(use)
		local currentState = use(state)
		local grid = #currentState > 6
		local result = {}
		for i = 1, math.max(#currentState, 6) do
			result[i] = { order = i, grid = grid, member = currentState[i] or false }
		end
		return result
	end)

	local function heading(text, position, size, textXAlignment)
		return displayText(scope, {
			Text = text,
			Position = position,
			Size = size or UDim2.fromOffset(300, 24),
			TextColor3 = v.Cyan,
			Font = Theme.Menu.Fonts.Header,
			TextXAlignment = textXAlignment or Enum.TextXAlignment.Left,
		})
	end

	local frame = scope:New("Frame")({
		Name = "Chapter",
		Position = UDim2.fromOffset(22, 22),
		Size = UDim2.fromOffset(1056, 308),
		BackgroundColor3 = v.Background,
		BorderSizePixel = 0,
		ClipsDescendants = true,
		[scope.Children] = {
			scope:New("UICorner")({ CornerRadius = UDim.new(0, 12) }),
			scope:New("UIStroke")({
				ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
				Color = v.Border,
				Thickness = 4,
			}),
			scope:New("ImageLabel")({
				Name = "Image",
				Size = UDim2.fromScale(1, 1),
				BackgroundTransparency = 1,
				Image = image,
				ScaleType = Enum.ScaleType.Crop,
				[scope.Children] = {
					scope:New("UICorner")({ CornerRadius = UDim.new(0, 12) }),
				},
			}),
			scope:New("Frame")({
				Name = "Scrim",
				AnchorPoint = Vector2.new(0, 1),
				Position = UDim2.fromScale(0, 1),
				Size = UDim2.fromScale(1, 0.7),
				BackgroundColor3 = v.Background,
				BorderSizePixel = 0,
				[scope.Children] = {
					scope:New("UICorner")({ CornerRadius = UDim.new(0, 12) }),
					scope:New("UIGradient")({
						Rotation = 90,
						Transparency = NumberSequence.new({
							NumberSequenceKeypoint.new(0, 1),
							NumberSequenceKeypoint.new(0.55, 0.3),
							NumberSequenceKeypoint.new(1, 0.05),
						}),
					}),
				},
			}),
			displayText(scope, {
				Name = "Story",
				Text = text,
				AnchorPoint = Vector2.new(0, 1),
				Position = UDim2.new(0, 24, 1, -100),
				Size = UDim2.new(0.7, 0, 0, 32),
				TextColor3 = v.Amber,
				Font = Theme.Menu.Fonts.Header,
				Stroke = 3,
			}),
			displayText(scope, {
				Name = "Title",
				Text = scopeText,
				AnchorPoint = Vector2.new(0, 1),
				Position = UDim2.new(0, 22, 1, -14),
				Size = UDim2.new(1, -44, 0, 84),
				Stroke = 3,
			}),
			scope:New("Frame")({
				Name = "LobbyType",
				Position = UDim2.fromOffset(16, 16),
				Size = UDim2.fromOffset(230, 46),
				BackgroundColor3 = v.Background,
				BackgroundTransparency = 0.15,
				BorderSizePixel = 0,
				[scope.Children] = {
					scope:New("UICorner")({ CornerRadius = UDim.new(0, 8) }),
					scope:New("UIStroke")({
						ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
						Color = v.Cyan,
						Thickness = 2,
					}),
					displayText(scope, {
						Text = text5,
						Position = UDim2.fromOffset(12, 11),
						Size = UDim2.new(1, -24, 1, -22),
						TextColor3 = v.Cyan,
						Font = Theme.Menu.Fonts.Header,
						TextXAlignment = Enum.TextXAlignment.Center,
					}),
				},
			}),
			scope:New("Frame")({
				Name = "Difficulty",
				AnchorPoint = Vector2.new(1, 0),
				Position = UDim2.new(1, -16, 0, 16),
				Size = UDim2.fromOffset(200, 46),
				BackgroundColor3 = backgroundColor,
				BorderSizePixel = 0,
				Visible = scope:Computed(function(use)
					return use(text2) ~= ""
				end),
				[scope.Children] = {
					scope:New("UICorner")({ CornerRadius = UDim.new(0, 8) }),
					displayText(scope, {
						Text = text2,
						Position = UDim2.fromOffset(10, 9),
						Size = UDim2.new(1, -20, 1, -18),
						TextXAlignment = Enum.TextXAlignment.Center,
						TextColor3 = v.Background,
					}),
				},
			}),
		},
	})

	local frame2 = scope:New("Frame")({
		Name = "Modifiers",
		Position = UDim2.fromOffset(24, 346),
		Size = UDim2.fromOffset(vector2_2.X, 32 + vector2_2.Y),
		BackgroundTransparency = 1,
		Visible = scope:Computed(function(use)
			return #use(computed) > 0
		end),
		[scope.Children] = {
			heading("MODIFIERS", UDim2.fromOffset(0, 0)),
			scope:New("Frame")({
				Name = "Tiles",
				Position = UDim2.fromOffset(0, 32),
				Size = UDim2.fromOffset(vector2_2.X, vector2_2.Y),
				BackgroundTransparency = 1,
				[scope.Children] = {
					scope:New("UIGridLayout")({
						CellSize = scope:Computed(function(use): UDim2
							local modifierLayout2 = modifierLayout(#use(value5))
							return UDim2.fromOffset(modifierLayout2, modifierLayout2)
						end),
						CellPadding = UDim2.fromOffset(8, 8),
						SortOrder = Enum.SortOrder.LayoutOrder,
						VerticalAlignment = Enum.VerticalAlignment.Center,
					}),
					scope:ForValues(computed, function(_, scope, value)
						return renderModifierTile(scope, value)
					end),
				},
			}),
		},
	})

	local frame3 = scope:New("Frame")({
		Name = "Squad",
		Position = UDim2.fromOffset(640, 346),
		Size = UDim2.fromOffset(vector2_3.X, 40 + vector2_3.Y),
		BackgroundTransparency = 1,
		[scope.Children] = {
			heading("SQUAD", UDim2.fromOffset(0, 0)),
			displayText(scope, {
				Name = "PlayerCount",
				Text = text3,
				AnchorPoint = Vector2.new(1, 0),
				Position = UDim2.new(1, 0, 0, -4),
				Size = UDim2.fromOffset(180, 30),
				TextXAlignment = Enum.TextXAlignment.Right,
			}),
			scope:New("Frame")({
				Name = "Slots",
				Position = UDim2.fromOffset(0, 40),
				Size = UDim2.fromOffset(vector2_3.X, vector2_3.Y),
				BackgroundTransparency = 1,
				[scope.Children] = {
					scope:New("UIGridLayout")({
						SortOrder = Enum.SortOrder.LayoutOrder,
						HorizontalAlignment = Enum.HorizontalAlignment.Left,
						VerticalAlignment = Enum.VerticalAlignment.Top,
						CellSize = scope:Computed(function(use): UDim2
							local vector = squadLayout(#use(state))
							return UDim2.fromOffset(vector.X, vector.Y)
						end),
						CellPadding = scope:Computed(function(use): UDim2
							local _, v = squadLayout(#use(state))
							return UDim2.fromOffset(v, v)
						end),
						FillDirectionMaxCells = scope:Computed(function(use)
							local _, _, v = squadLayout(#use(state))
							return v
						end),
					}),
					scope:ForValues(scopeComputed, function(_, scope, value)
						return renderSquadSlot(scope, value)
					end),
				},
			}),
		},
	})

	local frame4 = scope:New("Frame")({
		Name = "Footer",
		Position = UDim2.fromOffset(22, 484),
		Size = UDim2.fromOffset(1056, 96),
		BackgroundTransparency = 1,
		[scope.Children] = {
			scope:New("Frame")({
				Name = "Divider",
				Size = UDim2.new(1, 0, 0, 2),
				BackgroundColor3 = v.Border,
				BackgroundTransparency = 0.3,
				BorderSizePixel = 0,
			}),
			heading("STATUS", UDim2.fromOffset(2, 14)),
			displayText(scope, {
				Name = "StatusText",
				Text = scope:Computed(function(use)
					return string.upper(use(value))
				end),
				Position = UDim2.fromOffset(2, 42),
				Size = UDim2.fromOffset(680, 50),
				TextColor3 = v.Green,
			}),
			heading("HOST", UDim2.new(1, -302, 0, 14), UDim2.fromOffset(300, 24), Enum.TextXAlignment.Right),
			displayText(scope, {
				Name = "HostName",
				Text = text4,
				AnchorPoint = Vector2.new(1, 0),
				Position = UDim2.new(1, -2, 0, 46),
				Size = UDim2.fromOffset(340, 40),
				TextColor3 = v.Amber,
				Font = Theme.Menu.Fonts.Header,
				TextXAlignment = Enum.TextXAlignment.Right,
			}),
		},
	})

	uiScale = scope:New("UIScale")({})

	return LobbyPlayerInspectUI.Panel(scope, {
		Name = "Display",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromOffset(vector2.X, vector2.Y),
		CornerRadius = UDim.new(0, 0),
		StrokeThickness = 6,
		ClipsDescendants = true,
		Children = {
			uiScale,
			LobbyPlayerInspectUI.Pattern(scope, { TileSize = 22 }),
			frame,
			frame2,
			frame3,
			frame4,
		},
	})
end

local function renderHudRow(scope, data)
	local visible = scope:Computed(function(use)
		return use(state3) and not data.isSelf
	end)
	local computed = scope:Computed(function(use)
		return if use(state3) then -37 else -22
	end)
	local scopeComputed = scope:Computed(function(use)
		return if use(state3) then -92 else -77
	end)

	return scope:New("Frame")({
		Name = "Member_" .. tostring(data.userId),
		Size = UDim2.new(1, -3, 0, 34),
		LayoutOrder = data.order,
		BackgroundColor3 = LobbyPlayerInspectUI.Colors.Amber,
		BackgroundTransparency = if data.isSelf then 0.9 else 1,
		BorderSizePixel = 0,
		[scope.Children] = {
			scope:New("UICorner")({ CornerRadius = UDim.new(0, 4) }),
			UIKit.AvatarSlot({
				scope = scope,
				AnchorPoint = Vector2.new(0, 0.5),
				Position = UDim2.new(0, 4, 0.5, 0),
				Size = UDim2.fromOffset(26, 26),
				Thumb = data.thumb,
				CornerRadius = UDim.new(0, 4),
				BorderColor3 = if data.isSelf then Theme.Menu.Positive else Theme.Menu.Border,
				BorderThickness = 1.5,
				IsLeader = data.isHost,
			}),
			scope:New("TextLabel")({
				Name = "DisplayName",
				Position = UDim2.fromOffset(36, 5),
				Size = scope:Computed(function(use)
					return UDim2.new(1, use(scopeComputed), 0, 13)
				end),
				BackgroundTransparency = 1,
				Text = data.name,
				Font = if data.isSelf then LobbyPlayerInspectUI.Fonts.Header else Enum.Font.GothamMedium,
				TextColor3 = LobbyPlayerInspectUI.Colors.Text,
				TextSize = 12,
				TextTruncate = Enum.TextTruncate.AtEnd,
				TextXAlignment = Enum.TextXAlignment.Left,
			}),

			scope:New("TextLabel")({
				Name = "Stats",
				Position = UDim2.fromOffset(36, 19),
				Size = scope:Computed(function(use)
					return UDim2.new(1, use(scopeComputed), 0, 10)
				end),
				BackgroundTransparency = 1,
				RichText = true,
				Text = string.format(
					'<font color="#C8CDD7">TIME</font> %s  <font color="#C8CDD7">KILLS</font> %s',
					data.gtText,
					data.kText
				),
				Font = Enum.Font.GothamMedium,
				TextColor3 = LobbyPlayerInspectUI.Colors.Cyan,
				TextSize = 9,
				TextTruncate = Enum.TextTruncate.AtEnd,
				TextXAlignment = Enum.TextXAlignment.Left,
			}),
			scope:New("ImageLabel")({
				Name = "ClassIcon",
				AnchorPoint = Vector2.new(0.5, 0),
				Position = scope:Computed(function(use)
					return UDim2.new(1, use(computed), 0, 4)
				end),
				Size = UDim2.fromOffset(16, 16),
				BackgroundTransparency = 1,
				Image = data.classImage,
			}),
			scope:New("TextLabel")({
				Name = "Level",
				AnchorPoint = Vector2.new(0.5, 0),
				Position = scope:Computed(function(use)
					return UDim2.new(1, use(computed), 0, 21)
				end),
				Size = UDim2.fromOffset(36, 9),
				BackgroundTransparency = 1,
				Text = if data.classLevelText then string.upper(data.classLevelText) else "—",
				Font = LobbyPlayerInspectUI.Fonts.Header,
				TextColor3 =
					if data.classLevelText then LobbyPlayerInspectUI.Colors.Cyan else LobbyPlayerInspectUI.Colors.Muted,
				TextSize = 8,
			}),
			LobbyPlayerInspectUI.CloseButton(scope, {
				Name = "Kick",
				AnchorPoint = Vector2.new(1, 0.5),
				Position = UDim2.new(1, -3, 0.5, 0),
				Size = UDim2.fromOffset(14, 14),
				Height = 14,
				TextSize = 12,
				Visible = visible,
				OnClick = function()
					if data.player then
						LobbyNet.kickFromParty(data.player)
					end
				end,
			}),
			scope:New("Frame")({
				Name = "Separator",
				AnchorPoint = Vector2.new(0, 1),
				Position = UDim2.new(0, 5, 1, 0),
				Size = UDim2.new(1, -10, 0, 1),
				BackgroundColor3 = LobbyPlayerInspectUI.Colors.Border,
				BackgroundTransparency = 0.6,
				BorderSizePixel = 0,
				Visible = not data.isLast,
			}),
		},
	})
end

local function buildRoster()
	local scopeState = scope:Value(screenGui.AbsoluteSize)
	screenGui:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
		scopeState:set(screenGui.AbsoluteSize)
	end)

	local referenceScale = LobbyPlayerInspectUI.ReferenceScale(scope, scopeState)
	local scale = scope:Computed(function(use)
		local product = use(referenceScale) * (use(value3) and 0.7 or 1)
		if use(state5) then return product end
		local currentState = use(scopeState)
		local measured = LobbyHUDLayout.measure(
			currentState.X, currentState.Y, use(value3), LobbyUIFlags.LobbyFastTravel, true,
			LobbyUIFlags.FullscreenMenus
		)
		local y = currentState.Y - 2 * (measured.centered and 22 or 22 + measured.squadScale * 78)
		return math.min(product, math.max(0.35, y / 250))
	end)

	local computed = scope:Computed(function(use)
		return if use(state5) then 5 else 6
	end)
	local scopeComputed = scope:Computed(function(use)
		return math.clamp(#use(state), 1, use(computed)) * 34
	end)

	local computed2 = scope:Computed(function(use)
		return #use(state) > use(computed)
	end)
	local computed3 = scope:Computed(function(use)
		return 24 + use(scopeComputed) + 22
	end)
	local state6 = scope:Computed(function(use)
		return Vector2.new(216, use(computed3)) * use(scale)
	end)

	local function restingPosition(use, currentState: boolean): UDim2
		local currentState2 = use(state6)
		local currentState3 = use(scopeState)
		local v = if currentState then use(value7) else use(value8)
		if currentState then
			local xOffset = if v then currentState3.X - 14 - currentState2.X else currentState3.X + 24
			return UDim2.fromOffset(xOffset, currentState3.Y - 14 - currentState2.Y)
		end
		return UDim2.fromOffset(if v then 14 else -currentState2.X - 24, (currentState3.Y - currentState2.Y) / 2)
	end
	local position = scope:Spring(
		scope:Computed(function(use)
			return restingPosition(use, use(state5))
		end),
		24,
		1
	)

	scope:Observer(state5):onChange(function()
		local currentState = peek(state5)
		local currentState2 = peek(state6)
		local currentState3 = peek(scopeState)
		position:setPosition(
			if currentState then UDim2.fromOffset(currentState3.X + 24, currentState3.Y - 14 - currentState2.Y) else UDim2.fromOffset(
				-currentState2.X - 24,
				(currentState3.Y - currentState2.Y) / 2
			)
		)
	end)

	local panel = LobbyPlayerInspectUI.Panel(scope, {
		Name = "LobbyRoster",
		Size = scope:Computed(function(use)
			return UDim2.fromOffset(216, use(computed3))
		end),
		ClipsDescendants = true,
		Children = {
			scope:New("TextLabel")({
				Name = "Heading",
				Position = UDim2.fromOffset(8, 0),
				Size = UDim2.fromOffset(80, 22),
				BackgroundTransparency = 1,
				Text = "LOBBY",
				Font = LobbyPlayerInspectUI.Fonts.Header,
				TextColor3 = LobbyPlayerInspectUI.Colors.Cyan,
				TextSize = 10,
				TextXAlignment = Enum.TextXAlignment.Left,
			}),
			scope:New("TextLabel")({
				Name = "Count",
				AnchorPoint = Vector2.new(1, 0),
				Position = UDim2.new(1, -8, 0, 0),
				Size = UDim2.fromOffset(120, 22),
				BackgroundTransparency = 1,
				Text = scope:Computed(function(use)
					return (use(state2) and "PRIVATE" or "PUBLIC") .. "  ·  " .. use(text3)
				end),
				Font = LobbyPlayerInspectUI.Fonts.Header,
				TextColor3 = LobbyPlayerInspectUI.Colors.Amber,
				TextSize = 10,
				TextXAlignment = Enum.TextXAlignment.Right,
			}),
			scope:New("Frame")({
				Name = "HeaderDivider",
				Position = UDim2.fromOffset(0, 21),
				Size = UDim2.new(1, 0, 0, 1),
				BackgroundColor3 = LobbyPlayerInspectUI.Colors.Border,
				BackgroundTransparency = 0.3,
				BorderSizePixel = 0,
			}),
			scope:New("ScrollingFrame")({
				Name = "PlayerRows",
				Position = UDim2.fromOffset(5, 24),
				Size = scope:Computed(function(use)
					return UDim2.new(1, -10, 0, use(scopeComputed))
				end),
				BackgroundTransparency = 1,
				BorderSizePixel = 0,
				AutomaticCanvasSize = Enum.AutomaticSize.Y,
				CanvasSize = UDim2.new(),
				ElasticBehavior = Enum.ElasticBehavior.Never,
				ScrollingDirection = Enum.ScrollingDirection.Y,
				ScrollBarImageColor3 = LobbyPlayerInspectUI.Colors.Cyan,
				ScrollBarImageTransparency = 0.1,
				ScrollBarThickness = scope:Computed(function(use)
					return if use(computed2) then 6 else 0
				end),
				VerticalScrollBarInset = Enum.ScrollBarInset.Always,
				[scope.Children] = {
					scope:New("UIListLayout")({ SortOrder = Enum.SortOrder.LayoutOrder }),
					scope:ForValues(state, function(_, scope, value)
						return renderHudRow(scope, value)
					end),
				},
			}),
			scope:New("Frame")({
				Name = "FooterDivider",
				AnchorPoint = Vector2.new(0, 1),
				Position = UDim2.new(0, 0, 1, -21),
				Size = UDim2.new(1, 0, 0, 1),
				BackgroundColor3 = LobbyPlayerInspectUI.Colors.Border,
				BackgroundTransparency = 0.3,
				BorderSizePixel = 0,
			}),

			scope:New("TextLabel")({
				Name = "MatchStatus",
				AnchorPoint = Vector2.new(0, 1),
				Position = UDim2.new(0, 8, 1, 0),
				Size = UDim2.new(1, -16, 0, 21),
				BackgroundTransparency = 1,
				Text = scope:Computed(function(use)
					return string.upper(use(value))
				end),
				Font = LobbyPlayerInspectUI.Fonts.Header,
				TextColor3 = LobbyPlayerInspectUI.Colors.Positive,
				TextSize = 10,
				TextTruncate = Enum.TextTruncate.AtEnd,
			}),
		},
	})

	scope:New("UIScale")({ Scale = scale, Parent = panel })

	return scope:New("Frame")({
		Name = "RosterSurface",
		Position = position,
		Size = scope:Computed(function(use): UDim2
			local currentState = use(state6)
			return UDim2.fromOffset(currentState.X, currentState.Y)
		end),
		BackgroundTransparency = 1,
		Visible = scope:Computed(function(use)
			return use(enabled) and #use(state) > 0
		end),
		[scope.Children] = { panel },
	})
end

local function classTile(layoutOrder: number)
	local item = list[layoutOrder]
	local selected = scope:Computed(function(use)
		return use(value2) == item
	end)
	return UIKit.CategoryButton({
		scope = scope,
		Name = item,
		Size = UDim2.new(0.25, -8, 1, 0),
		LayoutOrder = layoutOrder,
		Selected = selected,
		SelectedStrokeColor3 = Theme.Menu.Positive,
		SelectedBackgroundColor3 = Theme.Menu.NavigationColors.Play.Fill,
		OnClick = function()
			LobbyNet.queueSetClass(item)
		end,
		Children = {
			scope:New("UIListLayout")({
				FillDirection = Enum.FillDirection.Vertical,
				SortOrder = Enum.SortOrder.LayoutOrder,
				HorizontalAlignment = Enum.HorizontalAlignment.Center,
				VerticalAlignment = Enum.VerticalAlignment.Center,
				Padding = UDim.new(0, 2),
			}),
			scope:New("UIPadding")({
				PaddingTop = UDim.new(0, 6),
				PaddingBottom = UDim.new(0, 6),
			}),
			scope:New("ImageLabel")({
				LayoutOrder = 1,
				Size = UDim2.new(0.72, 0, 0.66, 0),
				BackgroundTransparency = 1,
				Image = images[item],
				[scope.Children] = {
					scope:New("UIAspectRatioConstraint")({ AspectRatio = 1 }),
				},
			}),
			scope:New("TextLabel")({
				LayoutOrder = 2,
				Size = UDim2.new(1, 0, 0.26, 0),
				BackgroundTransparency = 1,
				Text = item,
				Font = Theme.Menu.Fonts.Button,
				TextColor3 = Theme.Menu.Text,
				TextScaled = true,
				[scope.Children] = {
					scope:New("UITextSizeConstraint")({ MaxTextSize = 14 }),
				},
			}),
		},
	})
end

local function actionButton(name, text, onClick, visible, size, layoutOrder)
	local v
	if name == "Start" then
		v = Theme.Menu.ActionStyles.Positive
	elseif name == "Leave" then
		v = Theme.Menu.ActionStyles.Danger
	else
		v = Theme.Menu.ActionStyles.Neutral
	end
	return UIKit.Card({
		scope = scope,
		Name = name,
		Size = size or UDim2.new(0.5, -6, 1, 0),
		LayoutOrder = layoutOrder or 0,
		BackgroundColor3 = Color3.new(1, 1, 1),
		GradientColor = v.Gradient,
		StrokeColor3 = v.Border,
		Visible = visible,
		OnClick = onClick,
		Children = {
			scope:New("TextLabel")({
				Size = UDim2.fromScale(1, 1),
				BackgroundTransparency = 1,
				Text = text,
				Font = Theme.Menu.Fonts.Button,
				TextColor3 = Theme.Menu.Text,
				TextScaled = true,
				[scope.Children] = {
					scope:New("UIPadding")({
						PaddingTop = UDim.new(0, 8),
						PaddingBottom = UDim.new(0, 8),
						PaddingLeft = UDim.new(0, 6),
						PaddingRight = UDim.new(0, 6),
					}),
				},
			}),
		},
	})
end

local function sectionLabel(text: string, layoutOrder: number)
	return UIKit.Card({
		scope = scope,
		Name = text .. "Header",
		Size = UDim2.new(1, 0, 0, 28),
		LayoutOrder = layoutOrder,
		BackgroundColor3 = Theme.Menu.PanelDeep,
		Children = {
			scope:New("TextLabel")({
				Size = UDim2.fromScale(1, 1),
				BackgroundTransparency = 1,
				Text = text,
				Font = Theme.Menu.Fonts.Button,
				TextColor3 = Theme.Menu.Text,
				TextScaled = true,
				TextXAlignment = Enum.TextXAlignment.Left,
				[scope.Children] = {
					scope:New("UIPadding")({
						PaddingLeft = UDim.new(0, 14),
						PaddingRight = UDim.new(0, 14),
						PaddingTop = UDim.new(0, 6),
						PaddingBottom = UDim.new(0, 6),
					}),
					scope:New("UITextSizeConstraint")({ MaxTextSize = 16 }),
				},
			}),
		},
	})
end

local function buildControls()
	local value = scope:Value(screenGui.AbsoluteSize)
	table.insert(scope, screenGui:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
		value:set(screenGui.AbsoluteSize)
	end))
	local computed = scope:Computed(function(use)
		local vector = use(value)
		local scale, y = LobbyHUDLayout.queueControls(
			vector.X,
			vector.Y,
			use(value3),
			use(state3) or use(state4),
			LobbyUIFlags.FullscreenMenus
		)
		return { scale = scale, y = y }
	end)
	local sectionLabel2 = sectionLabel("CHOOSE YOUR CLASS", 1)

	local frame = scope:New("Frame")({
		Name = "Classes",
		Size = UDim2.new(1, 0, 0, 96),
		LayoutOrder = 2,
		BackgroundTransparency = 1,
		[scope.Children] = {
			scope:New("UIListLayout")({
				FillDirection = Enum.FillDirection.Horizontal,
				SortOrder = Enum.SortOrder.LayoutOrder,
				HorizontalAlignment = Enum.HorizontalAlignment.Center,
				Padding = UDim.new(0, 8),
			}),
			classTile(1),
			classTile(2),
			classTile(3),
			classTile(4),
		},
	})

	local frame2 = scope:New("Frame")({
		Name = "HostActions",
		Size = UDim2.new(1, 0, 0, 50),
		LayoutOrder = 4,
		BackgroundTransparency = 1,
		Visible = scope:Computed(function(use)
			return use(state3) or use(state4)
		end),
		[scope.Children] = {
			scope:New("UIListLayout")({
				FillDirection = Enum.FillDirection.Horizontal,
				SortOrder = Enum.SortOrder.LayoutOrder,
				HorizontalAlignment = Enum.HorizontalAlignment.Center,
				Padding = UDim.new(0, 8),
			}),
			actionButton(
				"EditLobby",
				"EDIT LOBBY",
				function()
					if currentStorySelectHandler then
						withDebounce(currentStorySelectHandler) -- inferred equivalent call
					end
				end,
				true,
				scope:Computed(function(use)
					return if use(state3) then UDim2.new(0.5, -6, 1, 0) else UDim2.fromScale(1, 1)
				end),
				2
			),
			actionButton(
				"Start",
				scope:Computed(function(use)
					return use(scopeState) and "START GAME" or "SELECT STORY"
				end),
				onStart,
				state3,
				nil,
				1
			),
		},
	})

	local frame3 = scope:New("Frame")({
		Name = "Leave",
		Size = UDim2.new(1, 0, 0, 50),
		LayoutOrder = 5,
		BackgroundTransparency = 1,
		[scope.Children] = { actionButton("Leave", "LEAVE LOBBY", onLeave, true, UDim2.fromScale(1, 1)) },
	})

	return UIKit.Card({
		scope = scope,
		Name = "LobbyControls",
		AnchorPoint = Vector2.new(1, 0.5),
		Position = scope:Computed(function(use)
			return UDim2.new(1, -18, 0, use(computed).y)
		end),

		Size = scope:Computed(function(use): UDim2
			local yOffset = 210
			if use(state3) or use(state4) then
				yOffset += 58
			end
			return UDim2.fromOffset(300, yOffset)
		end),

		Visible = scope:Computed(function(use)
			return use(enabled) and #use(state) > 0 and not use(state5) and use(value8)
		end),
		Children = {
			scope:New("UIScale")({
				Scale = scope:Computed(function(use)
					return use(computed).scale
				end),
			}),
			scope:New("UIPadding")({
				PaddingLeft = UDim.new(0, 10),
				PaddingRight = UDim.new(0, 10),
				PaddingTop = UDim.new(0, 10),
				PaddingBottom = UDim.new(0, 10),
			}),
			scope:New("UIListLayout")({
				FillDirection = Enum.FillDirection.Vertical,
				SortOrder = Enum.SortOrder.LayoutOrder,
				HorizontalAlignment = Enum.HorizontalAlignment.Center,
				Padding = UDim.new(0, 8),
			}),
			sectionLabel2,
			frame,
			frame2,
			frame3,
		},
	})
end

function QueueController.Init()
	if done then
		return
	end
	done = true

	scope = Fusion.scoped(Fusion, fusion_utils)

	enabled = scope:Value(false)
	state = scope:Value({})
	value = scope:Value("")
	text = scope:Value("")
	scopeText = scope:Value("")
	image = scope:Value("")
	text2 = scope:Value("")
	backgroundColor = scope:Value(Theme.Menu.TextMuted)
	scopeState = scope:Value(false)
	value2 = scope:Value(nil)
	state2 = scope:Value(false)
	state3 = scope:Value(false)
	state4 = scope:Value(false)
	value4 = scope:Value(false)
	value3 = scope:Value(UserInputService.TouchEnabled)
	table.insert(scope, UserInputService:GetPropertyChangedSignal("TouchEnabled"):Connect(function()
		value3:set(UserInputService.TouchEnabled)
	end))
	value5 = scope:Value({})
	text3 = scope:Value("")
	value6 = scope:Value(false)
	text4 = scope:Value("")
	text5 = scope:Value("")
	state5 = scope:Value(false)
	value7 = scope:Value(false)
	value8 = scope:Value(true)

	screenGui = scope:New("ScreenGui")({
		Name = "FusionQueue",
		Parent = LocalPlayer:WaitForChild("PlayerGui"),
		ResetOnSpawn = false,

		ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
		DisplayOrder = 5,
		Enabled = enabled,
	})

	uiAspectRatioConstraint = scope:New("UIAspectRatioConstraint")({ AspectRatio = vector2.X / vector2.Y })
	uiSizeConstraint = scope:New("UISizeConstraint")({ MaxSize = vector2 })

	frame = scope:New("Frame")({
		Name = "QueuePanel",
		Size = UDim2.fromScale(0.62, 0.62),
		Position = UDim2.fromScale(0.5, 0.5),
		AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundColor3 = v.Background,
		BorderSizePixel = 0,
		ClipsDescendants = true,

		Visible = scope:Computed(function(use)
			return use(enabled) or use(value6)
		end),

		[scope.Children] = {
			uiAspectRatioConstraint,
			uiSizeConstraint,
			buildDisplay(),
		},
	})

	local function fitDisplay() -- 1 equivalent call inferred from this helper
		local x = frame.AbsoluteSize.X
		if x > 0 then
			uiScale.Scale = x / vector2.X
		end
	end
	frame:GetPropertyChangedSignal("AbsoluteSize"):Connect(fitDisplay)
	fitDisplay() -- inferred equivalent call

	buildControls().Parent = screenGui
	buildRoster().Parent = screenGui

	QueueController.MountToScreen()
end

function QueueController.SetLoadoutScene(loadoutScene: boolean)
	if state5 then
		state5:set(loadoutScene == true)
	end
end

function QueueController.SetHudVisible(hudVisible: boolean)
	if value8 then
		value8:set(hudVisible == true)
	end
end

function QueueController.WatchLoadoutFrame(instance)
	local selectItem = instance:FindFirstChild("SelectItem")
	local outfitSettings = instance:FindFirstChild("OutfitSettings")
	local function refresh() -- 1 equivalent call inferred from this helper
		if not value7 then
			return
		end
		value7:set(
			instance.Visible
				and not (selectItem and selectItem.Visible)
				and not (outfitSettings and outfitSettings.Position.Y.Scale < 1.05)
		)
	end
	instance:GetPropertyChangedSignal("Visible"):Connect(refresh)
	if selectItem then
		selectItem:GetPropertyChangedSignal("Visible"):Connect(refresh)
	end
	if outfitSettings then
		outfitSettings:GetPropertyChangedSignal("Position"):Connect(refresh)
	end
	refresh() -- inferred equivalent call
end

function QueueController.SetStorySelectHandler(storySelectHandler)
	currentStorySelectHandler = storySelectHandler
end

function QueueController.Open()
	if enabled then
		if frame and frame.Parent == nil then
			QueueController.MountToScreen()
		end
		enabled:set(true)
	end
end

function QueueController.Close()
	if enabled then
		enabled:set(false)
	end
end

function QueueController.IsOpen(): boolean
	return enabled ~= nil and peek(enabled) == true
end

function QueueController.MountToSurface(parent): boolean
	if not done or not frame or not parent then
		return false
	end

	mountedSurface = parent
	value6:set(true)
	frame.Parent = parent
	frame.AnchorPoint = Vector2.new(0, 0)
	frame.Position = UDim2.fromOffset(0, 0)
	frame.Size = UDim2.fromScale(1, 1)
	if uiSizeConstraint then
		uiSizeConstraint.MinSize = Vector2.new(0, 0)
		uiSizeConstraint.MaxSize = Vector2.new(math.huge, math.huge)
	end
	return true
end

function QueueController.MountToScreen(): boolean
	if not done or not frame or not screenGui then
		return false
	end

	mountedSurface = nil
	value6:set(false)
	frame.Parent = screenGui
	frame.AnchorPoint = Vector2.new(0.5, 0.5)
	frame.Position = UDim2.fromScale(0.5, 0.5)
	frame.Size = UDim2.fromScale(0.62, 0.62)
	if uiSizeConstraint then
		uiSizeConstraint.MinSize = Vector2.new(0, 0)
		uiSizeConstraint.MaxSize = vector2
	end
	return true
end

function QueueController.Detach()
	if frame then
		frame.Parent = nil
	end
	mountedSurface = nil
	if value6 then
		value6:set(false)
	end
end

function QueueController.GetMountedSurface()
	return mountedSurface
end

return QueueController