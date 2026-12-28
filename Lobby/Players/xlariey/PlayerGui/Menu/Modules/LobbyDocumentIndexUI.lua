local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Fusion = require(ReplicatedStorage.Packages.Fusion)
local peek = Fusion.peek

local Documents = require(ReplicatedStorage.common.Documents)
local UIKit = require(ReplicatedStorage.common.ZS_Framework.UI.UIKit)
local Theme = require(ReplicatedStorage.common.ZS_Framework.UI.Theme)
local LobbyPlayerInspectUI = require(script.Parent.LobbyPlayerInspectUI)

local function authoredSurfaceGui(assets, p) -- 2 equivalent calls inferred from this helper
	local model = Documents.FindModel(p, assets)
	return model and model:FindFirstChildWhichIsA("SurfaceGui", true) or nil
end

local function thumbnailFor(assets, document)
	local instance = authoredSurfaceGui(assets, document) -- inferred equivalent call
	if not instance then
		return ""
	end
	local contents = instance:FindFirstChild("contents", true)
	for _, childName in ipairs({ "squareImage", "portraitImage", "portraitImage2" }) do
		local guiObject = contents and contents:FindFirstChild(childName, true)
		if guiObject and (guiObject:IsA("ImageLabel") or guiObject:IsA("ImageButton")) and guiObject.Image ~= "" then
			return guiObject.Image
		end
	end
	return ""
end

local function isUnlocked(state, id): boolean -- 1 equivalent call inferred from this helper
	local currentState = peek(state)
	return type(currentState) == "table" and currentState[id] ~= nil and currentState[id] ~= false
end

local function unlockedCount(currentUnlocked, list)
	local count = 0
	for _, item in ipairs(list) do
		if type(currentUnlocked) == "table" and currentUnlocked[item.id] then
			count += 1
		end
	end
	return count
end

local function findDocumentScroll(frame): Instance? -- 2 equivalent calls inferred from this helper
	local contents = frame:FindFirstChild("contents", true)
	return if contents and contents:IsA("ScrollingFrame") then contents else nil
end

local function reflowDocumentForChrome(frame)
	local documentScroll = findDocumentScroll(frame) -- inferred equivalent call
	if not documentScroll then
		return
	end
	if documentScroll.AbsoluteSize.Y <= 104 then
		return
	end

	local outside = frame:FindFirstChild("outside", true)
	if outside and outside:IsA("GuiObject") then
		local y = documentScroll.AbsolutePosition.Y
		for _, guiObject in ipairs(outside:GetChildren()) do
			if guiObject:IsA("GuiObject") and y >= guiObject.AbsolutePosition.Y + guiObject.AbsoluteSize.Y then
				guiObject.Position += UDim2.fromOffset(0, 104)
			end
		end
	end

	documentScroll.Position += UDim2.fromOffset(0, 104)
	documentScroll.Size -= UDim2.fromOffset(0, 104)
end

local function makeGrid(scope, name, visible, cards)
	local value = scope:Value(Vector2.zero)
	return scope:New("ScrollingFrame")({
		Name = name,
		Position = UDim2.new(0, 24, 0, 104),
		Size = UDim2.new(1, -48, 1, -128),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Visible = visible,
		CanvasSize = scope:Computed(function(use)
			return UDim2.fromOffset(0, use(value).Y + 24)
		end),
		ScrollingDirection = Enum.ScrollingDirection.Y,
		ScrollBarThickness = 8,
		ScrollBarImageColor3 = Theme.Menu.Accent,
		ScrollBarImageTransparency = 0.25,
		ZIndex = Theme.ZIndex.Content,
		[scope.Children] = {
			scope:New("UIPadding")({
				PaddingLeft = UDim.new(0, 4),
				PaddingRight = UDim.new(0, 12),
				PaddingTop = UDim.new(0, 4),
				PaddingBottom = UDim.new(0, 4),
			}),
			scope:New("UIGridLayout")({
				CellSize = UDim2.new(0.5, -14, 0, 270),
				CellPadding = UDim2.fromOffset(18, 18),
				FillDirectionMaxCells = 2,
				HorizontalAlignment = Enum.HorizontalAlignment.Center,
				SortOrder = Enum.SortOrder.LayoutOrder,
				[scope.Out("AbsoluteContentSize")] = value,
			}),
			cards,
		},
	})
