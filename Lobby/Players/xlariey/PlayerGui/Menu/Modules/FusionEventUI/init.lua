local FusionEventUI = {}

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")

local parent = script.Parent.Parent
local resources = parent:WaitForChild("Resources")

local Fusion = require(ReplicatedStorage.Packages.Fusion)
local scope = Fusion.scoped(Fusion)

local function fn(...)
	return scope:New(...)
end
local children = scope.Children
local onEvent = scope.OnEvent
local onChange = scope.OnChange
local out = scope.Out
local ref = scope.Ref
local function fn2(...)
	return scope:Value(...)
end
local observer = scope.Observer
local function fn3(fn4) -- 3 equivalent calls inferred from this helper
	return scope:Computed(fn4)
end
local forPairs = scope.ForPairs
local spring = scope.Spring
local use = scope.use
local peek = scope.peek

local common = ReplicatedStorage.common
local ItemData = require(common.ItemData)
local EventData = require(ReplicatedStorage.common:WaitForChild("ZS_Shared"):WaitForChild("EventData"))

local EventSection, EventTemplates, UIStyles, v

local function loadModules()
	if not UIStyles then
		UIStyles = require("@self/UIStyles")
	end
	if not EventSection then
		EventSection = require("@self/EventSection")
	end
	if not EventTemplates then
		EventTemplates = require("@self/EventTemplates")
	end
	if not v then
		local success, result = pcall(function()
			return require("./FusionShop/CurrencyHandler")
		end)
		if success then
			v = result
		end
	end
	if EventTemplates and EventTemplates.SetActiveEvent then
		local currentEvent = peek(currentEvent)
		if currentEvent then
			EventTemplates.SetActiveEvent(currentEvent)
		end
	end
end

local state = fn2(false)
local state2 = fn2(nil)
local currentParent
local LocalPlayer = Players.LocalPlayer
local currentPlayerData

local activeEventIds = EventData.GetActiveEventIds()
local activeEvent = activeEventIds[1]
if activeEvent then
	state2:set(activeEvent)
end

local function isMobile() -- 13 equivalent calls inferred from this helper
	return UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled
end

local function getMobileConfig()
	if isMobile() then -- inferred equivalent call
		return {
			EventContainerSize = UDim2.new(0.99, 0, 0.75, 0),
			EventContainerPosition = UDim2.new(0.5, 0, 0.15, 0),
			HeaderHeight = 25,
			TitleTextSize = 18,
			CurrencyTextSize = 24,
			SectionHeaderHeight = 50,
			EventTimerTextSize = 16,
			BottomContainerHeight = 40,
		}
	end
	return {
		EventContainerSize = UDim2.new(0.71, 0, 0.8, 0),
		EventContainerPosition = UDim2.new(0.5, 0, 0, 90),
		HeaderHeight = 60,
		TitleTextSize = 32,
		CurrencyTextSize = 28,
		SectionHeaderHeight = 70,
		EventTimerTextSize = 24,
		BottomContainerHeight = 60,
	}
end

local function getOldShopFunctions() -- 3 equivalent calls inferred from this helper
	if FusionEventUI._oldShopFunctions then
		return FusionEventUI._oldShopFunctions
	end

	if _G.OldShopFunctions then
		return _G.OldShopFunctions
	end

	return nil
end

function FusionEventUI.SetActiveEvent(activeEvent)
	if activeEvent == nil then
		state2:set(nil)
		return
	end

	if not EventData.GetEvent(activeEvent) then
		warn(string.format("[FusionEventUI] Attempted to activate unknown event '%s'", tostring(activeEvent)))
		return
	end

	loadModules()
	if EventTemplates and EventTemplates.SetActiveEvent then
		EventTemplates.SetActiveEvent(activeEvent)
	end

	state2:set(activeEvent)
end

if activeEvent then
	FusionEventUI.SetActiveEvent(activeEvent)
end

function FusionEventUI.GetActiveEvent()
	return peek(state2)
end

function FusionEventUI.GetActiveEventConfig()
	local currentState = peek(state2)
	if not currentState then
		return nil
	end
	return EventData.GetEvent(currentState)
end

function FusionEventUI.IsOpen()
	return peek(state)
end

function FusionEventUI.OpenEventUI()
	if _G.MenuDebounce == true then return end

	if not peek(state2) then
		local activeEventIds = EventData.GetActiveEventIds()
		if activeEventIds[1] then
			FusionEventUI.SetActiveEvent(activeEventIds[1])
		end
	end

	local success, result = pcall(function()
		return require("./ShopRouter")
	end)
	if success and result and result.IsOpen() then
		result.CloseShop(false)
	end

	_G.MenuDebounce = true
	state:set(true)

	task.wait(0.1)
	_G.MenuDebounce = false
