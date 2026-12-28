local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")
local Value = require("@game/ReplicatedStorage/common/Fusion/State/Value")
local Graph = require("../../Graph")
local Fusion = require("@game/ReplicatedStorage/common/Fusion")
local MiscFunctions = require("../MiscFunctions")
local DamageFalloffUtil = require("@game/ReplicatedStorage/common/NPCs_Shared/Utils/DamageFalloffUtil")
local New, Children, FusionValue = Fusion.New, Fusion.Children, Fusion.Value

local v = {
	Damage = {
		Min = 0,
		Max = 250,
	},
	Reload = {
		Min = 0,
		Max = 8,
	},
	FireRate = {
		Min = 0,
		Max = 1300,
	},
	Spread = {
		Min = 0,
		Max = 10,
	},
	Piercing = {
		Min = 0,
		Max = 5,
	},
	PierceReduction = {
		Min = 0,
		Max = 1,
	},
	MaxTargets = {
		Min = 0,
		Max = 10,
	},
	Mobility = {
		Min = 0,
		Max = 2,
	},
	Control = {
		Min = 0,
		Max = 8,
	},
	Handling = {
		Min = 0,
		Max = 6,
	},
}

local result = utf8.char(176)
local dict = {
	Damage = 1,
	Reload = -1,
	FireRate = 1,
	Spread = -1,
	Piercing = 1,
	MaxTargets = 1,
	Mobility = 1,
	Control = 1,
	Handling = 1,
}
local dict2 = {
	["Pump Action"] = "Single",
	["Bolt Action"] = "Single",
	Auto = "Auto",
	["Semi-Auto"] = "Single",
	Burst = "Burst",
	Melee = "Melee",
}

local functions = {
	Damage = function(x): string
		return ("%d"):format(math.round(x))
	end,
	FireRate = function(x): string
		return ("%d"):format(math.round(x))
	end,
	Spread = function(p): string
		return ("%.1f" .. result):format(p)
	end,
	Piercing = function(p): string
		return ("%d"):format(p)
	end,
	MaxTargets = function(p): string
		return ("%d"):format(p)
	end,
	Control = function(p): string
		return ("%.1f"):format(p)
	end,
	Handling = function(p): string
		return ("%.1f"):format(p)
	end,
}

local function populateGraph(p, headShotMult)
	local damageAtDistances = {}
	for _, v in { "DMG", "HS DMG" } do
		local damageAtDistances2 = {}

		for i = 1, 100 do
			local damageAtDistance = DamageFalloffUtil.CalculateDamageAtDistance(p, i - 1)
			if v == "HS DMG" then
				damageAtDistance *= headShotMult
			end
			damageAtDistances2[i] = damageAtDistance
		end
		damageAtDistances[v] = damageAtDistances2
	end
	return damageAtDistances
end

