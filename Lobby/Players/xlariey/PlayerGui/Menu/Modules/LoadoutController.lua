local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Lighting = game:GetService("Lighting")
local GuiService = game:GetService("GuiService")
local LocalPlayer = Players.LocalPlayer

local Fusion = require(ReplicatedStorage.Packages.Fusion)
local peek = Fusion.peek
local fusion_utils = require(ReplicatedStorage.common.fusion_utils)
local UIKit = require(ReplicatedStorage.common.ZS_Framework.UI.UIKit)
local Theme = require(ReplicatedStorage.common.ZS_Framework.UI.Theme)
local ModifierTooltip = require(ReplicatedStorage.common.ZS_Shared.Modifiers.ModifierTooltip)
local OutfitSettings = require(ReplicatedStorage.common.OutfitMorph.OutfitSettings)
local LobbyNet = require(script.Parent.LobbyNet)
local WeaponStats = require(script.Parent.WeaponStats)
local ButtonFeedback = require(ReplicatedStorage.common.ZS_Framework.UI.UIKit.ButtonFeedback)

local list = { "Assault", "Medic", "Support", "Sniper" }
local keys = { "Primary", "Secondary", "Melee", "Outfit" }
local images = {
	Assault = "rbxassetid://4458718282",
	Medic = "rbxassetid://2706886795",
	Support = "rbxassetid://2706886028",
	Sniper = "rbxassetid://4458692655",
}

local v

local scope
local enabled
local state
local scopeState
local text
local value
local visible
local value2
local value3
local state2
local state3
local state4
local value4

local scopeVisible
local value5
local value6
local value7

local dict
local viewportFrames

local done = false

local flag = false

local flag2 = false

local menu
local function markZoneOpen() -- 2 equivalent calls inferred from this helper
	if menu then
		menu.IsOpen = true
	end
end
local function markZoneClosed() -- 5 equivalent calls inferred from this helper
	if menu then
		menu.IsOpen = false
	end
end

local LoadoutController = {}

local function isWeaponSlot(kind: string): boolean -- 5 equivalent calls inferred from this helper
	return kind ~= "Outfit"
end

local function equippedEntry(currentState: string, p: string) -- 7 equivalent calls inferred from this helper
	local class = v.Data.Loadout.Classes[v.shortClass[currentState]]
	local v2 = class and class[v.slotToIndex[p]]
	if not v2 then
		return nil, nil
	end
	return v.Data.Inventory[v2], v2
end

local function countModsForId(key)
	local weaponMod = v.Data.Loadout.WeaponMods and v.Data.Loadout.WeaponMods[key]
	if type(weaponMod) ~= "table" then
		return 0
	end

	local count = 0
	for _, v2 in weaponMod do
		if type(v2) == "table" then
			for _, v3 in v2 do
				if v3 ~= nil and v3 ~= 0 and v3 ~= false and v3 ~= "" then
					count += 1
				end
			end
		elseif v2 ~= nil and v2 ~= 0 and v2 ~= false and v2 ~= "" then
			count += 1
		end
	end
	return count
end

local count = 0
local function requestWeaponStats(currentState)
	count += 1
	local thisCount = count
	if not currentState then
		state4:set(nil)
		return
	end

	state4:set(nil)
	task.spawn(function()
		local result = WeaponStats.extract(currentState)
		if thisCount == count then
			state4:set(result)
		end
	end)
end

local function focusWeapon(p) -- 6 equivalent calls inferred from this helper
	if state3 and peek(state3) ~= p then
		state3:set(p)
	end
end

local function focusEquippedSlot(p: string) -- 4 equivalent calls inferred from this helper
	if isWeaponSlot(p) then -- inferred equivalent call
		local equippedEntry2 = equippedEntry(peek(state), p) -- inferred equivalent call
		focusWeapon(equippedEntry2 and equippedEntry2[1] or nil) -- inferred equivalent call
	else
		focusWeapon(nil) -- inferred equivalent call
	end
end

local function weaponInfo(id)
	local item = id and v.Items.List[id]
	if not item then
		return nil
	end

	local rarity = item.Rarity or "Stock"
	local stock = v.Items.RarityColors[rarity] or v.Items.RarityColors.Stock
	local currentState = peek(state4)
	local summary = currentState and currentState.Id == id and currentState.Summary or "Stats loading"
	return {
		Name = item.Name or tostring(id),
		NameColor = stock.Main,
		Description = item.Description or "",
		StatText = summary,
	}
end

local function refreshSlots()
	local currentState = peek(state)
	for _, key in keys do
		local equippedEntry2 = equippedEntry(currentState, key) -- inferred equivalent call
		if equippedEntry2 then
			local entry = equippedEntry2[1]
			local item = v.Items.List[entry]
			local rarity = item and item.Rarity or "Stock"
			dict[key].name:set(item and item.Name or "")
			dict[key].color:set(v.Items.RarityColors[rarity].Main)
			dict[key].border:set(v.Items.RarityColors[rarity].Back)
			dict[key].modCount:set(if isWeaponSlot(key) then countModsForId(entry) else 0) -- inferred equivalent call
			v.setupItemPreview(entry, viewportFrames[key], equippedEntry2[2] == 1)
		else
			dict[key].name:set("")
			dict[key].color:set(Theme.Menu.TextMuted)
			dict[key].border:set(Theme.Menu.Border)
			dict[key].modCount:set(0)
		end
	end
	focusEquippedSlot(peek(scopeState)) -- inferred equivalent call
end

local function refreshLevel()
	local currentState = peek(state)
	local class = v.Data.Progression.Classes[v.shortClass[currentState]]
	local lvl = class.Lvl
	local xp = class.Xp
	local requiredXp = v.LevelInfo:RequiredXp(lvl)
	text:set("LEVEL " .. lvl .. " | " .. xp .. "/" .. requiredXp)
	value:set(requiredXp > 0 and math.clamp(xp / requiredXp, 0, 1) or 0)
end