end

function FusionEventUI.CloseEventUI(p)
	if _G.MenuDebounce == true then return end

	_G.MenuDebounce = true
	state:set(false)

	if p ~= false then
		task.wait(0.1)
		local oldShopFunctions = getOldShopFunctions() -- inferred equivalent call
		if oldShopFunctions and oldShopFunctions.mainMenu then
			oldShopFunctions.mainMenu:Open()
		end
	end

	task.wait(0.1)
	_G.MenuDebounce = false
end

function FusionEventUI.CreateEventUI()
	loadModules()

	local mobileConfig = getMobileConfig()

	local eventUI = fn("Frame")({
		Name = "FusionEventUI",
		Size = UDim2.new(1, 0, 1, 0),
		Position = UDim2.new(0, 0, 0, 0),
		BackgroundTransparency = 1,
		ZIndex = 1,
		Visible = fn3(function(callback) -- inferred equivalent call
			return callback(state)
		end),

		[children] = {
			fn("Frame")({
				Name = "MainLayout",
				Size = UDim2.new(1, 0, 1, 0),
				BackgroundTransparency = 1,
				ZIndex = 1,

				[children] = {
					fn("UIListLayout")({
						SortOrder = Enum.SortOrder.LayoutOrder,
						FillDirection = Enum.FillDirection.Vertical,
						HorizontalAlignment = Enum.HorizontalAlignment.Center,
						Padding = UDim.new(0, if isMobile() then 5 else 10), -- inferred equivalent call
					}),

					fn("Frame")({
						Name = "HeaderContainer",
						Size = UDim2.new(if isMobile() then 0.99 else 0.71, 0, 0, mobileConfig.HeaderHeight), -- inferred equivalent call
						BackgroundTransparency = 1,
						LayoutOrder = 1,
						ZIndex = 3,

						[children] = { FusionEventUI.CreateHeader() },
					}),

					fn("ImageLabel")({
						Name = "EventContainer",
						Size = mobileConfig.EventContainerSize,
						BackgroundTransparency = 1,
						Image = UIStyles and UIStyles.Images and UIStyles.Images.FrameFill or "rbxassetid://2851927369",
						ImageColor3 = UIStyles and UIStyles.Colors and UIStyles.Colors.FrameFill
							or Color3.fromRGB(16, 32, 45),
						ScaleType = Enum.ScaleType.Slice,
						SliceCenter = UIStyles
							and UIStyles.SliceSettings
							and UIStyles.SliceSettings.Button
							and UIStyles.SliceSettings.Button.SliceCenter
							or Rect.new(10, 10, 10, 10),
						LayoutOrder = 2,
						ZIndex = 2,

						[children] = { FusionEventUI.CreateMainContent() },
					}),

					fn("Frame")({
						Name = "BottomContainer",
						Size = UDim2.new(0.71, 0, 0, mobileConfig.BottomContainerHeight),
						BackgroundTransparency = 1,
						LayoutOrder = 3,
						ZIndex = 5,

						[children] = { FusionEventUI.CreateBottomButtons() },
					}),
				},
			}),
		},
	})

	return eventUI
end

function FusionEventUI.CreateHeader()
	loadModules()

	local mobileConfig = getMobileConfig()

	return fn("Frame")({
		Name = "Header",
		Size = UDim2.new(1, 0, 1, 0),
		BackgroundTransparency = 1,
		ZIndex = 4,

		[children] = {
			fn("TextLabel")({
				Name = "Title",
				Size = UDim2.new(0, 200, 1, 0),
				Position = UDim2.new(0, 0, 0, 0),
				BackgroundTransparency = 1,
				Text = fn3(function() -- inferred equivalent call
					return "EVENT"
				end),
				TextColor3 = UIStyles and UIStyles.Colors and UIStyles.Colors.TextHeader
					or Color3.fromRGB(198, 236, 240),
				TextSize = mobileConfig.TitleTextSize,
				Font = UIStyles and UIStyles.Fonts and UIStyles.Fonts.Title or Enum.Font.SourceSansBold,
				TextXAlignment = Enum.TextXAlignment.Left,
				ZIndex = 5,
			}),

			FusionEventUI.CreateCurrencyDisplay(),
		},
	})
end

