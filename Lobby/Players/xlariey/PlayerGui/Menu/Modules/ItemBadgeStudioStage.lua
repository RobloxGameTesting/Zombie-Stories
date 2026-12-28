local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local ItemBadgeStudioStage = {}

ItemBadgeStudioStage.TEST_UNIVERSE_ID = 1970013852
ItemBadgeStudioStage.ITEM_ID = "1122"
ItemBadgeStudioStage.ATTRIBUTE = "ItemBadgeStage"
ItemBadgeStudioStage.GUI_NAME = "ItemBadgeStudioStage"
ItemBadgeStudioStage.DEFAULT_STAGE = "default"
ItemBadgeStudioStage.SURFACES = { "shop", "loadout", "inventory", "trade", "crate" }
ItemBadgeStudioStage.MODES = {
	ItemBadgeStudioStage.DEFAULT_STAGE,
	"shop",
	"loadout",
	"inventory",
	"trade",
	"crate",
	"all",
}

ItemBadgeStudioStage.SLOTS = {
	shop = Vector2.new(300, 380),
	loadout = Vector2.new(156, 176),
	inventory = Vector2.new(156, 176),
	trade = Vector2.new(156, 176),
	crate = Vector2.new(170, 200),
}
ItemBadgeStudioStage.CAPTIONS = {
	shop = "SHOP",
	loadout = "LOADOUT",
	inventory = "INVENTORY",
	trade = "TRADE",
	crate = "CRATE",
}

function ItemBadgeStudioStage.Surfaces(text: string?)
	text = if type(text) == "string" then string.lower(text) else nil
	if text == "all" then
		return table.clone(ItemBadgeStudioStage.SURFACES)
	end
	if text and ItemBadgeStudioStage.SLOTS[text] then
		return { text }
	end
	return { "shop", "loadout" }
end

function ItemBadgeStudioStage.IsMode(text: string?): boolean
	return type(text) == "string" and table.find(ItemBadgeStudioStage.MODES, string.lower(text)) ~= nil
end

function ItemBadgeStudioStage.ParseAttribute(attribute)
	if type(attribute) ~= "string" then
		return nil
	end
	return string.match(attribute, "^([%a]+)")
end

function ItemBadgeStudioStage.FormatAttribute(text: string, value: number): string
	return string.lower(text) .. "#" .. tostring(value)
end

local function isTestEnvironment(): boolean -- 2 equivalent calls inferred from this helper
	return RunService:IsStudio() or game.GameId == ItemBadgeStudioStage.TEST_UNIVERSE_ID
end

local function legacyTile(p, template)
	local items = p.Items
	local item = items.List[ItemBadgeStudioStage.ITEM_ID]
	local rarityColor = items.RarityColors[item.Rarity]
	local clone = template:Clone()
	clone.Name = ItemBadgeStudioStage.ITEM_ID
	clone.AnchorPoint = Vector2.zero
	clone.Position = UDim2.fromScale(0, 0)
	clone.Size = UDim2.fromScale(1, 1)
	clone.Visible = true
	local nameLabel = clone:WaitForChild("NameLabel", 5)
	if nameLabel then
		nameLabel.Text = item.Name
		nameLabel.TextColor3 = rarityColor.Main
	end
	if clone:IsA("ImageLabel") or clone:IsA("ImageButton") then
		clone.ImageColor3 = rarityColor.Main
	end
	local fill = clone:FindFirstChild("Fill")
	if fill and (fill:IsA("ImageLabel") or fill:IsA("ImageButton")) then
		fill.ImageColor3 = rarityColor.Back
	end
	return clone
end

local dict = {}

function dict.shop(p, _, parent)
	local FusionShop = require(script.Parent.FusionShop)
	if not FusionShop.setupItemPreview then
		FusionShop.setupItemPreview = p.setupItemPreview
	end
	local ItemTemplates = require(script.Parent.FusionShop.ItemTemplates)
	local item = p.Items.List[ItemBadgeStudioStage.ITEM_ID]
	local featuredItem = ItemTemplates.CreateFeaturedItem({
		ItemData = {
			ItemId = ItemBadgeStudioStage.ITEM_ID,
			Name = item.Name,
			Rarity = item.Rarity,
			Description = item.Description,
			Price = 12000,
			Currency = "ZBucks",
			RemainingTime = 3600,
		},
	})

	featuredItem.Parent = parent
	return featuredItem
end