local function deriveGridItems(currentState: string, currentState2: string)
	local byCriteria = v.Items:GetByCriteria(currentState, "All", currentState2)
	local list = {}

	for inventorySlot, v2 in v.Data.Inventory do
		if byCriteria[v2[1]] then
			table.insert(list, { Id = v2[1], InventorySlot = inventorySlot, Tradable = v2[2] == 1, Locked = false })
		end
	end

	local lvl = v.Data.Progression.Classes[v.shortClass[currentState]].Lvl

	for unlockLevel, v2 in v.LevelInfo.LevelUnlocks[currentState] do
		if unlockLevel > lvl and byCriteria[v2[1]] and not v.LevelInfo.OwnsWeapon(v.Data, v2[1]) then
			table.insert(list, {
				Id = v2[1],
				UnlockLevel = unlockLevel,
				Locked = true,
				LayoutOrder = 6 + unlockLevel,
			})
		end
		if unlockLevel <= lvl and byCriteria[v2[1]] and not v.LevelInfo.OwnsWeapon(v.Data, v2[1]) then
			LobbyNet.requestUnlock(currentState, unlockLevel, v2[1])
		end
	end

	local dict = {}
	local gridItems = {}
	for _, item in list do
		local item2 = v.Items.List[item.Id]
		item.rarity = item2 and item2.Rarity or "Stock"
		item.Name = item2 and item2.Name or tostring(item.Id)
		item.layoutOrder = item.LayoutOrder or v.rarityIndex[item.rarity] or 99
		if item.Locked then
			table.insert(gridItems, item)
		else
			local text = item.Name .. tostring(item.Tradable)
			local entry = dict[text]
			if entry then
				entry.dupCount += 1
			else
				item.dupCount = 1
				dict[text] = item
				table.insert(gridItems, item)
			end
		end
	end
	return gridItems
end

local function rebuildGrid() -- 1 equivalent call inferred from this helper
	local currentState = peek(state)
	local currentState2 = peek(scopeState)
	local _, v = equippedEntry(currentState, currentState2) -- inferred equivalent call
	value3:set(v)
	value2:set(deriveGridItems(currentState, currentState2))
end

local function currentOutfitId() -- 2 equivalent calls inferred from this helper
	local outfit = equippedEntry(peek(state), "Outfit") -- inferred equivalent call
	return outfit and outfit[1] or nil
end

local function syncOutfitToggles()
	local currentOutfitId2 = currentOutfitId() -- inferred equivalent call
	if not currentOutfitId2 then
		value5:set(false)
		value6:set(false)
		value7:set(false)
		return
	end
	local outfitMod = v.Data.Loadout.OutfitMods[currentOutfitId2]
	local resolved = OutfitSettings.Resolve(outfitMod, currentOutfitId2)
	value5:set(resolved.HatsToggleOn)
	value6:set(resolved.ForceOutfit)
	value7:set(resolved.HatsToggleVisible)
end

local function projectAll() -- 5 equivalent calls inferred from this helper
	refreshSlots()
	refreshLevel()
	syncOutfitToggles()
end

local function closePicker() -- 10 equivalent calls inferred from this helper
	visible:set(false)
	state2:set(nil)
	scopeVisible:set(false)
	local blur = Lighting:FindFirstChild("Blur")
	if blur then
		blur.Enabled = false
	end
end

local function onSelectClass(p: string)
	if p == peek(state) then
		return
	end
	v.Resources.button:Play()
	v.setSelectedClass(p)
	v.Data.Loadout.ActiveClass = p
	state:set(p)
	LobbyNet.setActiveClass(p)
	closePicker() -- inferred equivalent call
	task.spawn(v.updateLoadoutCharacter)
	projectAll() -- inferred equivalent call
end

local function onOpenSlotPicker(selectedSlot: string)
	v.Resources.button:Play()
	v.setSelectedSlot(selectedSlot)
	scopeState:set(selectedSlot)
	focusEquippedSlot(selectedSlot) -- inferred equivalent call
	rebuildGrid() -- inferred equivalent call
	state2:set(nil)
	visible:set(true)
	local blur = Lighting:FindFirstChild("Blur")
	if blur then
		blur.Enabled = true
	end

	task.spawn(v.updateLoadoutCharacter)
end

local function onEquip(currentState)
	v.Resources.button:Play()
	local currentState2 = peek(state)
	local currentState3 = peek(scopeState)
	LobbyNet.equip(currentState2, currentState3, currentState.InventorySlot)

	v.Data.Loadout.Classes[v.shortClass[currentState2]][v.slotToIndex[currentState3]] = currentState.InventorySlot
	value3:set(currentState.InventorySlot)
	task.spawn(v.updateLoadoutCharacter)
	refreshSlots()
	if isWeaponSlot(currentState3) then -- inferred equivalent call
		focusWeapon(currentState.Id) -- inferred equivalent call
	else
		focusEquippedSlot("Outfit") -- inferred equivalent call
	end

	syncOutfitToggles()
	closePicker() -- inferred equivalent call
end

local function onOutfitMod(p: number)
	local currentOutfitId2 = currentOutfitId() -- inferred equivalent call
	if not currentOutfitId2 then
		return
	end

	local outfitMod = v.Data.Loadout.OutfitMods[currentOutfitId2]
	local value = OutfitSettings.NextValue(outfitMod, p)
	LobbyNet.setOutfitMod(currentOutfitId2, p, value)
	v.Data.Loadout.OutfitMods[currentOutfitId2] = OutfitSettings.WriteBit(outfitMod, p, value)

	syncOutfitToggles()
end

local function openOutfitOptions() -- 1 equivalent call inferred from this helper
	v.Resources.button:Play()
	syncOutfitToggles()
	scopeVisible:set(true)
end

local function closeOutfitOptions() -- 1 equivalent call inferred from this helper
	scopeVisible:set(false)
end

local function onInspect(id, p) -- 2 equivalent calls inferred from this helper
	v.Resources.button:Play()
	state2:set(nil)
	flag = true
	enabled:set(false)
	v.inspectWeapon(id, p)
end

local function onSlotMods(text: string)
	if not peek(enabled) then
		return
	end
	if _G.MenuDebounce == true then
		return
	end
	local equippedEntry2 = equippedEntry(peek(state), text) -- inferred equivalent call
	if not equippedEntry2 then
		return
	end
	local entry = equippedEntry2[1]
	if tonumber(entry) >= 4000 then
		return
	end
	v.Resources.button:Play()
	v.setOpeningModding(true)
	LoadoutController.Close()
	v.enterMod(entry, v.Data.Loadout.WeaponMods[entry])
	v.queueCornerClose()
	v.moddingOpen()
end

local function onClose()
	if _G.MenuDebounce == true then
		return
	end
	_G.MenuDebounce = true
	v.Resources.button:Play()
	LoadoutController.Close()
	v.returnToMainMenu()
	task.wait(0.01)
	_G.MenuDebounce = false