function FusionEventUI.CreateMainContent()
	return fn("ScrollingFrame")({
		Name = "MainContent",
		Size = UDim2.new(1, -20, 1, -20),
		Position = UDim2.new(0, 10, 0, 10),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ScrollBarThickness = if isMobile() then 8 else 12, -- inferred equivalent call
		ScrollBarImageColor3 = UIStyles and UIStyles.Colors and UIStyles.Colors.ScrollBar or Color3.fromRGB(81, 81, 81),
		ScrollBarImageTransparency = 0.3,
		CanvasSize = UDim2.new(0, 0, 0, 0),
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
		ScrollingDirection = Enum.ScrollingDirection.Y,
		ZIndex = 3,

		[children] = {
			fn("UIPadding")({
				PaddingTop = UDim.new(0, 0),
				PaddingBottom = UDim.new(0, if isMobile() then 20 else 30), -- inferred equivalent call
				PaddingLeft = UDim.new(0, 0),
				PaddingRight = UDim.new(0, 0),
			}),

			fn("UIListLayout")({
				Name = "MainLayout",
				SortOrder = Enum.SortOrder.LayoutOrder,
				HorizontalAlignment = Enum.HorizontalAlignment.Center,
				VerticalAlignment = Enum.VerticalAlignment.Top,
				Padding = UDim.new(0, if isMobile() then 15 else 20), -- inferred equivalent call
			}),

			fn3(function(callback)
				local result = callback(state2)
				if result then
					local success, result2 = pcall(function()
						return require(script.Events[result])
					end)

					if success and result2 and result2.CreateContent then
						return result2.CreateContent()
					end
					warn("FusionEventUI: Failed to load event module:", result)
					return fn("TextLabel")({
						Name = "ErrorLabel",
						Size = UDim2.new(1, 0, 0, 200),
						BackgroundTransparency = 1,
						Text = "Failed to load event: " .. result,
						TextColor3 = Color3.fromRGB(255, 100, 100),
						TextSize = 18,
						Font = Enum.Font.SourceSans,
						TextXAlignment = Enum.TextXAlignment.Center,
						TextYAlignment = Enum.TextYAlignment.Center,
						LayoutOrder = 1,
					})
				end

				return fn("TextLabel")({
					Name = "NoEventLabel",
					Size = UDim2.new(1, 0, 0, 200),
					BackgroundTransparency = 1,
					Text = "No active event",
					TextColor3 = Color3.fromRGB(150, 150, 150),
					TextSize = 24,
					Font = Enum.Font.SourceSans,
					TextXAlignment = Enum.TextXAlignment.Center,
					TextYAlignment = Enum.TextYAlignment.Center,
					LayoutOrder = 1,
				})
			end),
		},
	})
end

