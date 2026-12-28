local TweenService = game:GetService("TweenService")
local AmmoUI = script.AmmoUI
local Ammo = AmmoUI.Ammo
local LocalPlayer = game.Players.LocalPlayer
local ZS_Framework = game:GetService("ReplicatedStorage").common.ZS_Framework

require(game.ReplicatedStorage.common:WaitForChild("HUDService"))
local WeaponController = require(ZS_Framework.Modules.Controllers.WeaponController)
local Objectives = require(ZS_Framework.Modules.Controllers.HUDController.HUDElements.Objectives)
local WeaponNameUtil = require(ZS_Framework.Modules.Utils.WeaponNameUtil)

local clones = {}
local children = {}
local v
local flag = false
local y = 0
local texts = {
	["Pump Action"] = "PUMP",
	["Bolt Action"] = "BOLT",
	Auto = "AUTO",
	["Semi-Auto"] = "SEMI",
	Burst = "BURST",
	Melee = "MELEE",
	Misc = "MISC",
}

AmmoUI.Parent = game.Players.LocalPlayer.PlayerGui

local AmmoDisplay = {}
AmmoDisplay.IsShowing = true

function AmmoDisplay:Show()
	AmmoUI.Enabled = true
	AmmoDisplay.IsShowing = true
end

function AmmoDisplay:Hide()
	AmmoUI.Enabled = false
	AmmoDisplay.IsShowing = false
end

function AmmoDisplay:MobileActive()
	flag = true
	if v then
		AmmoDisplay:WeaponEquipped(v)
	end
end

function AmmoDisplay:MobileInactive()
	flag = false
end

function AmmoDisplay:Reloaded()
	for i, clone in clones do
		clone.ImageTransparency = if i >= 13 then 1 else 0
	end
	UpdateAmmoBar(true)
end

function AmmoDisplay:UpdateFireMode()
	if v then
		Ammo.FireMode.Text = texts[v.FireMode]
	end
end

function AmmoDisplay:WeaponEquipped(p)
	v = p
	AmmoDisplay:ResetAmmoBar()
	if flag then
		Ammo.AnchorPoint = Vector2.new(1, 0)
		Ammo:TweenPosition(UDim2.new(0.99, 0, 0, y + 90), "Out", "Quad", 0.25, true)
	else
		Ammo.AnchorPoint = Vector2.new(1, 1)
		Ammo:TweenPosition(UDim2.new(0.99, 0, 0.99, 0), "Out", "Quad", 0.25, true)
	end
end

function AmmoDisplay:WeaponUnequipped()
	v = nil
	if flag then
		Ammo.AnchorPoint = Vector2.new(1, 0)
		Ammo:TweenPosition(UDim2.new(0.99, 0, -0.4, 0), "Out", "Quad", 0.25, true)
	else
		Ammo.AnchorPoint = Vector2.new(1, 1)
		Ammo:TweenPosition(UDim2.new(0.99, 0, 1.36, 0), "Out", "Quad", 0.25, true)
	end
end

function AmmoDisplay:ResetAmmoBar()
	if v then
		Ammo.FireMode.Text = texts[v.FireMode]

		local weaponName = Ammo.Header.WeaponName

		local config = v.Config
		local image = config.IsShotgun and "rbxassetid://4524757275"
			or (config.IsAPistol or config.UsePistolIcon) and "rbxassetid://5947844444"
			or "rbxassetid://4524673573"

		weaponName.Text = WeaponNameUtil.GetDisplayName(v.Name, config)

		for i, clone in clones do
			clone.ImageTransparency = if not (config.Ammo < 13) and i >= 13 then 1 else 0
			clone.Image = image
		end
		for i, child in children do
			child.Image = image
			child.ImageTransparency = if i > config.Ammo or i >= 13 then 1 else 0.75
		end
	end

	UpdateAmmoBar(true)
end

function AmmoDisplay:UpdateAmmo(flag: boolean)
	if not v then
		return
	end
	local ammo = v.Ammo
	local storedAmmo = v.StoredAmmo

	local text = string.sub(ammo, -1)
	local text2 = string.sub(storedAmmo, -1)

	local rounded = math.floor(ammo % 1000 / 100)
	local rounded2 = math.floor(ammo % 100 / 10)

	local scaledStoredAmmo = math.floor(storedAmmo / 1000)
	local rounded3 = math.floor(storedAmmo % 1000 / 100)
	local rounded4 = math.floor(storedAmmo % 100 / 10)

	local texts = {
		[Ammo.Mag.Digit1] = text,
		[Ammo.Mag.Digit2] = ammo >= 10 and rounded2 .. " " or "",
		[Ammo.Mag.Digit3] = ammo >= 100 and rounded .. "  " or "",

		[Ammo.Stored.Digit1] = text2,
		[Ammo.Stored.Digit2] = storedAmmo >= 10 and rounded4 .. " " or "",
		[Ammo.Stored.Digit3] = storedAmmo >= 100 and rounded3 .. "  " or "",
		[Ammo.Stored.Digit4] = storedAmmo >= 1000 and scaledStoredAmmo .. "  " or "",
	}

	for k, text3 in texts do
		local entry = k.Parent.Anim[k.Name]
		if text3 ~= k.Text then
			entry.Text = k.Text
			entry.Position = UDim2.new(0, 0, 1, 0)
			k.Position = UDim2.new(0, 0, 0, 0)
		end
		k.Text = v.Config.IsMelee and "" or text3
		k:TweenPosition(UDim2.new(0, 0, 1, 0), "Out", "Quad", 0.1, true)
		entry:TweenPosition(UDim2.new(0, 0, 2, 0), "Out", "Quad", 0.1, true)
	end

	UpdateAmmoBar(flag)
