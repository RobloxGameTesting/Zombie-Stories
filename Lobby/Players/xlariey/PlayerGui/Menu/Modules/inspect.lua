local TweenService = game:GetService("TweenService")
local WepConfig = require("@game/ReplicatedStorage/common/WepConfig")

local function initInspect(instance, p, callback, p2, tweenInfo, p3, callback2, callback3, callback4)
	local examineWeapon = instance:WaitForChild("ExamineWeapon")
	local buttonCover = examineWeapon:WaitForChild("ButtonCover")
	for _, guiObject in pairs(examineWeapon:GetDescendants()) do
		if guiObject:IsA("GuiObject") then
			guiObject.ZIndex += 25
		end
	end
	p.MouseEnterLeaveEvent(buttonCover)

	local function close()
		p2.button:Play()
		examineWeapon:TweenPosition(UDim2.new(0.5, 0, 1.9, 0), "Out", "Quad", 0.3, true)
		local tween = TweenService:Create(buttonCover, tweenInfo, { BackgroundTransparency = 1 })
		local completedConnection
		completedConnection = tween.Completed:Connect(function(playbackState)
			if playbackState == Enum.PlaybackState.Completed then
				buttonCover.Visible = false
			end
			completedConnection:Disconnect()
			completedConnection = nil
		end)
		tween:Play()
	end

	local result = callback(examineWeapon:WaitForChild("Close"))
	result:connect(function()
		close()
	end)

	local v, v2

	local result2 = callback(examineWeapon:WaitForChild("Sell"))
	result2:connect(function()
		if not v2 then return end
		close()
		instance.CasePreview.Visible = false
		callback3(v, v2)
	end)

	local result3 = callback(examineWeapon:WaitForChild("Listings"))
	result3:connect(function()
		if not v then return end
		close()
		instance.CasePreview.Visible = false
		callback4(v)
	end)

	local template = examineWeapon:WaitForChild("Frame"):WaitForChild("Inner"):WaitForChild("Template")
	local function inspectWeapon(key, p)
		examineWeapon.Sell.Deny.Visible = not p
		v = key
		v2 = p

		local tween = TweenService:Create(buttonCover, tweenInfo, { BackgroundTransparency = 0.25 })
		tween:Play()
		buttonCover.Visible = true
		template:WaitForChild("ViewportFrame"):ClearAllChildren()

		examineWeapon:TweenPosition(UDim2.new(0.5, 0, 0.5, 0), "Out", "Quad", 0.3, true)
		local rarity = p3.List[key].Rarity
		template:WaitForChild("NameLabel").Text = p3.List[key].Name
		template.NameLabel.TextColor3 = p3.RarityColors[rarity].Main
		template.ImageColor3 = p3.RarityColors[rarity].Main
		template:WaitForChild("Fill").ImageColor3 = p3.RarityColors[rarity].Back

		local other = examineWeapon.Other
		other:WaitForChild("TextLabel").Text = p3.List[key].Name
		other.TextLabel.TextColor3 = p3.RarityColors[rarity].Main
		other.ImageColor3 = p3.RarityColors[rarity].Main
		other:WaitForChild("Fill").ImageColor3 = p3.RarityColors[rarity].Back
		other.TextLabel.Text = "EXAMINE: " .. p3.List[key].Name

		local weaponConfig = WepConfig:GetWeaponConfig(key)
		if weaponConfig then
			template.Parent.Frame.Visible = true
			template.Parent.TextLabel.Visible = true
			template.Parent.Desc.Visible = false
			template.Parent.TextLabel.Text = "[BEFORE MODS APPLIED]"

			local shotgunPellets = weaponConfig.ShotgunPellets or 10
			for _, child in pairs(template.Parent.Frame:GetChildren()) do
				if weaponConfig[child.Name] then
					child.Val.Text = weaponConfig[child.Name]
					if weaponConfig.IsShotgun and child.Name == "Damage" then
						child.Val.Text = child.Val.Text .. " (x" .. shotgunPellets .. ")"
					end
				end

				if child.Name == "DelayPerShot" then
					child.Val.Text = tostring(math.floor(60 / weaponConfig[child.Name]))
					if weaponConfig.IsMelee then
						child.TextLabel.Text = "DELAY"
						local text = string.format("%.2f", weaponConfig[child.Name])
						child.Val.Text = text
					else
						child.TextLabel.Text = "RPM"
					end
				end
				if weaponConfig.IsMelee then
					if child.Name == "Ammo" then
						child.TextLabel.Text = "CAN STUN"
						if weaponConfig.CanStunEnemies then
							child.Val.Text = "YES"
						else
							child.Val.Text = "NO"
						end
					elseif child.Name == "StoredAmmo" then
						child.Visible = false
					end
				elseif child.Name == "Ammo" then
					child.TextLabel.Text = "AMMO"
				elseif child.Name == "StoredAmmo" then
					child.Visible = true
				end
				if child.Name == "HeadshotMultiplier" and weaponConfig[child.Name] then
					child.Val.Text = child.Val.Text .. "x"
				elseif child.Name == "HeadshotMultiplier" and not weaponConfig[child.Name] then
					child.Val.Text = "1x"
				end
				if
					(child.Name ~= "Penetration" or not weaponConfig[child.Name])
					and child.Name == "Penetration"
					and not weaponConfig[child.Name]
				then
					child.Val.Text = "0"
				end
			end
		else
			template.Parent.Desc.Text = p3.List[key].Description
			template.Parent.Desc.Visible = true
			template.Parent.Frame.Visible = false
			template.Parent.TextLabel.Visible = false
			template.Parent.TextLabel.Text = "[NO STATS AVAILABLE]"
		end

		local v3, _, fn = callback2(key, template:WaitForChild("ViewportFrame"))
		local heartbeatConnection
		heartbeatConnection = game:GetService("RunService").Heartbeat:Connect(function()
			if not v3.Parent then
				heartbeatConnection:Disconnect()
				fn()
			end
		end)
	end

	return inspectWeapon
end

return initInspect