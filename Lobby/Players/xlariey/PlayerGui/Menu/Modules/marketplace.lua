local Marketplace = {}
local v = {}

local Resources = script.Parent.Parent:WaitForChild("Resources")
local MarketplaceResources = Resources:WaitForChild("MarketplaceResources")

local MarketplaceGraph = require(script.Parent:WaitForChild("MarketplaceGraph"))

local marketplace = game.ReplicatedStorage.common:WaitForChild("Remotes"):WaitForChild("Marketplace")
local marketplaceFunc = game.ReplicatedStorage.common:WaitForChild("Remotes"):WaitForChild("MarketplaceFunc")

local ItemData = require(game.ReplicatedStorage.common:WaitForChild("ItemData"))

local listings = {}
local prices = {}

local uiElementsMarketplace = script.Parent.Parent:WaitForChild("UIElements"):WaitForChild("Marketplace")
local marketplaceFrame = uiElementsMarketplace:WaitForChild("MarketplaceFrame")
local innerFrame = marketplaceFrame:WaitForChild("InnerFrame")

local fn
local fn2
local number
local currentExitHandler
local debounce = false

local graph = uiElementsMarketplace:WaitForChild("Listing")
	:WaitForChild("InnerFrame")
	:WaitForChild("Frame")
	:WaitForChild("Graph")
local marketplaceGraph = MarketplaceGraph.new(graph)

local v2, v3

local function addCommas(p)
	local commas = p

	repeat
		local count
		commas, count = string.gsub(commas, "^(-?%d+)(%d%d%d)", "%1,%2")
	until count == 0

	return commas
end

