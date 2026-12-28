local EventTemplates = {}

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local common = ReplicatedStorage.common
local EventData = require(ReplicatedStorage.common:WaitForChild("ZS_Shared"):WaitForChild("EventData"))

local parent = script.Parent.Parent.Parent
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
local function fn3(fn4) -- 8 equivalent calls inferred from this helper
	return scope:Computed(fn4)
end
local forPairs = scope.ForPairs
local use = scope.use
local peek = scope.peek

local data
local playerData = fn2({})
local lastActiveEventId
local dataStoreKey

local reactiveZBucks = fn2(0)

local function formatNumberWithCommas(price)
	local text = tostring(price)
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

local fusionShop
local fusionShopItemTemplates
local itemDataModule

local function getItemDataModule() -- 3 equivalent calls inferred from this helper
	if not itemDataModule then
		local success, result = pcall(function()
			return require(common.ItemData)
		end)
		if success then
			itemDataModule = result
		else
			warn("EventTemplates: Failed to require ItemData:", result)
		end
	end
	return itemDataModule
end

local wepConfigModule
local function getWepConfigModule() -- 1 equivalent call inferred from this helper
	if not wepConfigModule then
		local success, result = pcall(function()
			return require(common.WepConfig)
		end)
		if success then
			wepConfigModule = result
		else
			warn("EventTemplates: Failed to require WepConfig:", result)
		end
	end
	return wepConfigModule
end

local function getFusionShop() -- 3 equivalent calls inferred from this helper
	if not fusionShop then
		local success, result = pcall(function()
			return require("../ShopRouter")
		end)
		if success then
			fusionShop = result
		else
			warn("EventTemplates: Failed to require FusionShop:", result)
		end
	end
	return fusionShop
end

local function getFusionShopItemTemplates() -- 1 equivalent call inferred from this helper
	if not fusionShopItemTemplates then
		local success, result = pcall(function()
			return require("../FusionShop/ItemTemplates")
		end)
		if success then
			fusionShopItemTemplates = result
		else
			warn("EventTemplates: Failed to require FusionShop.ItemTemplates:", result)
		end
	end
	return fusionShopItemTemplates
end

local function getItemData(key) -- 8 equivalent calls inferred from this helper
	local itemDataModule = getItemDataModule() -- inferred equivalent call
	return itemDataModule and itemDataModule.List and itemDataModule.List[key] or nil
end

local function getItemImage(p)
	local itemData = getItemData(p) -- inferred equivalent call
	return itemData and itemData.Image or "rbxassetid://4175209485"
end

local function getItemPrice(p)
	local itemData = getItemData(p) -- inferred equivalent call
	return itemData and itemData.Price or 0
end

local function getItemName(p)
	local itemData = getItemData(p) -- inferred equivalent call
	return itemData and itemData.Name or p
end

