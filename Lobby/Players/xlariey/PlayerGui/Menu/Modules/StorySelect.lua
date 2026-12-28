local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Fusion = require(ReplicatedStorage.Packages.Fusion)
local peek = Fusion.peek

local UIKit = require(ReplicatedStorage.common.ZS_Framework.UI.UIKit)
local Theme = require(ReplicatedStorage.common.ZS_Framework.UI.Theme)
local StoryData = require(ReplicatedStorage.common.StoryData)
local ModifierData = require(ReplicatedStorage.common.ZS_Shared.Data.ModifierData)
local GetModifierList = require(ReplicatedStorage.common.ZS_Shared.Modifiers.GetModifierList)
local ModifierTooltip = require(ReplicatedStorage.common.ZS_Shared.Modifiers.ModifierTooltip)
local LobbyNet = require(script.Parent.LobbyNet)
local LobbyUIFlags = require(script.Parent.LobbyUIFlags)
local ModifierSelect = require(script.Parent.ModifierSelect)
local ModifierUtil = require(ReplicatedStorage.common.ZS_Shared.Modifiers.ModifierUtil)

local state = {
	Order = require(script.Parent.StoryOrder),
	Registry = require(ReplicatedStorage.common.ZS_Shared.EventData),
	Art = require(script.Parent.HalloweenEvent.Art),
	CandyGlyph = require(ReplicatedStorage.common.ZS_Framework.UI.Components.Quests.CandyGlyph),
}
state.PUMPKIN = state.Art.PUMPKIN
local success, dataLoading = pcall(require, script.Parent.dataLoading)
if not success then
	dataLoading = { Data = nil, Version = 0 }
end

local difIndexToName = LobbyNet.difIndexToName
local DifficultyColors = Theme.Menu.DifficultyColors

local yOffset = math.ceil(296.25 + Theme.Menu.StrokeThickness * 2)

local list = {
	{
		Normal = "30 Z$\n50% completion XP multiplier.",
		Weekend = "60 Z$ (x2)\n50% completion XP multiplier.",
		Rarity = "Typical",
		RarityColor = Theme.Colors.Rarity.Typical,
	},
	{
		Normal = "100 Z$\n75% completion XP multiplier.",
		Weekend = "200 Z$ (x2)\n75% completion XP multiplier.",
		Rarity = "Rare",
		RarityColor = Theme.Colors.Rarity.Rare,
	},
	{
		Normal = "150 Z$\n100% completion XP multiplier.",
		Weekend = "300 Z$ (x2)\n100% completion XP multiplier.",
		Rarity = "Exclusive",
		RarityColor = Theme.Menu.AccentCyan,
	},
	{
		Normal = "200 Z$\n125% completion XP multiplier.",
		Weekend = "400 Z$ (x2)\n125% completion XP multiplier.",
		Rarity = "Mythical",
		RarityColor = Theme.Colors.Rarity.Mythical,
	},
}

local list2 = {
	"Standard",
	"Tougher",
	"Brutal",
	"Relentless",
}

local list3 = {
	{ Key = "GT", Label = "GAMEPLAY TIME" },
	{ Key = "FT", Label = "FASTEST" },
	{ Key = "K", Label = "KILLS" },
	{ Key = "HK", Label = "HEADSHOTS" },
	{ Key = "TC", Label = "TIMES DONE" },
}

local function isWeekend(): boolean -- 1 equivalent call inferred from this helper
	local values = workspace:FindFirstChild("Values")
	local valuesIsWeekend = values and values:FindFirstChild("IsWeekend")
	return valuesIsWeekend ~= nil and valuesIsWeekend:IsA("BoolValue") and valuesIsWeekend.Value == true
end

local function statTuple(key: string?, p: number, value: number) -- 3 equivalent calls inferred from this helper
	if not key then
		return nil
	end

	local data = dataLoading.Data
	local stories = data and data.Stats and data.Stats.Stories

	return stories and stories[key] and stories[key][tostring(p)] and stories[key][tostring(p)][tostring(value)]
end

local function overallStatTuple(currentState: string?, currentState2: number)
	if not currentState then
		return nil
	end

	local result = { 0, 0, 0, 0, 0, 0, 0 }
	for i = 1, 4 do
		local statTuple2 = statTuple(currentState, currentState2, i) -- inferred equivalent call

		if statTuple2 then
			for j = 1, 7 do
				if j == 2 then
					local v = statTuple2[2] or 0
					if v > 0 and (result[2] == 0 or v < result[2]) then
						result[2] = v
					end
				else
					result[j] += statTuple2[j] or 0
				end
			end
		end
	end
	return result
end

local LobbyDifficulty = require(ReplicatedStorage.common.ZS_Shared.LobbyDifficulty)
local function canPlayDifficulty(p: number, p2: string, p3: number) -- 2 equivalent calls inferred from this helper
	return LobbyDifficulty.CanPlay(
		StoryData,
		dataLoading.Data and dataLoading.Data.Stats,
		workspace.Values.ProServer.Value,
		p,
		p2,
		p3
	)
end

local function firstPlayableChapter(key: string) -- 2 equivalent calls inferred from this helper
	local storyData = StoryData[key]
	local chapters = storyData and storyData.Chapters
	if not chapters then
		return nil
	end

	for k, chapter in chapters do
		if not chapter.Disabled then
			return k
		end
	end

	return nil
end

local function playableChapters(key: string)
	local chapters = {}
	local storyData = StoryData[key]
	local storyDataChapters = storyData and storyData.Chapters
	if not storyDataChapters then
		return chapters
	end

	for k, chapter in storyDataChapters do
		if not chapter.Disabled then
			chapters[k] = chapter
		end
	end

	return chapters
end

local function chaptersComplete(p: string)
	local count = 0
	local count2 = 0

	for k, _ in playableChapters(p) do
		count2 += 1
		local found = false
		for i = 1, 4 do
			local statTuple2 = statTuple(p, k, i) -- inferred equivalent call

			if statTuple2 and (statTuple2[7] or 0) >= 1 then
				found = true
				break
			end
		end
		if found then
			count += 1
		end
	end

	return count, count2
end

local function storyAccent(key: string?) -- 4 equivalent calls inferred from this helper
	local storyData = key and StoryData[key]
	return storyData and storyData.AccentColor or Theme.Menu.AccentCyan
end

local function storyDescription(name: string?) -- 1 equivalent call inferred from this helper
	local storyData = name and StoryData[name]
	return storyData and (storyData.Description or storyData.Descripton) or ""
end

local function storyTag(name: string?) -- 1 equivalent call inferred from this helper
	local storyData = name and StoryData[name]
	return storyData and storyData.Tag
end

local function hasDifficulty(key: string?, key2: number, key3: number): boolean -- 2 equivalent calls inferred from this helper
	local storyData = key and StoryData[key]
	local chapter = storyData and storyData.Chapters and storyData.Chapters[key2]
	local difficulties = chapter and chapter.Difficulties
	if not difficulties then
		return key3 >= 1 and key3 <= 3
	end
	return difficulties[difIndexToName[key3]] == true
end