function dict.loadout(p, scope, parent)
	local UIKit = require(ReplicatedStorage.common.ZS_Framework.UI.UIKit)
	local item = p.Items.List[ItemBadgeStudioStage.ITEM_ID]
	local rarityColor = p.Items.RarityColors[item.Rarity]
	return UIKit.ItemTile({
		scope = scope,
		Name = "Tile_" .. ItemBadgeStudioStage.ITEM_ID .. "_Staged",
		Size = UDim2.fromScale(1, 1),
		DisplayName = item.Name,
		NameColor = rarityColor.Main,
		BorderColor3 = rarityColor.Back,
		Equipped = true,
		Parent = parent,
		RenderViewport = function(p2)
			task.defer(p.setupItemPreview, ItemBadgeStudioStage.ITEM_ID, p2, false)
		end,
	})
end

ItemBadgeStudioStage.TEMPLATE_PATHS = {
	inventory = { "Loadout", "SelectItem", "ScrollingFrame", "Template" },
	trade = { "Trade", "SelectItem", "ScrollingFrame", "Template" },
	crate = { "BoxOpening", "ItemColumn", "InnerFrame", "Template" },
}
local dict2 = {}

function ItemBadgeStudioStage.RegisterTemplate(key: string, p)
	if p and ItemBadgeStudioStage.TEMPLATE_PATHS[key] and isTestEnvironment() then -- inferred equivalent call
		dict2[key] = p
	end
end

function ItemBadgeStudioStage.FindTemplate(key: string, uiElements)
	if dict2[key] then
		return dict2[key]
	end
	local instance = uiElements
	for _, childName in ItemBadgeStudioStage.TEMPLATE_PATHS[key] or {} do
		instance = instance and instance:FindFirstChild(childName)
	end
	return instance
end

local function legacyBuilder(p: string, flag: boolean?) -- 3 equivalent calls inferred from this helper
	return function(p2, _, parent)
		local template = ItemBadgeStudioStage.FindTemplate(p, p2.UIElements)
		if not template then
			error("no " .. p .. " template (MenuScript has not registered it yet)")
		end
		local clone = legacyTile(p2, template)
		clone.Parent = parent
		local viewportFrame = clone:FindFirstChild("ViewportFrame") or clone:WaitForChild("ViewportFrame", 5)
		if not viewportFrame then
			error(p .. " template has no ViewportFrame")
		end
		task.defer(p2.setupItemPreview, ItemBadgeStudioStage.ITEM_ID, viewportFrame, flag)
		return clone
	end
end

dict.inventory = legacyBuilder("inventory", false) -- inferred equivalent call
dict.trade = legacyBuilder("trade") -- inferred equivalent call
dict.crate = legacyBuilder("crate") -- inferred equivalent call

local v

function ItemBadgeStudioStage.Close()
	if v then
		local v2 = v
		v = nil
		v2.gui:Destroy()
		if v2.scope then
			v2.scope:doCleanup()
		end
	end
end