local function populateEventViewport(viewportFrame, p)
	if not viewportFrame or not viewportFrame:IsA("ViewportFrame") then
		warn("EventTemplates: Invalid viewport frame")
		return
	end

	if not p or not p.ItemId then
		warn("EventTemplates: Invalid item data")
		return
	end

	viewportFrame:ClearAllChildren()
	local itemDataModule = getItemDataModule() -- inferred equivalent call
	if not itemDataModule or not itemDataModule.List then
		warn("EventTemplates: ItemData or ItemData.List not available")
		return
	end

	local item = itemDataModule.List[p.ItemId]

	if not item then
		warn("EventTemplates: Item not found:", p.ItemId)
		return
	end

	local eventViewportCamera = Instance.new("Camera")
	eventViewportCamera.Name = "EventViewportCamera"
	eventViewportCamera.Parent = viewportFrame
	viewportFrame.CurrentCamera = eventViewportCamera

	local function cleanWeaponModel(placeholder)
		for _, child in ipairs(placeholder:GetChildren()) do
			if
				child.Name ~= "KeyParts"
				and child.Name ~= "Weapon"
				and child.Name ~= "Attachments"
				and child.Name ~= "GlobalParts"
				and child.Name ~= "Animations"
			then
				child:Destroy()
			end
		end
		local keyParts = placeholder:FindFirstChild("KeyParts")
		if keyParts then
			for _, child in ipairs(keyParts:GetChildren()) do
				if child.Name == "Mag2" then
					child:Destroy()
				end
			end
			local viewCenter = keyParts:FindFirstChild("ViewCenter")
			if viewCenter then
				placeholder.PrimaryPart = viewCenter
			end
		end
	end

	local function tryLoadWeaponViewmodel()
		local wepConfigModule = getWepConfigModule() -- inferred equivalent call
		if not wepConfigModule then
			return nil, "WepConfig unavailable"
		end

		local set = {}
		local v

		local function attempt(p) -- 2 equivalent calls inferred from this helper
			if p == nil then
				return nil
			end
			local text = tostring(p)
			if text == "" or set[text] then
				return nil
			end
			set[text] = true
			local success, result = pcall(function()
				return wepConfigModule:StreamViewmodel(p):expect():Clone()
			end)
			if success and result then
				return result
			end
			v = result
			return nil
		end

		local function attemptIdentifier(item) -- 1 equivalent call inferred from this helper
			if item == nil then
				return nil
			end
			local result = attempt(item) -- inferred equivalent call
			if result then
				return result
			end
			local number = tonumber(item)
			if number then
				return attempt(number) -- inferred equivalent call
			end
			return nil
		end

		local list = {}
		table.insert(list, item.Name)
		table.insert(list, item.ItemId)
		if item.BaseWeaponId then
			table.insert(list, item.BaseWeaponId)
			local itemData = getItemData(item.BaseWeaponId) -- inferred equivalent call
			if itemData and itemData.Name then
				table.insert(list, itemData.Name)
			end
		end

		for _, item2 in ipairs(list) do
			local attemptIdentifier2 = attemptIdentifier(item2) -- inferred equivalent call
			if attemptIdentifier2 then
				return attemptIdentifier2, nil
			end
		end

		return nil, v or "Unknown model load failure"
	end

	local placeholder
	local part
	local v
	local itemId = tonumber(p.ItemId)
	if itemId and itemId < 4000 then
		local weaponViewmodel
		weaponViewmodel, v = tryLoadWeaponViewmodel()
		if weaponViewmodel then
			placeholder = weaponViewmodel:Clone()
			cleanWeaponModel(placeholder)
			local keyParts = placeholder:FindFirstChild("KeyParts")
			if keyParts then
				part = keyParts:FindFirstChild("ViewCenter") or keyParts:FindFirstChildWhichIsA("BasePart")
			end
		end
	else
		local outfits = ReplicatedStorage.common.SharedResources.Outfits
		placeholder = outfits[item.Name] and outfits[item.Name]:Clone()
		if placeholder then
			part = placeholder:FindFirstChild("HumanoidRootPart")
		end
	end

	if
		placeholder
		and part
		and placeholder:IsA("Model")
		and part:IsA("BasePart")
		and (not placeholder.PrimaryPart or placeholder.PrimaryPart ~= part)
	then
		placeholder.PrimaryPart = part
	end

	if not placeholder then
		warn(string.format(
			"EventTemplates: Failed to load model for %s (%s): %s",
			tostring(p.ItemId),
			tostring(item.Name),
			v or "Failed to load outfit model"
		))

		placeholder = Instance.new("Part")
		placeholder.Name = "Placeholder"
		placeholder.Size = Vector3.one
		placeholder.Material = Enum.Material.Neon
		placeholder.BrickColor = BrickColor.new("Hot pink")
		part = placeholder
	end

	placeholder.Parent = viewportFrame

	if placeholder:IsA("Model") and placeholder.PrimaryPart then
		local cframe = placeholder.PrimaryPart.CFrame
		local position = cframe.Position
		placeholder:SetPrimaryPartCFrame(CFrame.new(0, 0, 0) * (cframe - position))
	elseif placeholder:IsA("Part") then
		placeholder.CFrame = CFrame.new(0, 0, 0)
	end

	if not part and placeholder:IsA("Model") then
		local basePart = placeholder:FindFirstChildWhichIsA("BasePart", true)
		if basePart then
			if not placeholder.PrimaryPart then
				placeholder.PrimaryPart = basePart
			end
			part = basePart
		end
	end

	local v2 = part
		or placeholder:IsA("Model") and placeholder.PrimaryPart
		or placeholder:IsA("BasePart") and placeholder
		or nil

	if v2 then
		local cframe = CFrame.new(2, 0.3, 0)
		eventViewportCamera.CFrame = v2.CFrame:ToWorldSpace(cframe)

		eventViewportCamera.CFrame = CFrame.lookAt(eventViewportCamera.CFrame.Position, v2.Position)
	else
		eventViewportCamera.CFrame = CFrame.lookAt(
			Vector3.new(3.2, 2, 3.2),
			Vector3.zero
		)
	end

	eventViewportCamera.FieldOfView = 70
end

local function isMobile() -- 4 equivalent calls inferred from this helper
	return UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled
end

local UIStyles = require("./UIStyles")

local function getItemDescription(p)
	local itemData = getItemData(p) -- inferred equivalent call
	return itemData and itemData.Description or "No description available"
end

local function getItemRarity(p)
	local itemData = getItemData(p) -- inferred equivalent call
	return itemData and itemData.Rarity or "Stock"
end