end

local function onOpenSkillTree()
	if v.openSkillTree then
		v.Resources.button:Play()

		v.setGameplayInputSuspended("SkillTreePanel", true)
		if v.beginSkillTreeHandoff then
			v.beginSkillTreeHandoff()
		end
		LoadoutController.Close()
		if not v.openSkillTree() then
			v.setGameplayInputSuspended("SkillTreePanel", false)
		end
	end
end

local function onOpenShootingRange()
	if v.openShootingRange then
		v.Resources.button:Play()
		LoadoutController.Close()
		v.returnToMainMenu()
		v.openShootingRange()
	end
end

local function classTile(layoutOrder: number)
	local item = list[layoutOrder]
	local selected = scope:Computed(function(use)
		return use(state) == item
	end)
	return UIKit.CategoryButton({
		scope = scope,
		Name = item,
		Size = UDim2.new(0.25, -6, 1, 0),
		LayoutOrder = layoutOrder,
		Selected = selected,
		OnClick = function()
			onSelectClass(item)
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
				Size = UDim2.new(0.62, 0, 0.62, 0),
				BackgroundTransparency = 1,
				Image = images[item],
				[scope.Children] = {
					scope:New("UIAspectRatioConstraint")({ AspectRatio = 1 }),
				},
			}),
			scope:New("TextLabel")({
				LayoutOrder = 2,
				Size = UDim2.new(1, 0, 0.28, 0),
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

local function slotTile(text: string)
	local content = Theme.ZIndex.Content
	local flag = text ~= "Outfit"

	local viewportFrame = scope:New("ViewportFrame")({
		Name = "ViewportFrame",
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.fromScale(0.5, 0.06),
		Size = UDim2.fromScale(0.86, 0.54),
		BackgroundTransparency = 1,
		ZIndex = content,
	})
	viewportFrames[text] = viewportFrame

	local textButton = scope:New("TextButton")({
		Name = "Change",
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		Text = "",
		AutoButtonColor = false,
		ZIndex = content,
		[Fusion.OnEvent("Activated")] = function()
			onOpenSlotPicker(text)
		end,
	})

	if flag then
		ModifierTooltip.bindHover(textButton, function()
			local equippedEntry2 = equippedEntry(peek(state), text) -- inferred equivalent call
			local id = equippedEntry2 and equippedEntry2[1]
			if id then
				focusWeapon(id) -- inferred equivalent call
				return weaponInfo(id)
			end
			return nil
		end)
	end

	local children = {
		viewportFrame,
		textButton,
		scope:New("TextLabel")({
			Name = "SlotLabel",
			AnchorPoint = Vector2.new(0, 0),
			Position = UDim2.new(0, 10, 0, 42),
			Size = UDim2.fromScale(0.54, 0.13),
			BackgroundTransparency = 1,
			Text = string.upper(text),
			Font = Theme.Menu.Fonts.Button,
			TextColor3 = Theme.Menu.TextMuted,
			TextScaled = true,
			TextXAlignment = Enum.TextXAlignment.Left,
			ZIndex = content + 1,
			[scope.Children] = {
				scope:New("UITextSizeConstraint")({ MaxTextSize = 11 }),
			},
		}),

		scope:New("TextLabel")({
			Name = "NameLabel",
			AnchorPoint = Vector2.new(0.5, 1),
			Position = UDim2.fromScale(0.5, 0.98),
			Size = UDim2.fromScale(0.92, 0.2),
			BackgroundTransparency = 1,
			Text = dict[text].name,
			Font = Theme.Menu.Fonts.Body,
			TextColor3 = dict[text].color,
			TextScaled = true,
			ZIndex = content + 1,
			[scope.Children] = {
				scope:New("UIStroke")({ Color = Theme.Menu.HeaderStroke, Thickness = 1 }),
				scope:New("UITextSizeConstraint")({ MaxTextSize = 15 }),
			},
		}),
	}

	table.insert(
		children,
		scope:New("ImageButton")({
			Name = "Mods",
			AnchorPoint = Vector2.new(1, 0),
			Position = UDim2.new(1, -8, 0, 8),
			Size = UDim2.fromOffset(42, 42),
			BackgroundColor3 = Theme.Menu.PanelDeep,
			Image = "rbxassetid://10747383470",
			ImageColor3 = Theme.Menu.AccentCyan,
			ScaleType = Enum.ScaleType.Fit,
			AutoButtonColor = true,
			ZIndex = content + 2,
			[Fusion.OnEvent("Activated")] = function()
				if flag then
					onSlotMods(text)
				else
					openOutfitOptions() -- inferred equivalent call
				end
			end,
			[scope.Children] = {
				scope:New("UICorner")({ CornerRadius = UDim.new(0, Theme.Menu.CornerRadius) }),
				scope:New("UIPadding")({
					PaddingTop = UDim.new(0, 8),
					PaddingBottom = UDim.new(0, 8),
					PaddingLeft = UDim.new(0, 8),
					PaddingRight = UDim.new(0, 8),
				}),
			},
		})
	)

	return UIKit.Card({
		scope = scope,
		Name = text,
		Size = UDim2.new(1, 0, 0, 152),
		LayoutOrder = v.slotToIndex[text],
		StrokeColor3 = dict[text].border,
		ZIndex = content,
		Children = children,
	})
end

local function pickerTileMetrics(): (UDim2, UDim2)
	local UserInputService = game:GetService("UserInputService")
	if UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled then
		return UDim2.fromOffset(108, 122), UDim2.fromOffset(8, 8)
	end
	return UDim2.fromOffset(156, 176), UDim2.fromOffset(14, 14)
end

local function gridTile(scope, data)
	local main = v.Items.RarityColors[data.rarity].Main
	local back = v.Items.RarityColors[data.rarity].Back
	local displayName = if data.dupCount and data.dupCount > 1 then data.Name .. "  x" .. data.dupCount else data.Name
	local itemTile = UIKit.ItemTile({
		scope = scope,
		Name = "Tile_" .. tostring(data.Id) .. "_" .. tostring(data.InventorySlot or data.UnlockLevel or 0),
		Size = pickerTileMetrics(),
		LayoutOrder = data.layoutOrder,
		DisplayName = displayName,
		NameColor = main,
		BorderColor3 = back,
		Locked = data.Locked == true,
		LockText = if data.Locked then "UNLOCK AT LEVEL " .. tostring(data.UnlockLevel) else nil,
		Equipped = not data.Locked and scope:Computed(function(use)
			return use(value3) == data.InventorySlot
		end),
		OnClick = function()
			if isWeaponSlot(peek(scopeState)) then -- inferred equivalent call
				focusWeapon(data.Id) -- inferred equivalent call
			else
				focusEquippedSlot("Outfit") -- inferred equivalent call
			end

			if data.Locked then
				onInspect(data.Id) -- inferred equivalent call
			else
				v.Resources.button:Play()
				state2:set(data)
			end
		end,
		RenderViewport = function(p)
			v.setupItemPreview(data.Id, p, data.Tradable)
		end,
	})

	if isWeaponSlot(peek(scopeState)) then -- inferred equivalent call
		ModifierTooltip.bindHover(itemTile, function()
			focusWeapon(data.Id) -- inferred equivalent call
			return weaponInfo(data.Id)
		end)
	end

	return itemTile
end

local function optionButton(name, text, layoutOrder, backgroundColor, onClick, p)
	return UIKit.Card({
		scope = scope,
		Name = name,
		Size = UDim2.new(1, 0, 0, 40),
		LayoutOrder = layoutOrder,
		BackgroundColor3 = backgroundColor,
		Visible = p == nil or p,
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
					}),
				},
			}),
		},
	})