local function init(parent)
	local value = FusionValue(false)
	local falloff = FusionValue(false)

	local ammo = parent.Ammo
	local modes = parent.Modes
	local _modesLabel = modes.ModesLabel
	local rows = parent.Rows
	rows.Mobility.Value.RichText = true

	local piercing = rows.Piercing
	local maxTargets = piercing:Clone()
	maxTargets.Name = "MaxTargets"
	for _, label in maxTargets:GetDescendants() do
		if label:IsA("TextLabel") and string.upper(label.Text) == "PIERCING" then
			label.Text = "MAX TARGETS"
		end
	end
	for _, guiObject in rows:GetChildren() do
		if guiObject:IsA("GuiObject") and guiObject.LayoutOrder > piercing.LayoutOrder then
			guiObject.LayoutOrder += 1
		end
	end
	maxTargets.LayoutOrder = piercing.LayoutOrder + 1
	maxTargets.Visible = false
	maxTargets.Parent = rows

	game:GetService("RunService"):IsStudio()
	local endTime = 0
	local v2
	local thread
	local done = false

	local graphFrame = require("./CreateGraphFrame")({
		isOpen = value,
		onClose = function()
			value:set(false)
		end,
	})
	graphFrame.Parent = parent.Parent
	local graph = Graph.new(graphFrame)
	graph.Resolution = 10

	local function cancelGraphUpdates()
		done = true
		v2 = nil
		if thread then
			task.cancel(thread)
			thread = nil
		end
	end
	parent.Destroying:Once(cancelGraphUpdates)
	graphFrame.Destroying:Once(cancelGraphUpdates)

	local buttonList = require("./CreateButtonList")({
		graphOpen = value,
		ButtonVisibility = { Falloff = falloff },
		onFalloff = function()
			value:set(not value:get())
		end,
	})
	buttonList.Parent = parent

	local state = {
		Damage = 30,
		HeadShotDamage = 60,
		ReloadTime = 2.5,
		EmptyReloadTime = 3,
		FireRate = 500,
		Spread = 7,
		Piercing = 1,
		PierceReduction = 0.5,
		Mobility = 1,
		PassiveMobility = 1,
		Control = 3.5,
		Handling = 3,
		Magazine = 30,
		Reserve = 180,
	}
	local clone = table.clone(state)

	local functions2 = {}

	function functions2:UpdatePlacement(kind: string)
		if kind == "Nodes" then
			parent.AnchorPoint = Vector2.new(1, 1)
			parent.Position = UDim2.new(0.99, 0, 0.99, 0)
			ammo.AnchorPoint = Vector2.new(1, 0.5)
			ammo.Position = UDim2.new(-0.05, 0, 0.5, 0)
			buttonList.Position = UDim2.fromScale(0, -0.4)
		else
			parent.AnchorPoint = Vector2.new(0, 1)
			parent.Position = UDim2.new(0.01, 0, 0.65, 0)
			ammo.AnchorPoint = Vector2.new(0, 0.5)
			ammo.Position = UDim2.new(1.05, 0, 0.5, 0)

			buttonList.Position = UDim2.fromScale(1.05, 0.8)
		end
	end

	function functions2:UpdateGraph(data)
		if done then
			return
		end
		if not data.DamageDropoff then
			v2 = nil
			falloff:set(false)
			value:set(false)
			return
		end
		falloff:set(true)

		local damageDropoff = {}
		for k, v in data.DamageDropoff do
			damageDropoff[k] = table.clone(v)
		end
		v2 = {
			Damage = data.Damage,
			DamageDropoff = damageDropoff,
			HeadShotMult = data.Multipliers and data.Multipliers.Head or data.HeadShotMult or 1,
		}

		if thread then
			return
		end

		thread = task.delay(math.max(0, endTime - os.clock()), function()
			while v2 and not done do
				local v = v2
				v2 = nil
				endTime = os.clock() + 0.15
				graph.Data = populateGraph(v, v.HeadShotMult)
				if v2 and not done then
					task.wait(math.max(0, endTime - os.clock()))
				end
			end
			thread = nil
		end)
	end

	function functions2:SetBaseStats(baseStats)
		calculateStats(baseStats, state)
		clone = table.clone(state)
		self:UpdateGraph(baseStats)
	end

	function functions2:UpdateStats(data)
		calculateStats(data, clone)
		self:UpdateGraph(data)
	end

	local function updateStatBar(key, p, value)
		local entry = dict[key]
		local entry2 = v[key]
		local difference = entry2.Max - entry2.Min
		local bar = rows[key].Bar
		local xScale = math.clamp((p - entry2.Min) / difference, 0, 1)
		local xScale2 = math.clamp((value - entry2.Min) / difference, 0, 1)

		local bar2

		if math.sign(xScale2 - xScale) == entry then
			bar2 = bar.GoodBar
			bar.BadBar.Visible = false
		else
			bar2 = bar.BadBar
			bar.GoodBar.Visible = false
		end
		bar2.Visible = true

		if xScale < xScale2 then
			bar.BaseBar.Size = UDim2.new(xScale, 0, 1, 0)
			bar2.Size = UDim2.new(xScale2 - xScale, 0, 1, 0)
			bar2.Position = UDim2.new(xScale, 0, 0, 0)
		else
			bar.BaseBar.Size = UDim2.new(xScale2, 0, 1, 0)
			bar2.Size = UDim2.new(xScale - xScale2, 0, 1, 0)
			bar2.Position = UDim2.new(xScale2, 0, 0, 0)
		end
	end

	function functions2:UpdateDisplay()
		local damage = clone.Damage
		local headShotDamage = clone.HeadShotDamage
		local midpoint = (state.Damage + state.HeadShotDamage) * 0.5
		local midpoint2 = (damage + headShotDamage) * 0.5
		rows.Damage.Value.Text = ('%d <font color="#f2b035">(%d)</font>'):format(damage, headShotDamage)
		updateStatBar("Damage", midpoint, midpoint2)

		local reloadTime = clone.ReloadTime
		local emptyReloadTime = clone.EmptyReloadTime
		local midpoint3 = (state.ReloadTime + state.EmptyReloadTime) * 0.5
		local midpoint4 = (reloadTime + emptyReloadTime) * 0.5
		rows.Reload.Value.Text = ("%.1f-%.1fs"):format(reloadTime, emptyReloadTime)
		updateStatBar("Reload", midpoint3, midpoint4)

		local piercing = state.Piercing
		local clonePiercing = clone.Piercing
		local pierceReduction = clone.PierceReduction
		rows.Piercing.Value.Text = if clonePiercing < 1
			then ("%d"):format(clonePiercing)
			else ('%d <font color="#f2b035">(x%.1f)</font>'):format(clonePiercing, pierceReduction)
		updateStatBar("Piercing", piercing, clonePiercing)

		rows.Mobility.Value.Text = ('%.2fx <font color="#f2b035">(%.2fx)</font>'):format(
			clone.Mobility,
			clone.PassiveMobility
		)
		updateStatBar("Mobility", state.Mobility, clone.Mobility)

		for k, state2 in state do
			local entry = clone[k]

			if k ~= "Damage" and k ~= "Piercing" and k ~= "PierceReduction" and k ~= "Mobility" and v[k] then
				local row = rows[k]
				row.Value.Text = functions[k](entry)
				updateStatBar(k, state2, entry)
			end
		end

		if not clone.IsMelee then
			local baseSpread = clone.BaseSpread
			if clone.ADSSpreadReduction then
				local product = baseSpread * clone.ADSSpreadReduction
				rows.Spread.Value.Text = (
					"%.1f" .. result .. ' <font color="#f2b035">(%.1f' .. result .. ")</font>"
				):format(
					baseSpread,
					product
				)
			end
		end

		ammo.Visible = not clone.IsMelee

		if clone.Magazine > state.Magazine then
			ammo.Magazine.AmountLabel.TextColor3 = Color3.fromRGB(112, 216, 107)
		elseif clone.Magazine < state.Magazine then
			ammo.Magazine.AmountLabel.TextColor3 = Color3.fromRGB(216, 90, 90)
		else
			ammo.Magazine.AmountLabel.TextColor3 = Color3.new(1, 1, 1)
		end
		ammo.Magazine.AmountLabel.Text = clone.Magazine

		if clone.Reserve > state.Reserve then
			ammo.Reserve.AmountLabel.TextColor3 = Color3.fromRGB(112, 216, 107)
		elseif clone.Reserve < state.Reserve then
			ammo.Reserve.AmountLabel.TextColor3 = Color3.fromRGB(216, 90, 90)
		else
			ammo.Reserve.AmountLabel.TextColor3 = Color3.new(1, 1, 1)
		end
		ammo.Reserve.AmountLabel.Text = clone.Reserve

		local function colorText(p): string -- 4 equivalent calls inferred from this helper
			return ('<font color="#f2b035">%s</font>'):format(p)
		end

		if clone.IsMelee then
			modes.ModesLabel.Text = colorText("MELEE") -- inferred equivalent call
		else
			local v3 = if clone.FireModes.Single then colorText("SINGLE") else "SINGLE" -- inferred equivalent call
			local v4 = if clone.FireModes.Burst then colorText("BURST") else "BURST" -- inferred equivalent call
			local v5 = if clone.FireModes.Auto then colorText("AUTO") else "AUTO" -- inferred equivalent call
			modes.ModesLabel.Text = ("%s | %s | %s"):format(v3, v4, v5)
		end

		rows.Control.Visible = not clone.IsMelee
		rows.Reload.Visible = not clone.IsMelee
		rows.Spread.Visible = not clone.IsMelee
		rows.MaxTargets.Visible = clone.IsMelee

		if clone.IsMelee then
			parent.Size = UDim2.new(0.45, 0, 0.184, 0)
		else
			parent.Size = UDim2.new(0.45, 0, 0.246, 0)
		end
	end

	return functions2
