require(game.ReplicatedStorage.common:WaitForChild("HUDService"))
local TweenService = game:GetService("TweenService")
local DPadSelection = script:WaitForChild("DPadSelection")
local DPadSelect = DPadSelection:WaitForChild("DPadSelect")
local ImageLabel = DPadSelect:WaitForChild("ImageLabel")

local WeaponController

local set = {}
local set2 = {}
local set3 = {}
local slots = {}
local hotbarSlotsBySlot = {}
local clones = {}
local vector2 = Vector2.new()
local vector2_2 = Vector2.new()
local now = os.clock()
local flag = false
local flag2 = false

local udim = UDim2.new(0.01, 0, 0.5, 0)
local udim_2 = UDim2.new(0.01, -500, 0.5, 0)

local vectors = {
	Up = Vector2.new(0, 1),
	Down = Vector2.new(0, -1),
	Left = Vector2.new(-1, 0),
	Right = Vector2.new(1, 0),
}

local function getGlowOffsets(vector) -- 2 equivalent calls inferred from this helper
	local v, v2 = 0, 0
	if vector.X > 1 then
		v = 23
	elseif vector.X < -1 then
		v = -23
	elseif vector.Y > 1 then
		v2 = 20
	elseif vector.Y < -1 then
		v2 = -20
	end
	return v, v2
end

DPadSelection.ResetOnSpawn = false
DPadSelection.Parent = game.Players.LocalPlayer.PlayerGui

local DPadSelectionUI = {}
DPadSelectionUI.IsShowing = true

function DPadSelectionUI:Show()
	DPadSelectionUI.IsShowing = true
	DPadSelection.Enabled = true
end

function DPadSelectionUI:Hide()
	DPadSelectionUI.IsShowing = false
	DPadSelection.Enabled = false
end

function DPadSelectionUI:HoldingMobile()
	flag2 = true
end

function DPadSelectionUI:StopHoldingMobile()
	flag2 = false
end

function DPadSelectionUI:Interact(key: string, flag: boolean?)
	local vector = vectors[key]

	local previousVector2 = vector2

	if vector2_2 then
		if vector.X ~= 0 and vector2_2.Y ~= 0 or vector.Y ~= 0 and vector2_2.X ~= 0 then
			vector2 = Vector2.new(0, 0) + vector
		else
			vector2 += vector
		end
	else
		vector2 += vector
	end

	if vector2 == Vector2.new() then
		vector2 += vector
	end

	vector2_2 = vector

	if vector2 ~= Vector2.new() and not slots[tostring(vector2.X) .. "," .. tostring(vector2.Y)] then
		vector2 = previousVector2
		local text = tostring(vector2.X) .. "," .. tostring(vector2.Y)
		if not slots[text] then
			vector2 = Vector2.new()
		end

		return
	end

	local glowOffsets, v = getGlowOffsets(vector2) -- inferred equivalent call

	ImageLabel.Frame:TweenPosition(
		UDim2.new(0.5, math.clamp(vector2.X, -2, 2) * 80 + glowOffsets, 0.5, math.clamp(vector2.Y, -2, 2) * -82 + v),
		"Out",
		"Quad",
		0.25,
		true
	)

	if vector2.X <= -3 then
		ImageLabel.Long.Frame:TweenPosition(
			UDim2.new(1, 103 * ((vector2.X + 2) * -1), 0.5, 0),
			"Out",
			"Quad",
			0.25,
			true
		)
	elseif vector2.X > -3 then
		ImageLabel.Long.Frame:TweenPosition(UDim2.new(1, 0, 0.5, 0), "Out", "Quad", 0.25, true)
	end

	if flag then
		now = os.clock() + 0.5
	else
		now = os.clock() + 3
	end

	local text = tostring(vector2.X) .. "," .. tostring(vector2.Y)

	return slots[text]
end

