local CombineWeapons = {}

local parent = script.Parent.Parent
local resources = parent:WaitForChild("Resources")
local uiElements = parent:WaitForChild("UIElements")

local LoadoutTransition = require(script.Parent:WaitForChild("LoadoutTransition"))
local loadoutRoom = LoadoutTransition.GetLoadoutRoom()

local TweenService = game:GetService("TweenService")

local combine = uiElements:WaitForChild("Combine")

local net = game.ReplicatedStorage.common:WaitForChild("Remotes"):WaitForChild("Net")

function CombineWeapons.Init(
	object,
	p,
	saved,
	byRarity,
	callback,
	callback2,
	callback3,
	callback4,
	callback5,
	object2,
	callback6
)
	local bindableFunction = Instance.new("BindableFunction")
	CombineWeapons.GetData = bindableFunction

	object:SetOpenFunction(function()
		local part = LoadoutTransition.FindDescendant(loadoutRoom, "LoadoutCameraPart")
		if part and part:IsA("BasePart") then
			workspace.CurrentCamera.CFrame = part.CFrame
		end
		uiElements.Loadout.Visible = false
		combine:TweenPosition(UDim2.new(0, 0, 0, 0), "Out", "Quad", 0.5, true)
	end)

	local selectItem = combine:WaitForChild("SelectItem")
	local tradesUp = combine:WaitForChild("TradesUp")

	p.MouseEnterLeaveEvent(selectItem)
	p.MouseEnterLeaveEvent(tradesUp)

	local scrollingFrame = tradesUp:WaitForChild("Fill"):WaitForChild("ScrollingFrame")

	local selectItemScrollingFrame = selectItem:WaitForChild("ScrollingFrame")
	local template = selectItemScrollingFrame:WaitForChild("Template")
	template.Parent = nil

	local currentRarity
	local inventorySlotSet = {}

	object:SetCloseFunction(function()
		uiElements.Loadout.Visible = true
		local part = LoadoutTransition.FindDescendant(loadoutRoom, "LoadoutCameraPart")
		if part and part:IsA("BasePart") then
			local tween = TweenService:Create(
				workspace.CurrentCamera,
				TweenInfo.new(1, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
				{ CFrame = part.CFrame }
			)
			tween:Play()
		end
		combine:TweenPosition(UDim2.new(0, 0, -1.5, 0), "Out", "Quad", 0.5, true)
		for _, image in pairs(selectItemScrollingFrame:GetChildren()) do
			if image:IsA("ImageLabel") then
				image:Destroy()
			end
		end
		for _, image in pairs(scrollingFrame:GetChildren()) do
			if image:IsA("ImageLabel") then
				image:Destroy()
			end
		end
	end)

	local function setUpCombine()
		for _, image in pairs(selectItemScrollingFrame:GetChildren()) do
			if image:IsA("ImageLabel") then
				image:Destroy()
			end
		end
		for _, image in pairs(scrollingFrame:GetChildren()) do
			if image:IsA("ImageLabel") then
				image:Destroy()
			end
		end

		selectItem.Trade.Visible = false
		inventorySlotSet = {}
		local list = {}

		for inventorySlot, v in pairs(bindableFunction:Invoke().Inventory) do
			if saved.List[v[1]] then
				local rarity = saved.List[v[1]].Rarity
				if
					rarity ~= "Stock"
					and rarity ~= "Mythical"
					and rarity ~= "Rare"
					and rarity ~= "Outfit"
					and rarity ~= "Exclusive"
					and rarity ~= "Gamepass"
				then
					table.insert(list, { Id = v[1], InventorySlot = inventorySlot, Slot = saved.List[v[1]].Slot })
				end
			end
		end

		for _, item in pairs(list) do
			local clone = template:Clone()
			local id = item.Id
			local inventorySlot = item.InventorySlot
			local slot = item.Slot
			local rarity = saved.List[id].Rarity
			clone.Name = id
			clone:WaitForChild("NameLabel").Text = saved.List[id].Name
			clone.NameLabel.TextColor3 = saved.RarityColors[rarity].Main
			clone.ImageColor3 = saved.RarityColors[rarity].Main
			clone:WaitForChild("Fill").ImageColor3 = saved.RarityColors[rarity].Back
			clone.Parent = selectItemScrollingFrame
			clone.LayoutOrder = item.LayoutOrder or byRarity[rarity] or 99

			local _, _, fn = callback(id, clone:WaitForChild("ViewportFrame"))
			fn()

			local v, _, v2, v3 = callback2(clone)

			if not item.Locked then
				v:connect(function()
					if clone.Parent ~= scrollingFrame then
						if #scrollingFrame:GetChildren() < 6 then
							inventorySlotSet[inventorySlot] = true
							resources.button:Play()
							clone.Parent = scrollingFrame
							for _, child in pairs(selectItemScrollingFrame:GetChildren()) do
								if
									saved.List[child.Name]
									and (
										saved.List[child.Name].Rarity ~= rarity
										or saved.List[child.Name].Slot ~= slot
									)
								then
									child.Visible = false
								end
							end

							if #scrollingFrame:GetChildren() >= 6 then
								local list = {
									"Stock",
									"Typical",
									"Unique",
									"Rare",
									"Mythical",
									"Exclusive",
									"Gamepass",
								}
								currentRarity = rarity
								local entry = byRarity[rarity]
								local item = list[entry + 1]
								selectItem.Trade.Label.Text = "Combine for Random " .. item .. " " .. slot
								selectItem.Trade.Label.TextColor3 = saved.RarityColors[item].Main
								selectItem.Trade.ImageColor3 = saved.RarityColors[item].Main
								selectItem.Trade.Fill.ImageColor3 = saved.RarityColors[item].Back
								selectItem.Trade.Visible = true
							end
						else
							resources.error:Play()
						end
					else
						inventorySlotSet[inventorySlot] = nil
						resources.button:Play()
						clone.Parent = selectItemScrollingFrame
						selectItem.Trade.Visible = false
						if #scrollingFrame:GetChildren() <= 1 then
							for _, child in pairs(selectItemScrollingFrame:GetChildren()) do
								if saved.List[child.Name] then
									child.Visible = true
								end
							end
						end
					end
					selectItemScrollingFrame.CanvasSize = UDim2.new(
						0,
						0,
						0,
						selectItemScrollingFrame.UIGridLayout.AbsoluteContentSize.Y
					)
				end)
			end

			local result
			v2:Connect(function()
				callback3(id)
				result = callback4()
			end)
			v3:Connect(function()
				callback5(result)
			end)
		end
		selectItemScrollingFrame.CanvasSize = UDim2.new(
			0,
			0,
			0,
			selectItemScrollingFrame.UIGridLayout.AbsoluteContentSize.Y
		)
	end

	local result = callback2(selectItem:WaitForChild("Trade"))
	result:Connect(function()
		if selectItem.Trade.Visible and currentRarity then
			resources.button:Play()

			local v = {
				Text = "Are you sure you want to combine these items?",
				LeftText = "CONFIRM",
				RightText = "NOPE",
				LeftColor = Color3.fromRGB(74, 255, 249),
				RightColor = Color3.fromRGB(255, 82, 82),
			}
			local function fn()
				if _G.MenuDebounce == true then return end
				resources.button:Play()
				selectItem.Trade.Visible = false
				object:Close()
				object2:Close()
				for _, image in pairs(scrollingFrame:GetChildren()) do
					if image:IsA("ImageLabel") then
						image:Destroy()
					end
				end
				net:FireServer("Combine", inventorySlotSet)
				inventorySlotSet = {}
			end
			local function fn2()
				if _G.MenuDebounce == true then return end
				resources.button:Play()
				object2:Close()
			end

			callback6(v, fn, fn2)
			object2:Open()
		end
	end)

	local result2 = callback2(uiElements.Loadout:WaitForChild("Combine"))
	result2:Connect(function()
		resources.button:Play()
		object:Open()
		setUpCombine()
	end)

	local result3 = callback2(selectItem:WaitForChild("Back"))
	result3:Connect(function()
		resources.button:Play()
		object:Close()
	end)
end

return CombineWeapons