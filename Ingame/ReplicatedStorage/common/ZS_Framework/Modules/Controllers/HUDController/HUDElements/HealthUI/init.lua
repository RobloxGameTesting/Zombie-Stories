local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local SoundService = game:GetService("SoundService")

local Fusion = require(ReplicatedStorage.Packages.Fusion)
local scoped = Fusion.scoped
local peek = Fusion.peek

local HUDService = require("@game/ReplicatedStorage/common/HUDService")
local PlayerHandler = require("@game/ReplicatedStorage/common/PlayerHandler")
local ClassMirror = require("@game/ReplicatedStorage/common/NPCs_Shared/Utils/ClassMirror")
local HurtOverlay = require("@self/HurtOverlay")
local ShieldHitEffect = require("@self/ShieldHitEffect")
local HealthUI = require("@self/Components/HealthUI")

local scope = scoped(Fusion)

local healthPercentage = scope:Value(1)
local healthText = scope:Value("100 / 100")
local healthColor = scope:Value(Color3.fromRGB(178, 255, 161))
local playerFrameColor = scope:Value(Color3.fromRGB(39, 53, 66))
local overlineTransparency = scope:Value(NumberSequence.new({
	NumberSequenceKeypoint.new(0, 1),
	NumberSequenceKeypoint.new(0.01, 0),
	NumberSequenceKeypoint.new(0.02, 1),
	NumberSequenceKeypoint.new(1, 1),
}))
local underlineTransparency = scope:Value(NumberSequence.new({
	NumberSequenceKeypoint.new(0, 1),
	NumberSequenceKeypoint.new(0.5, 1),
	NumberSequenceKeypoint.new(1, 0),
}))
local state = scope:Value(true)
local shieldPercentage = scope:Value(0)
local shieldVisible = scope:Value(false)
local shieldBroken = scope:Value(false)
local shieldBgTransparency = scope:Value(0.5)

local sounds = {
	Alert = scope:New("Sound")({
		Name = "ShieldAlert",
		Volume = 1,
		Parent = SoundService,
		Looped = true,
		SoundId = "rbxassetid://5201662731",
	}),
	Recharge = scope:New("Sound")({
		Name = "ShieldRecharge",
		Volume = 1,
		Parent = SoundService,
		SoundId = "rbxassetid://187933025",
	}),
	Broken = scope:New("Sound")({
		Name = "ShieldBroken",
		Volume = 1,
		Parent = SoundService,
		SoundId = "rbxassetid://5201662997",
	}),
	Damaged = scope:New("Sound")({
		Name = "ShieldDamaged",
		Volume = 1,
		Parent = SoundService,
		SoundId = "rbxassetid://5201682882",
		PlaybackSpeed = 0.85,
		[Fusion.Children] = {
			scope:New("EqualizerSoundEffect")({
				HighGain = -20,
				MidGain = -6,
				LowGain = 3,
			}),
		},
	}),
}

local healthUI = HealthUI({
	scope = scope,
	healthPercentage = healthPercentage,
	healthText = healthText,
	healthColor = healthColor,
	playerFrameColor = playerFrameColor,
	overlineTransparency = overlineTransparency,
	underlineTransparency = underlineTransparency,
	shieldPercentage = shieldPercentage,
	shieldVisible = shieldVisible,
	shieldBroken = shieldBroken,
	shieldBgTransparency = shieldBgTransparency,
})

local screenGui = healthUI.screenGui
local playerFrame = healthUI.playerFrame

local figureClone = script.Figure:Clone()
local OtherPlayers = script.OtherPlayers
local Player = OtherPlayers:WaitForChild("Player")
Player.Visible = false
local byPlayer = {}

local instance = PlayerHandler:WaitForPlayerState(Players.LocalPlayer)
local v = 1

local flag = false
local colors = {
	Low = Color3.fromRGB(255, 148, 148),
	Medium = Color3.fromRGB(255, 249, 158),
	High = Color3.fromRGB(178, 255, 161),
}
local kind = "Downed"
local duration = 30
local currentHealth = 100

local v2 = false
local elapsed = 0

local images = {
	Assault = "rbxassetid://4458718282",
	Medic = "rbxassetid://2706886795",
	Sniper = "rbxassetid://4458692655",
	Support = "rbxassetid://2706886028",
	Arcade = "rbxassetid://112766246588072",
}

scope:Observer(state):onChange(function()
	screenGui.Enabled = peek(state)
end)