function EventTemplates.CreatePurchaseableItem(data2, _)
	local itemDataModule = getItemDataModule() -- inferred equivalent call
	if not itemDataModule or not itemDataModule.List then
		warn("EventTemplates: ItemData.List is nil - ItemData structure might be different")
		if itemDataModule then
			local keys = {}
			for key, _ in pairs(itemDataModule) do
				table.insert(keys, key)
			end
			warn("EventTemplates: ItemData keys:", table.concat(keys, ", "))
		end
	end

	local itemData = getItemData(data2.ItemId) -- inferred equivalent call
	if not itemData then
		warn("EventTemplates: Item not found in ItemData:", data2.ItemId, "- Using fallback data")

		itemData = {
			Name = "Event Item " .. (data2.ItemId or "Unknown"),
			Description = "This is a placeholder event item while ItemData is being configured.",
			Image = "rbxassetid://4175209485",
			Price = 1000,
			Rarity = "Rare",
		}
	end

	local displayName = data2.DisplayName or itemData.Name or "Event Item " .. tostring(data2.ItemId or "Unknown")
	local description = data2.Description or itemData.Description or "No description available"
	local currency = data2.Currency or "ZBucks"
	local price = data2.Price or itemData.Price or 1000
	local v = currency == "ZBucks" and "Z$" or currency

	local v2 = {
		ItemId = data2.ItemId,
		Name = displayName,
		Description = description,
		Image = itemData.Image or "rbxassetid://4175209485",
		Price = price,
		Rarity = itemData.Rarity or "Stock",
		Type = "Featured",
		Currency = currency,
		DisableTimer = true,
		IsAvailable = true,

		ZBucksPrice = currency == "ZBucks" and price or nil,
		RobuxPrice = nil,
	}

	local rarity = v2 and v2.Rarity or "Stock"
	local rarityColor = itemDataModule and itemDataModule.RarityColors and itemDataModule.RarityColors[rarity] or {
		Back = Color3.fromRGB(40, 40, 40),
		Main = Color3.fromRGB(255, 73, 73),
	}

	local purchaseableItem = fn("Frame")({
		Name = "EventPurchaseableItem_" .. tostring(data2 and data2.ItemId or "Unknown"),
		Size = UDim2.new(1, 0, 1, 0),
		BackgroundColor3 = rarityColor and rarityColor.Back or Color3.fromRGB(40, 40, 40),
		BackgroundTransparency = 0.05,
		ZIndex = UIStyles and UIStyles.ZIndex and UIStyles.ZIndex.Content or 2,

		[children] = {
			fn("UICorner")({ CornerRadius = UDim.new(0, 12) }),
			fn("UIStroke")({
				Color = rarityColor and rarityColor.Main or Color3.fromRGB(255, 73, 73),
				Thickness = 4,
				Transparency = 0.1,
			}),

			fn("TextButton")({
				Name = "ClickArea",
				Size = UDim2.new(1, 0, 1, 0),
				BackgroundTransparency = 1,
				Text = "",
				ZIndex = UIStyles and UIStyles.ZIndex and UIStyles.ZIndex.Buttons or 3,

				[onEvent("MouseButton1Click")] = function()
					if resources and resources:FindFirstChild("button") then
						resources.button:Play()
					end
					local fusionShop = getFusionShop() -- inferred equivalent call
					if fusionShop then
						if fusionShop.UpdatePlayerData and data then
							fusionShop.UpdatePlayerData(data)
						end

						if fusionShop.HandleItemClick then
							fusionShop.HandleItemClick(v2)
						else
							warn("EventTemplates: FusionShop.HandleItemClick not available")
						end
					else
						warn("EventTemplates: FusionShop not available")
					end
				end,
			}),

			fn("TextLabel")({
				Name = "ItemName",
				Size = UDim2.new(1, -20, 0, 40),
				Position = UDim2.new(0, 10, 0, 10),
				BackgroundTransparency = 1,
				Text = displayName,
				TextColor3 = rarityColor and rarityColor.Main or Color3.fromRGB(255, 73, 73),
				TextSize = 20,
				Font = Enum.Font.GothamBold,
				TextWrapped = true,
				TextXAlignment = Enum.TextXAlignment.Left,
				ZIndex = UIStyles and UIStyles.ZIndex and UIStyles.ZIndex.Header or 4,
			}),

			fn("ViewportFrame")({
				Name = "Viewport",
				Size = UDim2.new(1, -20, 1, -140),
				Position = UDim2.new(0, 10, 0, 60),
				BackgroundTransparency = 1,
				ZIndex = UIStyles and UIStyles.ZIndex and UIStyles.ZIndex.Content or 2,

				[children] = {
					fn("UICorner")({ CornerRadius = UDim.new(0, 12) }),
				},
			}),

			fn("TextButton")({
				Name = "PurchaseButton",
				Position = UDim2.new(0.5, 0, 1, -50),
				Size = UDim2.new(0.9, 0, 0, 40),
				AnchorPoint = Vector2.new(0.5, 0),
				BackgroundColor3 = Color3.fromRGB(113, 194, 118),
				Text = formatNumberWithCommas(price) .. " " .. v,
				TextColor3 = Color3.fromRGB(255, 255, 255),
				TextScaled = true,
				Font = Enum.Font.SourceSansBold,
				ZIndex = UIStyles and UIStyles.ZIndex and UIStyles.ZIndex.Buttons or 5,

				[children] = {
					fn("UICorner")({ CornerRadius = UDim.new(0, 8) }),
				},

				[onEvent("MouseButton1Click")] = function()
					local success, result = pcall(function()
						return script.Parent.Parent.Parent.Parent
					end)
					if success and result then
						local resources = result:FindFirstChild("Resources")
						if resources and resources:FindFirstChild("button") then
							resources.button:Play()
						end
					end
					local fusionShop = getFusionShop() -- inferred equivalent call
					if fusionShop then
						if fusionShop.UpdatePlayerData and data then
							fusionShop.UpdatePlayerData(data)
						end

						if fusionShop.HandleItemClick then
							if v2 then
								fusionShop.HandleItemClick(v2)
							else
								warn("EventTemplates: enhancedItemData is nil in click handler")
							end
						else
							warn("EventTemplates: FusionShop.HandleItemClick not available")
						end
					else
						warn("EventTemplates: FusionShop not available")
					end
				end,
			}),
		},
	})

	task.defer(function()
		task.wait(0.1)

		local viewport = purchaseableItem:FindFirstChild("Viewport", true)
		local itemViewport = purchaseableItem:FindFirstChild("ItemViewport", true)

		if viewport and viewport:IsA("ViewportFrame") and v2 and v2.ItemId then
			local success, result = pcall(function()
				populateEventViewport(viewport, v2)
			end)
			if not success then
				warn("Failed to populate main viewport for", v2.Name, ":", result)
			end
		end

		if itemViewport and itemViewport:IsA("ViewportFrame") and v2 and v2.ItemId and v2.RewardType == "Item" then
			local success, result = pcall(function()
				populateEventViewport(itemViewport, v2)
			end)
			if not success then
				warn("Failed to populate item viewport for", v2.Name, ":", result)
			end
		end
	end)

	return purchaseableItem