function FusionEventUI.CreateCurrencyDisplay()
	loadModules()

	return fn("Frame")({
		Name = "CurrencyDisplay",
		Size = UDim2.new(0, 200, 1, 0),
		Position = UDim2.new(1, -220, 0, 0),
		AnchorPoint = Vector2.new(0, 0),
		BackgroundTransparency = 1,
		ZIndex = 4,

		[children] = {
			fn("TextLabel")({
				Name = "ZBucksDisplay",
				Size = UDim2.new(1, if isMobile() then -16 else -30, 1, 0), -- inferred equivalent call
				Position = UDim2.new(0, 0, 0, 0),
				BackgroundTransparency = 1,
				Text = fn3(function(callback) -- inferred equivalent call
					loadModules()
					local v = 0

					if EventTemplates and EventTemplates.GetReactiveZBucks then
						v = callback(EventTemplates.GetReactiveZBucks())
					elseif currentPlayerData then
						if currentPlayerData.Progression and currentPlayerData.Progression.ZBucks then
							v = currentPlayerData.Progression.ZBucks
						elseif currentPlayerData.ZBucks then
							v = currentPlayerData.ZBucks
						end
					end

					local function formatNumber(value)
						local text = tostring(value)
						local text2 = ""
						local len = #text
						for i = 1, len do
							local char = text:sub(i, i)
							text2 ..= char
							local difference = len - i
							if difference > 0 and difference % 3 == 0 then
								text2 ..= ","
							end
						end
						return text2
					end

					return formatNumber(v) .. " Z$"
				end),
				TextColor3 = UIStyles and UIStyles.Colors and UIStyles.Colors.ZBucksTitle
					or Color3.fromRGB(150, 255, 134),
				TextSize = getMobileConfig().CurrencyTextSize,
				Font = UIStyles and UIStyles.Fonts and UIStyles.Fonts.Title or Enum.Font.SourceSansBold,
				TextXAlignment = Enum.TextXAlignment.Right,
				ZIndex = 5,
			}),

			fn("Frame")({
				Name = "PlusButton",
				Size = UDim2.new(0, if isMobile() then 14 else 28, 0, if isMobile() then 14 else 28), -- inferred equivalent call
				Position = UDim2.new(1, if isMobile() then -16 else -28, 0.5, if isMobile() then -7 else -14), -- inferred equivalent call
				BackgroundTransparency = 1,
				ZIndex = 5,

				[children] = {
					fn("UIStroke")({
						Color = UIStyles and UIStyles.Colors and UIStyles.Colors.ZBucksTitle
							or Color3.fromRGB(150, 255, 134),
						Thickness = 2,
					}),

					fn("UICorner")({ CornerRadius = UDim.new(0, 4) }),

					fn("TextButton")({
						Name = "PlusButtonArea",
						Size = UDim2.new(1, 0, 1, 0),
						BackgroundTransparency = 1,
						Text = "+",
						TextColor3 = UIStyles and UIStyles.Colors and UIStyles.Colors.ZBucksTitle
							or Color3.fromRGB(150, 255, 134),
						TextSize = if isMobile() then 10 else 16, -- inferred equivalent call
						Font = UIStyles and UIStyles.Fonts and UIStyles.Fonts.Button or Enum.Font.SourceSansBold,
						ZIndex = 6,

						[onEvent("MouseButton1Click")] = function()
							if _G.MenuDebounce == true then
								return
							end
							if _G.PromptActive == true then
								return
							end

							if resources and resources:FindFirstChild("button") then
								resources.button:Play()
							end

							print("FusionEventUI: + button clicked, transitioning to FusionShop")

							FusionEventUI.CloseEventUI(false)

							task.wait(0.1)

							local flag = false
							local ShopRouter

							pcall(function()
								ShopRouter = require("./ShopRouter")
								print("FusionEventUI: Successfully required FusionShop directly")
							end)

							if ShopRouter then
								print(
									"FusionEventUI: Opening FusionShop with current ZBucks:",
									currentPlayerData
										and currentPlayerData.Progression
										and currentPlayerData.Progression.ZBucks
										or "unknown"
								)

								if currentPlayerData then
									print("FusionEventUI: Updating FusionShop with fresh data")
									ShopRouter.UpdatePlayerData(currentPlayerData)

									if currentPlayerData.Progression and currentPlayerData.Progression.ZBucks then
										print(
											"FusionEventUI: Explicitly updating ZBucks display:",
											currentPlayerData.Progression.ZBucks
										)
										ShopRouter.UpdateZBucks(currentPlayerData.Progression.ZBucks)
									end

									task.wait(0.05)
								end

								ShopRouter.OpenShop()

								task.wait(0.3)
								if ShopRouter.ScrollToSection then
									print("FusionEventUI: Scrolling directly to ZBucks section")
									ShopRouter.ScrollToSection("ZBucks")
								else
									print("FusionEventUI: ScrollToSection method not found")
								end
								flag = true
							else
								print("FusionEventUI: Could not require FusionShop directly, trying old shop functions")
								local oldShopFunctions = getOldShopFunctions() -- inferred equivalent call
								if oldShopFunctions and oldShopFunctions.FusionShop then
									print("FusionEventUI: Using old shop functions method")

									if currentPlayerData then
										print("FusionEventUI: Updating old FusionShop with fresh data")
										oldShopFunctions.FusionShop.UpdatePlayerData(currentPlayerData)

										if currentPlayerData.Progression and currentPlayerData.Progression.ZBucks then
											print(
												"FusionEventUI: Explicitly updating ZBucks display via old functions:",
												currentPlayerData.Progression.ZBucks
											)
											if oldShopFunctions.FusionShop.UpdateZBucks then
												oldShopFunctions.FusionShop.UpdateZBucks(currentPlayerData.Progression.ZBucks)
											end
										end

										task.wait(0.05)
									end

									oldShopFunctions.FusionShop.OpenShop()

									task.wait(0.3)
									if oldShopFunctions.FusionShop.ScrollToSection then
										print("FusionEventUI: Scrolling directly to ZBucks section via old shop functions")
										oldShopFunctions.FusionShop.ScrollToSection("ZBucks")
									else
										print("FusionEventUI: ScrollToSection method not found in old shop functions")
									end
									flag = true
								else
									print("FusionEventUI: Old shop functions not available")
								end
							end

							if not flag then
								warn("FusionEventUI: Could not access FusionShop to open ZBucks section")
							end
						end,
					}),
				},
			}),
		},
	})
end