end

local function buildOptionsPopup()
	local computed = scope:Computed(function(use): boolean
		local currentState = use(state2)
		return currentState ~= nil and currentState.Tradable == true
	end)
	return scope:New("Frame")({
		Name = "OptionsPopup",
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = Theme.Colors.MainBackground,
		BackgroundTransparency = 0.45,
		[scope.Children] = {
			scope:New("TextButton")({
				Name = "Scrim",
				Size = UDim2.fromScale(1, 1),
				BackgroundTransparency = 1,
				Text = "",
				AutoButtonColor = false,
				[Fusion.OnEvent("Activated")] = function()
					state2:set(nil)
				end,
			}),
			UIKit.Card({
				scope = scope,
				Name = "OptionsCard",
				Size = UDim2.fromOffset(220, 232),
				Position = UDim2.fromScale(0.5, 0.5),
				AnchorPoint = Vector2.new(0.5, 0.5),
				Children = {
					scope:New("UIListLayout")({
						FillDirection = Enum.FillDirection.Vertical,
						SortOrder = Enum.SortOrder.LayoutOrder,
						VerticalAlignment = Enum.VerticalAlignment.Center,
						Padding = UDim.new(0, 6),
					}),
					scope:New("UIPadding")({
						PaddingTop = UDim.new(0, 10),
						PaddingBottom = UDim.new(0, 10),
						PaddingLeft = UDim.new(0, 10),
						PaddingRight = UDim.new(0, 10),
					}),
					scope:New("TextLabel")({
						Name = "Title",
						LayoutOrder = 0,
						Size = UDim2.new(1, 0, 0, 26),
						BackgroundTransparency = 1,
						Text = scope:Computed(function(use)
							local currentState = use(state2)
							return currentState and currentState.Name or ""
						end),
						Font = Theme.Menu.Fonts.Header,
						TextColor3 = scope:Computed(function(use)
							local currentState = use(state2)
							return currentState and v.Items.RarityColors[currentState.rarity].Main or Theme.Menu.Text
						end),
						TextScaled = true,
						[scope.Children] = {
							scope:New("UITextSizeConstraint")({ MaxTextSize = 18 }),
						},
					}),
					optionButton("Equip", "EQUIP", 1, Theme.Menu.AccentSoft, function()
						local currentState = peek(state2)
						if currentState then
							onEquip(currentState)
						end
					end),
					optionButton("Inspect", "EXAMINE", 2, Theme.Menu.Panel, function()
						local currentState = peek(state2)
						if currentState then
							onInspect(currentState.Id, currentState.Tradable and currentState.InventorySlot) -- inferred equivalent call
						end
					end),

					optionButton("Market", "SELL", 3, Theme.Menu.Panel, function()
						if _G.MenuDebounce == true then
							return
						end
						local currentState = peek(state2)
						if not currentState then
							return
						end
						v.Resources.button:Play()
						_G.MenuDebounce = true

						state2:set(nil)
						enabled:set(false)
						closePicker() -- inferred equivalent call
						markZoneClosed() -- inferred equivalent call
						v.sellItem(currentState.Id, currentState.InventorySlot)
						_G.MenuDebounce = false
					end, computed),
					optionButton("Cancel", "CANCEL", 4, Theme.Colors.CloseButton, function()
						state2:set(nil)
					end),
				},
			}),
		},
	})
end

