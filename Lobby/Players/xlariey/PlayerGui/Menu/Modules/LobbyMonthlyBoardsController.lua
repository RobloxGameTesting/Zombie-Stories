local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Fusion = require(ReplicatedStorage.Packages.Fusion)
local fusion_utils = require(ReplicatedStorage.common.fusion_utils)
local UIKit = require(ReplicatedStorage.common.ZS_Framework.UI.UIKit)
local Theme = require(ReplicatedStorage.common.ZS_Framework.UI.Theme)

local GetMonthlyLeaderboards = require(ReplicatedStorage.common.RedEvents.General.GetMonthlyLeaderboards)
local MonthlyLeaderboardConfig = require(ReplicatedStorage.common.MonthlyLeaderboardConfig)

local byLayoutOrder = {
	[1] = {
		Accent = Color3.fromRGB(255, 207, 64),
		Gradient = ColorSequence.new({
			ColorSequenceKeypoint.new(0, Color3.fromRGB(190, 137, 20)),
			ColorSequenceKeypoint.new(0.55, Color3.fromRGB(132, 82, 6)),
			ColorSequenceKeypoint.new(1, Color3.fromRGB(72, 41, 2)),
		}),
	},
	[2] = {
		Accent = Color3.fromRGB(215, 226, 235),
		Gradient = ColorSequence.new({
			ColorSequenceKeypoint.new(0, Color3.fromRGB(125, 136, 147)),
			ColorSequenceKeypoint.new(0.55, Color3.fromRGB(82, 92, 102)),
			ColorSequenceKeypoint.new(1, Color3.fromRGB(47, 55, 64)),
		}),
	},
	[3] = {
		Accent = Color3.fromRGB(224, 136, 71),
		Gradient = ColorSequence.new({
			ColorSequenceKeypoint.new(0, Color3.fromRGB(151, 79, 30)),
			ColorSequenceKeypoint.new(0.55, Color3.fromRGB(101, 48, 15)),
			ColorSequenceKeypoint.new(1, Color3.fromRGB(57, 25, 8)),
		}),
	},
}

local LobbyMonthlyBoardsController = {}

local scope
local dict = {}
local currentNextResetAt = 0
local list = {}
local surfaceGuiSet = {}
local set = {}

local debounce = false
local count = 0
local flag = false
local flag2 = false
local lastNextResetAt = 0
local childAddedConnection
local childRemovedConnection
local descendantAddedConnection
local descendantRemovingConnection
local lastNormalizedChild
local debounce2 = false

local callback
local fn

local function warnOnce(key, ...)
	if set[key] then
		return
	end
	set[key] = true
	warn("[LobbyMonthlyBoardsController]", ...)
end

local function normalizeName(text): (string, number) -- 5 equivalent calls inferred from this helper
	return string.lower(text):gsub("[^%w]", "")
end

local function findNormalizedChild(parent, text)
	local name = normalizeName(text) -- inferred equivalent call
	for _, child in ipairs(parent:GetChildren()) do
		if normalizeName(child.Name) == name then -- inferred equivalent call
			return child
		end
	end
	return nil
end

local function quantize(z): number -- 2 equivalent calls inferred from this helper
	return math.round(z / 0.5) * 0.5
end

local function getWorldPosition(instance) -- 1 equivalent call inferred from this helper
	if instance:IsA("BasePart") then
		return instance.Position
	elseif instance:IsA("Model") then
		local success, pivot = pcall(instance.GetPivot, instance)
		if success then
			return pivot.Position
		end
	end
	return Vector3.zero
end