end

return function(data)
	local scope = data.scope
	local unlocked = data.Unlocked
	local viewed = data.Viewed
	local state = scope:Value("categories")
	local value = scope:Value(nil)
	local scopeState = scope:Value(nil)

	local cards = {}
	for layoutOrder, category in ipairs(Documents.Categories) do
		local list = Documents.ByCategory(category.id)
		local card = UIKit.Card({
			scope = scope,
			Name = category.id,
			LayoutOrder = layoutOrder,
			Size = UDim2.new(0.5, -14, 0, 270),
			StrokeColor3 = Theme.Menu.Accent,
			OnClick = function()
				value:set(category.id)
				state:set("category")
			end,
			Children = {
				scope:New("TextLabel")({
					Name = "CategoryName",
					Position = UDim2.new(0, 22, 0, 34),
					Size = UDim2.new(1, -44, 0, 116),
					BackgroundTransparency = 1,
					Text = string.upper(category.name),
					Font = Theme.Menu.Fonts.Title,
					TextColor3 = Theme.Menu.Text,
					TextScaled = true,
					TextWrapped = true,
					ZIndex = Theme.ZIndex.Content + 1,
					[scope.Children] = {
						scope:New("UITextSizeConstraint")({ MaxTextSize = 34, MinTextSize = 15 }),
					},
				}),
				scope:New("Frame")({
					Position = UDim2.new(0, 22, 1, -72),
					Size = UDim2.new(1, -44, 0, 5),
					BackgroundColor3 = Theme.Menu.PanelInset,
					BorderSizePixel = 0,
					ZIndex = Theme.ZIndex.Content + 1,
					[scope.Children] = {
						scope:New("UICorner")({ CornerRadius = UDim.new(1, 0) }),
						scope:New("Frame")({
							Size = scope:Computed(function(use): UDim2
								local count = 0
								local currentUnlocked = use(unlocked)
								for _, item in ipairs(list) do
									if type(currentUnlocked) == "table" and currentUnlocked[item.id] then
										count += 1
									end
								end
								return UDim2.fromScale(if #list > 0 then count / #list else 0, 1)
							end),
							BackgroundColor3 = Theme.Menu.Accent,
							BorderSizePixel = 0,
							ZIndex = Theme.ZIndex.Content + 2,
							[scope.Children] = {
								scope:New("UICorner")({ CornerRadius = UDim.new(1, 0) }),
							},
						}),
					},
				}),
				scope:New("TextLabel")({
					Position = UDim2.new(0, 22, 1, -58),
					Size = UDim2.new(1, -44, 0, 34),
					BackgroundTransparency = 1,
					Text = scope:Computed(function(use): string
						local count = 0
						local currentUnlocked = use(unlocked)
						for _, item in ipairs(list) do
							if type(currentUnlocked) == "table" and currentUnlocked[item.id] then
								count += 1
							end
						end
						return string.format("%d out of %d UNLOCKED", count, #list)
					end),
					Font = Theme.Menu.Fonts.Button,
					TextColor3 = Theme.Menu.TextMuted,
					TextScaled = true,
					TextXAlignment = Enum.TextXAlignment.Left,
					ZIndex = Theme.ZIndex.Content + 1,
					[scope.Children] = {
						scope:New("UITextSizeConstraint")({ MaxTextSize = 18 }),
					},
				}),
			},
		})
		table.insert(cards, card)
	end

	local cards2 = {}
	for layoutOrder, document in ipairs(Documents.Documents) do
		local image = thumbnailFor(data.Assets, document)
		local visible = scope:Computed(function(use): boolean
			local currentUnlocked = use(unlocked)
			return type(currentUnlocked) ~= "table" or not currentUnlocked[document.id]
		end)
		local card = UIKit.Card({
			scope = scope,
			Name = document.id,
			LayoutOrder = layoutOrder,
			Size = UDim2.new(0.5, -14, 0, 270),
			Visible = scope:Computed(function(use)
				return use(value) == document.category
			end),
			StrokeColor3 = scope:Computed(function(use)
				return if use(visible) then Theme.Menu.BorderUnselected else Theme.Menu.Accent
			end),
			OnClick = function()
				if not isUnlocked(unlocked, document.id) then -- inferred equivalent call
					return
				end
				scopeState:set(document.id)
				state:set("document")
				local clone = table.clone(peek(viewed) or {})
				if not clone[document.id] then
					clone[document.id] = true
					viewed:set(clone)
					if data.OnViewed then
						data.OnViewed(document.id)
					end
				end
			end,
			Children = {
				scope:New("ImageLabel")({
					Name = "Thumbnail",
					AnchorPoint = Vector2.new(0.5, 0),
					Position = UDim2.new(0.5, 0, 0, 16),
					Size = UDim2.new(1, -32, 1, -82),
					BackgroundColor3 = Theme.Menu.PanelInset,
					BorderSizePixel = 0,
					Image = image,
					ScaleType = Enum.ScaleType.Crop,
					ZIndex = Theme.ZIndex.Content + 1,
					[scope.Children] = {
						scope:New("UICorner")({ CornerRadius = UDim.new(0, Theme.Menu.CornerRadius) }),
						scope:New("UIAspectRatioConstraint")({ AspectRatio = 1 }),
						scope:New("TextLabel")({
							Visible = image == "",
							Size = UDim2.fromScale(1, 1),
							BackgroundTransparency = 1,
							Text = "NO PREVIEW",
							Font = Theme.Menu.Fonts.Button,
							TextColor3 = Theme.Menu.TextMuted,
							TextScaled = true,
							ZIndex = Theme.ZIndex.Content + 2,
							[scope.Children] = {
								scope:New("UITextSizeConstraint")({ MaxTextSize = 20 }),
							},
						}),
					},
				}),
				scope:New("TextLabel")({
					Position = UDim2.new(0, 16, 1, -58),
					Size = UDim2.new(1, -32, 0, 42),
					BackgroundTransparency = 1,
					Text = document.title,
					Font = Theme.Menu.Fonts.Header,
					TextColor3 = Theme.Menu.Text,
					TextScaled = true,
					TextTruncate = Enum.TextTruncate.AtEnd,
					ZIndex = Theme.ZIndex.Content + 2,
					[scope.Children] = {
						scope:New("UITextSizeConstraint")({ MaxTextSize = 22 }),
					},
				}),
				scope:New("Frame")({
					Name = "LockedScrim",
					Visible = visible,
					Size = UDim2.fromScale(1, 1),
					BackgroundColor3 = Color3.new(0, 0, 0),
					BackgroundTransparency = 0.22,
					ZIndex = Theme.ZIndex.Overlay + 5,
					[scope.Children] = {
						scope:New("UICorner")({ CornerRadius = UDim.new(0, Theme.Menu.CornerRadius) }),
						scope:New("TextLabel")({
							Position = UDim2.new(0, 18, 0.34, 0),
							Size = UDim2.new(1, -36, 0, 46),
							BackgroundTransparency = 1,
							Text = "CLASSIFIED",
							Font = Theme.Menu.Fonts.Title,
							TextColor3 = Theme.Colors.CloseButton,
							TextScaled = true,
							ZIndex = Theme.ZIndex.Overlay + 6,
							[scope.Children] = {
								scope:New("UITextSizeConstraint")({ MaxTextSize = 28 }),
							},
						}),
						scope:New("TextLabel")({
							Position = UDim2.new(0, 24, 0.54, 0),
							Size = UDim2.new(1, -48, 0, 74),
							BackgroundTransparency = 1,
							Text = document.unlock.hint or "Unlock condition unknown",
							Font = Theme.Menu.Fonts.Body,
							TextColor3 = Theme.Menu.TextMuted,
							TextScaled = true,
							TextWrapped = true,
							ZIndex = Theme.ZIndex.Overlay + 6,
							[scope.Children] = {
								scope:New("UITextSizeConstraint")({ MaxTextSize = 16 }),
							},
						}),
					},
				}),
				scope:New("TextLabel")({
					Name = "NewBadge",
					Visible = scope:Computed(function(use): boolean
						local currentUnlocked = use(unlocked)
						local currentViewed = use(viewed)
						return type(currentUnlocked) == "table"
							and currentUnlocked[document.id] ~= nil
							and (type(currentViewed) ~= "table" or currentViewed[document.id] ~= true)
					end),
					Position = UDim2.new(1, -16, 0, 16),
					AnchorPoint = Vector2.new(1, 0),
					Size = UDim2.fromOffset(78, 34),
					BackgroundColor3 = Theme.Menu.Positive,
					Text = "NEW",
					Font = Theme.Menu.Fonts.Button,
					TextColor3 = Theme.Menu.PanelInset,
					TextScaled = true,
					ZIndex = Theme.ZIndex.Overlay + 8,
					[scope.Children] = {
						scope:New("UICorner")({ CornerRadius = UDim.new(0, Theme.Menu.CornerRadius) }),
						scope:New("UITextSizeConstraint")({ MaxTextSize = 17 }),
					},
				}),
			},
		})
		table.insert(cards2, card)
	end

	local frame = scope:New("Frame")({
		Name = "DocumentArt",
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = Theme.Menu.PanelInset,
		BorderSizePixel = 0,
		Visible = scope:Computed(function(use)
			return use(state) == "document"
		end),
		ZIndex = Theme.ZIndex.Content,
	})
	local frame2 = scope:New("Frame")({
		Name = "ArtContent",
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Parent = frame,
	})

	local function renderDocumentArt()
		if data.OnDocumentContentsChanged then
			data.OnDocumentContentsChanged(nil)
		end
		for _, child in ipairs(frame2:GetChildren()) do
			child:Destroy()
		end
		if peek(state) ~= "document" then
			return
		end
		local result = Documents.GetById(peek(scopeState))
		local instance = result and authoredSurfaceGui(data.Assets, result) -- inferred equivalent call
		if instance then
			for _, child in ipairs(instance:GetChildren()) do
				child:Clone().Parent = frame2
			end
			if data.OnDocumentContentsChanged then
				data.OnDocumentContentsChanged(findDocumentScroll(frame2), 104) -- inferred equivalent call
			end
			task.defer(function()
				RunService.Heartbeat:Wait()
				reflowDocumentForChrome(frame2)
			end)
			return
		end

		local missingDocumentAsset = Instance.new("TextLabel")
		missingDocumentAsset.Name = "MissingDocumentAsset"
		missingDocumentAsset.Position = UDim2.new(0.1, 0, 0.35, 0)
		missingDocumentAsset.Size = UDim2.new(0.8, 0, 0.3, 0)
		missingDocumentAsset.BackgroundTransparency = 1
		missingDocumentAsset.Text = "DOCUMENT ASSET UNAVAILABLE\nCheck common.Documents.Assets content."
		missingDocumentAsset.Font = Theme.Menu.Fonts.Header
		missingDocumentAsset.TextColor3 = Theme.Menu.TextMuted
		missingDocumentAsset.TextScaled = true
		missingDocumentAsset.TextWrapped = true
		missingDocumentAsset.ZIndex = Theme.ZIndex.Content + 1
		missingDocumentAsset.Parent = frame2
	end

	scope:Observer(state):onChange(function()
		renderDocumentArt()
		if data.OnDocumentViewChanged then
			data.OnDocumentViewChanged(peek(state) == "document")
		end
	end)
	scope:Observer(scopeState):onChange(renderDocumentArt)
	table.insert(scope, function()
		if data.OnDocumentContentsChanged then
			data.OnDocumentContentsChanged(nil)
		end
	end)

	local grid = makeGrid(
		scope,
		"Categories",
		scope:Computed(function(use)
			return use(state) == "categories"
		end),
		cards
	)
	local grid2 = makeGrid(
		scope,
		"CategoryDocuments",
		scope:Computed(function(use)
			return use(state) == "category"
		end),
		cards2
	)

	local function back()
		local currentState = peek(state)
		if currentState == "document" then
			scopeState:set(nil)
			state:set("category")
		elseif currentState == "category" then
			value:set(nil)
			state:set("categories")
		elseif data.OnClose then
			data.OnClose()
		end
	end

	local frame3 = scope:New("Frame")({
		Name = "Header",
		Size = UDim2.new(1, 0, 0, 104),
		BackgroundColor3 = Theme.Menu.PanelDeep,
		BorderSizePixel = 0,
		ZIndex = 50,
		[scope.Children] = {
			scope:New("TextLabel")({
				Visible = scope:Computed(function(use)
					return use(state) ~= "document"
				end),
				Position = UDim2.new(0, 24, 0, 16),
				Size = scope:Computed(function(use)
					return if use(state) == "categories" then UDim2.new(1, -134, 0, 42) else UDim2.new(1, -252, 0, 42)
				end),
				BackgroundTransparency = 1,
				Text = scope:Computed(function(use)
					local currentState = use(state)
					if currentState == "document" then
						local result = Documents.GetById(use(scopeState))
						return result and result.title or "DOCUMENT"
					elseif currentState == "category" then
						local id = use(value)
						for _, category in ipairs(Documents.Categories) do
							if category.id == id then
								return string.upper(category.name)
							end
						end
					end
					return "ARCHIVIST INDEX"
				end),
				Font = Theme.Menu.Fonts.Title,
				TextColor3 = Theme.Menu.Text,
				TextScaled = true,
				TextXAlignment = Enum.TextXAlignment.Left,
				ZIndex = 51,
				[scope.Children] = {
					scope:New("UITextSizeConstraint")({ MaxTextSize = 30 }),
				},
			}),
			scope:New("TextLabel")({
				Visible = scope:Computed(function(use)
					return use(state) ~= "document"
				end),
				Position = UDim2.new(0, 24, 0, 60),
				Size = scope:Computed(function(use)
					return if use(state) == "categories" then UDim2.new(1, -134, 0, 27) else UDim2.new(1, -252, 0, 27)
				end),
				BackgroundTransparency = 1,
				Text = scope:Computed(function(use): string
					local currentState = use(state)
					local currentUnlocked = use(unlocked)
					if currentState == "categories" then
						return string.format(
							"%d out of %d total documents unlocked",
							unlockedCount(currentUnlocked, Documents.Documents),
							Documents.Total()
						)
					end

					local result = use(value)
					local list = if result then Documents.ByCategory(result) else {}
					return string.format(
						"%d out of %d documents unlocked",
						unlockedCount(currentUnlocked, list),
						#list
					)
				end),
				Font = Theme.Menu.Fonts.Body,
				TextColor3 = Theme.Menu.TextMuted,
				TextScaled = true,
				TextXAlignment = Enum.TextXAlignment.Left,
				ZIndex = 51,
				[scope.Children] = {
					scope:New("UITextSizeConstraint")({ MaxTextSize = 17 }),
				},
			}),
			LobbyPlayerInspectUI.CloseButton(scope, {
				Size = UDim2.fromOffset(66, 66),
				Position = UDim2.new(1, -20, 0.5, 0),
				AnchorPoint = Vector2.new(1, 0.5),
				Height = 66,
				TextSize = 40,
				ZIndex = 52,
				OnClick = data.OnClose,
			}),
		},
	})

	local card = UIKit.Card({
		scope = scope,
		Name = "Back",
		Position = UDim2.new(1, -98, 0, 52),
		AnchorPoint = Vector2.new(1, 0.5),
		Size = UDim2.fromOffset(118, 64),
		BackgroundColor3 = Theme.Menu.Panel,
		StrokeColor3 = Theme.Menu.Accent,
		Visible = scope:Computed(function(use)
			return use(state) ~= "categories"
		end),
		ZIndex = 52,
		OnClick = back,
		Children = {
			scope:New("TextLabel")({
				Size = UDim2.fromScale(1, 1),
				BackgroundTransparency = 1,
				Text = "< BACK",
				Font = Theme.Menu.Fonts.Button,
				TextColor3 = Theme.Menu.Text,
				TextScaled = true,
				ZIndex = 53,
				[scope.Children] = {
					scope:New("UITextSizeConstraint")({ MaxTextSize = 18 }),
					scope:New("UIPadding")({
						PaddingLeft = UDim.new(0, 8),
						PaddingRight = UDim.new(0, 8),
					}),
				},
			}),
		},
	})

	local frame4 = scope:New("Frame")({
		Parent = data.Parent,
		Name = "LobbyDocumentIndex",
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = Theme.Menu.PanelInset,
		BorderSizePixel = 0,
		ClipsDescendants = true,
		[scope.Children] = {
			grid,
			grid2,
			frame,
			frame3,
			card,
		},
	})
	return frame4
end