local function buildPickerView()
	local value = scope:Value(Vector2.new(0, 0))
	local cellSize, cellPadding = pickerTileMetrics()
	local scrollingFrame = scope:New("ScrollingFrame")({
		Name = "Grid",
		Size = UDim2.new(1, 0, 1, -44),
		Position = UDim2.fromOffset(0, 44),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ScrollBarThickness = 5,
		ScrollBarImageColor3 = Theme.Menu.Border,
		ScrollBarImageTransparency = 0.4,
		ScrollingDirection = Enum.ScrollingDirection.Y,
		CanvasSize = scope:Computed(function(use)
			return UDim2.fromOffset(0, use(value).Y + 12)
		end),
		[scope.Children] = {
			scope:New("UIGridLayout")({
				CellSize = cellSize,
				CellPadding = cellPadding,
				SortOrder = Enum.SortOrder.LayoutOrder,
				HorizontalAlignment = Enum.HorizontalAlignment.Center,
				[scope.Out("AbsoluteContentSize")] = value,
			}),
			scope:New("UIPadding")({
				PaddingTop = UDim.new(0, 6),
				PaddingLeft = UDim.new(0, 6),
				PaddingRight = UDim.new(0, 6),
			}),
			scope:ForValues(value2, function(_, scope, value)
				return gridTile(scope, value)
			end),
		},
	})

	local frame = scope:New("Frame")({
		Name = "PickerHeader",
		Size = UDim2.new(1, 0, 0, 40),
		BackgroundTransparency = 1,
		[scope.Children] = {
			UIKit.Card({
				scope = scope,
				Name = "Back",
				Size = UDim2.fromOffset(72, 32),
				Position = UDim2.new(0, 0, 0.5, 0),
				AnchorPoint = Vector2.new(0, 0.5),
				BackgroundColor3 = Theme.Menu.PanelDeep,
				OnClick = function()
					v.Resources.button:Play()
					closePicker() -- inferred equivalent call
				end,
				Children = {
					scope:New("TextLabel")({
						Size = UDim2.fromScale(1, 1),
						BackgroundTransparency = 1,
						Text = "< BACK",
						Font = Theme.Menu.Fonts.Button,
						TextColor3 = Theme.Menu.Text,
						TextScaled = true,
						[scope.Children] = {
							scope:New("UIPadding")({
								PaddingTop = UDim.new(0, 6),
								PaddingBottom = UDim.new(0, 6),
							}),
						},
					}),
				},
			}),
			scope:New("TextLabel")({
				Name = "Title",
				AnchorPoint = Vector2.new(1, 0.5),
				Position = UDim2.new(1, -4, 0.5, 0),
				Size = UDim2.new(0.6, 0, 0.7, 0),
				BackgroundTransparency = 1,
				Text = scope:Computed(function(use)
					return "SELECT " .. string.upper(use(scopeState))
				end),
				Font = Theme.Menu.Fonts.Title,
				TextColor3 = Theme.Menu.Text,
				TextScaled = true,
				TextXAlignment = Enum.TextXAlignment.Right,
				[scope.Children] = {
					scope:New("UIStroke")({ Color = Theme.Menu.HeaderStroke, Thickness = 2 }),
					scope:New("UITextSizeConstraint")({ MaxTextSize = 20 }),
				},
			}),
		},
	})

	return scope:New("Frame")({
		Name = "PickerView",
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = Theme.Colors.MainBackground,
		BackgroundTransparency = 0.35,
		Visible = visible,
		[scope.Children] = {
			scope:New("TextButton")({
				Name = "Scrim",
				Size = UDim2.fromScale(1, 1),
				BackgroundTransparency = 1,
				Text = "",
				AutoButtonColor = false,
				[Fusion.OnEvent("Activated")] = function()
					closePicker() -- inferred equivalent call
				end,
			}),
			UIKit.Card({
				scope = scope,
				Name = "PickerPanel",
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.fromScale(0.5, 0.5),
				Size = UDim2.fromScale(0.84, 0.84),
				Children = {
					scope:New("UISizeConstraint")({
						MinSize = Vector2.new(520, 360),
						MaxSize = Vector2.new(1080, 760),
					}),
					scope:New("UIPadding")({
						PaddingLeft = UDim.new(0, 12),
						PaddingRight = UDim.new(0, 12),
						PaddingTop = UDim.new(0, 12),
						PaddingBottom = UDim.new(0, 12),
					}),
					frame,
					scrollingFrame,
				},
			}),
		},
	})
end

local function buildOutfitOptionsView()
	local sectionHeader, visible = UIKit.SectionHeader({
		scope = scope,
		Text = "OUTFIT",
		LayoutOrder = 1,
		ButtonSound = v.Resources.button,
	})

	local frame = scope:New("Frame")({
		Name = "OutfitOptionsHeader",
		Size = UDim2.new(1, 0, 0, 40),
		BackgroundTransparency = 1,
		[scope.Children] = {
			UIKit.Card({
				scope = scope,
				Name = "Back",
				Size = UDim2.fromOffset(72, 32),
				Position = UDim2.new(0, 0, 0.5, 0),
				AnchorPoint = Vector2.new(0, 0.5),
				BackgroundColor3 = Theme.Menu.PanelDeep,
				OnClick = function()
					v.Resources.button:Play()
					closeOutfitOptions() -- inferred equivalent call
				end,
				Children = {
					scope:New("TextLabel")({
						Size = UDim2.fromScale(1, 1),
						BackgroundTransparency = 1,
						Text = "< BACK",
						Font = Theme.Menu.Fonts.Button,
						TextColor3 = Theme.Menu.Text,
						TextScaled = true,
						[scope.Children] = {
							scope:New("UIPadding")({
								PaddingTop = UDim.new(0, 6),
								PaddingBottom = UDim.new(0, 6),
							}),
						},
					}),
				},
			}),
			scope:New("TextLabel")({
				Name = "Title",
				AnchorPoint = Vector2.new(1, 0.5),
				Position = UDim2.new(1, -4, 0.5, 0),
				Size = UDim2.new(0.6, 0, 0.7, 0),
				BackgroundTransparency = 1,
				Text = "OUTFIT SETTINGS",
				Font = Theme.Menu.Fonts.Title,
				TextColor3 = Theme.Menu.Text,
				TextScaled = true,
				TextXAlignment = Enum.TextXAlignment.Right,
				[scope.Children] = {
					scope:New("UIStroke")({ Color = Theme.Menu.HeaderStroke, Thickness = 2 }),
					scope:New("UITextSizeConstraint")({ MaxTextSize = 20 }),
				},
			}),
		},
	})

	local frame2 = scope:New("Frame")({
		Name = "Toggles",
		Size = UDim2.new(1, 0, 1, -44),
		Position = UDim2.fromOffset(0, 44),
		BackgroundTransparency = 1,
		[scope.Children] = {
			scope:New("UIListLayout")({
				FillDirection = Enum.FillDirection.Vertical,
				SortOrder = Enum.SortOrder.LayoutOrder,
				Padding = UDim.new(0, 10),
			}),
			scope:New("UIPadding")({
				PaddingLeft = UDim.new(0, 6),
				PaddingRight = UDim.new(0, 6),
				PaddingTop = UDim.new(0, 6),
			}),
			sectionHeader,
			UIKit.Toggle({
				scope = scope,
				Name = "UseHats",
				LayoutOrder = 2,
				Text = "USE OUTFIT HATS",
				Description = "Enables outfit hats.",
				Value = value5,
				Visible = scope:Computed(function(use)
					return use(value7) and use(visible)
				end),
				OnChanged = function()
					onOutfitMod(1)
				end,
				ButtonSound = v.Resources.button,
			}),
			UIKit.Toggle({
				scope = scope,
				Name = "ForceOutfit",
				LayoutOrder = 3,
				Text = "FORCE OUTFIT",
				Description = "Wear the full class outfit instead of your Roblox avatar.",
				Value = value6,
				Visible = visible,
				OnChanged = function()
					onOutfitMod(2)
				end,
				ButtonSound = v.Resources.button,
			}),
		},
	})

	return scope:New("Frame")({
		Name = "OutfitOptionsView",
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		Visible = scopeVisible,
		[scope.Children] = {
			frame,
			frame2,
		},
	})