function Marketplace.SetupListing(key: string, p: string)
	v3 = p
	fn(key, uiElementsMarketplace.Listing.InnerFrame.Frame.Template.ViewportFrame, true)

	marketplaceGraph.Resolution = 100

	local item = ItemData.List[key]

	uiElementsMarketplace.Listing.InnerFrame.Frame.TextLabel.Text = item.Name
		.. '<font size="3"><br/></font><font size="8">' .. item.Rarity .. "</font>"
	uiElementsMarketplace.Listing.InnerFrame.Frame.TextLabel.TextColor3 = ItemData.RarityColors[item.Rarity].Main

	uiElementsMarketplace.Listing.InnerFrame.Frame.Template.ImageColor3 = ItemData.RarityColors[item.Rarity].Main
	uiElementsMarketplace.Listing.InnerFrame.Frame.Template.Fill.ImageColor3 = ItemData.RarityColors[item.Rarity].Back

	uiElementsMarketplace.MedianPrices.InnerFrame.Header.Header.TitleLabel.Text = "Median Sale Prices: " .. item.Name
	task.spawn(function()
		prices = marketplaceFunc:InvokeServer("FetchMedians")
		local prices2 = prices[key]
		local isUnique = item.Featureable and (item.Rarity == "Unique" or item.Rarity == "Rare")
		if not prices2 or not prices2[1] then
			graph.Mark.Visible = false
			graph.MidText.Visible = true
			graph.MidText.Text = "No Sale Data."
				.. (isUnique and " Featured Price: " .. addCommas(item.Price) .. " Z$" or "")
			marketplaceGraph.Data = { Prices = {} }
		else
			graph.MidText.Visible = false
			graph.Mark.Visible = true
			graph.Mark.Text = "Latest Median Price: " .. addCommas(prices2[#prices2][1]) .. " Z$"
				.. (isUnique and "\n(Featured Price: " .. addCommas(item.Price) .. " Z$)" or "")
			local data = { Prices = {} }

			local prices3 = {}
			for _, price in prices2 do
				table.insert(prices3, price)
			end
			table.sort(prices3, function(a, b)
				return a[2] < b[2]
			end)
			for k, price in prices3 do
				data.Prices[k] = price
			end
			if not data.Prices[1] then
				data.Prices[1] = { 0, os.time() }
			end
			marketplaceGraph.Data = data
		end
	end)

	calculateFee()
end

function Marketplace.UpdateData(p)
	v = p
end

function Marketplace.SetExitHandler(exitHandler)
	currentExitHandler = exitHandler
end

function Marketplace.Init(p, p2, saved, object)
	v = p
	fn = p2
	fn2 = saved

	local filter = innerFrame:WaitForChild("Filter")

	uiElementsMarketplace:WaitForChild("ZBuck"):WaitForChild("ZBucksWallet"):WaitForChild("ZBucksLabel").Text = v.Progression.ZBucks

	uiElementsMarketplace.Listing.InnerFrame.Frame.Submit.MouseButton1Click:Connect(function()
		if not v2 then return end
		local v = {
			Text = "You will be charged " .. addCommas(v2) .. " Z$. \n(Will be refunded half ("
				.. addCommas(math.ceil(v2 / 2)) .. ") if your item isn't bought)",
			LeftText = "YES",
			RightText = "NO",
			LeftColor = Color3.fromRGB(117, 255, 82),
			RightColor = Color3.fromRGB(255, 82, 82),
		}
		local function fn()
			if _G.MenuDebounce == true then return end
			Resources.button:Play()

			_G.MenuDebounce = true

			local options = {
				Text = "Listing your item...",
				LeftText = "",
				RightText = "",
				LeftColor = Color3.new(0, 0, 0),
				RightColor = Color3.new(0, 0, 0),
			}

			local result = fn2(options)
			result.LoadCircle.Visible = true
			task.spawn(function()
				while result.LoadCircle.Visible do
					task.wait()
					result.LoadCircle.Rotation = result.LoadCircle.Rotation + 15
				end
			end)

			marketplaceFunc:InvokeServer("ListItem", v3, number)

			object:Close()

			marketplace:FireServer("Subscribe")
			uiElementsMarketplace.Listing:TweenPosition(UDim2.new(1.5, 0, 0.5, 0), "Out", "Quad", 0.3, true)
			marketplaceFrame:TweenPosition(UDim2.new(0.5, 0, 0.5, 0), "Out", "Quad", 0.3, true)

			task.wait(1)
			result.LoadCircle.Visible = false
			_G.MenuDebounce = false
		end
		local function fn3()
			if _G.MenuDebounce == true then return end
			Resources.button:Play()
			object:Close()
		end

		Resources.button:Play()
		fn2(v, fn, fn3)
		object:Open()
	end)

	uiElementsMarketplace.Listing.InnerFrame.Frame.Tax.Text = "30% Tax"

	local focused

	local textBox = uiElementsMarketplace.Listing.InnerFrame.Frame.Buyer.TextBox
	local recieveTextBox = uiElementsMarketplace.Listing.InnerFrame.Frame.Recieve.TextBox

	uiElementsMarketplace.Listing.InnerFrame.Frame.Fee.Text = "Fee: 0 Z$"

	local function round(x): number -- 2 equivalent calls inferred from this helper
		return math.floor(x + 0.5)
	end

	function calculateFee()
		if not tonumber(recieveTextBox.Text) then
			recieveTextBox.Text = "0"
		end

		local v = tonumber(recieveTextBox.Text) and round(tonumber(recieveTextBox.Text) * 0.3) or 0 -- inferred equivalent call
		v2 = 0 + v
		uiElementsMarketplace.Listing.InnerFrame.Frame.Fee.Text = "Fee: " .. addCommas(v2) .. " Z$"
		number = tonumber(recieveTextBox.Text)
	end

	recieveTextBox:GetPropertyChangedSignal("Text"):Connect(function()
		if not focused then return end
		local number2 = tonumber(recieveTextBox.Text)
		if number2 then
			local v = tonumber(recieveTextBox.Text) and round(tonumber(recieveTextBox.Text) * 0.3) or 0 -- inferred equivalent call
			textBox.Text = number2 + v
			number = tonumber(recieveTextBox.Text)
		end
		calculateFee()
	end)

	recieveTextBox.Focused:Connect(function()
		focused = true
	end)
	recieveTextBox.FocusLost:Connect(function()
		focused = false
	end)

	local text = ""

	filter:WaitForChild("ScrollingFrame"):WaitForChild("Search"):WaitForChild("TextBox").FocusLost:Connect(function()
		text = filter.ScrollingFrame.Search.TextBox.Text
		UpdateSearch()
	end)

	local text2 = "All"
	local index = 1

	local list = {
		"All",
		"Stock",
		"Typical",
		"Unique",
		"Rare",
		"Mythical",
		"Exclusive",
	}

	filter.ScrollingFrame:WaitForChild("Rarity"):WaitForChild("TextButton").MouseButton1Click:Connect(function()
		Resources.button:Play()
		index += 1
		if not list[index] then
			index = 1
		end
		text2 = list[index]
		filter.ScrollingFrame.Rarity.TextButton.Text = text2
		UpdateSearch()
	end)

	local nameSet = {
		Assault = true,
		Medic = true,
		Sniper = true,
		Support = true,
	}

	for _, button in filter.ScrollingFrame:WaitForChild("Class"):WaitForChild("Frame"):GetChildren() do
		if button:IsA("ImageButton") then
			local name = button.Name
			button.MouseButton1Click:Connect(function()
				Resources.button:Play()
				nameSet[name] = not nameSet[name]
				button.ImageColor3 = nameSet[name] and Color3.fromRGB(156, 217, 255) or Color3.fromRGB(6, 21, 38)
				UpdateSearch()
			end)
		end
	end

	local set = {
		Primary = true,
		Secondary = true,
		Melee = true,
	}

	for _, button in filter.ScrollingFrame:WaitForChild("Type"):GetChildren() do
		if button:IsA("ImageButton") then
			local name = button.Name
			button.MouseButton1Click:Connect(function()
				Resources.button:Play()
				set[name] = not set[name]
				button.ImageColor3 = set[name] and Color3.fromRGB(156, 217, 255) or Color3.fromRGB(6, 21, 38)
				UpdateSearch()
			end)
		end
	end

	local scrollingFrame = innerFrame:WaitForChild("ScrollingFrame")
	scrollingFrame:WaitForChild("UIListLayout"):GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
		scrollingFrame.CanvasSize = UDim2.new(0, 0, 0, scrollingFrame.UIListLayout.AbsoluteContentSize.Y)
	end)

	filter.ScrollingFrame
		:WaitForChild("UIListLayout")
		:GetPropertyChangedSignal("AbsoluteContentSize")
		:Connect(function()
			filter.ScrollingFrame.CanvasSize = UDim2.new(
				0,
				0,
				0,
				filter.ScrollingFrame.UIListLayout.AbsoluteContentSize.Y
			)
		end)
	filter.ScrollingFrame.CanvasSize = UDim2.new(0, 0, 0, filter.ScrollingFrame.UIListLayout.AbsoluteContentSize.Y)

	local template = scrollingFrame:WaitForChild("Template")

	local valuesByKey = {}
	local keys = {}
	local list2 = {}

	function ApplySearch()
		table.clear(keys)

		local function checkClass(p) -- 1 equivalent call inferred from this helper
			for k, v in nameSet do
				if v and ItemData:ClassCanUse(k, p) then
					return true
				end
			end
		end

		for key, listing in listings do
			local entry = listing[1]
			local item = ItemData.List[entry]

			if
				(string.find(item.Name:lower(), text:lower()) or text == "" or not text)
				and (text2 == "All" or text2 == item.Rarity)
				and checkClass(entry) -- inferred equivalent call
				and set[item.Slot]
			then
				table.insert(keys, key)
			end
		end
	end

	function UpdateSearch()
		ApplySearch()
		UpdateList()
	end

	local v4 = 1

	innerFrame:WaitForChild("PageSort"):WaitForChild("Left").MouseButton1Click:Connect(function()
		Resources.button:Play()
		v4 -= 1
		scrollingFrame.CanvasPosition = Vector2.new(0, 0)
		UpdatePages()
	end)

	innerFrame.PageSort:WaitForChild("Right").MouseButton1Click:Connect(function()
		Resources.button:Play()
		v4 += 1
		scrollingFrame.CanvasPosition = Vector2.new(0, 0)
		UpdatePages()
	end)

	local fn3

	local function ResetAllSorts()
		innerFrame.Sort.Labels.PriceSort.Rotation = 0
		innerFrame.Sort.Labels.PriceSort.Visible = false
		innerFrame.Sort.Labels.QuantitySort.Rotation = 0
		innerFrame.Sort.Labels.QuantitySort.Visible = false
		innerFrame.Sort.Labels.RaritySort.Rotation = 0
		innerFrame.Sort.Labels.RaritySort.Visible = false
		innerFrame.Sort.Labels.ItemSort.Rotation = 0
		innerFrame.Sort.Labels.ItemSort.Visible = false
	end

	local count = 1
	local count2 = 1
	local count3 = 1
	local count4 = 1

	local function SortByPrice()
		count = 1
		count3 = 1
		count4 = 1
		if count2 == 2 then
			ResetAllSorts()
			innerFrame.Sort.Labels.PriceSort.Rotation = 0
			innerFrame.Sort.Labels.PriceSort.Visible = true
			table.sort(keys, function(a, b): boolean
				local listing = listings[a]
				local key = listing[1]
				local listing2 = listings[b]
				local key2 = listing2[1]

				return valuesByKey[key].LowestPrice > valuesByKey[key2].LowestPrice
			end)
			fn3 = SortByPrice
		elseif count2 == 3 then
			ResetAllSorts()
			innerFrame.Sort.Labels.PriceSort.Rotation = 180
			innerFrame.Sort.Labels.PriceSort.Visible = true
			table.sort(keys, function(a, b): boolean
				local listing = listings[a]
				local key = listing[1]
				local listing2 = listings[b]
				local key2 = listing2[1]

				return valuesByKey[key].LowestPrice < valuesByKey[key2].LowestPrice
			end)
			fn3 = SortByPrice
		else
			ResetAllSorts()
			innerFrame.Sort.Labels.PriceSort.Visible = false
			count2 = 1
			fn3 = nil
		end
	end

	innerFrame:WaitForChild("Sort"):WaitForChild("Labels"):WaitForChild("Price").MouseButton1Click:Connect(function()
		Resources.button:Play()
		ApplySearch()
		count2 += 1
		SortByPrice()
		UpdateList()
	end)

	local function SortByQuantity()
		count2 = 1
		count3 = 1
		count4 = 1
		if count == 2 then
			ResetAllSorts()
			innerFrame.Sort.Labels.QuantitySort.Rotation = 0
			innerFrame.Sort.Labels.QuantitySort.Visible = true
			table.sort(keys, function(a, b): boolean
				local listing = listings[a]
				local key = listing[1]
				local listing2 = listings[b]
				local key2 = listing2[1]

				return valuesByKey[key].Count > valuesByKey[key2].Count
			end)
			fn3 = SortByQuantity
		elseif count == 3 then
			ResetAllSorts()
			innerFrame.Sort.Labels.QuantitySort.Rotation = 180
			innerFrame.Sort.Labels.QuantitySort.Visible = true
			table.sort(keys, function(a, b): boolean
				local listing = listings[a]
				local key = listing[1]
				local listing2 = listings[b]
				local key2 = listing2[1]

				return valuesByKey[key].Count < valuesByKey[key2].Count
			end)
			fn3 = SortByQuantity
		else
			ResetAllSorts()
			innerFrame.Sort.Labels.QuantitySort.Visible = false
			count = 1
			fn3 = nil
		end
	end

	innerFrame.Sort.Labels:WaitForChild("Quantity").MouseButton1Click:Connect(function()
		Resources.button:Play()
		ApplySearch()
		count += 1
		SortByQuantity()
		UpdateList()
	end)

	local byRarity = {
		Stock = 1,
		Typical = 2,
		Unique = 3,
		Rare = 4,
		Mythical = 5,
		Exclusive = 6,
	}

	local function SortByRarity()
		count = 1
		count2 = 1
		count4 = 1
		if count3 == 2 then
			ResetAllSorts()
			innerFrame.Sort.Labels.RaritySort.Rotation = 0
			innerFrame.Sort.Labels.RaritySort.Visible = true
			table.sort(keys, function(a, b): boolean
				local listing = listings[a]
				local key = listing[1]
				local item = ItemData.List[key]

				local listing2 = listings[b]
				local key2 = listing2[1]
				local item2 = ItemData.List[key2]

				return (byRarity[item.Rarity] or 7) > (byRarity[item2.Rarity] or 7)
			end)
			fn3 = SortByRarity
		elseif count3 == 3 then
			ResetAllSorts()
			innerFrame.Sort.Labels.RaritySort.Rotation = 180
			innerFrame.Sort.Labels.RaritySort.Visible = true
			table.sort(keys, function(a, b): boolean
				local listing = listings[a]
				local key = listing[1]
				local item = ItemData.List[key]

				local listing2 = listings[b]
				local key2 = listing2[1]
				local item2 = ItemData.List[key2]

				return (byRarity[item.Rarity] or 7) < (byRarity[item2.Rarity] or 7)
			end)
			fn3 = SortByRarity
		else
			ResetAllSorts()
			innerFrame.Sort.Labels.RaritySort.Visible = false
			count3 = 1
			fn3 = nil
		end
	end

	innerFrame.Sort.Labels:WaitForChild("Rarity").MouseButton1Click:Connect(function()
		Resources.button:Play()
		ApplySearch()
		count3 += 1
		SortByRarity()
		UpdateList()
	end)

	local function SortByItem()
		count = 1
		count2 = 1
		count3 = 1
		if count4 == 2 then
			ResetAllSorts()
			innerFrame.Sort.Labels.ItemSort.Rotation = 0
			innerFrame.Sort.Labels.ItemSort.Visible = true
			table.sort(keys, function(a, b): boolean
				local listing = listings[a]
				local key = listing[1]
				local item = ItemData.List[key]

				local listing2 = listings[b]
				local key2 = listing2[1]
				local item2 = ItemData.List[key2]

				return item.Name < item2.Name
			end)
			fn3 = SortByItem
		elseif count4 == 3 then
			ResetAllSorts()
			innerFrame.Sort.Labels.ItemSort.Rotation = 180
			innerFrame.Sort.Labels.ItemSort.Visible = true
			table.sort(keys, function(a, b): boolean
				local listing = listings[a]
				local key = listing[1]
				local item = ItemData.List[key]

				local listing2 = listings[b]
				local key2 = listing2[1]
				local item2 = ItemData.List[key2]

				return item.Name > item2.Name
			end)
			fn3 = SortByItem
		else
			ResetAllSorts()
			innerFrame.Sort.Labels.ItemSort.Visible = false
			count4 = 1
			fn3 = nil
		end
	end

	innerFrame.Sort.Labels:WaitForChild("Item").MouseButton1Click:Connect(function()
		Resources.button:Play()
		ApplySearch()
		count4 += 1
		SortByItem()
		UpdateList()
	end)

	local function secondsToHMS(seconds)
		local days = math.floor(seconds / 86400)
		seconds %= 86400
		local hours = math.floor(seconds / 3600)
		seconds %= 3600
		local rounded = math.floor(seconds / 60)
		seconds %= 60
		local text = ""
		if days > 0 then
			text ..= days .. "D "
		end
		if hours > 0 then
			text ..= hours .. "H "
		end
		if rounded > 0 or hours > 0 or days > 0 then
			text ..= rounded .. "M "
		end
		if hours == 0 or days == 0 then
			text ..= seconds .. "S"
		end
		return text
	end

	function Marketplace.FormatHistoryExpiry(item)
		local expire = tonumber(item.Expire)
		local date = tonumber(item.Date)
		if expire and date and expire > date then
			expire -= date
		end
		return expire and "Expire Date Set:\n" .. secondsToHMS(expire) or "-"
	end

	local innerFrameScrollingFrame = uiElementsMarketplace:WaitForChild("ListingsFrame")
		:WaitForChild("InnerFrame")
		:WaitForChild("ScrollingFrame")
	local scrollingFrameTemplate = innerFrameScrollingFrame:WaitForChild("Template")
	local list3 = {}
	local instances = {}
	local v5
	local debounce2

	local set2 = {}

	local v6 = 1
	local function UpdateListingPages()
		local rounded = math.ceil(#list3 / 15)

		if rounded < v6 then
			v6 = rounded
		end
		if v6 <= 0 and rounded > 0 then
			v6 = 1
		elseif v6 <= 0 and rounded <= 0 then
			v6 = 0
		end

		uiElementsMarketplace.ListingsFrame.InnerFrame.PageSort.Count.Text = v6 .. "/" .. rounded

		local start = (v6 - 1) * 15 + 1
		local limit = v6 * 15
		if limit > #list3 then
			limit = #list3
		end

		for _, item in list3 do
			item.UI.Visible = false
		end

		for i = start, limit do
			if list3[i] then
				list3[i].UI.Visible = true
			end
		end
	end

	innerFrameScrollingFrame:WaitForChild("UIListLayout")
		:GetPropertyChangedSignal("AbsoluteContentSize")
		:Connect(function()
			innerFrameScrollingFrame.CanvasSize = UDim2.new(
				0,
				0,
				0,
				innerFrameScrollingFrame.UIListLayout.AbsoluteContentSize.Y
			)
		end)
	innerFrameScrollingFrame.CanvasSize = UDim2.new(
		0,
		0,
		0,
		innerFrameScrollingFrame.UIListLayout.AbsoluteContentSize.Y
	)

	uiElementsMarketplace.ListingsFrame.InnerFrame:WaitForChild("PageSort"):WaitForChild("Left").MouseButton1Click:Connect(function()
		Resources.button:Play()
		v6 -= 1
		innerFrameScrollingFrame.CanvasPosition = Vector2.new(0, 0)
		for instance, _ in set2 do
			set2[instance] = nil
			instance:Destroy()
		end
		UpdateListingPages()
	end)

	uiElementsMarketplace.ListingsFrame.InnerFrame.PageSort:WaitForChild("Right").MouseButton1Click:Connect(function()
		Resources.button:Play()
		v6 += 1
		innerFrameScrollingFrame.CanvasPosition = Vector2.new(0, 0)
		for instance, _ in set2 do
			set2[instance] = nil
			instance:Destroy()
		end
		UpdateListingPages()
	end)

	local count5 = 1
	local count6 = 1

	local function GenerateListings(key)
		local item = ItemData.List[key]
		uiElementsMarketplace.ListingsFrame.InnerFrame.Header.Header.TitleLabel.Text = "Listings: " .. item.Name

		for k, instance in instances do
			if not listings[k] then
				if not instance[2].Expired.Visible then
					instance[2].Expired.Visible = true
					instance[2].Expiry.Text = "BOUGHT"
				end
				list3[instance[1]] = nil
				set2[instance[2]] = true
				local instance2 = instance[2]
				task.delay(600, function()
					if instance2 then
						instance2:Destroy()
					end
				end)
				instances[k] = nil
			end
		end

		for _, item2 in list3 do
			item2.UI:Destroy()
		end
		table.clear(list3)

		local keys = {}

		for key2, listing in listings do
			local entry = listing[1]
			local _ = ItemData.List[entry]

			if key == entry then
				table.insert(keys, key2)
			end
		end

		if count5 == 1 then
			if count6 == 2 then
				uiElementsMarketplace.ListingsFrame.InnerFrame.Sort.Labels.ExpirySort.Rotation = 0
				uiElementsMarketplace.ListingsFrame.InnerFrame.Sort.Labels.ExpirySort.Visible = true
				uiElementsMarketplace.ListingsFrame.InnerFrame.Sort.Labels.PriceSort.Visible = false
				table.sort(keys, function(a, b): boolean
					local listing = listings[a]
					local listing2 = listings[b]

					return listing[3] < listing2[3]
				end)
			elseif count6 == 3 then
				uiElementsMarketplace.ListingsFrame.InnerFrame.Sort.Labels.ExpirySort.Rotation = 180
				uiElementsMarketplace.ListingsFrame.InnerFrame.Sort.Labels.ExpirySort.Visible = true
				uiElementsMarketplace.ListingsFrame.InnerFrame.Sort.Labels.PriceSort.Visible = false
				table.sort(keys, function(a, b): boolean
					local listing = listings[a]
					local listing2 = listings[b]

					return listing[3] > listing2[3]
				end)
			else
				uiElementsMarketplace.ListingsFrame.InnerFrame.Sort.Labels.PriceSort.Rotation = 180
				uiElementsMarketplace.ListingsFrame.InnerFrame.Sort.Labels.PriceSort.Visible = true
				uiElementsMarketplace.ListingsFrame.InnerFrame.Sort.Labels.ExpirySort.Visible = false
				table.sort(keys, function(a, b): boolean
					local listing = listings[a]
					local listing2 = listings[b]

					return listing[2] < listing2[2]
				end)
			end
		elseif count5 == 2 then
			uiElementsMarketplace.ListingsFrame.InnerFrame.Sort.Labels.PriceSort.Rotation = 0
			uiElementsMarketplace.ListingsFrame.InnerFrame.Sort.Labels.PriceSort.Visible = true
			uiElementsMarketplace.ListingsFrame.InnerFrame.Sort.Labels.ExpirySort.Visible = false
			table.sort(keys, function(a, b): boolean
				local listing = listings[a]
				local listing2 = listings[b]

				return listing[2] > listing2[2]
			end)
		end

		table.clear(instances)
		for k, key2 in keys do
			local listing = listings[key2]
			local expiry = listing[1]
			local item2 = ItemData.List[expiry]

			local clone = scrollingFrameTemplate:Clone()
			clone.Name = k

			if tostring(listing[4]) == tostring(game.Players.LocalPlayer.UserId) then
				clone.Expired.Visible = true
			else
				clone.MouseButton1Click:Connect(function()
					if debounce2 then return end
					if _G.MenuDebounce then return end

					debounce2 = true
					MarketplaceResources.Purchase:Play()

					local v = {
						Text = "Buy " .. item2.Name .. " for " .. addCommas(listing[2]) .. " Z$ ?",
						LeftText = "YES",
						RightText = "NO",
						LeftColor = Color3.fromRGB(117, 255, 82),
						RightColor = Color3.fromRGB(255, 82, 82),
					}
					local function fn()
						if _G.MenuDebounce == true then return end
						Resources.button:Play()

						_G.MenuDebounce = true

						local options = {
							Text = "Processing purchase...",
							LeftText = "",
							RightText = "",
							LeftColor = Color3.new(0, 0, 0),
							RightColor = Color3.new(0, 0, 0),
						}

						local result = fn2(options)
						result.LoadCircle.Visible = true
						task.spawn(function()
							while result.LoadCircle.Visible do
								task.wait()
								result.LoadCircle.Rotation = result.LoadCircle.Rotation + 15
							end
						end)

						local message = marketplaceFunc:InvokeServer("Buy", key2)
						if message ~= true then
							warn(message)
						else
							print("we have bought it!")
						end

						object:Close()

						task.wait(1)
						debounce2 = false
						result.LoadCircle.Visible = false
						_G.MenuDebounce = false
					end
					local function fn4()
						if _G.MenuDebounce == true then return end
						debounce2 = false
						Resources.button:Play()
						object:Close()
					end

					Resources.button:Play()
					fn2(v, fn, fn4)
					object:Open()
				end)
			end

			clone.ItemName.Text = item2.Name .. '<font size="3"><br/></font><font size="8">' .. item2.Rarity
				.. (clone.Expired.Visible and " (Your Listing)" or "") .. "</font>"
			clone.ItemName.TextColor3 = ItemData.RarityColors[item2.Rarity].Main

			local seconds = listing[3] - workspace.Values:GetAttribute("ServerUTC")

			clone.Expiry.Text = secondsToHMS(seconds)
			clone.Expiry.TextColor3 = ItemData.RarityColors[item2.Rarity].Main
			if seconds <= 3600 then
				clone.Expiry.TextColor3 = ItemData.RarityColors.Exclusive.Main
			end

			clone.LowestPrice.Text = addCommas(listing[2]) .. " Z$"

			clone.ImageColor3 = ItemData.RarityColors[item2.Rarity].Main
			clone.Fill.ImageColor3 = ItemData.RarityColors[item2.Rarity].Back

			clone.LayoutOrder = k

			clone.Parent = innerFrameScrollingFrame

			fn(expiry, clone.ViewportFrame, true)

			local index = #list3 + 1

			table.insert(list3, index, { UI = clone, expiry = listing[3] })
			instances[key2] = { index, clone }
		end

		UpdateListingPages()
	end

	uiElementsMarketplace.ListingsFrame.InnerFrame:WaitForChild("Sort"):WaitForChild("Labels"):WaitForChild("Price").MouseButton1Click:Connect(function()
		Resources.button:Play()
		count6 = 1
		count5 += 1
		if count5 >= 3 then
			count5 = 1
		end
		if v5 then
			GenerateListings(v5)
		end
	end)

	uiElementsMarketplace.ListingsFrame.InnerFrame:WaitForChild("Sort"):WaitForChild("Labels"):WaitForChild("Expiry").MouseButton1Click:Connect(function()
		Resources.button:Play()
		count5 = 1
		count6 += 1
		if count6 >= 4 then
			count6 = 2
		end
		if v5 then
			GenerateListings(v5)
		end
	end)

	uiElementsMarketplace.ListingsFrame.Back.MouseButton1Click:Connect(function()
		Resources.button:Play()
		MarketplaceResources.Back:Play()
		uiElementsMarketplace.ListingsFrame:TweenPosition(UDim2.new(1.5, 0, 0.5, 0), "Out", "Quad", 0.3, true)
		marketplaceFrame:TweenPosition(UDim2.new(0.5, 0, 0.5, 0), "Out", "Quad", 0.3, true)
	end)

	local v7 = 1

	local clones = {}

	local historyInnerFrame = uiElementsMarketplace:WaitForChild("History"):WaitForChild("InnerFrame")
	local scrollingFrame2 = historyInnerFrame:WaitForChild("ScrollingFrame")

	local function UpdateHistoryPages()
		local rounded = math.ceil(#clones / 15)

		if rounded < v7 then
			v7 = rounded
		end
		if v7 <= 0 and rounded > 0 then
			v7 = 1
		elseif v7 <= 0 and rounded <= 0 then
			v7 = 0
		end

		historyInnerFrame.PageSort.Count.Text = v7 .. "/" .. rounded

		local start = (v7 - 1) * 15 + 1
		local limit = v7 * 15
		if limit > #clones then
			limit = #clones
		end

		for _, clone in clones do
			clone.Visible = false
		end

		for i = start, limit do
			if clones[i] then
				clones[i].Visible = true
			end
		end
	end

	local function genTime(time): string
		local list = { "Jan", "Feb", "Mar", "Apr", "May", "Jun", "Jul", "Aug", "Sep", "Oct", "Nov", "Dec" }

		local result = os.date("*t", time)
		local hour = result.hour
		local text = "AM"
		if hour >= 12 then
			text = "PM"
			if hour > 12 then
				hour -= 12
			end
		end
		local text3 = string.format("%s %02d %02d:%02d %s", list[result.month], result.day, hour, result.min, text)
		return text3 .. " (UTC)"
	end

	local namesByUserId = {}
	local function getNameFromUserId(userId) -- 1 equivalent call inferred from this helper
		local name = namesByUserId[userId]
		if name then
			return name
		end

		local playersName
		local success = pcall(function()
			playersName = game.Players:GetNameFromUserIdAsync(userId)
		end)
		if success then
			namesByUserId[userId] = playersName
			return playersName
		end

		warn("Unable to find Name for UserId:", userId)
		return nil
	end

	local debounce3 = false
	local v8

	function GenerateHistory(flag: boolean?)
		for _, clone in clones do
			clone:Destroy()
		end
		table.clear(clones)

		local list = {}

		for _, v9 in flag and v.Marketplace.ListedItems or v.Marketplace.History or {} do
			table.insert(list, v9)
		end

		if flag then
			table.sort(list, function(a, b)
				return tonumber(a.Expire) > tonumber(b.Expire)
			end)
		else
			table.sort(list, function(a, b)
				return a.Date > b.Date
			end)
		end

		for name, item in list do
			local wepId = item.WepId or item.Id
			local item2 = ItemData.List[wepId]

			local clone = scrollingFrame2.Template:Clone()
			clone.Name = name
			clone.Visible = false

			local text = ""

			if not flag then
				if item.Type == "ListedItem" then
					text = "(Listed Item)"
				elseif item.Type == "BoughtItem" then
					text = "(Bought Item)"
				elseif item.Type == "SoldItem" then
					text = "(Sold Item)"
				elseif item.Type == "CancelItem" then
					text = "(Cancelled Item)"
				end
			end

			clone.Parent = scrollingFrame2

			if flag then
				clone.MouseButton1Click:Connect(function()
					if _G.MenuDebounce or debounce3 then return end
					v8 = item
					debounce3 = true
					MarketplaceResources.Purchase:Play()

					local v = {
						Text = "Cancel " .. item2.Name .. "? Your item and " .. addCommas(math.ceil(v8.Fee / 2))
							.. " Z$ will be returned.",
						LeftText = "YES",
						RightText = "NO",
						LeftColor = Color3.fromRGB(117, 255, 82),
						RightColor = Color3.fromRGB(255, 82, 82),
					}
					local function fn()
						if _G.MenuDebounce == true then return end
						Resources.button:Play()

						_G.MenuDebounce = true

						local options = {
							Text = "Processing cancellation...",
							LeftText = "",
							RightText = "",
							LeftColor = Color3.new(0, 0, 0),
							RightColor = Color3.new(0, 0, 0),
						}

						local result = fn2(options)
						result.LoadCircle.Visible = true
						task.spawn(function()
							while result.LoadCircle.Visible do
								task.wait()
								result.LoadCircle.Rotation = result.LoadCircle.Rotation + 15
							end
						end)

						local message = marketplaceFunc:InvokeServer("Cancel", v8.UUID)
						if message ~= true then
							warn(message)
						else
							print("we have cancelled it!")
						end

						uiElementsMarketplace.History:TweenPosition(UDim2.new(1.5, 0, 0.5, 0), "Out", "Quad", 0.3, true)
						marketplaceFrame:TweenPosition(UDim2.new(0.5, 0, 0.5, 0), "Out", "Quad", 0.3, true)

						object:Close()

						task.wait(1)
						debounce3 = false
						result.LoadCircle.Visible = false
						_G.MenuDebounce = false
					end
					local function fn4()
						if _G.MenuDebounce == true then return end
						Resources.button:Play()
						object:Close()
						debounce3 = false
					end

					Resources.button:Play()
					fn2(v, fn, fn4)
					object:Open()
				end)
			end

			if flag then
				clone.Detail1.Text = "Expires In:\n"
					.. secondsToHMS(tonumber(item.Expire) - workspace.Values:GetAttribute("ServerUTC"))
				task.spawn(function()
					while clone.Parent do
						clone.Detail1.Text = "Expires In:\n"
							.. secondsToHMS(tonumber(item.Expire) - workspace.Values:GetAttribute("ServerUTC"))
						task.wait(1)
					end
				end)
			elseif item.Seller or item.Buyer then
				clone.Detail1.Text = item.Seller and "[Click To Reveal Seller]" or "[Click To Reveal Buyer]"
				local done = false
				clone.Detail1.MouseButton1Click:Connect(function()
					if done then return end
					Resources.button:Play()
					done = true
					clone.Detail1.Text = "Fetching..."
					clone.Detail1.Text = getNameFromUserId(tonumber(item.Seller or item.Buyer)) or "ERROR" -- inferred equivalent call
				end)
			else
				clone.Detail1.Text = Marketplace.FormatHistoryExpiry(item)
			end

			clone.Detail2.Text = item.Date and genTime(item.Date) or "-"
			clone.Detail3.Text = addCommas(item.Price) .. " Z$" or "-"

			if item.Fee then
				clone.Detail3.Text = clone.Detail3.Text .. " (" .. addCommas(item.Fee) .. " fee)"
			end

			clone.ItemName.Text = item2.Name .. '<font size="3"><br/></font><font size="8">' .. item2.Rarity .. " "
				.. text .. "</font>"
			clone.ItemName.TextColor3 = ItemData.RarityColors[item2.Rarity].Main

			clone.ImageColor3 = ItemData.RarityColors[item2.Rarity].Main
			clone.Fill.ImageColor3 = ItemData.RarityColors[item2.Rarity].Back

			clone.Detail1.TextColor3 = ItemData.RarityColors[item2.Rarity].Main
			clone.Detail2.TextColor3 = ItemData.RarityColors[item2.Rarity].Main

			fn(wepId, clone.ViewportFrame, true)

			table.insert(clones, clone)
		end

		UpdateHistoryPages()
	end

	scrollingFrame2:WaitForChild("UIListLayout"):GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
		scrollingFrame2.CanvasSize = UDim2.new(0, 0, 0, scrollingFrame2.UIListLayout.AbsoluteContentSize.Y)
	end)
	scrollingFrame2.CanvasSize = UDim2.new(0, 0, 0, scrollingFrame2.UIListLayout.AbsoluteContentSize.Y)

	historyInnerFrame:WaitForChild("PageSort"):WaitForChild("Left").MouseButton1Click:Connect(function()
		Resources.button:Play()
		v7 -= 1
		scrollingFrame2.CanvasPosition = Vector2.new(0, 0)
		UpdateHistoryPages()
	end)

	historyInnerFrame.PageSort:WaitForChild("Right").MouseButton1Click:Connect(function()
		Resources.button:Play()
		v7 += 1
		scrollingFrame2.CanvasPosition = Vector2.new(0, 0)
		UpdateHistoryPages()
	end)

	historyInnerFrame.Parent:WaitForChild("Back").MouseButton1Click:Connect(function()
		Resources.button:Play()
		MarketplaceResources.Back:Play()
		uiElementsMarketplace.History:TweenPosition(UDim2.new(1.5, 0, 0.5, 0), "Out", "Quad", 0.3, true)
		marketplaceFrame:TweenPosition(UDim2.new(0.5, 0, 0.5, 0), "Out", "Quad", 0.3, true)
	end)

	filter.ScrollingFrame:WaitForChild("Buttons"):WaitForChild("History").MouseButton1Click:Connect(function()
		Resources.button:Play()
		MarketplaceResources.Swipe:Play()
		uiElementsMarketplace.History:TweenPosition(UDim2.new(0.5, 0, 0.5, 0), "Out", "Quad", 0.3, true)
		marketplaceFrame:TweenPosition(UDim2.new(-0.5, 0, 0.5, 0), "Out", "Quad", 0.3, true)
		GenerateHistory()
	end)

	filter.ScrollingFrame:WaitForChild("Buttons"):WaitForChild("MyItems").MouseButton1Click:Connect(function()
		Resources.button:Play()
		MarketplaceResources.Swipe:Play()
		uiElementsMarketplace.History:TweenPosition(UDim2.new(0.5, 0, 0.5, 0), "Out", "Quad", 0.3, true)
		marketplaceFrame:TweenPosition(UDim2.new(-0.5, 0, 0.5, 0), "Out", "Quad", 0.3, true)
		GenerateHistory(true)
	end)

	uiElementsMarketplace.Listing.Back.MouseButton1Click:Connect(function()
		Resources.button:Play()
		MarketplaceResources.Back:Play()
		uiElementsMarketplace.Listing:TweenPosition(UDim2.new(1.5, 0, 0.5, 0), "Out", "Quad", 0.3, true)
		marketplaceFrame:TweenPosition(UDim2.new(0.5, 0, 0.5, 0), "Out", "Quad", 0.3, true)
		marketplace:FireServer("Subscribe")
	end)

	local marketplaceGraph = MarketplaceGraph.new(
		uiElementsMarketplace:WaitForChild("MedianPrices")
			:WaitForChild("InnerFrame")
			:WaitForChild("Frame")
			:WaitForChild("Graph")
	)

	marketplaceGraph.Resolution = 100

	local function GenerateMedianPrices()
		local item = ItemData.List[v5]
		uiElementsMarketplace.MedianPrices.InnerFrame.Header.Header.TitleLabel.Text = "Median Sale Prices: "
			.. item.Name
		local prices2 = prices[v5]
		local isUnique = item.Featureable and (item.Rarity == "Unique" or item.Rarity == "Rare")
		if not prices2 or not prices2[1] then
			uiElementsMarketplace.MedianPrices.InnerFrame.Frame.Graph.Mark.Visible = false
			uiElementsMarketplace.MedianPrices.InnerFrame.Frame.Graph.MidText.Visible = true
			uiElementsMarketplace.MedianPrices.InnerFrame.Frame.Graph.MidText.Text = "No Sale Data."
				.. (isUnique and " Featured Price: " .. addCommas(item.Price) .. " Z$" or "")
			marketplaceGraph.Data = { Prices = {} }
		else
			uiElementsMarketplace.MedianPrices.InnerFrame.Frame.Graph.MidText.Visible = false
			uiElementsMarketplace.MedianPrices.InnerFrame.Frame.Graph.Mark.Visible = true
			uiElementsMarketplace.MedianPrices.InnerFrame.Frame.Graph.Mark.Text = "Latest Median Price: "
				.. addCommas(prices2[#prices2][1]) .. " Z$"
				.. (isUnique and "\n(Featured Price: " .. addCommas(item.Price) .. " Z$)" or "")
			local data = { Prices = {} }

			local prices3 = {}
			for _, price in prices2 do
				table.insert(prices3, price)
			end
			table.sort(prices3, function(a, b)
				return a[2] < b[2]
			end)
			for k, price in prices3 do
				data.Prices[k] = price
			end
			if not data.Prices[1] then
				data.Prices[1] = { 0, os.time() }
			end
			marketplaceGraph.Data = data
		end
	end

	uiElementsMarketplace.ListingsFrame.History.MouseButton1Click:Connect(function()
		Resources.button:Play()
		MarketplaceResources.Swipe:Play()
		uiElementsMarketplace.ListingsFrame:TweenPosition(UDim2.new(-0.5, 0, 0.5, 0), "Out", "Quad", 0.3, true)
		uiElementsMarketplace.MedianPrices:TweenPosition(UDim2.new(0.5, 0, 0.5, 0), "Out", "Quad", 0.3, true)
		GenerateMedianPrices()
	end)

	uiElementsMarketplace.MedianPrices.Back.MouseButton1Click:Connect(function()
		Resources.button:Play()
		MarketplaceResources.Back:Play()
		uiElementsMarketplace.MedianPrices:TweenPosition(UDim2.new(1.5, 0, 0.5, 0), "Out", "Quad", 0.3, true)
		uiElementsMarketplace.ListingsFrame:TweenPosition(UDim2.new(0.5, 0, 0.5, 0), "Out", "Quad", 0.3, true)
	end)

	marketplaceFrame.Back.MouseButton1Click:Connect(function()
		if debounce then
			return
		end
		debounce = true
		Resources.button:Play()
		MarketplaceResources.Back:Play()
		uiElementsMarketplace:TweenPosition(UDim2.new(1, 0, 0, 0), "Out", "Quad", 0.3, true)
		marketplace:FireServer("Unsubscribe")
		local previousExitHandler = currentExitHandler
		currentExitHandler = nil
		task.wait(0.3)
		debounce = false

		if previousExitHandler then
			local success, result = pcall(previousExitHandler)
			if not success then
				warn("Marketplace: exit handler failed:", result)
			end
		else
			require(script.Parent.ShopRouter).OpenShop()
		end
	end)

	function Marketplace.generateListings(p)
		v5 = p
		GenerateListings(p)
	end

	function UpdateList(flag: boolean)
		for _, value in valuesByKey do
			value.UI:Destroy()
		end

		table.clear(valuesByKey)
		table.clear(list2)

		if v5 then
			GenerateListings(v5)
		end

		for _, key in keys do
			local names = listings[key]
			local name = names[1]
			if valuesByKey[name] then
				local ui = valuesByKey[name].UI
				valuesByKey[name].Count += 1
				local _count = valuesByKey[name].Count
				if tonumber(names[2]) <= valuesByKey[name].LowestPrice then
					valuesByKey[name].LowestPrice = tonumber(names[2])
				end

				ui.LowestPrice.Text = addCommas(valuesByKey[name].LowestPrice) .. " Z$"
				ui.Quantity.Text = valuesByKey[name].Count

				table.insert(valuesByKey[name].Listings, names)
			else
				local item = ItemData.List[name]
				local clone = template:Clone()
				clone.Name = name

				clone.MouseButton1Click:Connect(function()
					for instance, _ in set2 do
						set2[instance] = nil
						instance:Destroy()
					end
					v5 = name
					GenerateListings(name)
					Resources.button:Play()
					MarketplaceResources.Swipe:Play()
					uiElementsMarketplace.ListingsFrame:TweenPosition(
						UDim2.new(0.5, 0, 0.5, 0),
						"Out",
						"Quad",
						0.3,
						true
					)
					marketplaceFrame:TweenPosition(UDim2.new(-0.5, 0, 0.5, 0), "Out", "Quad", 0.3, true)
				end)

				clone.ItemName.Text = item.Name .. '<font size="3"><br/></font><font size="8">' .. item.Rarity
					.. "</font>"
				clone.ItemName.TextColor3 = ItemData.RarityColors[item.Rarity].Main

				clone.Quantity.Text = "1"
				clone.Quantity.TextColor3 = ItemData.RarityColors[item.Rarity].Main

				clone.LowestPrice.Text = addCommas(names[2]) .. " Z$"

				clone.ImageColor3 = ItemData.RarityColors[item.Rarity].Main
				clone.Fill.ImageColor3 = ItemData.RarityColors[item.Rarity].Back

				clone.Parent = scrollingFrame
				valuesByKey[name] = {
					UI = clone,
					Count = 1,
					LowestPrice = tonumber(names[2]),
					Listings = { names },
				}

				fn(name, clone.ViewportFrame, true)

				table.insert(list2, valuesByKey[name])
			end
		end

		if fn3 and not flag then
			ApplySearch()
			fn3()
			UpdateList(true)
		end

		UpdatePages()
	end

	function UpdatePages()
		local rounded = math.ceil(#list2 / 15)

		if rounded < v4 then
			v4 = rounded
		end
		if v4 <= 0 and rounded > 0 then
			v4 = 1
		elseif v4 <= 0 and rounded <= 0 then
			v4 = 0
		end

		innerFrame.PageSort.Count.Text = v4 .. "/" .. rounded

		local start = (v4 - 1) * 15 + 1
		local limit = v4 * 15
		if limit > #list2 then
			limit = #list2
		end

		for _, item in list2 do
			item.UI.Visible = false
		end

		for i = start, limit do
			if list2[i] then
				list2[i].UI.Visible = true
			end
		end
	end

	marketplace.OnClientEvent:Connect(function(kind: string, ...)
		if kind == "UpdateList" then
			local v9, v10, v11 = unpack({ ... })
			if v11 then
				v = v11
			end
			prices = v10
			for k, _ in v9 do
				v9[k][2] = tonumber(v9[k][2])
			end
			listings = v9
			ApplySearch()
			UpdateList()
		end
	end)

	workspace:WaitForChild("Values"):GetAttributeChangedSignal("ServerUTC"):Connect(function()
		for _, item in list3 do
			local seconds = item.expiry - workspace.Values:GetAttribute("ServerUTC")
			if seconds <= 300 then
				if seconds % 2 == 0 then
					item.UI.Expiry.TextColor3 = ItemData.RarityColors.Exclusive.Main
				else
					item.UI.Expiry.TextColor3 = Color3.new(1, 1, 1)
				end
			elseif seconds <= 3600 then
				item.UI.Expiry.TextColor3 = ItemData.RarityColors.Exclusive.Main
			end
			if seconds <= 0 then
				item.UI.Expired.Visible = true
				item.UI.Expiry.Text = "EXPIRED"
			else
				item.UI.Expiry.Text = secondsToHMS(seconds)
			end
		end
	end)
end

return Marketplace