local function discoverFaces()
	local normalizedChild = findNormalizedChild(Workspace, "Map")
	local normalizedChild2 = normalizedChild and findNormalizedChild(normalizedChild, "centerRoom")
	if not normalizedChild2 then
		warnOnce("center-room", "Unable to resolve workspace.Map.centerRoom")
		return {}
	end

	local list = {}
	for _, model in ipairs(normalizedChild2:GetChildren()) do
		if normalizeName(model.Name) == "overhangscreens" then -- inferred equivalent call
			local normalizedChild3 = findNormalizedChild(model, "screen2")
			if normalizedChild3 and not normalizedChild3:IsA("BasePart") then
				normalizedChild3 = nil
			end
			local worldPosition = getWorldPosition(normalizedChild3 or model) -- inferred equivalent call
			list[#list + 1] = {
				model = model,
				part = normalizedChild3,
				position = worldPosition,
			}
		end
	end

	table.sort(list, function(a, b): boolean
		local result = quantize(a.position.Z) -- inferred equivalent call
		local result2 = quantize(b.position.Z) -- inferred equivalent call
		if result ~= result2 then
			return result < result2
		elseif a.position.X == b.position.X then
			return a.position.Y < b.position.Y
		end

		return a.position.X < b.position.X
	end)

	local result = {}
	for i, item in ipairs(list) do
		if item.part then
			local list2 = { "leaderboardsLeft", "leaderboardsRight" }
			for j, text in ipairs(list2) do
				local slot = (i - 1) * 2 + j
				local normalizedChild3 = findNormalizedChild(item.part, text)
				if normalizedChild3 and normalizedChild3:IsA("SurfaceGui") then
					result[#result + 1] = {
						slot = slot,
						surfaceGui = normalizedChild3,
					}
				else
					warnOnce(
						("face:%d:%s"):format(i, text),
						"Missing SurfaceGui",
						text,
						"under",
						item.part:GetFullName()
					)
				end
			end
		else
			warnOnce("screen2:" .. i, "Overhang screen has no screen2 BasePart:", item.model:GetFullName())
		end
	end

	if #list ~= 2 then
		warnOnce("screen-count", ("Expected 2 overhangScreens models, found %d"):format(#list))
	end

	return result
end

local function getCategoryForFace(surfaceGui, slot)
	local entry = MonthlyLeaderboardConfig.FACE_ORDER[slot]
	local leaderboardCategory = surfaceGui:GetAttribute("LeaderboardCategory")
	if type(leaderboardCategory) == "string" and leaderboardCategory ~= "" then
		leaderboardCategory = string.upper(leaderboardCategory)
		if MonthlyLeaderboardConfig.GetCategory(leaderboardCategory) then
			return MonthlyLeaderboardConfig.GetCategory(leaderboardCategory)
		end
		warnOnce(
			"category:" .. surfaceGui:GetFullName(),
			("Ignoring invalid LeaderboardCategory '%s' on %s"):format(leaderboardCategory, surfaceGui:GetFullName())
		)
	end

	return entry and MonthlyLeaderboardConfig.GetCategory(entry) or nil
end

local function formatInteger(value)
	local clamped = math.max(0, math.floor(tonumber(value) or 0))
	local v = tostring(clamped)
	while true do
		local replaced, count = v:gsub("^(%d+)(%d%d%d)", "%1,%2")
		v = replaced
		if count == 0 then
			return v
		end
	end
end

local function limitLabelText(value) -- 2 equivalent calls inferred from this helper
	local text = tostring(value or "UNKNOWN")
	local result = utf8.len(text)
	if not result or result <= 20 then
		return text
	end

	local result2 = utf8.offset(text, 20)
	return result2 and string.sub(text, 1, result2 - 1) .. "…" or text
end

local function buildPlayerDetails(scope, computed, flag, backgroundColor)
	return scope:New("Frame")({
		Name = "PlayerDetails",
		Size = UDim2.new(0, 0, 1, 0),
		BackgroundTransparency = 1,
		LayoutOrder = 2,

		[scope.Children] = {
			scope:New("UIFlexItem")({ FlexMode = Enum.UIFlexMode.Fill }),
			scope:New("Frame")({
				Name = "DetailsGroup",
				AnchorPoint = Vector2.new(0, 0.5),
				Position = UDim2.fromScale(0, 0.5),
				Size = UDim2.new(1, 0, 0, 0),
				AutomaticSize = Enum.AutomaticSize.Y,
				BackgroundTransparency = 1,

				[scope.Children] = {
					scope:New("UIListLayout")({
						FillDirection = Enum.FillDirection.Vertical,
						SortOrder = Enum.SortOrder.LayoutOrder,
						Padding = UDim.new(0, 10),
					}),
					scope:New("Frame")({
						Name = "NameStack",
						Size = UDim2.new(1, 0, 0, 0),
						AutomaticSize = Enum.AutomaticSize.Y,
						LayoutOrder = 1,
						BackgroundTransparency = 1,

						[scope.Children] = {
							scope:New("UIListLayout")({
								FillDirection = Enum.FillDirection.Vertical,
								SortOrder = Enum.SortOrder.LayoutOrder,
								Padding = UDim.new(0, 0),
							}),
							scope:New("TextLabel")({
								Name = "DisplayName",
								Size = UDim2.new(1, 0, 0, if flag then 52 else 46),
								LayoutOrder = 1,
								BackgroundTransparency = 1,
								ClipsDescendants = true,
								Text = scope:Computed(function(use)
									local result = use(computed)
									return result and limitLabelText(result.DisplayName or result.Username) or "" -- inferred equivalent call
								end),
								Font = Theme.Menu.Fonts.Title,
								TextColor3 = Theme.Menu.Text,
								TextScaled = true,
								TextWrapped = false,
								TextTruncate = Enum.TextTruncate.AtEnd,
								TextXAlignment = Enum.TextXAlignment.Left,
								TextYAlignment = Enum.TextYAlignment.Bottom,

								[scope.Children] = {
									scope:New("UITextSizeConstraint")({
										MinTextSize = 20,
										MaxTextSize = if flag then 46 else 40,
									}),
								},
							}),
							scope:New("TextLabel")({
								Name = "Username",
								Size = UDim2.new(1, 0, 0, if flag then 36 else 32),
								LayoutOrder = 2,
								BackgroundTransparency = 1,
								ClipsDescendants = true,
								Text = scope:Computed(function(use)
									local result = use(computed)
									return result and limitLabelText("@" .. tostring(result.Username or "UNKNOWN")) -- inferred equivalent call
										or ""
								end),
								Font = Theme.Menu.Fonts.Header,
								TextColor3 = Theme.Menu.TextMuted,
								TextScaled = true,
								TextWrapped = false,
								TextTruncate = Enum.TextTruncate.AtEnd,
								TextXAlignment = Enum.TextXAlignment.Left,
								TextYAlignment = Enum.TextYAlignment.Top,

								[scope.Children] = {
									scope:New("UITextSizeConstraint")({
										MinTextSize = 18,
										MaxTextSize = if flag then 34 else 30,
									}),
								},
							}),
						},
					}),
					scope:New("Frame")({
						Name = "ValueDivider",
						Size = UDim2.new(1, 0, 0, 3),
						LayoutOrder = 2,
						BackgroundColor3 = backgroundColor,
						BorderSizePixel = 0,
					}),
					scope:New("TextLabel")({
						Name = "Value",
						Size = UDim2.new(1, 0, 0, if flag then 68 else 58),
						LayoutOrder = 3,
						BackgroundTransparency = 1,
						Text = scope:Computed(function(use)
							local result = use(computed)
							return result and formatInteger(result.Value) or ""
						end),
						Font = Theme.Menu.Fonts.Title,
						TextColor3 = Theme.Menu.Text,
						TextScaled = true,
						TextXAlignment = Enum.TextXAlignment.Left,

						[scope.Children] = {
							scope:New("UITextSizeConstraint")({
								MinTextSize = 28,
								MaxTextSize = if flag then 64 else 56,
							}),
						},
					}),
				},
			}),
		},
	})
end

local function buildPodiumCard(scope, p, layoutOrder)
	local computed = scope:Computed(function(use)
		local result = use(p)
		return result.entries[layoutOrder]
	end)
	local flag = layoutOrder == 1
	local entry = byLayoutOrder[layoutOrder]

	return UIKit.Card({
		scope = scope,
		Name = "Rank" .. layoutOrder,
		Size = if flag then UDim2.new(0.35, 0, 1, 0) else UDim2.new(0.3, 0, 0.88, 0),
		LayoutOrder = layoutOrder,
		Visible = scope:Computed(function(use)
			return use(computed) ~= nil
		end),
		BackgroundColor3 = Color3.new(1, 1, 1),
		GradientColor = entry.Gradient,
		GradientRotation = 90,
		StrokeColor3 = entry.Accent,
		StrokeThickness = if flag then Theme.Stroke.Thick else Theme.Stroke.Medium,

		Children = {
			scope:New("UIPadding")({
				PaddingLeft = UDim.new(0, 14),
				PaddingRight = UDim.new(0, 14),
				PaddingTop = UDim.new(0, 14),
				PaddingBottom = UDim.new(0, 14),
			}),
			scope:New("UIListLayout")({
				FillDirection = Enum.FillDirection.Horizontal,
				SortOrder = Enum.SortOrder.LayoutOrder,
				VerticalAlignment = Enum.VerticalAlignment.Center,
				Padding = UDim.new(0, 16),
			}),
			scope:New("Frame")({
				Name = "AvatarArea",
				Size = UDim2.new(0.49, 0, 1, 0),
				LayoutOrder = 1,
				BackgroundTransparency = 1,

				[scope.Children] = {
					scope:New("ImageLabel")({
						Name = "Headshot",
						AnchorPoint = Vector2.new(0.5, 0.5),
						Position = UDim2.fromScale(0.5, 0.5),
						Size = UDim2.fromScale(1, 1),
						BackgroundColor3 = Theme.Menu.PanelInset,
						ScaleType = Enum.ScaleType.Crop,
						Image = scope:Computed(function(use)
							local result = use(computed)
							return result and tostring(result.Thumbnail or "") or ""
						end),

						[scope.Children] = {
							scope:New("UIAspectRatioConstraint")({
								AspectRatio = 1,
								DominantAxis = Enum.DominantAxis.Width,
							}),
							scope:New("UICorner")({
								CornerRadius = UDim.new(0, Theme.Menu.CornerRadius),
							}),
							scope:New("UIStroke")({
								ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
								Color = entry.Accent,
								Thickness = Theme.Stroke.Thick,
							}),
							scope:New("Frame")({
								Name = "RankBadge",
								Position = UDim2.fromOffset(8, 8),
								Size = UDim2.fromOffset(if flag then 92 else 80, if flag then 66 else 58),
								BackgroundColor3 = Theme.Menu.PanelDeep,
								BackgroundTransparency = 0.08,
								BorderSizePixel = 0,
								ZIndex = 2,

								[scope.Children] = {
									scope:New("UICorner")({
										CornerRadius = UDim.new(0, Theme.Menu.CornerRadius),
									}),
									scope:New("UIStroke")({
										ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
										Color = entry.Accent,
										Thickness = Theme.Stroke.Medium,
									}),
									scope:New("TextLabel")({
										Name = "Rank",
										Size = UDim2.fromScale(1, 1),
										BackgroundTransparency = 1,
										Text = scope:Computed(function(use)
											local result = use(computed)
											return result and "#" .. tostring(result.Rank or layoutOrder) or ""
										end),
										Font = Theme.Menu.Fonts.Title,
										TextColor3 = Theme.Menu.Text,
										TextScaled = true,
										ZIndex = 3,

										[scope.Children] = {
											scope:New("UITextSizeConstraint")({
												MinTextSize = 24,
												MaxTextSize = if flag then 48 else 42,
											}),
										},
									}),
								},
							}),
						},
					}),
				},
			}),
			buildPlayerDetails(scope, computed, flag, entry.Accent),
		},
	})
end

local function buildPanel(scope, parent, category, p)
	local visible = scope:Computed(function(use)
		return #use(p).entries > 0
	end)

	return UIKit.Card({
		scope = scope,
		Parent = parent,
		Name = "MonthlyLeaderboardPanel",
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = Theme.Menu.PanelDeep,
		CornerRadius = UDim.new(0, 0),
		ClipsDescendants = true,

		Children = {
			scope:New("Frame")({
				Name = "Inner",
				Position = UDim2.fromOffset(24, 20),
				Size = UDim2.new(1, -48, 1, -40),
				BackgroundTransparency = 1,

				[scope.Children] = {
					scope:New("Frame")({
						Name = "Header",
						Size = UDim2.new(1, 0, 0, 128),
						BackgroundTransparency = 1,

						[scope.Children] = {
							scope:New("TextLabel")({
								Name = "Title",
								Position = UDim2.fromOffset(8, 0),
								Size = UDim2.new(0.55, -8, 1, -12),
								BackgroundTransparency = 1,
								Text = scope:Computed(function(use)
									return tostring(use(p).title or category.Title)
								end),
								Font = Theme.Menu.Fonts.Title,
								TextColor3 = Theme.Menu.Text,
								TextScaled = true,
								TextXAlignment = Enum.TextXAlignment.Left,

								[scope.Children] = {
									scope:New("UIStroke")({
										Color = Theme.Menu.HeaderStroke,
										Thickness = 3,
									}),
								},
							}),
							scope:New("Frame")({
								Name = "PeriodTag",
								AnchorPoint = Vector2.new(1, 0.5),
								Position = UDim2.new(1, -8, 0.5, -6),
								Size = UDim2.new(0.25, 0, 0.56, 0),
								BackgroundColor3 = Theme.Menu.PanelInset,
								BorderSizePixel = 0,

								[scope.Children] = {
									scope:New("UICorner")({
										CornerRadius = UDim.new(0, Theme.Menu.CornerRadius),
									}),
									scope:New("UIStroke")({
										ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
										Color = Theme.Menu.Border,
										Thickness = Theme.Stroke.Medium,
									}),
									scope:New("TextLabel")({
										Name = "Period",
										Position = UDim2.fromOffset(14, 8),
										Size = UDim2.new(1, -28, 1, -16),
										BackgroundTransparency = 1,
										Text = scope:Computed(function(use)
											return tostring(use(p).label)
										end),
										Font = Theme.Menu.Fonts.Header,
										TextColor3 = Theme.Menu.TextMuted,
										TextScaled = true,
										TextXAlignment = Enum.TextXAlignment.Center,
									}),
								},
							}),
							scope:New("Frame")({
								Name = "AccentLine",
								AnchorPoint = Vector2.new(0.5, 1),
								Position = UDim2.new(0.5, 0, 1, 0),
								Size = UDim2.new(1, 0, 0, 4),
								BackgroundColor3 = Theme.Menu.Accent,
								BorderSizePixel = 0,
							}),
						},
					}),
					scope:New("Frame")({
						Name = "Body",
						Position = UDim2.fromOffset(0, 144),
						Size = UDim2.new(1, 0, 1, -144),
						BackgroundTransparency = 1,

						[scope.Children] = {
							scope:New("Frame")({
								Name = "Podium",
								Size = UDim2.fromScale(1, 1),
								BackgroundTransparency = 1,
								Visible = visible,
								[scope.Children] = {
									scope:New("UIListLayout")({
										FillDirection = Enum.FillDirection.Horizontal,
										SortOrder = Enum.SortOrder.LayoutOrder,
										HorizontalAlignment = Enum.HorizontalAlignment.Center,
										VerticalAlignment = Enum.VerticalAlignment.Bottom,
										Padding = UDim.new(0, 20),
									}),
									buildPodiumCard(scope, p, 1),
									buildPodiumCard(scope, p, 2),
									buildPodiumCard(scope, p, 3),
								},
							}),
							scope:New("TextLabel")({
								Name = "EmptyState",
								Size = UDim2.fromScale(1, 1),
								BackgroundTransparency = 1,
								Visible = scope:Computed(function(use)
									return not use(visible)
								end),
								Text = scope:Computed(function(use): string
									if use(p).loaded then
										return "NO ENTRIES YET — BE THE FIRST"
									end
									return "LOADING STANDINGS…"
								end),
								Font = Theme.Menu.Fonts.Title,
								TextColor3 = Theme.Menu.TextMuted,
								TextScaled = true,
							}),
						},
					}),
				},
			}),
		},
	})
end

local function mountFace(p): boolean
	if surfaceGuiSet[p.surfaceGui] then
		return false
	end

	local category = getCategoryForFace(p.surfaceGui, p.slot)
	if not category then
		warnOnce("slot:" .. p.slot, ("No monthly leaderboard category configured for slot %d"):format(p.slot))
		return false
	end

	local normalizedChild = findNormalizedChild(p.surfaceGui, "ImageLabel")
	local v = {
		surfaceGui = p.surfaceGui,
		placeholder = if normalizedChild and normalizedChild:IsA("ImageLabel") then normalizedChild else nil,
		placeholderVisible =
			if normalizedChild and normalizedChild:IsA("ImageLabel") then normalizedChild.Visible else nil,
		zIndexBehavior = p.surfaceGui.ZIndexBehavior,
	}
	list[#list + 1] = v

	if v.placeholder then
		v.placeholder.Visible = false
	else
		warnOnce(
			"placeholder:" .. p.surfaceGui:GetFullName(),
			"Surface has no ImageLabel placeholder:",
			p.surfaceGui:GetFullName()
		)
	end
	p.surfaceGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	surfaceGuiSet[p.surfaceGui] = true

	buildPanel(scope, p.surfaceGui, category, dict[category.Key])
	return true
end

local function disconnectConnection(connection) -- 6 equivalent calls inferred from this helper
	if connection then
		connection:Disconnect()
	end
end

local function watchMap(normalizedChild)
	if lastNormalizedChild == normalizedChild then
		return
	end

	disconnectConnection(descendantAddedConnection) -- inferred equivalent call
	disconnectConnection(descendantRemovingConnection) -- inferred equivalent call
	descendantAddedConnection = nil
	descendantRemovingConnection = nil
	lastNormalizedChild = normalizedChild
	if not normalizedChild then
		return
	end

	descendantAddedConnection = normalizedChild.DescendantAdded:Connect(function()
		fn()
	end)
	descendantRemovingConnection = normalizedChild.DescendantRemoving:Connect(function()
		fn()
	end)
end

local function mountAvailableFaces()
	if not debounce then
		return 0
	end

	local normalizedChild = findNormalizedChild(Workspace, "Map")
	watchMap(normalizedChild)

	local count = 0
	for _, v in ipairs(discoverFaces()) do
		if mountFace(v) then
			count += 1
		end
	end
	if #list == 0 then
		warnOnce("no-faces", "No monthly leaderboard SurfaceGuis were mounted")
	end
	return count
end

fn = function()
	if debounce2 then
		return
	end
	debounce2 = true
	task.defer(function()
		debounce2 = false
		if debounce then
			mountAvailableFaces()
		end
	end)
end

local function checkForRollover() -- 3 equivalent calls inferred from this helper
	local currentNextResetAt2 = currentNextResetAt
	if type(currentNextResetAt2) ~= "number" or currentNextResetAt2 <= 0 then
		return
	end

	local timeLeft = math.max(0, math.floor(currentNextResetAt2 - Workspace:GetServerTimeNow()))
	if timeLeft <= 0 and lastNextResetAt ~= currentNextResetAt2 then
		lastNextResetAt = currentNextResetAt2
		callback()
	end
end

local function applyPayload(data)
	if type(data) ~= "table" or type(data.boards) ~= "table" then
		warn("[LobbyMonthlyBoardsController] Monthly leaderboard response was malformed")
		return
	end

	local boards = {}
	for _, board in ipairs(data.boards) do
		if type(board) == "table" and type(board.key) == "string" then
			boards[board.key] = board
		end
	end

	for _, category in ipairs(MonthlyLeaderboardConfig.CATEGORIES) do
		local board = boards[category.Key] or {}
		dict[category.Key]:set({
			key = category.Key,
			title = type(board.title) == "string" and board.title or category.Title,
			isFinal = board.isFinal == true,
			label = type(board.label) == "string" and board.label or tostring(data.periodLabel or "CURRENT MONTH"),
			entries = type(board.entries) == "table" and board.entries or {},
			loaded = true,
		})
	end

	local nextResetAt = tonumber(data.nextResetAt) or 0
	currentNextResetAt = nextResetAt
	if Workspace:GetServerTimeNow() < nextResetAt then
		lastNextResetAt = 0
	end
	checkForRollover() -- inferred equivalent call
end

callback = function()
	if not debounce then
		return
	end
	if flag then
		flag2 = true
		return
	end

	flag = true
	local thisCount = count
	GetMonthlyLeaderboards:Call({}):After(function(flag3, data)
		if thisCount ~= count or not debounce then
			return
		end

		flag = false
		if flag3 then
			applyPayload(data)
		else
			warn("[LobbyMonthlyBoardsController] Monthly leaderboard fetch failed:", data)
		end

		if flag2 then
			flag2 = false
			task.defer(callback)
		end
	end)
end

function LobbyMonthlyBoardsController.Init(): boolean
	if debounce then
		return true
	end
	debounce = true
	count += 1
	local thisCount = count

	scope = Fusion.scoped(Fusion, fusion_utils)
	currentNextResetAt = 0
	for _, category in ipairs(MonthlyLeaderboardConfig.CATEGORIES) do
		dict[category.Key] = scope:Value({
			key = category.Key,
			title = category.Title,
			isFinal = false,
			label = "CURRENT MONTH",
			entries = {},
			loaded = false,
		})
	end

	childAddedConnection = Workspace.ChildAdded:Connect(function(child)
		if normalizeName(child.Name) == "map" then -- inferred equivalent call
			fn()
		end
	end)
	childRemovedConnection = Workspace.ChildRemoved:Connect(function(child)
		if normalizeName(child.Name) == "map" then -- inferred equivalent call
			fn()
		end
	end)
	mountAvailableFaces()

	callback()
	checkForRollover() -- inferred equivalent call

	task.spawn(function()
		task.wait(30)
		if debounce and count == thisCount then
			callback()
		end
		while debounce and count == thisCount do
			task.wait(300)
			if debounce and count == thisCount then
				callback()
			end
		end
	end)

	task.spawn(function()
		while debounce and count == thisCount do
			checkForRollover() -- inferred equivalent call
			task.wait(60)
		end
	end)

	return true
end

function LobbyMonthlyBoardsController.Destroy()
	if not debounce then
		return
	end
	debounce = false
	count += 1
	flag = false
	flag2 = false
	lastNextResetAt = 0
	debounce2 = false
	disconnectConnection(childAddedConnection) -- inferred equivalent call
	disconnectConnection(childRemovedConnection) -- inferred equivalent call
	disconnectConnection(descendantAddedConnection) -- inferred equivalent call
	disconnectConnection(descendantRemovingConnection) -- inferred equivalent call
	childAddedConnection = nil
	childRemovedConnection = nil
	descendantAddedConnection = nil
	descendantRemovingConnection = nil
	lastNormalizedChild = nil

	if scope then
		scope:doCleanup()
		scope = nil
	end

	for _, item in ipairs(list) do
		local surfaceGui = item.surfaceGui
		if surfaceGui and surfaceGui.Parent then
			surfaceGui.ZIndexBehavior = item.zIndexBehavior
		end
		local placeholder = item.placeholder
		if placeholder and placeholder.Parent then
			placeholder.Visible = item.placeholderVisible
		end
	end

	table.clear(dict)
	table.clear(list)
	table.clear(surfaceGuiSet)
	table.clear(set)
	currentNextResetAt = 0
end

return LobbyMonthlyBoardsController