end

local function buildLevelBar(size: UDim2)
	return UIKit.Card({
		scope = scope,
		Name = "LevelXP",
		Size = size,
		BackgroundColor3 = Theme.Menu.PanelInset,
		Children = {
			scope:New("Frame")({
				Name = "Fill",
				Size = scope:Computed(function(use)
					return UDim2.fromScale(use(value), 1)
				end),
				BackgroundColor3 = Theme.Menu.Accent,
				BorderSizePixel = 0,
				[scope.Children] = {
					scope:New("UICorner")({ CornerRadius = UDim.new(0, Theme.Menu.CornerRadius) }),
				},
			}),
			scope:New("TextLabel")({
				Name = "Label",
				Size = UDim2.fromScale(1, 1),
				BackgroundTransparency = 1,
				Text = text,
				Font = Theme.Menu.Fonts.Button,
				TextColor3 = Theme.Menu.Text,
				TextScaled = true,
				[scope.Children] = {
					scope:New("UIStroke")({ Color = Theme.Menu.HeaderStroke, Thickness = 1 }),
					scope:New("UITextSizeConstraint")({ MaxTextSize = 16 }),
				},
			}),
		},
	})
end

local function buildTopBar()
	return scope:New("Frame")({
		Name = "TopBar",
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 0, GuiService:GetGuiInset().Y + 14),
		Size = UDim2.new(1, -120, 0, 112),
		BackgroundTransparency = 1,
		Visible = scope:Computed(function(use)
			return not use(visible) and not use(scopeVisible)
		end),
		[scope.Children] = {
			scope:New("UISizeConstraint")({
				MinSize = Vector2.new(360, 0),
				MaxSize = Vector2.new(680, 112),
			}),
			scope:New("UIListLayout")({
				FillDirection = Enum.FillDirection.Vertical,
				SortOrder = Enum.SortOrder.LayoutOrder,
				HorizontalAlignment = Enum.HorizontalAlignment.Center,
				VerticalAlignment = Enum.VerticalAlignment.Top,
				Padding = UDim.new(0, 8),
			}),
			scope:New("Frame")({
				Name = "Classes",
				Size = UDim2.new(1, 0, 0, 66),
				LayoutOrder = 1,
				BackgroundTransparency = 1,
				[scope.Children] = {
					scope:New("UIListLayout")({
						FillDirection = Enum.FillDirection.Horizontal,
						SortOrder = Enum.SortOrder.LayoutOrder,
						HorizontalAlignment = Enum.HorizontalAlignment.Center,
						VerticalAlignment = Enum.VerticalAlignment.Center,
						Padding = UDim.new(0, 8),
					}),
					classTile(1),
					classTile(2),
					classTile(3),
					classTile(4),
				},
			}),
			scope:New("Frame")({
				Name = "LevelWrap",
				Size = UDim2.new(0.78, 0, 0, 36),
				LayoutOrder = 2,
				BackgroundTransparency = 1,
				[scope.Children] = { buildLevelBar(UDim2.fromScale(1, 1)) },
			}),
		},
	})
end

local function buildLeftColumn()
	return scope:New("Frame")({
		Name = "LeftColumn",
		Position = UDim2.new(0, 24, 0, GuiService:GetGuiInset().Y + 118),
		Size = UDim2.new(0.24, 0, 1, -(GuiService:GetGuiInset().Y + 214)),
		BackgroundTransparency = 1,
		Visible = scope:Computed(function(use)
			return not use(visible) and not use(scopeVisible)
		end),
		[scope.Children] = {
			scope:New("UIPadding")({ PaddingRight = UDim.new(0, 2) }),
			scope:New("UIListLayout")({
				FillDirection = Enum.FillDirection.Vertical,
				SortOrder = Enum.SortOrder.LayoutOrder,
				HorizontalAlignment = Enum.HorizontalAlignment.Center,
				Padding = UDim.new(0, 12),
			}),
			slotTile("Primary"),
			slotTile("Secondary"),
			slotTile("Melee"),
		},
	})
end

local function statBar(layoutOrder: number)
	local computed = scope:Computed(function(use)
		local currentState = use(state4)
		if not currentState then
			return nil
		end
		local v = if use(value4) == "combat" then currentState.Combat else currentState.Stats
		return v and v[layoutOrder]
	end)

	return scope:New("Frame")({
		Name = "Stat" .. layoutOrder,
		Size = UDim2.new(1, 0, 0, 34),
		LayoutOrder = layoutOrder,
		BackgroundTransparency = 1,
		[scope.Children] = {
			scope:New("TextLabel")({
				Size = UDim2.new(0.42, 0, 1, 0),
				BackgroundTransparency = 1,
				Text = scope:Computed(function(use)
					local result = use(computed)
					return result and result.Label or "--"
				end),
				Font = Theme.Menu.Fonts.Button,
				TextColor3 = Theme.Menu.TextMuted,
				TextScaled = true,
				TextXAlignment = Enum.TextXAlignment.Left,
				[scope.Children] = {
					scope:New("UITextSizeConstraint")({ MaxTextSize = 12 }),
				},
			}),
			scope:New("Frame")({
				Name = "Track",
				Position = UDim2.new(0.42, 8, 0.5, -5),
				Size = UDim2.new(0.38, -8, 0, 10),
				BackgroundColor3 = Theme.Menu.PanelInset,
				BorderSizePixel = 0,
				[scope.Children] = {
					scope:New("UICorner")({ CornerRadius = UDim.new(1, 0) }),
					scope:New("Frame")({
						Name = "Fill",
						Size = scope:Computed(function(use): UDim2
							local result = use(computed)
							return UDim2.fromScale(result and result.Alpha or 0, 1)
						end),
						BackgroundColor3 = Theme.Menu.Accent,
						BorderSizePixel = 0,
						[scope.Children] = {
							scope:New("UICorner")({ CornerRadius = UDim.new(1, 0) }),
						},
					}),
				},
			}),
			scope:New("TextLabel")({
				AnchorPoint = Vector2.new(1, 0),
				Position = UDim2.fromScale(1, 0),
				Size = UDim2.new(0.2, -4, 1, 0),
				BackgroundTransparency = 1,
				Text = scope:Computed(function(use)
					local result = use(computed)
					return result and result.Value or "--"
				end),
				Font = Theme.Menu.Fonts.Body,
				TextColor3 = Theme.Menu.Text,
				RichText = true,
				TextScaled = true,
				TextXAlignment = Enum.TextXAlignment.Right,
				[scope.Children] = {
					scope:New("UITextSizeConstraint")({ MaxTextSize = 13 }),
				},
			}),
		},
	})