end

function EventTemplates.CreateLimitedBundleItem(data2, _)
	local fusionShopItemTemplates = getFusionShopItemTemplates() -- inferred equivalent call
	if not fusionShopItemTemplates then
		warn("EventTemplates: FusionShop item templates unavailable for limited bundle render")
		return nil
	end

	local itemData = {
		ProductId = data2.ProductId,
		Name = data2.Name,
		Description = data2.Description,
		Price = data2.Price,
		Currency = data2.Currency or "Robux",
		Type = "Bundle",
		ImageId = data2.ImageId,
		Special = data2.Special,
		EndTimestamp = data2.EndTimestamp,
		IsDeveloperProduct = data2.IsDeveloperProduct,
		ProductType = data2.ProductType or data2.IsDeveloperProduct and "DeveloperProduct",
	}

	if data2.EndTimestamp then
		local remainingTime = math.max(data2.EndTimestamp - os.time(), 0)
		itemData.RemainingTime = remainingTime
		itemData.IsAvailable = remainingTime > 0
	end

	local function handlePurchase()
		local fusionShop = getFusionShop() -- inferred equivalent call
		if fusionShop then
			if fusionShop.UpdatePlayerData and data then
				fusionShop.UpdatePlayerData(data)
			end
			if fusionShop.HandleItemClick then
				fusionShop.HandleItemClick(itemData)
			end
		end
	end

	return fusionShopItemTemplates.CreateBundleItem({
		ItemData = itemData,
		PlayerData = playerData,
		OnClick = handlePurchase,
	})
end

local dict = {}

local function ensureEventProgressContainer()
	if not dataStoreKey then
		return nil
	end

	if not data then
		data = { Stats = { UniqueAwards = {} } }
	end

	data.Stats = data.Stats or {}
	data.Stats.UniqueAwards = data.Stats.UniqueAwards or {}

	if data.Stats.UniqueAwards[dataStoreKey] == nil and lastActiveEventId then
		data.Stats.UniqueAwards[dataStoreKey] = EventData.BuildDefaultAwardsForEvent(lastActiveEventId)
	end

	return data.Stats.UniqueAwards[dataStoreKey]
end

function EventTemplates.SetActiveEvent(activeEventId)
	if lastActiveEventId ~= activeEventId then
		for k in pairs(dict) do
			dict[k] = nil
		end
	end

	lastActiveEventId = activeEventId
	local event = activeEventId and EventData.GetEvent(activeEventId) or nil
	dataStoreKey = event and event.DataStoreKey or nil
	if dataStoreKey then
		ensureEventProgressContainer()
	end
	EventTemplates.UpdateRewardProgress()
end

local function getRewardProgress(key)
	local v = { count = 0, rewarded = false }

	if not dataStoreKey then
		return v
	end

	local eventProgressContainer = ensureEventProgressContainer()
	if not eventProgressContainer then
		return v
	end

	local entry = eventProgressContainer[key]
	if not entry then
		eventProgressContainer[key] = {
			count = 0,
			rewarded = false,
		}
		entry = eventProgressContainer[key]
	end

	return {
		count = entry.count or 0,
		rewarded = entry.rewarded or false,
	}
end

local function formatProgressText(p: number?, requiredCount): string
	return string.format("%d / %d", p or 0, requiredCount or 1)
end

function EventTemplates.UpdateRewardProgress()
	if not dataStoreKey then
		return
	end

	for k, v in pairs(dict) do
		local rewardProgress = getRewardProgress(k)

		v.progressValue:set(rewardProgress.count)
		v.isCompleted:set(rewardProgress.rewarded)
	end
end

function EventTemplates.TestRewardProgress(key, count, rewarded)
	local eventProgressContainer = ensureEventProgressContainer()
	if not eventProgressContainer then
		warn("EventTemplates: Cannot test reward progress without an active event")
		return
	end

	eventProgressContainer[key] = {
		count = count or 0,
		rewarded = rewarded or false,
	}

	EventTemplates.UpdateRewardProgress()
end