function FusionEventUI.CreateBottomButtons()
	loadModules()

	getMobileConfig()
	local mobile = isMobile() -- inferred equivalent call
	local xOffset = if mobile then 90 else 120
	local yOffset = if mobile then 32 else 40
	return fn("Frame")({
		Name = "BottomButtons",
		Size = UDim2.new(1, 0, 1, 0),
		BackgroundTransparency = 1,
		ZIndex = 5,

		[children] = {
			fn("UIPadding")({
				PaddingTop = UDim.new(0, 5),
				PaddingBottom = UDim.new(0, 5),
				PaddingLeft = UDim.new(0, 10),
				PaddingRight = UDim.new(0, 10),
			}),

			fn("ImageLabel")({
				Name = "MainMenuButton",
				Size = UDim2.new(0, xOffset, 0, yOffset),
				Position = UDim2.new(0.5, 0, 0.5, 0),
				AnchorPoint = Vector2.new(0.5, 0.5),
				BackgroundTransparency = 1,
				Image = "rbxassetid://2851926732",
				ImageColor3 = Color3.fromRGB(255, 73, 73),
				ScaleType = Enum.ScaleType.Slice,
				SliceCenter = Rect.new(10, 10, 10, 10),
				ZIndex = 5,

				[children] = {
					fn("ImageLabel")({
						Name = "Fill",
						Size = UDim2.new(1, -8, 1, -8),
						Position = UDim2.new(0.5, 0, 0.5, 0),
						AnchorPoint = Vector2.new(0.5, 0.5),
						BackgroundTransparency = 1,
						Image = "rbxassetid://2851928361",
						ImageColor3 = Color3.fromRGB(49, 49, 49),
						ScaleType = Enum.ScaleType.Slice,
						SliceCenter = Rect.new(7, 7, 7, 7),
						ZIndex = 5,
					}),

					fn("TextButton")({
						Name = "MainMenuArea",
						Size = UDim2.new(0.9, 0, 0.8, 0),
						Position = UDim2.new(0.5, 0, 0.5, 0),
						AnchorPoint = Vector2.new(0.5, 0.5),
						BackgroundTransparency = 1,
						Text = "MAIN MENU",
						TextColor3 = Color3.fromRGB(255, 73, 73),
						TextScaled = true,
						Font = Enum.Font.SourceSansBold,
						ZIndex = 6,

						[onEvent("MouseButton1Click")] = function()
							if _G.MenuDebounce == true then
								return
							end

							if _G.PromptActive == true then
								return
							end

							if _G.CrateOpening == true then
								return
							end

							if resources and resources:FindFirstChild("button") then
								resources.button:Play()
							end
							FusionEventUI.CloseEventUI()
							task.wait(0.1)
							local oldShopFunctions = getOldShopFunctions() -- inferred equivalent call
							if oldShopFunctions and oldShopFunctions.mainMenu then
								oldShopFunctions.mainMenu:Open()
							else
								warn("FusionEventUI: Main menu not available")
							end
						end,
					}),
				},
			}),
		},
	})
end

function FusionEventUI.LoadEventModule(key)
	local success, result = pcall(function()
		return require(script.Events[key])
	end)

	if success then
		return result
	end
	warn("FusionEventUI: Failed to load event module '" .. key .. "': " .. tostring(result))
	return nil
end

function FusionEventUI.Initialize(parent)
	currentParent = parent

	local eventUI = FusionEventUI.CreateEventUI()
	eventUI.Parent = parent

	if _G.OldShopFunctions then
		FusionEventUI._oldShopFunctions = _G.OldShopFunctions
	end

	local ReplicatedStorage = game:GetService("ReplicatedStorage")
	local remotes = ReplicatedStorage:FindFirstChild("Remotes")
	if remotes then
		local net = remotes:FindFirstChild("Net")
		if net then
			net.OnClientEvent:Connect(function(kind, ...)
				if kind == "UpdateStats" or kind == "UpdateAwards" or kind == "UpdateUniqueAwards" then
					local EventTemplates = require("@self/EventTemplates")
					if EventTemplates.UpdateRewardProgress then
						task.wait(0.1)
						EventTemplates.UpdateRewardProgress()
					end
				end
			end)
		end
	end
end

function FusionEventUI.SetOldShopFunctions(oldShopFunctions)
	FusionEventUI._oldShopFunctions = oldShopFunctions
end

function FusionEventUI.UpdatePlayerData(playerData)
	currentPlayerData = playerData

	local EventTemplates = require("@self/EventTemplates")
	if EventTemplates.SetPlayerData then
		EventTemplates.SetPlayerData(playerData)
	end

	if EventTemplates.UpdateRewardProgress then
		EventTemplates.UpdateRewardProgress()
	end
end

function FusionEventUI.Cleanup()
	if scope then
		scope:doCleanup()
	end
end

return FusionEventUI