end

local function statsTabButton(name: string, text: string, layoutOrder: number)
	return UIKit.CategoryButton({
		scope = scope,
		Name = name,
		Size = UDim2.new(0.5, -5, 1, 0),
		LayoutOrder = layoutOrder,
		Text = text,
		Selected = scope:Computed(function(use)
			return use(value4) == name
		end),
		OnClick = function()
			value4:set(name)
		end,
	})
end

local function buildStatsPanel()
	return UIKit.Card({
		scope = scope,
		Name = "WeaponStats",
		Size = UDim2.new(1, 0, 1, -170),
		LayoutOrder = 2,
		BackgroundColor3 = Theme.Menu.PanelDeep,
		Visible = scope:Computed(function(use)
			return use(state3) ~= nil
		end),
		Children = {
			scope:New("UIPadding")({
				PaddingLeft = UDim.new(0, 12),
				PaddingRight = UDim.new(0, 12),
				PaddingTop = UDim.new(0, 12),
				PaddingBottom = UDim.new(0, 12),
			}),
			scope:New("TextLabel")({
				Name = "Title",
				Size = UDim2.new(1, 0, 0, 28),
				BackgroundTransparency = 1,
				Text = scope:Computed(function(use)
					local currentState = use(state3)
					local item = currentState and v.Items.List[currentState]
					return item and string.upper(item.Name) or "WEAPON"
				end),
				Font = Theme.Menu.Fonts.Header,
				TextColor3 = scope:Computed(function(use)
					local currentState = use(state3)
					local item = currentState and v.Items.List[currentState]
					local rarity = item and item.Rarity or "Stock"
					return (v.Items.RarityColors[rarity] or v.Items.RarityColors.Stock).Main
				end),
				TextScaled = true,
				TextXAlignment = Enum.TextXAlignment.Left,
				[scope.Children] = {
					scope:New("UITextSizeConstraint")({ MaxTextSize = 20 }),
				},
			}),
			scope:New("Frame")({
				Name = "Tabs",
				Position = UDim2.new(0, 0, 0, 36),
				Size = UDim2.new(1, 0, 0, 34),
				BackgroundTransparency = 1,
				[scope.Children] = {
					scope:New("UIListLayout")({
						FillDirection = Enum.FillDirection.Horizontal,
						SortOrder = Enum.SortOrder.LayoutOrder,
						Padding = UDim.new(0, 10),
					}),
					statsTabButton("combat", "COMBAT", 1),
					statsTabButton("stats", "STATS", 2),
				},
			}),
			scope:New("Frame")({
				Name = "Bars",
				Position = UDim2.new(0, 0, 0, 82),
				Size = UDim2.new(1, 0, 1, -82),
				BackgroundTransparency = 1,
				[scope.Children] = {
					scope:New("UIListLayout")({
						FillDirection = Enum.FillDirection.Vertical,
						SortOrder = Enum.SortOrder.LayoutOrder,
						Padding = UDim.new(0, 8),
					}),
					statBar(1),
					statBar(2),
					statBar(3),
					statBar(4),
					statBar(5),
				},
			}),
		},
	})
end

local function buildRightColumn()
	return scope:New("Frame")({
		Name = "RightColumn",
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, -24, 0, GuiService:GetGuiInset().Y + 118),
		Size = UDim2.new(0.25, 0, 1, -(GuiService:GetGuiInset().Y + 214)),
		BackgroundTransparency = 1,
		Visible = scope:Computed(function(use)
			return not use(visible) and not use(scopeVisible)
		end),
		[scope.Children] = {
			scope:New("UIListLayout")({
				FillDirection = Enum.FillDirection.Vertical,
				SortOrder = Enum.SortOrder.LayoutOrder,
				HorizontalAlignment = Enum.HorizontalAlignment.Center,
				Padding = UDim.new(0, 12),
			}),
			slotTile("Outfit"),
			buildStatsPanel(),
		},
	})
end

local function footerButton(name: string, text: string, layoutOrder: number, backgroundColor, onClick)
	return UIKit.Card({
		scope = scope,
		Name = name,
		Size = UDim2.new(0, 150, 1, 0),
		LayoutOrder = layoutOrder,
		BackgroundColor3 = backgroundColor,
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
					scope:New("UITextSizeConstraint")({ MaxTextSize = 16 }),
				},
			}),
		},
	})
end

local function buildBottomBar()
	return scope:New("Frame")({
		Name = "BottomBar",
		AnchorPoint = Vector2.new(0.5, 1),
		Position = UDim2.new(0.5, 0, 1, -24),
		Size = UDim2.new(1, -48, 0, 46),
		BackgroundTransparency = 1,
		Visible = scope:Computed(function(use)
			return not use(visible) and not use(scopeVisible)
		end),
		[scope.Children] = {
			scope:New("UIListLayout")({
				FillDirection = Enum.FillDirection.Horizontal,
				SortOrder = Enum.SortOrder.LayoutOrder,
				HorizontalAlignment = Enum.HorizontalAlignment.Center,
				Padding = UDim.new(0, 12),
			}),
			footerButton("SkillTree", "SKILL TREE", 1, Theme.Menu.PanelDeep, onOpenSkillTree),
			footerButton("ShootingRange", "SHOOTING RANGE", 2, Theme.Menu.PanelDeep, onOpenShootingRange),
		},
	})
end

local function buildCloseButton()
	return UIKit.CloseButton({
		scope = scope,
		Size = UDim2.fromOffset(44, 44),
		Position = UDim2.new(1, -24, 0, GuiService:GetGuiInset().Y + 18),
		AnchorPoint = Vector2.new(1, 0),
		ZIndex = Theme.ZIndex.Buttons,
		OnClick = onClose,
	})
end

local function buildBody()
	return scope:New("Frame")({
		Name = "Body",
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		[scope.Children] = {
			buildTopBar(),
			buildLeftColumn(),
			buildRightColumn(),
			buildBottomBar(),
			buildCloseButton(),
			buildPickerView(),
			buildOutfitOptionsView(),
		},
	})
end