function EventTemplates.CreateRewardItem(data, _)
	local v

	if data and data.RewardType == "Item" then
		local itemData = getItemData(data.ItemId) -- inferred equivalent call
		if not itemData then
			warn("EventTemplates: Reward item not found in ItemData:", data.ItemId, "- Using fallback data")
			itemData = {
				Name = "Reward Item " .. (data.ItemId or "Unknown"),
				Description = "This is a placeholder reward item while ItemData is being configured.",
				Image = "rbxassetid://4175209485",
				Rarity = "Legendary",
			}
		end

		v = {
			ItemId = data.ItemId,
			Name = itemData.Name,
			Description = itemData.Description,
			Image = itemData.Image,
			Rarity = itemData.Rarity or "Stock",
			Type = data.Type,
			RewardId = data.RewardId,
			RewardType = data.RewardType,
			Requirement = data.Requirement,
		}
	elseif data and data.RewardType == "ZBucks" then
		v = {
			ItemId = nil,
			Name = "+" .. (data.RewardAmount or 0) .. " ZBucks",
			Description = "ZBucks currency reward",
			Image = nil,
			Rarity = "Currency",
			Type = data.Type,
			RewardId = data.RewardId,
			RewardType = data.RewardType,
			RewardAmount = data.RewardAmount,
			Requirement = data.Requirement,
		}
	elseif data and data.RewardType == "FreeCrate" then
		local rewardAmount = data.RewardAmount or 1
		local rewardCrateType = data.RewardCrateType or "Primary"
		v = {
			ItemId = nil,
			Name = string.format("%d Free %s Lootbox%s", rewardAmount, rewardCrateType, rewardAmount > 1 and "es" or ""),
			Description = "Free lootbox reward",
			Image = "rbxassetid://4905109077",
			Rarity = "Crate",
			Type = data.Type,
			RewardId = data.RewardId,
			RewardType = data.RewardType,
			RewardAmount = data.RewardAmount,
			RewardCrateType = data.RewardCrateType,
			Requirement = data.Requirement,
		}
	else
		local rewardType = data and data.RewardType or "Unknown"
		warn("EventTemplates: Unknown or missing reward type:", rewardType)
		v = {
			ItemId = data and data.ItemId,
			Name = data and data.Title or "Unknown Reward",
			Description = "Unknown reward type",
			Image = "rbxassetid://4175209485",
			Rarity = "Unknown",
			Type = data and data.Type,
			RewardId = data and data.RewardId,
			RewardType = rewardType,
			Requirement = data and data.Requirement,
		}
	end

	if not v.RewardType then
		v.RewardType = "Unknown"
		warn("EventTemplates: RewardType was nil, setting to Unknown")
	end

	local rewardId = data.RewardId
	local requiredCount = data.RequiredCount or 1

	local rewardProgress = getRewardProgress(rewardId)
	local progressValue = fn2(rewardProgress.count)
	local isCompleted = fn2(rewardProgress.rewarded)

	dict[rewardId] = {
		progressValue = progressValue,
		isCompleted = isCompleted,
		maxValue = requiredCount,
	}

	local rarity = v and v.RewardType == "Item" and v.Rarity or "Stock"
	local rarityColor = v
		and v.RewardType == "Item"
		and itemDataModule
		and itemDataModule.RarityColors
		and itemDataModule.RarityColors[rarity]
		or nil

	local rewardItem = fn("Frame")({
		Name = "RewardItem_" .. (v.Name or "Unknown"),
		Size = UDim2.new(1, -20, 0, 120),
		BackgroundColor3 = Color3.fromRGB(49, 49, 49),
		BackgroundTransparency = 0.05,
		ZIndex = UIStyles and UIStyles.ZIndex and UIStyles.ZIndex.Content and UIStyles.ZIndex.Content or 2,

		[children] = {
			fn("UICorner")({ CornerRadius = UDim.new(0, 12) }),
			fn("UIStroke")({
				Color = fn3(function(callback) -- inferred equivalent call
					return callback(isCompleted) and Color3.fromRGB(76, 175, 80) or Color3.fromRGB(128, 128, 128)
				end),
				Thickness = 2,
				Transparency = 0.3,
			}),

			v and v.RewardType == "ZBucks" and fn("Frame")({
				Name = "ZBucksDisplay",
				Size = UDim2.new(0, 120, 1, -20),
				Position = UDim2.new(0, 10, 0, 10),
				BackgroundTransparency = 1,
				ZIndex = UIStyles and UIStyles.ZIndex and UIStyles.ZIndex.Content and UIStyles.ZIndex.Content or 2,

				[children] = {
					fn("UICorner")({ CornerRadius = UDim.new(0, 8) }),

					fn("TextLabel")({
						Name = "ZBucksText",
						Size = UDim2.new(1, 0, 1, 0),
						Position = UDim2.new(0, 0, 0, 0),
						BackgroundColor3 = Color3.fromRGB(30, 30, 35),
						BackgroundTransparency = 0.3,
						Text = "+" .. (v.RewardAmount or 0) .. " Z$",
						TextColor3 = UIStyles and UIStyles.Colors and UIStyles.Colors.ZBucks and UIStyles.Colors.ZBucks
							or Color3.fromRGB(150, 255, 134),
						TextSize = 18,
						Font = Enum.Font.GothamBold,
						TextXAlignment = Enum.TextXAlignment.Center,
						TextYAlignment = Enum.TextYAlignment.Center,
						ZIndex = UIStyles
							and UIStyles.ZIndex
							and UIStyles.ZIndex.Content
							and UIStyles.ZIndex.Content + 1
							or 3,

						[children] = {
							fn("UICorner")({ CornerRadius = UDim.new(0, 8) }),
						},
					}),
				},
			}) or nil,

			v and v.RewardType == "FreeCrate" and fn("Frame")({
				Name = "CrateDisplay",
				Size = UDim2.new(0, 120, 1, -20),
				Position = UDim2.new(0, 10, 0, 10),
				BackgroundTransparency = 1,
				ZIndex = UIStyles and UIStyles.ZIndex and UIStyles.ZIndex.Content and UIStyles.ZIndex.Content or 2,

				[children] = {
					fn("UICorner")({ CornerRadius = UDim.new(0, 8) }),

					fn("ImageLabel")({
						Name = "CrateImage",
						Size = UDim2.new(1, 0, 1, 0),
						Position = UDim2.new(0, 0, 0, 0),
						BackgroundTransparency = 1,
						Image = v.Image or "rbxassetid://4905109077",
						ScaleType = Enum.ScaleType.Fit,
						ZIndex = UIStyles
							and UIStyles.ZIndex
							and UIStyles.ZIndex.Content
							and UIStyles.ZIndex.Content + 1
							or 3,
					}),
				},
			}) or nil,

			v and v.RewardType == "Item" and fn("Frame")({
				Name = "ItemContainer",
				Size = UDim2.new(0, 120, 1, -20),
				Position = UDim2.new(0, 10, 0, 10),
				BackgroundColor3 = rarityColor and rarityColor.Back or Color3.fromRGB(40, 40, 40),
				BackgroundTransparency = 0.1,
				ZIndex = UIStyles and UIStyles.ZIndex and UIStyles.ZIndex.Content and UIStyles.ZIndex.Content or 2,

				[children] = {
					fn("UICorner")({ CornerRadius = UDim.new(0, 8) }),
					fn("UIStroke")({
						Color = rarityColor and rarityColor.Main or Color3.fromRGB(255, 73, 73),
						Thickness = 3,
						Transparency = 0.1,
					}),

					fn("ViewportFrame")({
						Name = "ItemViewport",
						Size = UDim2.new(1, -8, 1, -30),
						Position = UDim2.new(0, 4, 0, 4),
						BackgroundColor3 = Color3.fromRGB(15, 15, 20),
						BackgroundTransparency = 1,
						ZIndex = UIStyles
							and UIStyles.ZIndex
							and UIStyles.ZIndex.Content
							and UIStyles.ZIndex.Content + 1
							or 3,

						[children] = {
							fn("UICorner")({ CornerRadius = UDim.new(0, 6) }),
						},
					}),

					fn("TextLabel")({
						Name = "ItemName",
						Size = UDim2.new(1, -6, 0, 22),
						Position = UDim2.new(0, 3, 1, -24),
						BackgroundTransparency = 1,
						Text = v.Name or "Unknown Item",
						TextColor3 = rarityColor and rarityColor.Main or Color3.fromRGB(255, 73, 73),
						TextSize = 14,
						Font = Enum.Font.GothamBold,
						TextXAlignment = Enum.TextXAlignment.Center,
						TextYAlignment = Enum.TextYAlignment.Center,
						TextScaled = true,
						ZIndex = UIStyles and UIStyles.ZIndex and UIStyles.ZIndex.Header and UIStyles.ZIndex.Header or 4,
					}),
				},
			}) or nil,

			fn("Frame")({
				Name = "InfoSection",
				Size = UDim2.new(1, -140, 1, -20),
				Position = UDim2.new(0, 140, 0, 10),
				BackgroundTransparency = 1,
				ZIndex = UIStyles and UIStyles.ZIndex and UIStyles.ZIndex.Content and UIStyles.ZIndex.Content or 2,

				[children] = {
					fn("TextLabel")({
						Name = "RewardTitle",
						Size = UDim2.new(1, 0, 0, 25),
						Position = UDim2.new(0, 0, 0, 0),
						BackgroundTransparency = 1,
						Text = data.Title or v.Name or "Unknown Reward",
						TextColor3 = UIStyles
							and UIStyles.Colors
							and UIStyles.Colors.TextHeader
							and UIStyles.Colors.TextHeader
							or Color3.fromRGB(198, 236, 240),
						TextSize = 20,
						Font = Enum.Font.GothamBold,
						TextXAlignment = Enum.TextXAlignment.Left,
						TextYAlignment = Enum.TextYAlignment.Top,
						ZIndex = UIStyles and UIStyles.ZIndex and UIStyles.ZIndex.Header and UIStyles.ZIndex.Header or 4,
					}),

					fn("TextLabel")({
						Name = "RequirementText",
						Size = UDim2.new(1, 0, 0, 35),
						Position = UDim2.new(0, 0, 0, 30),
						BackgroundTransparency = 1,
						Text = data.Requirement or "Complete challenges to unlock this reward!",
						TextColor3 = UIStyles
							and UIStyles.Colors
							and UIStyles.Colors.TextSecondary
							and UIStyles.Colors.TextSecondary
							or Color3.fromRGB(200, 200, 200),
						TextScaled = true,
						Font = Enum.Font.Gotham,
						TextWrapped = true,
						TextXAlignment = Enum.TextXAlignment.Left,
						TextYAlignment = Enum.TextYAlignment.Top,
						ZIndex = UIStyles and UIStyles.ZIndex and UIStyles.ZIndex.Content and UIStyles.ZIndex.Content
							or 2,

						[onEvent("AncestryChanged")] = function(parent)
							if parent.Parent and not parent:FindFirstChild("UITextSizeConstraint") then
								local uiTextSizeConstraint = Instance.new("UITextSizeConstraint")
								uiTextSizeConstraint.MaxTextSize = 14
								uiTextSizeConstraint.MinTextSize = 8
								uiTextSizeConstraint.Parent = parent
							end
						end,
					}),

					fn("Frame")({
						Name = "ProgressContainer",
						Size = UDim2.new(1, -10, 0, 25),
						Position = UDim2.new(0, 0, 1, -35),
						BackgroundColor3 = Color3.fromRGB(30, 30, 35),
						BackgroundTransparency = 0.3,
						ZIndex = UIStyles and UIStyles.ZIndex and UIStyles.ZIndex.Content and UIStyles.ZIndex.Content
							or 2,

						[children] = {
							fn("UICorner")({ CornerRadius = UDim.new(0, 12) }),

							fn("Frame")({
								Name = "ProgressFill",
								Size = fn3(function(callback): UDim2 -- inferred equivalent call
									local xScale = math.clamp(
										(callback(progressValue) or 0) / (requiredCount or 1),
										0,
										1
									)
									return UDim2.new(xScale, 0, 1, 0)
								end),
								Position = UDim2.new(0, 0, 0, 0),
								BackgroundColor3 = fn3(function(callback) -- inferred equivalent call
									return callback(isCompleted) and Color3.fromRGB(76, 175, 80)
										or Color3.fromRGB(33, 150, 243)
								end),
								ZIndex = UIStyles
									and UIStyles.ZIndex
									and UIStyles.ZIndex.Overlay
									and UIStyles.ZIndex.Overlay
									or 3,

								[children] = {
									fn("UICorner")({ CornerRadius = UDim.new(0, 12) }),
								},
							}),

							fn("TextLabel")({
								Name = "ProgressText",
								Size = UDim2.new(1, 0, 1, 0),
								BackgroundTransparency = 1,
								Text = fn3(function(callback) -- inferred equivalent call
									local result = callback(progressValue)
									return formatProgressText(result, requiredCount)
								end),
								TextColor3 = Color3.fromRGB(255, 255, 255),
								TextSize = 16,
								Font = Enum.Font.GothamBold,
								TextXAlignment = Enum.TextXAlignment.Center,
								TextStrokeTransparency = 0.5,
								TextStrokeColor3 = Color3.fromRGB(0, 0, 0),
								ZIndex = UIStyles
									and UIStyles.ZIndex
									and UIStyles.ZIndex.Header
									and UIStyles.ZIndex.Header
									or 4,
							}),
						},
					}),
				},
			}),
		},
	})

	if v.RewardType == "Item" then
		task.defer(function()
			task.wait(0.1)
			local itemViewport = rewardItem:FindFirstChild("ItemViewport", true)
			if itemViewport and itemViewport:IsA("ViewportFrame") and v and v.ItemId then
				local success, result = pcall(function()
					populateEventViewport(itemViewport, v)
				end)
				if not success then
					warn("Failed to populate reward viewport for", v.Name, ":", result)
				end
			end
		end)
	end

	return rewardItem