end

local function getAverageSpread(data)
	local keys = {
		"CrouchSpreadReduction",
		"ProneSpreadReduction",
		"ADSSpreadReduction",
		"MovementSpread",
		"AirSpread",
		"SlidingSpread",
		"DivingSpread",
		"ShootingSpreadIncrement",
		"ShootingSpreadDecay",
	}

	local count, sum = 1, 1
	for _, key in keys do
		local entry = data[key]
		if entry then
			sum += entry
			count += 1
		end
	end

	return sum / count * math.deg(data.BaseSpread)
end

function calculateStats(data, state)
	state.Damage = data.Damage
	state.HeadShotMult = data.Multipliers.Head or 1
	state.HeadShotDamage = data.Damage * state.HeadShotMult

	if data.IsMelee then
		state.IsMelee = true

		if data.MaxHitsPerEnemy then
			state.Damage *= data.MaxHitsPerEnemy
			state.HeadShotDamage *= data.MaxHitsPerEnemy
		end
		state.MaxTargets = data.MaxEnemiesPerSwing or 3

		state.Handling = (data.DrawSpeed + data.HolsterSpeed) / 2 * 2
	else
		state.IsMelee = false

		if data.DamageDropoff then
			state.DamageDropoff = data.DamageDropoff
		end

		state.FireModes = {}
		for _, key in data.FireMode do
			state.FireModes[dict2[key]] = true
		end

		if data.BulletsPerShot then
			state.Damage *= data.BulletsPerShot
			state.HeadShotDamage *= data.BulletsPerShot
		end

		state.ReloadTime = data.ReloadTime
		state.EmptyReloadTime = data.EmptyReloadTime

		if data.UsesLoadLoop then
			state.ReloadTime = data.LoadStartTime + data.InsertTime

			if data.LoadStartEmptyTime then
				state.EmptyReloadTime = data.LoadStartEmptyTime + data.InsertTime * (data.Ammo - 1) + data.LoadStopTime
			else
				state.EmptyReloadTime = data.LoadStartTime + data.InsertTime * data.Ammo + data.LoadStopTime
			end
		end

		state.Spread = getAverageSpread(data)
		state.BaseSpread = math.deg(data.BaseSpread)
		state.ADSSpreadReduction = data.ADSSpreadReduction
		state.Control = v.Control.Max - (data.VerticalRecoil + data.HorizontalRecoil) * 0.5
		state.Handling = (data.ADSSpeed + data.DrawSpeed + data.HolsterSpeed) / 3 * 2
		state.Magazine = data.Ammo
		state.Reserve = data.StoredAmmo
	end

	state.Piercing = data.Penetration
	state.PierceReduction = data.PenetrationReduction
	state.FireRate = 1 / data.DelayPerShot * 60
	state.Mobility = data.EquippedWalkspeedMultiplier or 1
	state.PassiveMobility = data.HolsteredWalkspeedMultiplier or 1
end

return init