healthText:set(string.format("%d / %d", math.ceil(instance.HP), math.ceil(instance.MaxHP)))

local HealthUI2 = {}
HealthUI2.IsShowing = true

function HealthUI2:Show()
	state:set(true)
	HealthUI2.IsShowing = true
end

function HealthUI2:Hide()
	state:set(false)
	HealthUI2.IsShowing = false
end

local function DownedTheme() -- 1 equivalent call inferred from this helper
	playerFrameColor:set(Color3.fromRGB(66, 26, 26))
	healthColor:set(Color3.fromRGB(255, 78, 78))
end

local function AliveTheme() -- 1 equivalent call inferred from this helper
	playerFrameColor:set(Color3.fromRGB(39, 53, 66))
	healthColor:set(Color3.fromRGB(178, 255, 161))
end

local function ReviveTheme() -- 2 equivalent calls inferred from this helper
	playerFrameColor:set(Color3.fromRGB(66, 66, 66))
	healthColor:set(Color3.fromRGB(255, 255, 255))
end

local function setCirclePercentage(circlePercentage: number) -- 7 equivalent calls inferred from this helper
	healthPercentage:set(circlePercentage)
end

local function garbage(count: number): string
	local chars = table.create(count)
	for i = 1, count do
		local randomValue = math.random(1, 14)
		chars[i] = string.sub("0123456789#?%!", randomValue, randomValue)
	end
	return table.concat(chars)
end