end

function EventTemplates.CreateContentItem(data, layoutOrder)
	local isEventDescription = data.Name == "EventDescription"

	return fn("Frame")({
		Name = "ContentItem_" .. (data.Name or "Content"),
		Size = UDim2.new(1, 0, 0, data.Height or 100),
		BackgroundColor3 = isEventDescription and UIStyles.Colors.SectionContent
			or data.ShowBackground and UIStyles.Colors.HeaderBackground
			or Color3.new(0, 0, 0),
		BackgroundTransparency = if isEventDescription or data.ShowBackground then 0.05 else 1,
		ZIndex = UIStyles.ZIndex.Content,
		LayoutOrder = layoutOrder or 1,

		[children] = {
			(isEventDescription or data.ShowBackground) and fn("UICorner")({
				CornerRadius = UDim.new(0, 8),
			}) or nil,

			isEventDescription and fn("UIStroke")({
				Color = UIStyles.Colors.SectionContentBorder,
				Thickness = 2,
				Transparency = 0.2,
			}) or nil,

			fn("TextLabel")({
				Name = "ContentText",
				Size = UDim2.new(1, -20, 1, -20),
				Position = UDim2.new(0, 10, 0, 10),
				BackgroundTransparency = 1,
				Text = data.Text or data.Title or "Content",
				TextColor3 = isEventDescription and UIStyles.Colors.TextEventDescription
					or UIStyles.Colors.TextSecondary,
				TextXAlignment = Enum.TextXAlignment.Center,
				TextYAlignment = Enum.TextYAlignment.Center,
				TextWrapped = true,
				Font = UIStyles.Fonts.Header,
				TextSize = 18,
				ZIndex = UIStyles.ZIndex.Header,
			}),
		},
	})