function DPadSelectionUI:UpdateSelected(p)
	for text, slot in pairs(slots) do
		if slot == p then
			local match, match2 = string.match(text, "(%-?%d+),(%-?%d+)")
			vector2 = Vector2.new(tonumber(match), tonumber(match2))
			vector2_2 = vector2

			local glowOffsets, v = getGlowOffsets(vector2) -- inferred equivalent call
			ImageLabel.Frame.Position = UDim2.new(
				0.5,
				math.clamp(vector2.X, -2, 2) * 80 + glowOffsets,
				0.5,
				math.clamp(vector2.Y, -2, 2) * -82 + v
			)

			if vector2.X <= -3 then
				ImageLabel.Long.Frame.Position = UDim2.new(1, 103 * ((vector2.X + 2) * -1), 0.5, 0)
			elseif vector2.X > -3 then
				ImageLabel.Long.Frame.Position = UDim2.new(1, 0, 0.5, 0)
			end

			return
		end
	end
end

function DPadSelectionUI:AddItem(data, instance)
	if data.Config then
		local hideFromHotbar = data.Config.HideFromHotbar
		if type(hideFromHotbar) == "function" then
			hideFromHotbar = hideFromHotbar(data.Config, data)
		end
		if hideFromHotbar then
			return
		end
	end
	local clone = instance:Clone()
	clone.Cover.BackgroundTransparency = 1
	clone.Size = UDim2.new(0, 100, 0, 100)
	clone.Visible = true
	clone.NumberLabel.Visible = false
	if not data.Config.IsAPistol and not data.Config.IsMelee then
		table.insert(set, true)
		slots["-" .. #set .. ",0"] = data.Slot
		clone.LayoutOrder = -#set
		clone.Parent = ImageLabel.Long.Frame
	elseif data.Config.IsAPistol then
		table.insert(set2, true)
		slots[#set2 .. ",0"] = data.Slot
		clone.LayoutOrder = #set2
		clone.Parent = ImageLabel.Short.Frame
	else
		table.insert(set3, true)
		slots["0,-" .. #set3] = data.Slot
		clone.LayoutOrder = #set3
		clone.Parent = ImageLabel.Misc.Frame
	end
	hotbarSlotsBySlot[data.Slot] = data.HotbarSlot
	table.insert(clones, clone)
end

function DPadSelectionUI:ResetInventory()
	table.clear(set)
	table.clear(set2)
	table.clear(set3)
	table.clear(slots)
	table.clear(hotbarSlotsBySlot)
	for _, clone in clones do
		clone:Destroy()
	end
	table.clear(clones)
	vector2 = Vector2.new()
	vector2_2 = Vector2.new()
	ImageLabel.Frame.Position = UDim2.new(0.5, 0, 0.5, 0)
	ImageLabel.Long.Frame.Position = UDim2.new(1, 0, 0.5, 0)
end

function DPadSelectionUI:GetHotbarSlot(key)
	return hotbarSlotsBySlot[key] or key
end

ImageLabel.Settings.Button.MouseButton1Click:Connect(function()
	local interact = DPadSelectionUI:Interact("Up", true)
	if interact then
		WeaponController:SwapWeapon(hotbarSlotsBySlot[interact] or interact, nil)
	end
end)
ImageLabel.Long.Button.MouseButton1Click:Connect(function()
	local interact = DPadSelectionUI:Interact("Left", true)
	if interact then
		WeaponController:SwapWeapon(hotbarSlotsBySlot[interact] or interact, nil)
	end
end)
ImageLabel.Short.Button.MouseButton1Click:Connect(function()
	local interact = DPadSelectionUI:Interact("Right", true)
	if interact then
		WeaponController:SwapWeapon(hotbarSlotsBySlot[interact] or interact, nil)
	end
end)
ImageLabel.Misc.Button.MouseButton1Click:Connect(function()
	local interact = DPadSelectionUI:Interact("Down", true)
	if interact then
		WeaponController:SwapWeapon(hotbarSlotsBySlot[interact] or interact, nil)
	end
end)

task.spawn(function()
	WeaponController = require("../../WeaponController")
	while task.wait() do
		if flag2 then
			now = os.clock() + 1
		end
		if now > os.clock() then
			if not flag then
				flag = true
				DPadSelect:TweenPosition(udim, "Out", "Quad", 0.5, true)
			end
		elseif flag then
			flag = false
			DPadSelect:TweenPosition(udim_2, "Out", "Quad", 0.5, true)
		end
	end
end)

return DPadSelectionUI