function ItemBadgeStudioStage.Show(p, text: string?)
	ItemBadgeStudioStage.Close()
	local Fusion = require(ReplicatedStorage.Packages.Fusion)
	local fusion_utils = require(ReplicatedStorage.common.fusion_utils)
	local UIKit = require(ReplicatedStorage.common.ZS_Framework.UI.UIKit)
	local Theme = require(ReplicatedStorage.common.ZS_Framework.UI.Theme)
	local scope = Fusion.scoped(Fusion, fusion_utils)
	local localPlayer = Players.LocalPlayer

	local screenGui = Instance.new("ScreenGui")
	screenGui.Name = ItemBadgeStudioStage.GUI_NAME
	screenGui.ResetOnSpawn = false
	screenGui.DisplayOrder = 15
	screenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	screenGui:SetAttribute("Stage", text or ItemBadgeStudioStage.DEFAULT_STAGE)
	v = { gui = screenGui, scope = scope }

	local badgeStageSurfaces = ItemBadgeStudioStage.Surfaces(text)

	local xOffset, maxY = 0, 0
	for i, badgeStageSurface in badgeStageSurfaces do
		local slot = ItemBadgeStudioStage.SLOTS[badgeStageSurface]
		xOffset += slot.X + (i > 1 and 16 or 0)
		maxY = math.max(maxY, slot.Y + 30)
	end

	local panel = UIKit.Panel({
		scope = scope,
		Name = "Panel",
		Size = UDim2.fromOffset(xOffset + 32, maxY + 40 + 32),
		Position = UDim2.fromScale(0.5, 0.5),
		AnchorPoint = Vector2.new(0.5, 0.5),
		Parent = screenGui,
	})
	local uiScale = Instance.new("UIScale")
	uiScale.Parent = panel

	local title = Instance.new("TextLabel")
	title.Name = "Title"
	title.BackgroundTransparency = 1
	title.Position = UDim2.fromOffset(16, 16)
	title.Size = UDim2.new(1, -76, 0, 28)
	title.Font = Theme.Menu.Fonts.Title
	title.TextSize = 24
	title.TextXAlignment = Enum.TextXAlignment.Left
	title.TextColor3 = Theme.Colors.SectionTitle
	title.Text = "BADGE PREVIEW"
	title.Parent = panel

	local surfaces = Instance.new("Frame")
	surfaces.Name = "Surfaces"
	surfaces.BackgroundTransparency = 1
	surfaces.Position = UDim2.fromOffset(16, 56)
	surfaces.Size = UDim2.fromOffset(xOffset, maxY)
	surfaces.Parent = panel
	local uiListLayout = Instance.new("UIListLayout")
	uiListLayout.FillDirection = Enum.FillDirection.Horizontal
	uiListLayout.VerticalAlignment = Enum.VerticalAlignment.Bottom
	uiListLayout.SortOrder = Enum.SortOrder.LayoutOrder
	uiListLayout.Padding = UDim.new(0, 16)
	uiListLayout.Parent = surfaces

	local badgeStageSurfaces2 = {}
	for layoutOrder, badgeStageSurface in badgeStageSurfaces do
		local slot = ItemBadgeStudioStage.SLOTS[badgeStageSurface]
		local frame = Instance.new("Frame")
		frame.Name = "Surface_" .. badgeStageSurface
		frame.LayoutOrder = layoutOrder
		frame.BackgroundTransparency = 1
		frame.Size = UDim2.fromOffset(slot.X, slot.Y + 30)
		frame.Parent = surfaces
		local slot2 = Instance.new("Frame")
		slot2.Name = "Slot"
		slot2.BackgroundTransparency = 1
		slot2.Size = UDim2.fromOffset(slot.X, slot.Y)
		slot2.Parent = frame
		local caption = Instance.new("TextLabel")
		caption.Name = "Caption"
		caption.BackgroundTransparency = 1
		caption.AnchorPoint = Vector2.new(0.5, 1)
		caption.Position = UDim2.fromScale(0.5, 1)
		caption.Size = UDim2.new(1, 0, 0, 22)
		caption.Font = Theme.Menu.Fonts.Button
		caption.TextSize = 16
		caption.TextColor3 = Theme.Menu.TextMuted
		caption.Text = ItemBadgeStudioStage.CAPTIONS[badgeStageSurface]
		caption.Parent = frame

		local success, result = pcall(dict[badgeStageSurface], p, scope, slot2)
		if success and result then
			result:SetAttribute("BadgeStageSurface", badgeStageSurface)
		else
			badgeStageSurfaces2[#badgeStageSurfaces2 + 1] = badgeStageSurface
			warn("[ItemBadgeStudioStage] " .. badgeStageSurface .. " tile did not build: " .. tostring(result))
		end
	end
	screenGui:SetAttribute("FailedSurfaces", table.concat(badgeStageSurfaces2, ","))

	local result = UIKit.CloseButton({
		scope = scope,
		OnClick = ItemBadgeStudioStage.Close,
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, -10, 0, 10),
		Size = UDim2.fromOffset(36, 36),
	})
	result.Parent = panel

	local vector2 = Vector2.new(panel.Size.X.Offset, panel.Size.Y.Offset)
	local function fitToScreen()
		local currentCamera = workspace.CurrentCamera
		if not currentCamera or not panel.Parent then
			return
		end
		local viewportSize = currentCamera.ViewportSize
		uiScale.Scale = math.min(1, (viewportSize.X - 40) / vector2.X, (viewportSize.Y - 60) / vector2.Y)
	end
	if workspace.CurrentCamera then
		table.insert(
			scope,
			workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(fitToScreen)
		)
	end

	screenGui.Parent = localPlayer:WaitForChild("PlayerGui")
	task.defer(fitToScreen)
	return screenGui
end

function ItemBadgeStudioStage.Start(p)
	if not isTestEnvironment() then -- inferred equivalent call
		return
	end
	local localPlayer = Players.LocalPlayer
	local function show(attribute) -- 1 equivalent call inferred from this helper
		local success, result = pcall(ItemBadgeStudioStage.Show, p, attribute)
		if not success then
			warn("[ItemBadgeStudioStage] could not stage " .. tostring(attribute) .. ": " .. tostring(result))
		end
	end
	localPlayer:GetAttributeChangedSignal(ItemBadgeStudioStage.ATTRIBUTE):Connect(function()
		show(ItemBadgeStudioStage.ParseAttribute(localPlayer:GetAttribute(ItemBadgeStudioStage.ATTRIBUTE))) -- inferred equivalent call
	end)

	local attribute = localPlayer:GetAttribute(ItemBadgeStudioStage.ATTRIBUTE)
	if attribute ~= nil and not v then
		task.spawn(show, ItemBadgeStudioStage.ParseAttribute(attribute))
	end
end

return ItemBadgeStudioStage