end

function EventTemplates.CreateThumbnailItem(p, layoutOrder)
	local image = p.Image or p.ImageId or UIStyles.Images.EventThumbnail

	return fn("Frame")({
		Name = "ContentItem_EventThumbnail",
		Size = UDim2.new(1, 0, 0, 400),
		BackgroundTransparency = 1,
		ZIndex = UIStyles.ZIndex.Content,
		LayoutOrder = layoutOrder or 1,

		[children] = {
			fn("ImageLabel")({
				Name = "EventThumbnail",
				Size = UDim2.new(1, 0, 1, 0),
				Position = UDim2.new(0, 0, 0, 0),
				BackgroundTransparency = 1,
				Image = image,
				ScaleType = Enum.ScaleType.Crop,
				ZIndex = UIStyles.ZIndex.Header,

				[children] = {
					fn("UICorner")({ CornerRadius = UDim.new(0, 12) }),
				},
			}),
		},
	})
end

function EventTemplates.CreateCountdownTimer(p, layoutOrder)
	local endTimestamp = p.EndTimestamp
	if not endTimestamp then
		warn("CreateCountdownTimer: EndTimestamp is required")
		return nil
	end

	local udim = isMobile() and UDim2.new(0, 120, 0, 24) or UDim2.new(0, 160, 0, 28) -- inferred equivalent call
	local xOffset = if isMobile() then 120 else 150 -- inferred equivalent call
	local xOffset2 = if isMobile() then -130 else -180 -- inferred equivalent call
	local textSize = if isMobile() then 12 else 16 -- inferred equivalent call
	local state = fn2(math.max(0, endTimestamp - os.time()))
	local result = fn2("00:00:00")
	local state2 = fn2(false)

	local function formatTime(currentState): string
		if currentState <= 0 then
			return "EXPIRED"
		end
		local days = math.floor(currentState / 86400)
		local hours = math.floor(currentState % 86400 / 3600)
		local minutes = math.floor(currentState % 3600 / 60)
		local remainder = currentState % 60

		if days > 0 then
			return string.format("%dd %02dh %02dm", days, hours, minutes)
		end
		return string.format("%02d:%02d:%02d", hours, minutes, remainder)
	end

	local function updateTimer()
		local currentState = peek(state)
		result:set(formatTime(currentState))

		if currentState <= 86400 and not peek(state2) then
			state2:set(true)
		elseif currentState > 86400 and peek(state2) then
			state2:set(false)
		end
	end

	local _thread = task.spawn(function()
		while true do
			local timeLeft = math.max(0, endTimestamp - os.time())
			state:set(timeLeft)
			updateTimer()

			if timeLeft <= 0 then
				break
			end

			task.wait(1)
		end

		result:set("ENDED")
	end)

	updateTimer()

	return fn("Frame")({
		Name = "ContentItem_EventTimer",
		Size = UDim2.new(1, 0, 1, 0),
		BackgroundTransparency = 1,
		ZIndex = UIStyles.ZIndex.Content,
		LayoutOrder = layoutOrder or 1,

		[children] = {
			fn("Frame")({
				Name = "TimerDisplay",
				Size = udim,
				Position = UDim2.new(1, -5, 0.5, 0),
				AnchorPoint = Vector2.new(1, 0.5),
				BackgroundColor3 = fn3(function(callback) -- inferred equivalent call
					return callback(state2) and Color3.fromRGB(255, 80, 80) or Color3.fromRGB(40, 40, 50)
				end),
				ZIndex = UIStyles.ZIndex.Header,

				[children] = {
					fn("UICorner")({ CornerRadius = UDim.new(0, 6) }),
					fn("UIStroke")({
						Color = fn3(function(callback) -- inferred equivalent call
							return callback(state2) and Color3.fromRGB(255, 120, 120) or Color3.fromRGB(100, 100, 110)
						end),
						Thickness = 1,
					}),
					fn("TextLabel")({
						Size = UDim2.new(1, 0, 1, 0),
						BackgroundTransparency = 1,
						Text = fn3(function(callback) return callback(result) end), -- inferred equivalent call
						TextColor3 = fn3(function(callback) -- inferred equivalent call
							return callback(state2) and Color3.fromRGB(255, 255, 255) or Color3.fromRGB(200, 200, 200)
						end),
						TextSize = textSize,
						Font = Enum.Font.GothamBold,
						ZIndex = UIStyles.ZIndex.Header,
					}),
				},
			}),

			fn("TextLabel")({
				Name = "TimerLabel",
				Size = UDim2.new(0, xOffset, 1, 0),
				Position = UDim2.new(1, xOffset2, 0, 0),
				AnchorPoint = Vector2.new(1, 0),
				BackgroundTransparency = 1,
				Text = "Event Ends In:",
				TextColor3 = UIStyles.Colors.TextSecondary,
				TextSize = textSize,
				Font = UIStyles.Fonts.Body,
				TextXAlignment = Enum.TextXAlignment.Right,
				TextYAlignment = Enum.TextYAlignment.Center,
				ZIndex = UIStyles.ZIndex.Content,
			}),
		},
	})
end

function EventTemplates.SetPlayerData(options)
	data = options
	playerData:set(options or {})
	ensureEventProgressContainer()

	if options and options.Progression and options.Progression.ZBucks then
		reactiveZBucks:set(options.Progression.ZBucks)
	elseif options and options.ZBucks then
		reactiveZBucks:set(options.ZBucks)
	end

	EventTemplates.UpdateRewardProgress()
end

function EventTemplates.GetReactiveZBucks()
	return reactiveZBucks
end

local activeEventIds = EventData.GetActiveEventIds()
if activeEventIds[1] then
	EventTemplates.SetActiveEvent(activeEventIds[1])
end

return EventTemplates