local function scrambleHealth()
	local list = { colors.Low, colors.Medium, colors.High }
	healthText:set(garbage(math.random(2, 3)) .. " / " .. garbage(3))
	healthColor:set(list[math.random(1, #list)])
	v = 1 + math.random() * 2
	setCirclePercentage(math.random()) -- inferred equivalent call
end

local sum = 0
RunService.RenderStepped:Connect(function(dt: number)
	if not screenGui.Enabled then
		return
	end

	local maxHP = instance.MaxHP

	sum += dt * v

	local time = sum % 1

	local time2 = (time - 0.5) % 1
	local flag = time < 0.5

	local numberSequenceKeypoints = {
		NumberSequenceKeypoint.new(math.max(time - 0.5, 0), if flag then 0.5 / time else 1),
		NumberSequenceKeypoint.new(time, 0),
		NumberSequenceKeypoint.new(math.min(time + 0.01, 1), 1),
		NumberSequenceKeypoint.new(1, if flag then time / 0.5 else 1),
	}

	local numberSequenceKeypoints2 = {
		NumberSequenceKeypoint.new(0, 1),
		NumberSequenceKeypoint.new(math.max(time - 0.01, 0), 1),
		NumberSequenceKeypoint.new(time, 0),
		NumberSequenceKeypoint.new(math.min(time + 0.01, 1), 0),
		NumberSequenceKeypoint.new(math.min(time + 0.02, 1), 1),
		NumberSequenceKeypoint.new(1, 1),
	}

	if flag then
		table.insert(numberSequenceKeypoints, 4, NumberSequenceKeypoint.new(time2, 1))
	else
		table.insert(numberSequenceKeypoints, 1, NumberSequenceKeypoint.new(0, 1))
	end

	underlineTransparency:set(NumberSequence.new(numberSequenceKeypoints))
	overlineTransparency:set(NumberSequence.new(numberSequenceKeypoints2))

	if instance.InSwanSong then
		if kind ~= "SwanSong" then
			kind = "SwanSong"
			ReviveTheme() -- inferred equivalent call
		end

		local timeLeft = math.max(0, instance.SwanSongEndTime - workspace:GetServerTimeNow())
		setCirclePercentage(timeLeft / 4) -- inferred equivalent call
		healthText:set(string.format("%.1f", timeLeft))
	elseif instance.IsDowned and instance.StatusEffects.Downed then
		if instance.StatusEffects.Downed.ReviveProgress > 0 and kind ~= "Revive" then
			kind = "Revive"
			ReviveTheme() -- inferred equivalent call
		elseif instance.StatusEffects.Downed.ReviveProgress <= 0 and kind ~= "Downed" then
			kind = "Downed"
			DownedTheme() -- inferred equivalent call
		end
	elseif not instance.IsDowned and kind ~= "Alive" then
		kind = "Alive"
		AliveTheme() -- inferred equivalent call
		setCirclePercentage(instance.HP / instance.MaxHP) -- inferred equivalent call
	end

	if instance.IsDowned and instance.StatusEffects.Downed then
		if instance.StatusEffects.Downed.ReviveProgress > 0 then
			setCirclePercentage(instance.StatusEffects.Downed.ReviveProgress / 1) -- inferred equivalent call
			local rounded = math.ceil(instance.StatusEffects.Downed.ReviveProgress / 1 * 100)
			if rounded == 100 then
				healthText:set(tostring(math.ceil(currentHealth / maxHP * 100)))
			else
				healthText:set(rounded .. "%")
			end
		else
			if instance.StatusEffects.Downed.Duration > duration then
				duration = instance.StatusEffects.Downed.Duration
			end
			setCirclePercentage(instance.StatusEffects.Downed.Duration / duration) -- inferred equivalent call
			healthText:set(tostring(math.ceil(instance.StatusEffects.Downed.Duration)))
		end
	end

	if v2 and kind == "Alive" then
		elapsed += dt
		if elapsed >= 1 / 12 then
			elapsed = 0
			scrambleHealth()
		end
	end
end)

instance.Damaged:Connect(function(_: number, _: number, p)
	if p and not v2 then
		local liveDamagePos = ClassMirror:GetLiveDamagePos(p)
		if liveDamagePos then
			local hurtArrowClone = script.HurtArrow:Clone()
			if p.arrowColor then
				hurtArrowClone.lockdir.ImageColor3 = p.arrowColor
			end
			hurtArrowClone.Parent = Players.LocalPlayer.PlayerGui
			local renderSteppedConnection
			local endTime = os.clock() + 1
			renderSteppedConnection = RunService.RenderStepped:connect(function(dt)
				local liveDamagePos2, v = ClassMirror:GetLiveDamagePos(p)
				if v then
					liveDamagePos = liveDamagePos2
				end
				local lockdir = hurtArrowClone.lockdir
				local list = { Players.LocalPlayer.Character:GetPivot().Position, liveDamagePos }
				local direction = (
					list[2]
					- Vector3.new(0, list[2].Y, 0)
					- (list[1] - Vector3.new(0, list[1].Y, 0))
				).unit
				local rotation = math.deg(math.atan2(
					workspace.Camera.CFrame.lookVector.Z,
					workspace.Camera.CFrame.lookVector.X
				))
					* -1
					+ math.deg(math.atan2(direction.Z, direction.X))
				lockdir.Rotation = rotation
				if os.clock() > endTime then
					lockdir.ImageTransparency += dt
					if lockdir.ImageTransparency >= 1 then
						renderSteppedConnection:Disconnect()
						hurtArrowClone:Destroy()
						renderSteppedConnection = nil
					end
				end
			end)
		end
	end
end)

local function showHealth(x: number)
	local maxHP = instance.MaxHP

	local v3
	if x <= maxHP * 0.4 then
		v3 = colors.Low
	elseif x <= maxHP * 0.6 then
		v3 = colors.Medium
	else
		v3 = colors.High
	end

	healthText:set(string.format("%d / %d", math.ceil(x), math.ceil(maxHP)))
	healthColor:set(v3)

	v = (1 - x / maxHP) * 2 + 1

	setCirclePercentage(x / maxHP) -- inferred equivalent call
end

function HealthUI2:SetObscured(suppressed: boolean)
	v2 = suppressed
	HurtOverlay.SetSuppressed(suppressed)
	if not suppressed then
		showHealth(instance.HP)
	end
end

instance.HealthChanged:Connect(function(health: number, p: number)
	local difference = p - health

	currentHealth = health

	if not v2 then
		showHealth(health)

		if difference > 0 then
			HurtOverlay.DamageTaken(health)
		elseif difference < -1 and not flag then
			HurtOverlay.Healed(health)
		end
	end

	flag = health <= 0
end)

local currentSpartanShield = 0
local flag2 = false
local renderSteppedConnection

local function stopShieldBrokenEffect() -- 4 equivalent calls inferred from this helper
	shieldBroken:set(false)
	shieldBgTransparency:set(0.5)
	if renderSteppedConnection then
		renderSteppedConnection:Disconnect()
		renderSteppedConnection = nil
	end
end

local function updateShieldUI()
	local spartanShield = instance.SpartanShield or 0
	local spartanShieldMax = instance.SpartanShieldMax or 0

	local flag = spartanShieldMax > 0

	shieldVisible:set(flag)
	shieldPercentage:set(if flag then spartanShield / spartanShieldMax else 0)

	if instance.IsDowned then
		stopShieldBrokenEffect() -- inferred equivalent call
		currentSpartanShield = spartanShield
		return
	end

	if spartanShield < currentSpartanShield then
		flag2 = true
		if not v2 then
			local hp = instance.HP
			task.defer(function()
				ShieldHitEffect.Play(instance.HP >= hp)
			end)
		end
		if spartanShield > 0 then
			sounds.Damaged:Play()
		else
			shieldBroken:set(true)
			sounds.Broken:Play()

			local alertClone = sounds.Alert:Clone()
			alertClone.Parent = SoundService
			alertClone:Play()
			task.delay(1, function()
				for _ = 1, 10 do
					alertClone.Volume *= 0.8
					task.wait(0.05)
				end
				alertClone:Stop()
				alertClone:Destroy()
			end)

			if not renderSteppedConnection then
				renderSteppedConnection = RunService.RenderStepped:Connect(function()
					if instance.IsDowned or not peek(shieldBroken) then
						stopShieldBrokenEffect() -- inferred equivalent call
						return
					end

					local angle = tick() * 10 % 3 * math.pi / 2
					shieldBgTransparency:set((math.sin(angle) + 1) / 4)
				end)
			end
		end
	elseif spartanShield > currentSpartanShield and flag2 then
		stopShieldBrokenEffect() -- inferred equivalent call

		sounds.Recharge:Play()
		flag2 = false
	end

	currentSpartanShield = spartanShield
end

instance:GetPropertyChangedSignal("IsDowned"):Connect(function()
	if instance.IsDowned then
		stopShieldBrokenEffect() -- inferred equivalent call
	end
end)

instance:GetPropertyChangedSignal("SpartanShield"):Connect(updateShieldUI)
instance:GetPropertyChangedSignal("SpartanShieldMax"):Connect(updateShieldUI)

instance:GetPropertyChangedSignal("MaxHP"):Connect(function(x: number)
	if v2 then
		return
	end
	local hp = instance.HP
	healthText:set(string.format("%d / %d", math.ceil(hp), math.ceil(x)))
	setCirclePercentage(hp / x) -- inferred equivalent call
end)

updateShieldUI()

local function getBodyAttachment(figure, childName: string)
	local child
	repeat
		child = figure:FindFirstChild(childName, true)
		task.wait(0.1)
	until child ~= nil
	return child
end

local function placeAccessories(figure)
	for _, accessory in figure:GetChildren() do
		if accessory:IsA("Accessory") then
			local basePart = accessory:FindFirstChildWhichIsA("BasePart")
			local attachment = basePart:FindFirstChildOfClass("Attachment")

			task.defer(function()
				local bodyAttachment = getBodyAttachment(figure, attachment.Name)
				local parent = bodyAttachment.Parent
				basePart.CFrame = parent.CFrame * bodyAttachment.CFrame * attachment.CFrame:Inverse()
			end)
		end
	end
end

task.defer(function()
	local humanoidDescription
	repeat
		local success = pcall(function()
			humanoidDescription = Players:GetHumanoidDescriptionFromUserId(if tonumber(Players.LocalPlayer.UserId) > 0 then Players.LocalPlayer.UserId else 8351982)
		end)
		if not success then
			task.wait(1)
		end
	until success

	local camera = Instance.new("Camera")
	camera.FieldOfView = 70

	camera.CFrame = CFrame.new(
		-426.923065, 6.61176538, 297.054443,
		-0.888728499, -0.0244553108, 0.45778212,
		-0.0000308100134, 0.998579323, 0.053285595,
		-0.45843485, 0.0473422967, -0.887466669
	)
	camera.Parent = playerFrame
	playerFrame.CurrentCamera = camera

	figureClone.Parent = playerFrame
	figureClone:WaitForChild("Humanoid"):ApplyDescriptionReset(humanoidDescription)
	placeAccessories(figureClone)
end)

local function setupOtherPlayersHealthBars()
	local values = workspace:FindFirstChild("Values")
	local isLobby = values and values:FindFirstChild("IsLobby")
	if isLobby and isLobby.Value then
		return
	end

	if Players.LocalPlayer.PlayerScripts:FindFirstChild("ArcadeClient") then
		return
	end

	OtherPlayers.Parent = screenGui
	OtherPlayers.Visible = false

	local color = Color3.fromRGB(100, 180, 255)

	local function updateOtherPlayersVisibility() -- 2 equivalent calls inferred from this helper
		OtherPlayers.Visible = next(byPlayer) ~= nil
	end

	local function removeOtherPlayer(player)
		local entry = byPlayer[player]
		if not entry then
			return
		end

		if entry.healthConn then
			entry.healthConn:Disconnect()
		end
		if entry.shieldConns then
			for _, shieldConn in entry.shieldConns do
				shieldConn:Disconnect()
			end
		end

		entry.Frame:Destroy()
		byPlayer[player] = nil
		updateOtherPlayersVisibility() -- inferred equivalent call
	end

	local function applyHealthToBar(healthBarColor, p: number?, max: number?)
		max = max or 100
		p = math.clamp(p or max, 0, max)

		local backgroundColor
		if p <= max * 0.4 then
			backgroundColor = colors.Low
		elseif p <= max * 0.6 then
			backgroundColor = colors.Medium
		else
			backgroundColor = colors.High
		end

		healthBarColor.BackgroundColor3 = backgroundColor
		local xScale = if max > 0 then p / max else 0
		healthBarColor.Size = UDim2.new(xScale, 0, 1, 0)
	end

	local function addOtherPlayer(player)
		if player == Players.LocalPlayer or byPlayer[player] then
			return
		end

		local playerClone = Player:Clone()
		playerClone.Visible = true
		playerClone.Name = player.Name
		playerClone.Parent = Player.Parent
		playerClone.Username.Text = player.Name

		local class = "Assault"
		local loadingStatus = workspace:FindFirstChild("LoadingStatus")

		if loadingStatus and loadingStatus:FindFirstChild("Players") then
			local player2 = loadingStatus.Players:FindFirstChild(player.Name)
			if player2 and player2:FindFirstChild("Class") then
				class = player2.Class.Value
			end
		end

		playerClone.HealthBar.Class.Image = images[class] or "rbxassetid://4458718282"

		byPlayer[player] = { Frame = playerClone }
		updateOtherPlayersVisibility() -- inferred equivalent call

		task.spawn(function()
			local success, result = pcall(function()
				return PlayerHandler:WaitForPlayerState(player)
			end)

			if not success or not result or not byPlayer[player] then
				return
			end

			local healthBarColor = playerClone.HealthBar.HealthBarColor
			local entry = byPlayer[player]

			local function updateHealth(p: number) -- 2 equivalent calls inferred from this helper
				if not byPlayer[player] then
					return
				end

				applyHealthToBar(healthBarColor, p, result.MaxHP)
			end

			entry.healthConn = result.HealthChanged:Connect(function(health: number)
				updateHealth(health) -- inferred equivalent call
			end)

			updateHealth(result.HP or result.MaxHP or 0) -- inferred equivalent call

			local shieldFill = Instance.new("Frame")
			shieldFill.Name = "ShieldFill"
			shieldFill.BorderSizePixel = 0
			shieldFill.BackgroundColor3 = color
			shieldFill.BackgroundTransparency = 0.45
			shieldFill.ZIndex = healthBarColor.ZIndex + 1
			shieldFill.Visible = false
			local uiCorner = healthBarColor:FindFirstChildOfClass("UICorner")
			if uiCorner then
				uiCorner:Clone().Parent = shieldFill
			end
			shieldFill.Parent = playerClone.HealthBar

			local function updateShield() -- 1 equivalent call inferred from this helper
				local spartanShieldMax = result.SpartanShieldMax or 0
				local spartanShield = math.clamp(result.SpartanShield or 0, 0, math.max(spartanShieldMax, 0))
				shieldFill.Visible = spartanShieldMax > 0 and spartanShield > 0
				shieldFill.Size = UDim2.fromScale(
					if spartanShieldMax > 0 then spartanShield / spartanShieldMax else 0,
					1
				)
			end

			entry.shieldConns = {
				result:GetPropertyChangedSignal("SpartanShield"):Connect(updateShield),
				result:GetPropertyChangedSignal("SpartanShieldMax"):Connect(updateShield),
			}
			updateShield() -- inferred equivalent call
		end)
	end

	for _, player in Players:GetPlayers() do
		addOtherPlayer(player)
	end

	Players.PlayerAdded:Connect(addOtherPlayer)
	Players.PlayerRemoving:Connect(removeOtherPlayer)
end

task.defer(setupOtherPlayersHealthBars)

return HealthUI2