local function availableDifficultyOptions(currentState: string?, currentState2: number)
	local result = {}
	for i = 1, 4 do
		if hasDifficulty(currentState, currentState2, i) then -- inferred equivalent call
			table.insert(result, { Index = i })
		end
	end
	local count = math.max(#result, 1)
	for _, v in result do
		v.Count = count
	end
	return result
end

local function orderedStories(flag: boolean?)
	return state.Order.Ordered(StoryData, function(p)
		return firstPlayableChapter(p) ~= nil -- inferred equivalent call
	end, flag)
end

local function halloweenPill(scope, props)
	local iconSize = props.IconSize
	local v
	if state.Art.HALLOWEEN_CANDY_ICON and state.Art.HALLOWEEN_CANDY_ICON ~= "" then
		v = scope:New("ImageLabel")({
			Name = "CandyIcon",
			AnchorPoint = Vector2.new(0, 0.5),
			Position = UDim2.new(0, 6, 0.5, 0),
			Size = UDim2.fromOffset(iconSize, iconSize),
			BackgroundTransparency = 1,
			Image = state.Art.HALLOWEEN_CANDY_ICON,
			ScaleType = Enum.ScaleType.Fit,
			ZIndex = props.ZIndex + 1,
		})
	else
		v = scope:New("Frame")({
			Name = "CandyIcon",
			AnchorPoint = Vector2.new(0, 0.5),
			Position = UDim2.new(0, 6, 0.5, 0),
			Size = UDim2.fromOffset(iconSize, iconSize),
			BackgroundTransparency = 1,
			ZIndex = props.ZIndex + 1,
			[scope.Children] = state.CandyGlyph({ scope = scope, ZIndex = props.ZIndex + 1 }),
		})
	end
	return UIKit.Badge({
		scope = scope,
		Name = "HalloweenPill",
		Text = "HALLOWEEN",
		BackgroundColor3 = Theme.Menu.PanelInset,
		StrokeColor3 = state.PUMPKIN,
		TextColor3 = state.PUMPKIN,
		Size = props.Size,
		Position = props.Position,
		AnchorPoint = props.AnchorPoint,
		ZIndex = props.ZIndex,
		TextSize = props.TextSize,
		TextPaddingLeft = iconSize + 8,
		Visible = props.Visible,
		Children = { v },
	})
end

local function formatTime(item: number): string -- 1 equivalent call inferred from this helper
	local seconds = math.floor(tonumber(item) or 0)
	local hours = math.floor(seconds / 3600)
	local minutes = math.floor(seconds % 3600 / 60)
	return string.format("%02d:%02d:%02d", hours, minutes, seconds % 60)
end

local function statText(list, key: string)
	if not list then
		if key == "GT" or key == "FT" then
			return "00:00:00"
		end
		return "0"
	end

	if key == "GT" then
		return formatTime(list[1] or 0)
	elseif key == "FT" then
		return list[2] and list[2] > 0 and formatTime(list[2]) or "00:00:00" -- inferred equivalent call
	end
	if key == "K" then
		return tostring(list[3] or 0)
	elseif key == "HK" then
		return tostring(list[4] or 0)
	elseif key == "TC" then
		return tostring(list[7] or 0)
	end
	return "0"
end

return function(props)
	local scope = props.scope
	local storyModifiers = LobbyUIFlags.StoryModifiers == true

	local scopeState = scope:Value("stories")
	local value = scope:Value(state.Order.Promotion(state.Registry))
	local function refreshPromotion() -- 2 equivalent calls inferred from this helper
		value:set(state.Order.Promotion(state.Registry))
	end

	local function christmasPills(scope, flag, visible)
		local zIndex = Theme.ZIndex.Content + 2
		local function badge(name, text, color, xOffset, xOffset2)
			return UIKit.Badge({
				scope = scope,
				Name = name,
				Text = text,
				TextSize = if flag then 10 else 13,
				TextColor3 = color,
				StrokeColor3 = color,
				BackgroundColor3 = Theme.Menu.PanelInset,
				Position = UDim2.fromOffset(xOffset, 0),
				Size = UDim2.fromOffset(xOffset2, if flag then 18 else 26),
				ZIndex = zIndex,
			})
		end
		local text = scope:Computed(function(use)
			local result = use(value)
			return if result and result.Id == state.Order.CHRISTMAS then state.Order.SnowflakeLabel(result) else ""
		end)
		local v = if props.Fullscreen then 12 else 22
		return scope:New("Frame")({
			Name = "ChristmasPills",
			BackgroundTransparency = 1,
			Position = if flag then UDim2.fromOffset(48, 6) else UDim2.fromOffset(v, v),
			Size = if flag then UDim2.fromOffset(116, 18) else UDim2.fromOffset(154, 26),
			ZIndex = zIndex,
			Visible = visible,
			[scope.Children] = {
				badge("Updated", "UPDATED", Color3.fromRGB(255, 210, 94), 0, if flag then 66 else 88),
				badge(
					"Snowflakes",
					text,
					Color3.fromRGB(139, 222, 255),
					if flag then 72 else 96,
					if flag then 44 else 58
				),
			},
		})
	end

	scope:Observer(scopeState):onChange(function()
		if peek(scopeState) == "stories" then
			refreshPromotion() -- inferred equivalent call
		end
	end)
	local offset = if props.Embedded then 6 else 12
	local chapterMiddleLift = props.ChapterMiddleLift or 0
	if props.onPreferredHeightChanged then
		local function updatePreferredHeight() -- 1 equivalent call inferred from this helper
			props.onPreferredHeightChanged(
				if peek(scopeState) == "stories" then yOffset - 48 - 12 + offset else nil
			)
		end
		updatePreferredHeight() -- inferred equivalent call
		scope:Observer(scopeState):onChange(updatePreferredHeight)
	end
	local state2 = scope:Value(nil)
	local state3 = scope:Value(1)
	local state4 = scope:Value(1)
	local value2 = scope:Value("difficulty")
	local modifierList = GetModifierList(scope)
	local value3 = scope:Value(nil)
	local disabled = scope:Computed(function(use)
		return ModifierUtil.AreModifiersDisabled(use(state2), use(state3))
	end)
	local value4 = scope:Value(dataLoading.Version or 0)
	if dataLoading.Changed then
		table.insert(
			scope,
			dataLoading.Changed:Connect(function()
				value4:set(dataLoading.Version or 0)
			end)
		)
	end

	if storyModifiers then
		ModifierTooltip.init()
	end

	local function snapDifficulty(p: string?, p2: number)
		if not p then
			state4:set(1)
			return
		end

		local v
		for i = 1, 4 do
			if not hasDifficulty(p, p2, i) then -- inferred equivalent call
				continue
			end
			v = v or i
			if canPlayDifficulty(i, p, p2) then -- inferred equivalent call
				state4:set(i)
				return
			end
		end

		state4:set(v or 1)
	end

	local function emitArgs()
		return
			peek(state2),
			peek(state3),
			peek(state4),
			if storyModifiers and not peek(disabled) then modifierList.GetSelected() else {}
	end

	if props.onSelectionChanged then
		local computed = scope:Computed(function(use): string
			local texts = { tostring(use(state2)), tostring(use(state3)), tostring(use(state4)) }
			if storyModifiers then
				local keys = {}
				local currentDisabled = use(disabled)
				for key, modifier in modifierList.ModifierList do
					if not currentDisabled and use(modifier.IsActive) then
						table.insert(keys, key)
					end
				end
				table.sort(keys)
				table.insert(texts, table.concat(keys, ","))
			end
			return table.concat(texts, "|")
		end)
		scope:Observer(computed):onChange(function()
			props.onSelectionChanged(emitArgs())
		end)
	end

	if props.OpenState then
		scope:Observer(props.OpenState):onChange(function()
			if peek(props.OpenState) then
				refreshPromotion() -- inferred equivalent call
				value2:set("difficulty")
				modifierList.Clear()
				value3:set(nil)

				local initialSelection = props.GetInitialSelection and props.GetInitialSelection()
				local storyData = initialSelection and StoryData[initialSelection.storyId]
				if storyData and storyData.Chapters and storyData.Chapters[initialSelection.chapter or 1] then
					state2:set(initialSelection.storyId)
					state3:set(initialSelection.chapter or 1)
					state4:set(initialSelection.difficulty or 1)
					if storyModifiers and type(initialSelection.modifiers) == "table" then
						for k, modifier in initialSelection.modifiers do
							modifierList.ActivateModifier(if type(k) == "string" then k else modifier)
						end
					end
					scopeState:set("chapter")
				else
					state2:set(nil)
					scopeState:set("stories")
				end
			end
		end)
	end

	local computed = scope:Computed(function(use)
		local currentState = use(state2)
		local storyData = currentState and StoryData[currentState]
		return storyData and (storyData.Name or currentState) or "CHOOSE STORY"
	end)

	local scopeComputed = scope:Computed(function(use)
		local currentState = use(state2)
		local storyData = currentState and StoryData[currentState]
		local chapter = storyData and storyData.Chapters and storyData.Chapters[use(state3)]
		return chapter and chapter.Name or "Chapter"
	end)

	local state5 = scope:Computed(function(use)
		return orderedStories(use(value) ~= nil)
	end)
	local function storyRevealOrder(name: string): number? -- 1 equivalent call inferred from this helper
		return table.find(peek(state5), name)
	end

	local function openStory(name: string)
		local v = firstPlayableChapter(name) or 1 -- inferred equivalent call
		state2:set(name)
		state3:set(v)
		snapDifficulty(name, v)
		value2:set("difficulty")
		scopeState:set("chapter")
	end

	local function selectChapter(layoutOrder: number) -- 1 equivalent call inferred from this helper
		state3:set(layoutOrder)
		snapDifficulty(peek(state2), layoutOrder)
		value2:set("difficulty")
	end

	if props.RegisterTestAction then
		props.RegisterTestAction("OpenStory", openStory)
		props.RegisterTestAction("SelectChapter", selectChapter)
		props.RegisterTestAction("Back", function()
			scopeState:set("stories")
		end)
	end

	local function storyTile(scope, name: string)
		local storyData = StoryData[name]
		local color = storyAccent(name) -- inferred equivalent call
		local result = storyTag(name) -- inferred equivalent call
		local computed = scope:Computed(function(use)
			local result = use(value)
			return if result and state.Order.StoryPill(name, true) then result.Id else nil
		end)
		local value5 = scope:Value(0)
		local tween = scope:Tween(
			value5,
			TweenInfo.new(Theme.Animations.Fast, Theme.Animations.EasingStyle, Theme.Animations.EasingDirection)
		)
		local count = 0

		local function reveal() -- 2 equivalent calls inferred from this helper
			count += 1
			local thisCount = count
			value5:set(0)

			task.defer(function()
				task.delay(((storyRevealOrder(name) or 1) - 1) * 0.04, function() -- inferred equivalent call
					if thisCount == count then
						value5:set(1)
					end
				end)
			end)
		end

		task.defer(reveal)
		scope:Observer(scopeState):onChange(function()
			if peek(scopeState) == "stories" then
				reveal() -- inferred equivalent call
			end
		end)
		if props.OpenState then
			scope:Observer(props.OpenState):onChange(function()
				if peek(props.OpenState) then
					reveal() -- inferred equivalent call
				end
			end)
		end

		local card = UIKit.Card({
			scope = scope,
			Name = name,
			Size = if props.Fullscreen then UDim2.new(1, -4, 1, -4) else UDim2.new(0, 420, 1, -4),
			Position = UDim2.fromOffset(2, 2),
			StrokeColor3 = color,
			ClipsDescendants = true,
			OnClick = function()
				openStory(name)
			end,
			Children = {
				scope:New("UIAspectRatioConstraint")({
					AspectRatio = 16 / 9,
					DominantAxis = Enum.DominantAxis.Height,
				}),
				scope:New("ImageLabel")({
					Name = "Thumb",
					Position = if props.Fullscreen then UDim2.new() else UDim2.new(0, 14, 0, 14),
					Size = if props.Fullscreen then UDim2.fromScale(1, 1) else UDim2.new(1, -28, 1, -128),
					BackgroundColor3 = Theme.Menu.PanelInset,
					BorderSizePixel = 0,
					Image = storyData.Thumb or "",
					ScaleType = Enum.ScaleType.Crop,
					[scope.Children] = {
						scope:New("UICorner")({ CornerRadius = UDim.new(0, Theme.Menu.CornerRadius) }),
					},
				}),
				if props.Fullscreen
					then scope:New("Frame")({
						Name = "CaptionShade",
						AnchorPoint = Vector2.new(0, 1),
						Position = UDim2.fromScale(0, 1),
						Size = UDim2.new(1, 0, 0, 150),
						BackgroundColor3 = Theme.Menu.PanelDeep,
						BorderSizePixel = 0,
						[scope.Children] = {
							scope:New("UIGradient")({
								Rotation = 90,
								Transparency = NumberSequence.new({
									NumberSequenceKeypoint.new(0, 1),
									NumberSequenceKeypoint.new(0.32, 0.14),
									NumberSequenceKeypoint.new(1, 0),
								}),
							}),
						},
					})
					else nil,

				scope:New("TextLabel")({
					Name = "Tag",
					Visible = scope:Computed(function(use)
						return result ~= nil and not use(computed)
					end),
					Position = if props.Fullscreen then UDim2.fromOffset(12, 12) else UDim2.new(0, 22, 0, 22),
					Size = UDim2.fromOffset(84, 30),
					BackgroundColor3 = color,
					Text = string.upper(result or ""),
					Font = Theme.Menu.Fonts.Button,
					TextColor3 = Theme.Menu.PanelInset,
					TextScaled = true,
					ZIndex = Theme.ZIndex.Content + 2,
					[scope.Children] = {
						scope:New("UICorner")({ CornerRadius = UDim.new(0, Theme.Menu.CornerRadius) }),
						scope:New("UIPadding")({
							PaddingLeft = UDim.new(0, 8),
							PaddingRight = UDim.new(0, 8),
							PaddingTop = UDim.new(0, 5),
							PaddingBottom = UDim.new(0, 5),
						}),
						scope:New("UITextSizeConstraint")({ MaxTextSize = 13 }),
					},
				}),
				christmasPills(
					scope,
					false,
					scope:Computed(function(use)
						return use(computed) == state.Order.CHRISTMAS
					end)
				),
				halloweenPill(scope, {
					Size = UDim2.fromOffset(118, 30),
					Position = if props.Fullscreen then UDim2.fromOffset(12, 12) else UDim2.fromOffset(22, 22),
					ZIndex = Theme.ZIndex.Content + 2,
					TextSize = 12,
					IconSize = 16,
					Visible = scope:Computed(function(use)
						return use(computed) == state.Order.HALLOWEEN
					end),
				}),
				scope:New("TextLabel")({
					Name = "Name",
					Position = UDim2.new(0, 18, 1, -108),
					Size = UDim2.new(1, -36, 0, 30),
					BackgroundTransparency = 1,
					Text = string.upper(storyData.Name or name),
					Font = Theme.Menu.Fonts.Header,
					TextColor3 = Theme.Menu.Text,
					TextScaled = true,
					TextWrapped = false,
					TextTruncate = Enum.TextTruncate.AtEnd,
					TextXAlignment = Enum.TextXAlignment.Left,
					TextYAlignment = Enum.TextYAlignment.Bottom,
					[scope.Children] = {
						scope:New("UITextSizeConstraint")({ MaxTextSize = 21 }),
					},
				}),
				scope:New("TextLabel")({
					Name = "Description",
					Position = UDim2.new(0, 18, 1, -76),
					Size = UDim2.new(1, -36, 0, 42),
					BackgroundTransparency = 1,
					Text = storyDescription(name), -- inferred equivalent call
					Font = Theme.Menu.Fonts.Body,
					TextColor3 = Theme.Menu.TextMuted,
					TextScaled = true,
					TextWrapped = true,
					TextXAlignment = Enum.TextXAlignment.Left,
					TextYAlignment = Enum.TextYAlignment.Top,
					[scope.Children] = {
						scope:New("UITextSizeConstraint")({ MaxTextSize = 13 }),
					},
				}),
				scope:New("Frame")({
					Name = "ProgressRow",
					AnchorPoint = Vector2.new(0, 1),
					Position = UDim2.new(0, 18, 1, -4),
					Size = UDim2.new(1, -36, 0, 24),
					BackgroundTransparency = 1,
					[scope.Children] = {
						scope:New("Frame")({
							Name = "ProgressTrack",
							AnchorPoint = Vector2.new(0, 0.5),
							Position = UDim2.fromScale(0, 0.5),
							Size = UDim2.new(1, -42, 0, 6),
							BackgroundColor3 = Theme.Menu.PanelInset,
							BorderSizePixel = 0,
							[scope.Children] = {
								scope:New("UICorner")({ CornerRadius = UDim.new(1, 0) }),
								scope:New("Frame")({
									Name = "Fill",
									Size = scope:Computed(function(use): UDim2
										use(value4)
										local count, count2 = chaptersComplete(name)
										local xScale = if count2 > 0 then math.clamp(count / count2, 0, 1) else 0
										return UDim2.fromScale(xScale, 1)
									end),
									BackgroundColor3 = color,
									BorderSizePixel = 0,
									[scope.Children] = {
										scope:New("UICorner")({ CornerRadius = UDim.new(1, 0) }),
									},
								}),
							},
						}),
						scope:New("TextLabel")({
							Name = "ProgressText",
							AnchorPoint = Vector2.new(1, 0.5),
							Position = UDim2.fromScale(1, 0.5),
							Size = UDim2.fromOffset(40, 22),
							BackgroundTransparency = 1,
							Text = scope:Computed(function(use): string
								use(value4)
								local count, count2 = chaptersComplete(name)
								return ("%d/%d"):format(count, count2)
							end),
							Font = Theme.Menu.Fonts.Button,
							TextColor3 = color,
							TextScaled = true,
							TextXAlignment = Enum.TextXAlignment.Right,
							[scope.Children] = {
								scope:New("UITextSizeConstraint")({ MaxTextSize = 16 }),
							},
						}),
					},
				}),
			},
		})

		return scope:New("CanvasGroup")({
			Name = name .. "Reveal",
			Size = UDim2.new(0, 424, 1, 0),

			LayoutOrder = scope:Computed(function(use)
				return table.find(use(state5), name) or 99
			end),
			BackgroundTransparency = 1,
			ClipsDescendants = false,
			GroupTransparency = scope:Computed(function(use)
				return 1 - use(tween)
			end),
			[scope.Children] = card,
		})
	end

	local function difficultyButton(scope, layoutOrder: number, count: number)
		local name = difIndexToName[layoutOrder]
		local disabled = scope:Computed(function(use): boolean
			use(value4)
			local currentState = use(state2)
			if not currentState then
				return true
			end
			return not canPlayDifficulty(layoutOrder, currentState, use(state3)) -- inferred equivalent call
		end)
		local selected = scope:Computed(function(use)
			return use(state4) == layoutOrder and not use(disabled)
		end)
		return UIKit.CategoryButton({
			scope = scope,
			Name = name,
			Size = UDim2.new(1 / math.max(count, 1), -8, 1, 0),
			LayoutOrder = layoutOrder,
			Selected = selected,
			Disabled = disabled,
			AccentColor3 = DifficultyColors[layoutOrder],
			SelectedBackgroundColor3 = DifficultyColors[layoutOrder],
			SelectedStrokeColor3 = DifficultyColors[layoutOrder],
			SelectedTextColor3 = Theme.Menu.PanelInset,
			UnselectedBackgroundColor3 = Theme.Menu.PanelInset,
			UnselectedBackgroundTransparency = 0.2,
			UnselectedStrokeColor3 = Theme.Menu.BorderUnselected,
			UnselectedTextColor3 = Theme.Menu.TextMuted,
			TextMaxSize = 17,
			Text = scope:Computed(function(use)
				if not use(disabled) then
					return name
				end
				return name .. (layoutOrder == 4 and "\nBEAT HARD FIRST" or "\nLOCKED")
			end),
			OnClick = function()
				if not peek(disabled) then
					state4:set(layoutOrder)
				end
			end,
		})
	end

	local function actionButton(name, text, layoutOrder, strokeColor, onClick, props)
		props = props or {}
		return UIKit.Card({
			scope = scope,
			Name = name,
			Size = props.Size or UDim2.new(1, 0, 0, 42),
			Position = props.Position,
			AnchorPoint = props.AnchorPoint,
			LayoutOrder = layoutOrder,
			BackgroundColor3 = Color3.new(1, 1, 1),
			StrokeColor3 = strokeColor,
			GradientColor = props.GradientColor
				or (if name == "Back" then Theme.Menu.ActionStyles.Danger.Gradient else Theme.Menu.ActionStyles.Positive.Gradient),
			Visible = props.Visible == nil or props.Visible,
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
							PaddingLeft = UDim.new(0, 8),
							PaddingRight = UDim.new(0, 8),
						}),
						scope:New("UITextSizeConstraint")({ MaxTextSize = if name == "Deploy" then 21 else 18 }),
					},
				}),
			},
		})
	end

	local state6 = scope:Computed(function(use)
		local currentState = use(state2)
		local storyData = currentState and StoryData[currentState]
		local chapter = storyData and storyData.Chapters and storyData.Chapters[use(state3)]
		return chapter and chapter.SoloOnly == true
	end)
	local hasOnSolo = props.onSolo ~= nil
	local computed2 = scope:Computed(function(use)
		return hasOnSolo and not use(state6)
	end)

	local value5 = scope:Value(Vector2.new(0, 204))
	local computed3 = scope:Computed(function(use)
		return use(value5).Y
	end)
	local function cappedFraction(p: number, p2: number) -- 3 equivalent calls inferred from this helper
		return scope:Computed(function(use)
			return math.min(p, p2 / math.max(use(computed3), 1))
		end)
	end

	local cappedFraction2 = cappedFraction(0.205, 42) -- inferred equivalent call
	local cappedFraction3 = cappedFraction(0.125, 26) -- inferred equivalent call
	local cappedFraction4 = cappedFraction(0.03, 6) -- inferred equivalent call
	local computed4 = scope:Computed(function(use)
		return use(cappedFraction2) + use(cappedFraction4)
	end)
	local size = scope:Computed(function(use): UDim2
		if hasOnSolo and not use(state6) then
			return UDim2.new(0.5, -6, use(cappedFraction2), 0)
		end
		return UDim2.fromScale(1, use(cappedFraction2))
	end)
	local text = scope:Computed(function(use)
		return hasOnSolo and use(state6) and "PLAY SOLO" or "DEPLOY"
	end)

	local children = scope:ForValues(state5, function(_, scope, value)
		return storyTile(scope, value)
	end)
	local function storyGrid()
		local value = scope:Value(Vector2.zero)
		return scope:New("ScrollingFrame")({
			Name = "Stories",
			Size = UDim2.fromScale(1, 1),
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			AutomaticCanvasSize = Enum.AutomaticSize.Y,
			CanvasSize = UDim2.new(),
			ScrollingDirection = Enum.ScrollingDirection.Y,
			ScrollBarThickness = 4,
			ScrollBarImageColor3 = Theme.Menu.Border,
			[scope.Out("AbsoluteSize")] = value,
			[scope.Children] = {
				scope:New("UIPadding")({ PaddingTop = UDim.new(0, 6), PaddingBottom = UDim.new(0, 8) }),
				scope:New("UIGridLayout")({
					SortOrder = Enum.SortOrder.LayoutOrder,
					HorizontalAlignment = Enum.HorizontalAlignment.Center,
					CellPadding = UDim2.fromOffset(14, 14),
					CellSize = scope:Computed(function(use): UDim2
						local vector = use(value)
						local v = if vector.X >= 1220 then 3 elseif vector.X >= 596 then 2 else 1
						local xOffset = math.max(1, math.floor((vector.X - 20 - (v - 1) * 14) / v))
						if vector.Y < 300 then
							xOffset = math.min(xOffset, math.max(292, math.floor((vector.Y - 14) * (16 / 9))))
						end
						return UDim2.fromOffset(xOffset, math.floor((xOffset - 4) / (16 / 9)) + 4)
					end),
				}),
				children,
			},
		})
	end
	local frame = scope:New("Frame")({
		Name = "StoriesView",
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		Visible = scope:Computed(function(use)
			return use(scopeState) == "stories"
		end),
		[scope.Children] = {
			if props.Fullscreen then storyGrid() else UIKit.ScrollList({
				scope = scope,
				Name = "Stories",
				Size = UDim2.fromScale(1, 1),
				Padding = UDim.new(0, 12),
				FillDirection = Enum.FillDirection.Horizontal,
				HorizontalAlignment = Enum.HorizontalAlignment.Left,
				CanvasPadding = 18,
				ContentPadding = Theme.Menu.StrokeThickness,
				Children = children,
			}),
		},
	})

	local scrollList = UIKit.ScrollList({
		scope = scope,
		Name = "Chapters",
		Size = UDim2.new(1, 0, 1, -154),
		LayoutOrder = 2,
		Padding = UDim.new(0, 12),
		CanvasPadding = 12,
		ContentPadding = 6,
		Children = scope:ForPairs(
			scope:Computed(function(use)
				local currentState = use(state2)
				return if currentState then playableChapters(currentState) else {}
			end),
			function(_, scope, layoutOrder, value6)
				local storyAccent2 = storyAccent(peek(state2)) -- inferred equivalent call
				local selected = scope:Computed(function(use)
					return use(state3) == layoutOrder
				end)
				local computed = scope:Computed(function(use)
					local result = use(value)
					if result and state.Order.ChapterPill(use(state2), layoutOrder, true, result) then
						return result.Id
					end
					return nil
				end)
				local visible = scope:Computed(function(use)
					return use(computed) == state.Order.CHRISTMAS
				end)

				return layoutOrder, UIKit.CategoryButton({
					scope = scope,
					Name = "Chapter" .. layoutOrder,
					Size = UDim2.new(1, -12, 0, 62),
					LayoutOrder = layoutOrder,
					Selected = selected,
					AccentColor3 = storyAccent2,
					SelectedBackgroundColor3 = Theme.Menu.PanelInset,
					SelectedBackgroundTransparency = 0.1,
					SelectedStrokeColor3 = storyAccent2,
					SelectedTextColor3 = Theme.Menu.Text,
					UnselectedBackgroundColor3 = Theme.Menu.PanelInset,
					UnselectedBackgroundTransparency = 0.1,
					UnselectedStrokeColor3 = Theme.Menu.BorderUnselected,
					OnClick = function()
						selectChapter(layoutOrder) -- inferred equivalent call
					end,
					Children = {
						scope:New("TextLabel")({
							Size = UDim2.new(0, 42, 1, 0),
							Position = UDim2.new(0, 10, 0, 0),
							BackgroundTransparency = 1,
							Text = ("%02d"):format(layoutOrder),
							Font = Theme.Menu.Fonts.Title,
							TextColor3 = scope:Computed(function(use)
								return if use(selected) then storyAccent2 else Theme.Menu.BorderUnselected
							end),
							TextScaled = true,
							TextXAlignment = Enum.TextXAlignment.Left,
							[scope.Children] = {
								scope:New("UITextSizeConstraint")({ MaxTextSize = 21 }),
							},
						}),
						scope:New("TextLabel")({
							Position = UDim2.new(0, 48, 0, 8),

							Size = scope:Computed(function(use)
								return UDim2.new(1, if use(computed) then -150 else -56, 0, 16)
							end),
							BackgroundTransparency = 1,
							Visible = scope:Computed(function(use)
								return not use(visible)
							end),
							Text = string.upper(("CHAPTER %d"):format(layoutOrder)),
							Font = Theme.Menu.Fonts.Button,
							TextColor3 = scope:Computed(function(use)
								return if use(selected) then Theme.Menu.Text else Theme.Menu.TextMuted
							end),
							TextScaled = true,
							TextWrapped = false,
							TextTruncate = Enum.TextTruncate.AtEnd,
							TextXAlignment = Enum.TextXAlignment.Left,
							[scope.Children] = {
								scope:New("UITextSizeConstraint")({ MaxTextSize = 10 }),
							},
						}),
						scope:New("TextLabel")({
							Position = UDim2.new(0, 48, 0, 30),
							Size = UDim2.new(1, -56, 0, 20),
							BackgroundTransparency = 1,
							Text = string.upper(value6.Name or "Chapter"),
							Font = Theme.Menu.Fonts.Button,
							TextColor3 = Theme.Menu.Text,
							TextScaled = true,
							TextWrapped = false,
							TextTruncate = Enum.TextTruncate.AtEnd,
							TextXAlignment = Enum.TextXAlignment.Left,
							[scope.Children] = {
								scope:New("UITextSizeConstraint")({ MaxTextSize = 15 }),
							},
						}),
						christmasPills(scope, true, visible), halloweenPill(scope, {
							Size = UDim2.fromOffset(86, 18),
							AnchorPoint = Vector2.new(1, 0),
							Position = UDim2.new(1, -8, 0, 7),
							ZIndex = Theme.ZIndex.Content + 2,
							TextSize = 10,
							IconSize = 12,
							Visible = scope:Computed(function(use)
								return use(computed) == state.Order.HALLOWEEN
							end),
						}),
					},
				})
			end
		),
	})

	local function statsTabButton(name: string, text, layoutOrder: number)
		local selected = scope:Computed(function(use)
			return use(value2) == name
		end)
		return UIKit.CategoryButton({
			scope = scope,
			Name = name,
			Size = UDim2.new(0.5, -5, 1, 0),
			LayoutOrder = layoutOrder,
			Selected = selected,
			Text = text,
			AccentColor3 = Theme.Menu.AccentCyan,
			SelectedBackgroundColor3 = Theme.Menu.PanelInset,
			SelectedBackgroundTransparency = 0,
			SelectedStrokeColor3 = Theme.Menu.AccentCyan,
			SelectedTextColor3 = Theme.Menu.AccentCyan,
			UnselectedBackgroundColor3 = Theme.Menu.PanelInset,
			UnselectedBackgroundTransparency = 0.2,
			UnselectedStrokeColor3 = Theme.Menu.BorderUnselected,
			UnselectedTextColor3 = Theme.Menu.BorderUnselected,
			TextMaxSize = 10,
			OnClick = function()
				value2:set(name)
			end,
		})
	end

	local frame2 = scope:New("Frame")({
		Name = "StatsTabs",
		Size = UDim2.new(1, 0, 0, 26),
		LayoutOrder = 1,
		BackgroundTransparency = 1,
		[scope.Children] = {
			scope:New("UIListLayout")({
				FillDirection = Enum.FillDirection.Horizontal,
				SortOrder = Enum.SortOrder.LayoutOrder,
				Padding = UDim.new(0, 10),
			}),
			statsTabButton(
				"difficulty",
				scope:Computed(function(use)
					return string.upper(difIndexToName[use(state4)] or "Easy") .. " STATS"
				end),
				1
			),
			statsTabButton("overall", "OVERALL STATS", 2),
		},
	})

	local function statRow(p, layoutOrder: number)
		return scope:New("Frame")({
			Name = p.Key,
			Size = UDim2.new(1, 0, 0, 30),
			LayoutOrder = layoutOrder,
			BackgroundTransparency = 1,
			[scope.Children] = {
				scope:New("TextLabel")({
					Size = UDim2.new(0.58, 0, 1, 0),
					BackgroundTransparency = 1,
					Text = p.Label,
					Font = Theme.Menu.Fonts.Body,
					TextColor3 = Theme.Menu.TextMuted,
					TextScaled = true,
					TextXAlignment = Enum.TextXAlignment.Left,
					TextYAlignment = Enum.TextYAlignment.Center,
					[scope.Children] = {
						scope:New("UITextSizeConstraint")({ MaxTextSize = 12 }),
					},
				}),
				scope:New("TextLabel")({
					Position = UDim2.fromScale(0.58, 0),
					Size = UDim2.new(0.42, 0, 1, 0),
					BackgroundTransparency = 1,
					Text = scope:Computed(function(use)
						local currentState = use(state2)
						local currentState2 = use(state3)
						local list
						if use(value2) == "overall" then
							list = overallStatTuple(currentState, currentState2)
						else
							list = statTuple(currentState, currentState2, use(state4)) -- inferred equivalent call
						end
						return statText(list, p.Key)
					end),
					Font = Theme.Menu.Fonts.Header,
					TextColor3 = Theme.Menu.Accent,
					TextScaled = true,
					TextXAlignment = Enum.TextXAlignment.Right,
					TextYAlignment = Enum.TextYAlignment.Center,
					[scope.Children] = {
						scope:New("UITextSizeConstraint")({ MaxTextSize = 15 }),
					},
				}),
				scope:New("Frame")({
					AnchorPoint = Vector2.new(0.5, 1),
					Position = UDim2.fromScale(0.5, 1),
					Size = UDim2.new(1, 0, 0, 1),
					BackgroundColor3 = Theme.Menu.Border,
					BackgroundTransparency = 0.55,
					BorderSizePixel = 0,
				}),
			},
		})
	end

	local function modifierTotals(use)
		local sum = 0
		local sum2 = 0
		local count = 0
		for k, modifier in modifierList.ModifierList do
			if use(modifier.IsActive) then
				local modifierData = ModifierData[k]
				if modifierData then
					sum += modifierData.ZBucksMultiplier or 0
					sum2 += modifierData.XPMultiplier or 0
					count += 1
				end
			end
		end
		return count, sum, sum2
	end

	local function formatModifierPercent(xpMultiplier: number): string -- 3 equivalent calls inferred from this helper
		return string.format("%+d%%", math.round(xpMultiplier * 100))
	end

	local function modifierDetailText(use)
		if use(disabled) then
			return "MODIFIERS DISABLED", "ZB +0%     XP +0%"
		end

		local result = use(value3)
		local modifierData = result and ModifierData[result]
		if modifierData then
			return modifierData.Name or result, string.format(
				"%s     ZB %s     XP %s",
				modifierData.Description or "",
				formatModifierPercent(modifierData.ZBucksMultiplier or 0), -- inferred equivalent call
				formatModifierPercent(modifierData.XPMultiplier or 0)
			)
		end

		local count, sum, sum2 = modifierTotals(use)
		return
			count == 0 and "NO MODIFIERS" or string.upper(tostring(count) .. " ACTIVE MODIFIERS"),
			"ZB " .. formatModifierPercent(sum) .. "     XP " .. formatModifierPercent(sum2) -- inferred equivalent call
	end

	local card

	if storyModifiers then
		local scopeText = scope:Computed(function(use)
			local modifierDetailText2 = modifierDetailText(use)
			return modifierDetailText2
		end)
		local text2 = scope:Computed(function(use)
			local _, v = modifierDetailText(use)
			return v
		end)

		local scrollList2 = UIKit.ScrollList({
			scope = scope,
			Name = "StatsScroll",
			Size = UDim2.new(1, 0, 1, -70),
			LayoutOrder = 2,
			Padding = UDim.new(0, 6),
			Children = {
				statRow(list3[1], 1),
				statRow(list3[2], 2),
				statRow(list3[3], 3),
				statRow(list3[4], 4),
				statRow(list3[5], 5),
				ModifierSelect.Section({
					scope = scope,
					Selection = modifierList,
					Disabled = disabled,
					LayoutOrder = 7,
					OnHover = function(p)
						value3:set(p)
					end,
				}),
			},
		})

		local frame3 = scope:New("Frame")({
			Name = "ModifierDetail",
			Size = UDim2.new(1, 0, 0, 38),
			LayoutOrder = 3,
			BackgroundColor3 = Theme.Menu.PanelInset,
			BackgroundTransparency = 0.15,
			BorderSizePixel = 0,
			[scope.Children] = {
				scope:New("UICorner")({ CornerRadius = UDim.new(0, 4) }),
				scope:New("TextLabel")({
					Position = UDim2.fromOffset(6, 2),
					Size = UDim2.new(1, -12, 0, 16),
					BackgroundTransparency = 1,
					Text = scopeText,
					Font = Theme.Menu.Fonts.Button,
					TextColor3 = Theme.Menu.AccentCyan,
					TextSize = 13,
					TextTruncate = Enum.TextTruncate.AtEnd,
					TextXAlignment = Enum.TextXAlignment.Left,
				}),
				scope:New("TextLabel")({
					Position = UDim2.fromOffset(6, 18),
					Size = UDim2.new(1, -12, 0, 18),
					BackgroundTransparency = 1,
					Text = text2,
					Font = Theme.Menu.Fonts.Body,
					TextColor3 = Theme.Menu.TextMuted,
					TextSize = 12,
					TextTruncate = Enum.TextTruncate.AtEnd,
					TextXAlignment = Enum.TextXAlignment.Left,
				}),
			},
		})

		card = UIKit.Card({
			scope = scope,
			Name = "StatsPanel",
			Size = UDim2.new(1, 0, 1, -90),
			LayoutOrder = 3,
			BackgroundColor3 = Theme.Menu.PanelDeep,
			StrokeColor3 = Theme.Menu.Border,
			Children = {
				scope:New("UIPadding")({
					PaddingLeft = UDim.new(0, 18),
					PaddingRight = UDim.new(0, 18),
					PaddingTop = UDim.new(0, 8),
					PaddingBottom = UDim.new(0, 10),
				}),
				scope:New("UIListLayout")({
					FillDirection = Enum.FillDirection.Vertical,
					SortOrder = Enum.SortOrder.LayoutOrder,
					Padding = UDim.new(0, 6),
				}),
				frame2,
				scrollList2,
				frame3,
			},
		})
	else
		card = UIKit.Card({
			scope = scope,
			Name = "StatsPanel",
			Size = UDim2.new(1, 0, 1, -90),
			LayoutOrder = 3,
			BackgroundColor3 = Theme.Menu.PanelDeep,
			StrokeColor3 = Theme.Menu.Border,
			Children = {
				scope:New("UIPadding")({
					PaddingLeft = UDim.new(0, 18),
					PaddingRight = UDim.new(0, 18),
					PaddingTop = UDim.new(0, 8),
					PaddingBottom = UDim.new(0, 10),
				}),
				scope:New("UIListLayout")({
					FillDirection = Enum.FillDirection.Vertical,
					SortOrder = Enum.SortOrder.LayoutOrder,
					Padding = UDim.new(0, 6),
				}),
				frame2,
				statRow(list3[1], 2),
				statRow(list3[2], 3),
				statRow(list3[3], 4),
				statRow(list3[4], 5),
				statRow(list3[5], 6),
			},
		})
	end

	local frame3 = scope:New("Frame")({
		Name = "Difficulties",
		Size = UDim2.new(1, 0, 0, 34),
		LayoutOrder = 2,
		BackgroundTransparency = 1,
		[scope.Children] = {
			scope:New("UIListLayout")({
				FillDirection = Enum.FillDirection.Horizontal,
				SortOrder = Enum.SortOrder.LayoutOrder,
				HorizontalAlignment = Enum.HorizontalAlignment.Center,
				Padding = UDim.new(0, 10),
			}),

			scope:ForPairs(
				scope:Computed(function(use)
					return availableDifficultyOptions(use(state2), use(state3))
				end),
				function(_, scope, key, value)
					return key, difficultyButton(scope, value.Index, value.Count)
				end
			),
		},
	})

	local computed5 = scope:Computed(function(use)
		local remaining = 1 - use(computed4)
		if props.FriendsOnly then
			remaining -= use(cappedFraction3) + use(cappedFraction4)
		end
		return remaining
	end)

	local value6 = scope:Value(Vector2.zero)
	local computed6 = scope:Computed(function(use)
		local y = use(value6).Y
		return if y > 0 then y / (204 * use(computed5)) else 1
	end)
	local function scaledText(value: number) -- 6 equivalent calls inferred from this helper
		return scope:Computed(function(use)
			return math.max(1, math.floor(value * use(computed6)))
		end)
	end

	local function infoRow(text: string, text2, layoutOrder: number, textColor, yScale: number)
		local scaledText2 = scaledText(14) -- inferred equivalent call
		return scope:New("Frame")({
			Name = text,
			Size = UDim2.fromScale(1, yScale),
			LayoutOrder = layoutOrder,
			BackgroundTransparency = 1,
			[scope.Children] = {
				scope:New("TextLabel")({
					Size = scope:Computed(function(use)
						return UDim2.new(1, 0, 0, use(scaledText2))
					end),
					BackgroundTransparency = 1,
					Text = string.upper(text),
					Font = Theme.Menu.Fonts.Button,
					TextColor3 = Theme.Menu.TextMuted,
					TextScaled = true,
					TextXAlignment = Enum.TextXAlignment.Left,
					[scope.Children] = {
						scope:New("UITextSizeConstraint")({ MaxTextSize = scaledText(10) }), -- inferred equivalent call
					},
				}),
				scope:New("TextLabel")({
					Position = scope:Computed(function(use)
						return UDim2.fromOffset(0, use(scaledText2) + 2)
					end),
					Size = scope:Computed(function(use)
						return UDim2.new(1, 0, 1, -(use(scaledText2) + 2))
					end),
					BackgroundTransparency = 1,
					Text = text2,
					Font = Theme.Menu.Fonts.Body,
					TextColor3 = textColor or Theme.Menu.Text,
					TextScaled = true,
					TextWrapped = true,
					TextXAlignment = Enum.TextXAlignment.Left,
					TextYAlignment = Enum.TextYAlignment.Top,
					[scope.Children] = {
						scope:New("UITextSizeConstraint")({ MaxTextSize = scaledText(12) }), -- inferred equivalent call
					},
				}),
			},
		})
	end

	local value7 = scope:Value("details")
	local visible = scope:Computed(function(use)
		return use(value7) == "details"
	end)
	local scopeVisible = scope:Computed(function(use)
		return use(value7) == "options"
	end)
	for _, v in { scopeState, state2, state3 } do
		scope:Observer(v):onChange(function()
			value7:set("details")
		end)
	end
	if props.OpenState then
		scope:Observer(props.OpenState):onChange(function()
			value7:set("details")
		end)
	end

	local function optionRow(layoutOrder: number, text: string, text2: string, friendsOnly, onChanged)
		return scope:New("Frame")({
			Name = text,
			Size = UDim2.fromScale(1, 0),
			AutomaticSize = Enum.AutomaticSize.Y,
			LayoutOrder = layoutOrder,
			BackgroundTransparency = 1,
			[scope.Children] = {
				scope:New("UIListLayout")({
					FillDirection = Enum.FillDirection.Vertical,
					SortOrder = Enum.SortOrder.LayoutOrder,
					Padding = UDim.new(0, 4),
				}),
				scope:New("TextLabel")({
					Name = "Title",
					Size = UDim2.fromScale(1, 0),
					AutomaticSize = Enum.AutomaticSize.Y,
					LayoutOrder = 1,
					BackgroundTransparency = 1,
					Text = string.upper(text),
					Font = Theme.Menu.Fonts.Button,
					TextColor3 = Theme.Menu.Text,
					TextSize = 13,
					TextWrapped = true,
					TextXAlignment = Enum.TextXAlignment.Left,
				}),
				UIKit.Toggle({
					scope = scope,
					Name = "Toggle",
					Size = UDim2.new(1, 0, 0, 36),
					LayoutOrder = 2,
					Value = friendsOnly,
					OnChanged = onChanged,
				}),
				scope:New("TextLabel")({
					Name = "Description",
					Size = UDim2.fromScale(1, 0),
					AutomaticSize = Enum.AutomaticSize.Y,
					LayoutOrder = 3,
					BackgroundTransparency = 1,
					Text = text2,
					Font = Theme.Menu.Fonts.Body,
					TextColor3 = Theme.Menu.TextMuted,
					TextSize = 12,
					TextWrapped = true,
					TextXAlignment = Enum.TextXAlignment.Left,
					[scope.Children] = {
						scope:New("UIPadding")({
							PaddingLeft = UDim.new(0, 4),
							PaddingRight = UDim.new(0, 4),
						}),
					},
				}),
			},
		})
	end

	local frame4 = if props.FriendsOnly
		then scope:New("Frame")({
			Name = "OptionsView",
			Size = scope:Computed(function(use)
				return UDim2.fromScale(1, 1 - use(computed4))
			end),
			BackgroundTransparency = 1,
			Visible = scopeVisible,
			[scope.Children] = {
				scope:New("TextLabel")({
					Name = "OptionsLabel",
					Size = UDim2.new(1, 0, 0, 15),
					BackgroundTransparency = 1,
					Text = "OPTIONS",
					Font = Theme.Menu.Fonts.Button,
					TextColor3 = Theme.Menu.Text,
					TextScaled = true,
					TextXAlignment = Enum.TextXAlignment.Left,
					[scope.Children] = {
						scope:New("UITextSizeConstraint")({ MaxTextSize = 10 }),
					},
				}),
				UIKit.ScrollList({
					scope = scope,
					Name = "OptionsList",
					Position = UDim2.fromOffset(0, 22),
					Size = UDim2.new(1, 0, 1, -22),
					Padding = UDim.new(0, 10),
					Children = {
						optionRow(
							1,
							"Friends Only",
							"Only your Roblox friends can join this lobby.",
							props.FriendsOnly,
							function(p)
								props.FriendsOnly:set(p == true)
							end
						),
					},
				}),
			},
		})
		else nil

	local textButton = if props.FriendsOnly
		then scope:New("TextButton")({
			Name = "OptionsButton",
			AnchorPoint = Vector2.new(0, 1),
			Position = scope:Computed(function(use)
				return UDim2.fromScale(0, 1 - use(computed4))
			end),
			Size = scope:Computed(function(use)
				return UDim2.fromScale(1, use(cappedFraction3))
			end),
			ZIndex = 2,
			AutoButtonColor = false,
			BackgroundColor3 = Theme.Menu.Panel,
			Visible = visible,
			Text = scope:Computed(function(use)
				return use(props.FriendsOnly) and "OPTIONS •" or "OPTIONS"
			end),
			Font = Theme.Menu.Fonts.Button,
			TextColor3 = scope:Computed(function(use)
				return if use(props.FriendsOnly) then Theme.Menu.Accent else Theme.Menu.Text
			end),
			TextScaled = true,
			[Fusion.OnEvent("Activated")] = function()
				value7:set("options")
			end,
			[scope.Children] = {
				scope:New("UIPadding")({
					PaddingTop = UDim.new(0.22, 0),
					PaddingBottom = UDim.new(0.22, 0),
				}),
				scope:New("UITextSizeConstraint")({ MaxTextSize = scaledText(11) }), -- inferred equivalent call
				scope:New("UICorner")({ CornerRadius = UDim.new(0, Theme.Menu.CornerRadius) }),
				scope:New("UIStroke")({
					ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
					Color = Theme.Menu.Border,
					Thickness = Theme.Menu.StrokeThickness,
				}),
			},
		})
		else nil

	local card2 = UIKit.Card({
		scope = scope,
		Name = "DifficultyInfo",
		Size = UDim2.new(1, 0, 1, -58),
		LayoutOrder = 1,
		BackgroundColor3 = Theme.Menu.PanelDeep,
		StrokeColor3 = scope:Computed(function(use)
			return DifficultyColors[use(state4)] or Theme.Menu.Border
		end),
		Children = {
			scope:New("UIPadding")({
				PaddingLeft = UDim.new(0, 12),
				PaddingRight = UDim.new(0, 12),
				PaddingTop = UDim.new(0.03, 0),
				PaddingBottom = UDim.new(0.035, 0),
			}),
			scope:New("Frame")({
				Name = "Measure",
				Size = UDim2.fromScale(1, 1),
				BackgroundTransparency = 1,
				[scope.Out("AbsoluteSize")] = value5,
			}),
			textButton,
			frame4,
			scope:New("Frame")({
				Name = "DifficultyDetails",
				Size = scope:Computed(function(use)
					return UDim2.fromScale(1, use(computed5))
				end),
				Visible = visible,
				BackgroundTransparency = 1,
				[scope.Out("AbsoluteSize")] = value6,
				[scope.Children] = {
					scope:New("UIListLayout")({
						FillDirection = Enum.FillDirection.Vertical,
						SortOrder = Enum.SortOrder.LayoutOrder,
						Padding = UDim.new(0.015, 0),
					}),
					scope:New("TextLabel")({
						Name = "DifficultyLabel",
						Size = UDim2.fromScale(1, 0.12),
						LayoutOrder = 1,
						BackgroundTransparency = 1,
						Text = "DIFFICULTY",
						Font = Theme.Menu.Fonts.Button,
						TextColor3 = Theme.Menu.Text,
						TextScaled = true,
						TextXAlignment = Enum.TextXAlignment.Left,
						[scope.Children] = {
							scope:New("UITextSizeConstraint")({ MaxTextSize = scaledText(10) }), -- inferred equivalent call
						},
					}),
					scope:New("TextLabel")({
						Name = "DifficultyName",
						Size = UDim2.fromScale(1, 0.19),
						LayoutOrder = 2,
						BackgroundTransparency = 1,
						Text = scope:Computed(function(use)
							return string.upper(difIndexToName[use(state4)] or "Easy")
						end),
						Font = Theme.Menu.Fonts.Title,
						TextColor3 = scope:Computed(function(use)
							return DifficultyColors[use(state4)] or Theme.Menu.Text
						end),
						TextScaled = true,
						TextXAlignment = Enum.TextXAlignment.Left,
						[scope.Children] = {
							scope:New("UITextSizeConstraint")({ MaxTextSize = scaledText(24) }), -- inferred equivalent call
						},
					}),
					infoRow(
						"Reward",
						scope:Computed(function(use)
							local result = list[use(state4)] or list[1]
							return isWeekend() and result.Weekend or result.Normal -- inferred equivalent call
						end),
						3,
						scope:Computed(function(use)
							local item = list[use(state4)] or list[1]
							return item.RarityColor
						end),
						0.41
					),
					infoRow(
						"Enemies",
						scope:Computed(function(use)
							return list2[use(state4)] or list2[1]
						end),
						4,
						nil,
						0.23
					),
				},
			}),
			actionButton("Deploy", text, 10, Theme.Menu.AccentSoft, function()
				if peek(state6) and props.onSolo then
					props.onSolo(emitArgs())
				else
					props.onPlay(emitArgs())
				end
			end, {
				Position = UDim2.fromScale(0, 1),
				AnchorPoint = Vector2.new(0, 1),
				Size = size,
				Visible = visible,
			}),
			actionButton("Solo", "PLAY SOLO", 11, Theme.Menu.Positive, function()
				if props.onSolo then
					props.onSolo(emitArgs())
				end
			end, {
				Position = UDim2.fromScale(1, 1),
				AnchorPoint = Vector2.new(1, 1),
				Size = scope:Computed(function(use)
					return UDim2.new(0.5, -6, use(cappedFraction2), 0)
				end),
				Visible = scope:Computed(function(use)
					return use(computed2) and use(visible)
				end),
			}),
			if props.FriendsOnly then actionButton("OptionsBack", "BACK", 12, Theme.Menu.Border, function()
				value7:set("details")
			end, {
				Position = UDim2.fromScale(0, 1),
				AnchorPoint = Vector2.new(0, 1),
				Size = scope:Computed(function(use)
					return UDim2.fromScale(1, use(cappedFraction2))
				end),
				Visible = scopeVisible,
				GradientColor = Theme.Menu.ActionStyles.Neutral.Gradient,
			}) else nil,
		},
	})

	local card3 = UIKit.Card({
		scope = scope,
		Name = "StoryHero",
		Size = UDim2.new(1, 0, 0, 138),
		LayoutOrder = 1,
		BackgroundColor3 = Theme.Menu.PanelDeep,
		StrokeColor3 = scope:Computed(function(use)
			return storyAccent(use(state2)) -- inferred equivalent call
		end),
		ClipsDescendants = false,
		Children = {
			scope:New("ImageLabel")({
				Name = "Thumb",
				Position = UDim2.fromOffset(3, 3),
				Size = UDim2.new(1, -6, 1, -6),
				BackgroundColor3 = Theme.Menu.PanelInset,
				BorderSizePixel = 0,
				Image = scope:Computed(function(use)
					local currentState = use(state2)
					local storyData = currentState and StoryData[currentState]
					return storyData and storyData.Thumb or ""
				end),
				ImageTransparency = 0.18,
				ScaleType = Enum.ScaleType.Crop,
				[scope.Children] = {
					scope:New("UICorner")({ CornerRadius = UDim.new(0, Theme.Menu.CornerRadius) }),
				},
			}),
			scope:New("Frame")({
				Name = "Shade",
				Position = UDim2.fromOffset(3, 3),
				Size = UDim2.new(1, -6, 1, -6),
				BackgroundColor3 = Theme.Menu.PanelInset,
				BackgroundTransparency = 0.34,
				BorderSizePixel = 0,
				[scope.Children] = {
					scope:New("UICorner")({ CornerRadius = UDim.new(0, Theme.Menu.CornerRadius) }),
				},
			}),
			scope:New("TextLabel")({
				Name = "StoryName",
				AnchorPoint = Vector2.new(0, 1),
				Position = UDim2.new(0, 14, 1, -38),
				Size = UDim2.new(1, -28, 0, 24),
				BackgroundTransparency = 1,
				Text = scope:Computed(function(use)
					return string.upper(use(computed))
				end),
				Font = Theme.Menu.Fonts.Header,
				TextColor3 = Theme.Menu.Text,
				TextScaled = true,
				TextWrapped = false,
				TextTruncate = Enum.TextTruncate.AtEnd,
				TextXAlignment = Enum.TextXAlignment.Left,
				TextYAlignment = Enum.TextYAlignment.Bottom,
				[scope.Children] = {
					scope:New("UITextSizeConstraint")({ MaxTextSize = 13 }),
				},
			}),
			scope:New("TextLabel")({
				Name = "Complete",
				AnchorPoint = Vector2.new(0, 1),
				Position = UDim2.new(0, 14, 1, -14),
				Size = UDim2.new(1, -28, 0, 18),
				BackgroundTransparency = 1,
				Text = scope:Computed(function(use): string
					local currentState = use(state2)
					use(value4)
					if not currentState then
						return "0/0 CHAPTERS COMPLETE"
					end
					local count, count2 = chaptersComplete(currentState)
					return ("%d/%d CHAPTERS COMPLETE"):format(count, count2)
				end),
				Font = Theme.Menu.Fonts.Button,
				TextColor3 = scope:Computed(function(use)
					return storyAccent(use(state2)) -- inferred equivalent call
				end),
				TextScaled = true,
				TextWrapped = false,
				TextTruncate = Enum.TextTruncate.AtEnd,
				TextXAlignment = Enum.TextXAlignment.Left,
				[scope.Children] = {
					scope:New("UITextSizeConstraint")({ MaxTextSize = 9 }),
				},
			}),
		},
	})

	local frame5 = scope:New("Frame")({
		Name = "ChapterView",
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		Visible = scope:Computed(function(use)
			return use(scopeState) == "chapter"
		end),
		[scope.Children] = {
			scope:New("UIListLayout")({
				FillDirection = Enum.FillDirection.Horizontal,
				SortOrder = Enum.SortOrder.LayoutOrder,
				Padding = UDim.new(0, 12),
			}),
			scope:New("Frame")({
				Name = "LeftRail",
				Size = UDim2.new(0.29, -8, 1, 0),
				LayoutOrder = 1,
				BackgroundTransparency = 1,
				[scope.Children] = {
					scope:New("UIListLayout")({
						FillDirection = Enum.FillDirection.Vertical,
						SortOrder = Enum.SortOrder.LayoutOrder,
						Padding = UDim.new(0, 12),
					}),
					card3,
					scrollList,
				},
			}),
			scope:New("Frame")({
				Name = "Middle",
				Size = UDim2.new(0.45, -8, 1, 0),
				LayoutOrder = 2,
				BackgroundTransparency = 1,
				[scope.Children] = {
					scope:New("Frame")({
						Name = "MiddleContent",
						Position = scope:Computed(function(use)
							return UDim2.fromOffset(0, -use(chapterMiddleLift))
						end),
						Size = scope:Computed(function(use)
							return UDim2.new(1, 0, 1, use(chapterMiddleLift))
						end),
						BackgroundTransparency = 1,
						[scope.Children] = {
							scope:New("UIListLayout")({
								FillDirection = Enum.FillDirection.Vertical,
								SortOrder = Enum.SortOrder.LayoutOrder,
								Padding = UDim.new(0, 12),
							}),
							scope:New("TextLabel")({
								Name = "ChapterTitle",
								Size = UDim2.new(1, 0, 0, 40),
								LayoutOrder = 1,
								BackgroundTransparency = 1,
								Text = scope:Computed(function(use)
									return string.upper(use(scopeComputed))
								end),
								Font = Theme.Menu.Fonts.Title,
								TextColor3 = Theme.Menu.Text,
								TextScaled = true,
								TextWrapped = false,
								TextTruncate = Enum.TextTruncate.AtEnd,
								TextXAlignment = Enum.TextXAlignment.Left,
								[scope.Children] = {
									scope:New("UITextSizeConstraint")({ MaxTextSize = 25 }),
								},
							}),
							frame3, card,
						},
					}),
				},
			}),
			scope:New("Frame")({
				Name = "Right",
				Size = UDim2.new(0.26, -8, 1, 0),
				LayoutOrder = 3,
				BackgroundTransparency = 1,
				[scope.Children] = {
					scope:New("UIListLayout")({
						FillDirection = Enum.FillDirection.Vertical,
						SortOrder = Enum.SortOrder.LayoutOrder,
						Padding = UDim.new(0, 12),
					}),
					card2,
					actionButton("Back", "BACK", 5, Theme.Colors.CloseButton, function()
						scopeState:set("stories")
					end),
				},
			}),
		},
	})

	local buttons = Theme.ZIndex.Buttons
	local frame6 = scope:New("Frame")({
		Name = "Header",
		Size = UDim2.new(1, 0, 0, 48),
		BackgroundTransparency = 1,
		Visible = scope:Computed(function(use)
			return not props.Embedded and use(scopeState) == "stories"
		end),
		ZIndex = buttons,
		[scope.Children] = {
			scope:New("TextLabel")({
				Name = "Title",
				Position = UDim2.new(0, 14, 0, 7),
				Size = UDim2.new(0.72, 0, 0, 34),
				BackgroundTransparency = 1,
				Text = "CHOOSE STORY",
				Font = Theme.Menu.Fonts.Title,
				TextColor3 = Theme.Menu.Text,
				TextScaled = true,
				TextXAlignment = Enum.TextXAlignment.Left,
				ZIndex = buttons,
				[scope.Children] = {
					scope:New("UITextSizeConstraint")({ MaxTextSize = 28 }),
				},
			}),
			UIKit.CloseButton({
				scope = scope,
				Size = UDim2.fromOffset(36, 36),
				Position = UDim2.new(1, -12, 0.5, 0),
				AnchorPoint = Vector2.new(1, 0.5),
				Text = "X",
				TextScaled = false,
				TextSize = 20,
				TextColor3 = Color3.fromRGB(255, 255, 255),
				TextStrokeTransparency = 0,
				TextStrokeColor3 = Color3.fromRGB(45, 12, 16),
				ZIndex = buttons,
				OnClick = function()
					if peek(scopeState) == "chapter" then
						scopeState:set("stories")
					else
						props.onClose()
					end
				end,
				Children = {
					scope:New("UICorner")({ CornerRadius = UDim.new(0, Theme.Menu.CornerRadius) }),
				},
			}),
		},
	})

	local frame7 = scope:New("Frame")({
		Name = "Body",
		Position = scope:Computed(function(use): UDim2
			if not props.Embedded and use(scopeState) == "stories" then
				return UDim2.new(0, 0, 0, 48)
			end
			return UDim2.fromScale(0, 0)
		end),
		Size = scope:Computed(function(use): UDim2
			if not props.Embedded and use(scopeState) == "stories" then
				return UDim2.new(1, 0, 1, -48)
			end
			return UDim2.fromScale(1, 1)
		end),
		BackgroundTransparency = 1,
		[scope.Children] = {
			scope:New("UIPadding")({
				PaddingLeft = UDim.new(0, 12),
				PaddingRight = UDim.new(0, 12),
				PaddingTop = scope:Computed(function(use)
					return UDim.new(0, if use(scopeState) == "chapter" then 12 else 0)
				end),
				PaddingBottom = UDim.new(0, offset),
			}),
			frame,
			frame5,
		},
	})

	local card4 = UIKit.Card({
		scope = scope,
		Name = "StorySelectSurface",
		BackgroundTransparency = if props.Embedded then 1 else 0,
		StrokeTransparency = if props.Embedded then 1 else 0,
		Size = scope:Computed(function(use): UDim2
			if not props.Embedded and use(scopeState) == "stories" then
				return UDim2.new(1, 0, 0, yOffset)
			end
			return UDim2.fromScale(1, 1)
		end),
		Position = UDim2.fromScale(0.5, 0.5),
		AnchorPoint = Vector2.new(0.5, 0.5),
		Children = {
			frame6,
			frame7,
		},
	})

	return scope:New("Frame")({
		Parent = props.Parent,
		Name = "StorySelectPanel",
		Size = props.Size or UDim2.fromScale(0.96, 0.82),
		Position = props.Position or UDim2.fromScale(0.5, 0.5),
		AnchorPoint = props.AnchorPoint or Vector2.new(0.5, 0.5),
		Visible = props.Visible,
		BackgroundTransparency = 1,
		[scope.Children] = {
			if not props.Embedded then scope:New("UIAspectRatioConstraint")({ AspectRatio = 16 / 9 }) else nil,
			scope:New("UISizeConstraint")({
				MinSize = if props.Embedded then Vector2.zero else Vector2.new(520, 300),
				MaxSize = if props.Fullscreen then Vector2.new(1560, 10000) else Vector2.new(1360, 820),
			}),
			card4,
		},
	})
end