function LoadoutController.Init(p)
	if done then
		return
	end
	done = true
	v = p

	menu = v.Menu.new(nil, nil, "Center")
	menu:SetCloseFunction(function()
		LoadoutController.Close()
	end)

	scope = Fusion.scoped(Fusion, fusion_utils)

	enabled = scope:Value(false)
	local activeClass = v.Data.Loadout.ActiveClass
	if not v.shortClass[activeClass] then
		activeClass = "Assault"
	end
	state = scope:Value(activeClass)
	scopeState = scope:Value("Primary")
	text = scope:Value("")
	value = scope:Value(0)
	visible = scope:Value(false)
	value2 = scope:Value({})
	value3 = scope:Value(nil)
	state2 = scope:Value(nil)
	state3 = scope:Value(nil)
	state4 = scope:Value(nil)
	value4 = scope:Value("combat")
	scopeVisible = scope:Value(false)
	value5 = scope:Value(false)
	value6 = scope:Value(false)
	value7 = scope:Value(true)

	dict = {}
	viewportFrames = {}
	for _, key in keys do
		dict[key] = {
			name = scope:Value(""),
			color = scope:Value(Theme.Menu.Text),
			border = scope:Value(Theme.Menu.Border),
			modCount = scope:Value(0),
		}
	end

	scope:Observer(state3):onChange(function()
		requestWeaponStats(peek(state3))
	end)

	ModifierTooltip.init()

	local screenGui = scope:New("ScreenGui")({
		Name = "FusionLoadout",
		Parent = LocalPlayer:WaitForChild("PlayerGui"),
		ResetOnSpawn = false,
		IgnoreGuiInset = true,
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
		DisplayOrder = 5,
		Enabled = enabled,
	})

	scope:New("Frame")({
		Parent = screenGui,
		Name = "LoadoutRoot",
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		Active = false,
		[scope.Children] = { buildBody() },
	})
	ButtonFeedback.BindTree(screenGui)

	local screenGui2 = scope:New("ScreenGui")({
		Name = "FusionLoadoutOptions",
		Parent = LocalPlayer:WaitForChild("PlayerGui"),
		ResetOnSpawn = false,
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
		DisplayOrder = 6,
		Enabled = scope:Computed(function(use)
			return use(state2) ~= nil
		end),
		[scope.Children] = { buildOptionsPopup() },
	})
	ButtonFeedback.BindTree(screenGui2)
end

function LoadoutController.Open()
	if not enabled or peek(enabled) then
		return
	end
	flag2 = false
	if v.PushMainMenuSuppression then
		v.PushMainMenuSuppression("LoadoutPanel")
	end
	markZoneOpen() -- inferred equivalent call

	flag = false
	local activeClass = v.Data.Loadout.ActiveClass
	if activeClass and v.shortClass[activeClass] then
		v.setSelectedClass(activeClass)
		state:set(activeClass)
	end
	closePicker() -- inferred equivalent call
	projectAll() -- inferred equivalent call

	local openingModding = v.getOpeningModding()
	local returning = v.getReturningFromSkillTree and v.getReturningFromSkillTree()

	if not openingModding then
		v.setGameplayInputSuspended("LoadoutPanel", false)
	end
	v.setGameplayInputSuspended("LoadoutPanel", true)
	v.cameraHandler.PauseCycle()
	v.cameraHandler.CameraTween:Pause()
	local function revealLoadout() -- 1 equivalent call inferred from this helper
		enabled:set(true)
		projectAll() -- inferred equivalent call

		v.updateLoadoutCharacter()
		v.Quests:Hide()
	end
	if (openingModding or returning) and v.LoadoutTransition.ResumeLoadoutCamera() then
		if returning and v.finishReturningFromSkillTree then
			v.finishReturningFromSkillTree()
		end
		revealLoadout() -- inferred equivalent call
	else
		v.LoadoutTransition.PlayEnter(revealLoadout)
	end
end

function LoadoutController.Close()
	flag2 = false
	if not enabled then
		return
	end

	flag = false
	markZoneClosed() -- inferred equivalent call
	if v.isSkillTreeHandoff and v.isSkillTreeHandoff() then
		enabled:set(false)
		closePicker() -- inferred equivalent call
		v.setGameplayInputSuspended("LoadoutPanel", false)
		if v.PopMainMenuSuppression then
			v.PopMainMenuSuppression("LoadoutPanel")
		end
		v.finishSkillTreeHandoff()
		return
	end
	if v.getOpeningModding() then
		v.openTransition()
		task.wait(0.25)
		enabled:set(false)
		closePicker() -- inferred equivalent call
		v.LoadoutTransition.HoldForModding()
	else
		v.LoadoutTransition.PlayExit(function()
			enabled:set(false)
			closePicker() -- inferred equivalent call
			v.Quests:Show()

			v.setGameplayInputSuspended("LoadoutPanel", false)
			if v.PopMainMenuSuppression then
				v.PopMainMenuSuppression("LoadoutPanel")
			end
		end)
	end
end

function LoadoutController.PrepareForMarketplace()
	flag = false
	flag2 = false
	markZoneClosed() -- inferred equivalent call
	if v and v.PopMainMenuSuppression then
		v.PopMainMenuSuppression("LoadoutPanel")
	end
end

function LoadoutController.PrepareForTrade()
	flag2 = false
	if not enabled or not peek(enabled) then
		return
	end
	flag2 = true
	flag = false
	markZoneClosed() -- inferred equivalent call
	enabled:set(false)
	closePicker() -- inferred equivalent call
end

function LoadoutController.RevealAfterTrade()
	if not flag2 then
		return
	end
	flag2 = false
	if not enabled or peek(enabled) then
		return
	end
	markZoneOpen() -- inferred equivalent call
	projectAll() -- inferred equivalent call

	enabled:set(true)
	v.Quests:Hide()
end

function LoadoutController.Reveal()
	if not enabled or not flag then
		return
	end
	flag = false
	enabled:set(true)
end

function LoadoutController.DismissInspect()
	if not flag then
		return
	end
	flag = false
	markZoneClosed() -- inferred equivalent call
end

function LoadoutController.Refresh()
	if not enabled or not peek(enabled) then
		return
	end
	projectAll() -- inferred equivalent call
	if peek(visible) then
		local _, v = equippedEntry(peek(state), peek(scopeState)) -- inferred equivalent call
		value3:set(v)
	end
end

function LoadoutController.IsOpen(): boolean
	return enabled ~= nil and peek(enabled) == true
end

return LoadoutController