end

function init()
	for i = 1, 14 do
		local clone = Ammo.BulletsClip.Bullets.Template:Clone()
		clone.Name = i
		clone.Visible = true
		clone.LayoutOrder = i
		clone.Parent = Ammo.BulletsClip.Bullets
		if i >= 13 then
			clone.ImageTransparency = 1
		end
		table.insert(clones, clone)
	end
	local bulletsBG = Ammo.BulletsClip.Bullets:Clone()
	bulletsBG.Name = "BulletsBG"
	bulletsBG.Position = UDim2.new(0, 0, 0, 0)
	bulletsBG.Parent = Ammo.BulletsClip
	for _, child in bulletsBG:GetChildren() do
		if tonumber(child.Name) then
			table.insert(children, child)
			child.ImageTransparency = 0.75
			if child.Name == "13" then
				child.ImageTransparency = 1
			end
		end
	end

	local running
	Ammo.MouseButton1Down:Connect(function()
		running = true
		task.spawn(function()
			local elapsed = 0
			while running and elapsed < 0.25 do
				elapsed += task.wait()
			end
			if elapsed < 0.25 then
				WeaponController:Reload()
			else
				WeaponController:CycleFiremode()
			end
		end)
	end)

	Ammo.MouseButton1Up:Connect(function()
		running = false
	end)

	WeaponController.FireModeChanged:Connect(function(_)
		AmmoDisplay:UpdateFireMode()
	end)
	WeaponController.AmmoChanged:Connect(function(_)
		AmmoDisplay:UpdateAmmo()
	end)
	WeaponController.Reloaded:Connect(function()
		AmmoDisplay:Reloaded()
	end)

	local guiList = Objectives:GetGuiList()
	guiList:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
		if flag then
			y = guiList.AbsoluteSize.Y
			if v then
				AmmoDisplay:WeaponEquipped(v)
			end
		end
	end)
end

function UpdateAmmoBar(flag: boolean)
	if v then
		local ammo = v.Ammo
		local sum = Ammo.BulletsClip.AbsoluteSize.Y / Ammo.BulletsClip.AbsoluteSize.X
			+ Ammo.BulletsClip.Bullets.UIListLayout.Padding.Scale
		if ammo < 13 then
			if Ammo.BulletsClip.Bullets["14"].ImageTransparency == 1 then
				Ammo.BulletsClip.Bullets["13"].ImageTransparency = 0
				if flag then
					Ammo.BulletsClip.Bullets["14"].ImageTransparency = 0
				else
					local tween = TweenService:Create(
						Ammo.BulletsClip.Bullets["14"],
						TweenInfo.new(0.1, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
						{ ImageTransparency = 0 }
					)
					tween:Play()
				end
			end

			local v2 = 14 - ammo
			if flag then
				Ammo.BulletsClip.Bullets.Position = UDim2.new(-v2 * sum, 0, 0, 0)
				Ammo.BulletsClip.Bullets[v2].ImageTransparency = 1
			else
				Ammo.BulletsClip.Bullets:TweenPosition(
					UDim2.new(-v2 * sum, 0, 0, 0),
					"Out",
					"Quad",
					0.1,
					true
				)
				Ammo.BulletsClip.Bullets[v2].ImageTransparency = 0
				local tween = TweenService:Create(
					Ammo.BulletsClip.Bullets[v2],
					TweenInfo.new(0.1, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
					{ ImageTransparency = 1 }
				)
				tween:Play()
			end
		else
			Ammo.BulletsClip.Bullets.Position = UDim2.new(-0 * sum, 0, 0, 0)
			if not flag then
				Ammo.BulletsClip.Bullets:TweenPosition(
					UDim2.new(-1 * sum, 0, 0, 0),
					"Out",
					"Quad",
					0.1,
					true
				)
				Ammo.BulletsClip.Bullets["1"].ImageTransparency = 0
				local tween = TweenService:Create(
					Ammo.BulletsClip.Bullets["1"],
					TweenInfo.new(0.1, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
					{ ImageTransparency = 1 }
				)
				tween:Play()
				Ammo.BulletsClip.Bullets["13"].ImageTransparency = 1
				local _13Tween = TweenService:Create(
					Ammo.BulletsClip.Bullets["13"],
					TweenInfo.new(0.1, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
					{ ImageTransparency = 0 }
				)
				_13Tween:Play()
			end
		end
	end
end

init()
AmmoDisplay:WeaponUnequipped()

return AmmoDisplay