local TweenService = game:GetService("TweenService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Players = game:GetService("Players")

local zap = require("@game/ReplicatedStorage/common/zap")
local LookAngleInbox = require(script.Parent.Parent.Utils.LookAngleInbox)

local CurrentCamera = workspace.CurrentCamera
local common = ReplicatedStorage.common
local sharedResources = ReplicatedStorage.common:WaitForChild("SharedResources")
local assets = sharedResources:WaitForChild("Assets")
local Utils = script.Parent.Parent.Utils
local redEvents = ReplicatedStorage.common.RedEvents

local WepConfig = require(common:WaitForChild("WepConfig"))
local Promise = require(common:WaitForChild("Promise"))
local PlayerHandler = require(common:WaitForChild("PlayerHandler"))
local FlashlightController = require("./FlashlightController")

local ClassMirror = require(ReplicatedStorage.common.NPCs_Shared.Utils.ClassMirror)
local CharacterAnimator = require(script.Parent.Parent.Utils:WaitForChild("CharacterAnimator"))
local Settings = require(ReplicatedStorage.common.Settings)
local peek = require(ReplicatedStorage.Packages.Fusion).peek

local WorldViewmodel = require("../Classes/WorldViewmodel")
local WorldWeapon = require("../Classes/WorldWeapon")
local BulletUtil = require(Utils:WaitForChild("BulletUtil"))
local RaycastUtil = require(Utils:WaitForChild("RaycastUtil"))

local GunID = require(common:WaitForChild("GunID"))

local FrameworkEvents = require(redEvents.Framework.FrameworkEvents)
local isLobby = workspace.Values:FindFirstChild("IsLobby") ~= nil and workspace.Values.IsLobby.Value
local enableLobbyPeerReplication = workspace.Values:GetAttribute("EnableLobbyPeerReplication")
local flag = not isLobby or enableLobbyPeerReplication == true
local playersByName = {}
local valuesByKey = {}

local base = 0

local animationIdSet = { ["rbxassetid://180426354"] = true }

local function reliefIKDisabled(): boolean -- 3 equivalent calls inferred from this helper
	if not isLobby then
		return false
	end
	return workspace.Values:GetAttribute("LobbyReliefIK") == true
end

local function applyProceduralIKSetting()
	local ikEnabled = peek(Settings.Graphics.ProceduralAnimations) and not reliefIKDisabled() -- inferred equivalent call
	for _, value in valuesByKey do
		if value.Animator then
			value.Animator:SetIKEnabled(ikEnabled)
		end
	end
end

Settings.SettingsChanged:Connect(function(list)
	if list and list[1] == "Graphics" and list[2] == "ProceduralAnimations" then
		applyProceduralIKSetting()
	end
end)

local now = os.clock()
local currentPitch
local currentYaw

local priority = Enum.RenderPriority.Character.Value + 1

local cframe = CFrame.new(0, -0.5, 0, -1, 0, 0, 0, 0, 1, 0, 1, -0)
local cframe2 = CFrame.new(0, 0, 0, -1, 0, 0, 0, 0, 1, 0, 1, -0)
local cframe3 = CFrame.new(0, -0.25, 0) * CFrame.Angles(0, math.pi, 0)
local cframe4 = CFrame.new(0, -0.25, 0) * cframe2
local v = if isLobby then 0.25 else 0.1

if isLobby then
	workspace.Values:GetAttributeChangedSignal("EnableLobbyPeerReplication"):Connect(function()
		flag = workspace.Values:GetAttribute("EnableLobbyPeerReplication") == true
	end)
	workspace.Values:GetAttributeChangedSignal("LobbyReliefIK"):Connect(applyProceduralIKSetting)
end

local cframe5 = CFrame.new(0, -0.15, -0.3) * CFrame.Angles(math.rad(30), 0, 0)

local cframe6 = CFrame.new(-0.3, -0.5, -0.2) * CFrame.Angles(math.rad(35), math.rad(-15), 0)
local cframe7 = CFrame.new(0.25, 0, 0) * CFrame.Angles(0, math.rad(-10), 0)
local cframe8 = CFrame.new(-0.25, 0, 0) * CFrame.Angles(0, math.rad(10), 0)
local cframe9 = CFrame.new(-0.25, 0, -0.1) * CFrame.Angles(0, math.rad(10), 0)

local function GetMirroredCFrame(cframe: CFrame): CFrame -- 1 equivalent call inferred from this helper
	return CFrame.fromMatrix(cframe.Position, cframe.XVector * -1, cframe.YVector, cframe.ZVector)
end

local function GetPlayerSkinColor(player)
	local character = player and player.Character
	local color = Color3.fromRGB(255, 204, 153)

	if character then
		local bodyColors = character:FindFirstChildOfClass("BodyColors")
		if bodyColors then
			return bodyColors.RightArmColor3 or bodyColors.LeftArmColor3 or color
		end
		local rightArm = character:FindFirstChild("Right Arm")
		if rightArm then
			color = rightArm.Color
		end
	end

	return color
end

local function CreateMirroredArmModel(parent, player)
	local rightArm = assets:FindFirstChild("RightArm")
	if not rightArm then
		warn("[ReplicationController] Could not find RightArm template for dual wield arm model")
		return nil
	end

	local rightArm2 = parent:FindFirstChild("Right Arm")
	if not rightArm2 then
		return nil
	end

	local dualWieldArmModel = rightArm:Clone()
	dualWieldArmModel.Name = "DualWieldArmModel"
	dualWieldArmModel.CanCollide = false
	dualWieldArmModel.Anchored = false

	dualWieldArmModel.Color = GetPlayerSkinColor(player)

	local fileMesh = dualWieldArmModel:FindFirstChildOfClass("FileMesh")
		or dualWieldArmModel:FindFirstChildOfClass("SpecialMesh")
	if fileMesh then
		fileMesh.Scale = Vector3.new(-1, 1, 1)
	end

	local armModelWeld = Instance.new("Motor6D")
	armModelWeld.Name = "ArmModelWeld"
	armModelWeld.Part0 = rightArm2
	armModelWeld.Part1 = dualWieldArmModel
	armModelWeld.C0 = CFrame.Angles(0, -math.pi, 0)
	armModelWeld.C1 = CFrame.new(0, 0, 0)
	armModelWeld.Parent = dualWieldArmModel

	dualWieldArmModel.Parent = parent

	return dualWieldArmModel
end

local function round(number, value: number?): number? -- 3 equivalent calls inferred from this helper
	return tonumber(string.format("%." .. (value or 0) .. "f", number))
end
local function roundVector(vector, value)
	return round(vector.X, value), round(vector.Y, value), round(vector.Z, value) -- inferred equivalent call
end
local function isInView(worldPoint: Vector3): boolean
	if isLobby then
		local viewportPoint = CurrentCamera:WorldToViewportPoint(worldPoint)
		local viewportSize = CurrentCamera.ViewportSize

		return viewportPoint.Z > 0
			and viewportPoint.X >= -48
			and viewportPoint.Y >= -48
			and viewportPoint.X <= viewportSize.X + 48
			and viewportPoint.Y <= viewportSize.Y + 48
	end
	local lookVector = CurrentCamera.CFrame.LookVector
	local difference = worldPoint - CurrentCamera.CFrame.Position

	local v = CurrentCamera.FieldOfView + 2
	local angle = math.floor(math.deg(difference.Unit:Angle(lookVector)))

	return v >= angle
end

local ReplicationController = {}

function ReplicationController.Init()
	local function cleanPlayer(player)
		if valuesByKey[player] then
			if valuesByKey[player].LookAttachment then
				valuesByKey[player].LookAttachment:Destroy()
			end
			if valuesByKey[player].WorldModel then
				DestroyModel(valuesByKey[player])
			end
			if valuesByKey[player].SecondaryWorldModel then
				DestroySecondaryModel(valuesByKey[player])
			end
			if valuesByKey[player].OffHandWorldModel then
				DestroyOffHandModel(valuesByKey[player])
			end
			if valuesByKey[player].Animator then
				valuesByKey[player].Animator:Destroy()
			end
		end
		playersByName[player.Name] = nil
		valuesByKey[player] = nil
	end

	local characterLoaded = FrameworkEvents.CharacterLoaded

	local function CharAdded(parent, player)
		local function finishLocalCharacterReady() -- 5 equivalent calls inferred from this helper
			if player == game.Players.LocalPlayer then
				characterLoaded:FireServer()
			end
		end

		if valuesByKey[player] then
			if valuesByKey[player].LookAttachment then
				valuesByKey[player].LookAttachment:Destroy()
			end
			if valuesByKey[player].WorldModel then
				DestroyModel(valuesByKey[player])
			end
			if valuesByKey[player].SecondaryWorldModel then
				DestroySecondaryModel(valuesByKey[player])
			end
			if valuesByKey[player].OffHandWorldModel then
				DestroyOffHandModel(valuesByKey[player])
			end
			if valuesByKey[player].Animator then
				valuesByKey[player].Animator:Destroy()
			end
		end

		local humanoid = parent:FindFirstChildOfClass("Humanoid") or parent:WaitForChild("Humanoid", 5)
		local humanoidRootPart = parent:FindFirstChild("HumanoidRootPart") or parent:WaitForChild("HumanoidRootPart", 5)
		local head = parent:FindFirstChild("Head") or parent:WaitForChild("Head", 5)
		valuesByKey[player].HRP = humanoidRootPart
		valuesByKey[player].Head = head

		if not humanoid or not humanoid:IsA("Humanoid") then
			warn("[ReplicationController] Character has no Humanoid:", parent:GetFullName())
			finishLocalCharacterReady() -- inferred equivalent call
		elseif humanoid.RigType ~= Enum.HumanoidRigType.R6 then
			warn("[ReplicationController] R6 replication setup skipped for unsupported rig:", humanoid.RigType.Name)
			finishLocalCharacterReady() -- inferred equivalent call
		else
			local torso = parent:FindFirstChild("Torso") or parent:WaitForChild("Torso", 5)
			if not humanoidRootPart or not head or not torso then
				warn("[ReplicationController] R6 character is missing a required body part:", parent:GetFullName())
				finishLocalCharacterReady() -- inferred equivalent call
			else
				local neck = torso:FindFirstChild("Neck") or torso:WaitForChild("Neck", 5)
				if not neck then
					warn("[ReplicationController] R6 character is missing Torso.Neck:", parent:GetFullName())
					finishLocalCharacterReady() -- inferred equivalent call
					return
				end

				local headcopy = head:Clone()
				headcopy:ClearAllChildren()
				headcopy.Name = "HEADCOPY"
				headcopy.Transparency = 1
				headcopy.CollisionGroup = "Player"

				local neckClone = neck:Clone()
				neckClone.Name = "NeckClone"
				neckClone.Part1 = headcopy
				neckClone.C0 = neck.C0
				neckClone.C1 = neck.C1
				neckClone.Parent = torso

				headcopy.Parent = parent

				valuesByKey[player].HeadCopy = headcopy
				valuesByKey[player].Head = head
				valuesByKey[player].HRP = humanoidRootPart
				valuesByKey[player].RootJoint = humanoidRootPart:WaitForChild("RootJoint", 5)
				valuesByKey[player].Shoulders = {}
				valuesByKey[player].LastLookAngleTick = 0
				local leftShoulder = torso:WaitForChild("Left Shoulder", 5)
				local rightShoulder = torso:WaitForChild("Right Shoulder", 5)
				if leftShoulder then
					table.insert(valuesByKey[player].Shoulders, leftShoulder)
				end
				if rightShoulder then
					table.insert(valuesByKey[player].Shoulders, rightShoulder)
				end

				if player ~= game.Players.LocalPlayer then
					valuesByKey[player].Animator = CharacterAnimator.new(parent, false)
					if valuesByKey[player].Animator then
						valuesByKey[player].Animator:SetRaycastParams(RaycastUtil:GetAltRaycastParams())
						valuesByKey[player].Animator:SetIKEnabled(
							peek(Settings.Graphics.ProceduralAnimations) and not reliefIKDisabled() -- inferred equivalent call
						)
					end

					local humanoid2 = parent:FindFirstChildOfClass("Humanoid")
					local animator = humanoid2 and humanoid2:FindFirstChildOfClass("Animator")
					if animator then
						animator.AnimationPlayed:Connect(function(animationTrack)
							if
								animationTrack.Animation
								and animationTrack.Animation.Name == "Animation"
								and animationIdSet[animationTrack.Animation.AnimationId]
							then
								animationTrack:Stop(0)
							end
						end)
					end
				end
				valuesByKey[player].LookAttachment = Instance.new("Attachment")
				valuesByKey[player].LookAttachment.WorldCFrame = torso.CFrame + torso.CFrame.LookVector * 3
				valuesByKey[player].LookAttachment.Parent =
					if player == game.Players.LocalPlayer then workspace.Terrain else humanoidRootPart

				valuesByKey[player].Neck = neck
				valuesByKey[player].NeckCF = CFrame.new()
				if player ~= game.Players.LocalPlayer then
					valuesByKey[player].LookAttachment.CFrame = CFrame.new(0, 0, -5)
					valuesByKey[player].LookGoal = 0
					valuesByKey[player].YawGoal = 0
				end

				if player == game.Players.LocalPlayer then
					finishLocalCharacterReady() -- inferred equivalent call
				else
					local vehicle = parent:WaitForChild("Vehicle", 2)
					if vehicle then
						vehicle:Destroy()
					end
				end
			end
		end
	end

	local function PlrAdded(player)
		playersByName[player.Name] = player
		local character = player.Character or player.CharacterAdded:Wait()
		if flag or Players.LocalPlayer == player then
			valuesByKey[player] = { Update = os.clock(), RootJoint = nil, LastLookAngleTick = 0 }
			CharAdded(character, player)
		end

		player.CharacterAdded:Connect(function(character)
			if flag or Players.LocalPlayer == player then
				CharAdded(character, player)
			end
		end)

		base = #Players:GetPlayers()
	end

	for _, player in Players:GetPlayers() do
		task.defer(function()
			PlrAdded(player)
		end)
	end

	game.Players.PlayerAdded:Connect(PlrAdded)
	game.Players.PlayerRemoving:Connect(function(player)
		base = #Players:GetPlayers()
		cleanPlayer(player)
	end)

	FrameworkEvents.HitReplication:SetClientListener(function(texts)
		local foundText
		local worldModel
		local obj
		local texts2 = {}
		local config
		for k, text in texts do
			if k == 1 then
				foundText = text
				worldModel = if valuesByKey[foundText] then valuesByKey[foundText].WorldModel else nil
				if not worldModel then
					return
				end
				config = worldModel.Weapon and worldModel.Weapon.Config
			elseif typeof(text) == "Vector3" then
				table.insert(texts2, text)
			elseif string.sub(text, 1, 1) == "m" then
				if not obj or not obj.Model or not obj.Model.Parent then
					return
				end
				local entry, flag
				local text2 = string.sub(text, 2)
				if obj.ArmorHPs and obj.ArmorHPs[text2] then
					entry = obj.Model[obj.ArmorHPs[text2][2]]
					flag = true
				elseif obj.UIDTable and obj.UIDTable[text2] then
					entry = obj.UIDTable[text2]
				end
				if not entry then
					return
				end

				local raycastParams = RaycastParams.new()
				raycastParams.FilterType = Enum.RaycastFilterType.Include
				raycastParams.FilterDescendantsInstances = { entry }

				local offset = entry.Position - valuesByKey[foundText].HRP.Position

				local raycastResult = workspace:Raycast(valuesByKey[foundText].HRP.Position, offset, raycastParams)

				local position = entry.Position + offset.Unit * -0.5

				if raycastResult then
					position = raycastResult.Position
				end

				if obj.Flinch then
					obj:Flinch(
						position,
						valuesByKey[foundText].HRP.Position,
						(config and config.Damage or 5) / obj.MaxHP
					)
				end
				if not flag and config then
					BulletUtil:BloodNPC(config or {}, obj.UID, text2)
				end
			else
				obj = ClassMirror:GetObjFromId(text)
			end
		end
		if worldModel and config and not config.IsMelee then
			worldModel.Weapon:Shoot(texts2)

			worldModel.Weapon.LastShotTime = os.clock()
		end
	end)

	FrameworkEvents.MeleeSwing:SetClientListener(function(list)
		local key, v, v2 = unpack(list)
		local worldModel = if valuesByKey[key] then valuesByKey[key].WorldModel else nil
		if worldModel and worldModel.Weapon then
			worldModel.Weapon:Melee(v, v2)
		end
	end)

	FrameworkEvents.Reloading:SetClientListener(function(list)
		local item, item2 = list[1], list[2]
		if valuesByKey[item] and valuesByKey[item].WorldModel and valuesByKey[item].WorldModel.Weapon then
			valuesByKey[item].WorldModel.Weapon:Reload(not item2)
		end
	end)

	local clientTick = 0
	local playerSet = {}
	local endTime = 0
	local function updateLobbySelection()
		if not isLobby or os.clock() < endTime then
			return
		end
		endTime = os.clock() + 0.1
		local list = {}
		local position = CurrentCamera.CFrame.Position
		local lobbyWorldCharactersHidden = workspace:GetAttribute("LobbyWorldCharactersHidden")
		for player, value in valuesByKey do
			value.ProceduralVisible = false
			local hrp = value.HRP
			value.LobbyVisible = not lobbyWorldCharactersHidden
				and player ~= Players.LocalPlayer
				and player.Parent
				and hrp
				and hrp:IsDescendantOf(workspace)
				and isInView(hrp.Position)
			if value.LobbyVisible then
				local offset = hrp.Position - position
				local distanceSquared = offset:Dot(offset)
				if distanceSquared <= 14400 then
					table.insert(list, { player = player, distanceSquared = distanceSquared })
				end
			end
		end
		table.sort(list, function(a, b)
			return a.distanceSquared < b.distanceSquared
		end)
		playerSet = {}
		local v = if reliefIKDisabled() then 2 else 5 -- inferred equivalent call
		for i = 1, math.min(v, #list) do
			local player = list[i].player
			playerSet[player] = true
			valuesByKey[player].ProceduralVisible = list[i].distanceSquared <= 900
		end
	end

	RunService.Stepped:Connect(function(_, dt)
		for player, value in valuesByKey do
			if
				player ~= Players.LocalPlayer
				and value.Animator
				and player.Parent
				and (not isLobby or value.ProceduralVisible == true)
			then
				value.Animator:UpdateStepped(dt)
			end
		end
	end)

	RunService:BindToRenderStep("REPLICATION", priority, function(dt)
		updateLobbySelection()
		if os.clock() > now then
			local pitch = CurrentCamera.CFrame:ToOrientation()

			local localPlayer = Players.LocalPlayer

			local humanoidRootPart = localPlayer
				and localPlayer.Character
				and localPlayer.Character:FindFirstChild("HumanoidRootPart")
			local yaw = 0
			if humanoidRootPart then
				local unit = (humanoidRootPart.CFrame.LookVector * Vector3.new(1, 0, 1)).Unit
				local unit2 = (CurrentCamera.CFrame.LookVector * Vector3.new(1, 0, 1)).Unit

				local cross = unit2:Cross(unit)
				local dot = unit2:Dot(unit)
				yaw = math.atan2(cross.Y, dot)
			end

			now = os.clock() + v

			local flag = not currentPitch or math.abs(currentPitch - pitch) > 0.05
			local flag2 = not currentYaw or math.abs(currentYaw - yaw) > 0.05

			if flag or flag2 then
				clientTick += 1
				currentPitch = pitch
				currentYaw = yaw
				zap.UpdateLookAngle.Fire({
					Pitch = math.clamp(pitch, -1.4, 1.4),
					Yaw = math.clamp(yaw, -1.57, 1.57),
					ClientTick = clientTick,
				})
			end
		end

		for player, value in valuesByKey do
			if player.Parent then
				local result = LookAngleInbox.Take(player)
				if result and result.ClientTick >= (value.LastLookAngleTick or 0) then
					value.LastLookAngleTick = result.ClientTick
					local states = value.Animator and value.Animator.States
					value.LookGoal = math.clamp(result.Pitch + (states and states.Proning and 0.1 or 0.3), -1.4, 1.4)
					value.YawGoal = math.clamp(result.Yaw, -1.57, 1.57)
				end
				if player == Players.LocalPlayer or os.clock() > value.Update then
					local distanceFromCharacter = player:DistanceFromCharacter(workspace.CurrentCamera.CFrame.p)
						or math.huge

					local v2
					if player ~= Players.LocalPlayer and valuesByKey[player].LastTick then
						v2 = os.clock() - valuesByKey[player].LastTick
					else
						v2 = dt
					end

					local alpha = math.clamp(v2 * 10, 0.01, 1)

					valuesByKey[player].LastTick = os.clock()

					local clamped = math.clamp(math.pow(base, 4) * 0.01, 1, 4)

					local hrp = value.HRP

					local v3
					if isLobby and player ~= Players.LocalPlayer then
						v3 = value.LobbyVisible
					else
						v3 = hrp and hrp.Parent and isInView(hrp.Position) or false
					end

					if not isLobby then
						value.ProceduralVisible = v3 and distanceFromCharacter <= 120
					end

					valuesByKey[player].Update = os.clock()
						+ clamped * math.clamp(math.max(distanceFromCharacter / 100 * 0.1, 1 / 60), 0, 1)

					local playerState = PlayerHandler:GetPlayerState(player)

					if playerState then
						local rootJoint = value.RootJoint
						if rootJoint and hrp and rootJoint.Parent and hrp.Parent and v3 then
							if value.Animator then
								value.Animator:SetState(playerState)
								value.Animator:SetWeaponEquipped(playerState.Equipped and playerState.Equipped ~= "")
								value.Animator:Heartbeat(v2)

								local v4
								if isLobby and player ~= Players.LocalPlayer and not playerSet[player] then
									v4 = math.max(distanceFromCharacter, 31)
								else
									v4 = distanceFromCharacter
								end

								value.Animator:UpdateRenderStepped(v2, v4)
							end

							if player ~= Players.LocalPlayer then
								local proning = playerState.Proning
								local diving = playerState.Diving
								local value2 = -hrp.Velocity:Dot(hrp.CFrame.RightVector)

								local cframe10 = diving
									and CFrame.Angles(0, math.clamp(value2, math.rad(-60), math.rad(60)), 0)
									or CFrame.new()

								local c0 = rootJoint.C0:Lerp(
									(not proning or diving) and cframe4 * cframe10 or cframe3,
									alpha
								)
								if not rootJoint.C0:FuzzyEq(c0, 0.0001) then
									rootJoint.C0 = c0
								end
							end
						end

						if value.NeckCF and value.Neck and (not isLobby or v3 or player == Players.LocalPlayer) then
							value.NeckCF = value.NeckCF:Lerp(
								playerState.Aiming and CFrame.Angles(0, 0.3, 0) or CFrame.new(),
								alpha
							)

							local c1 = cframe * value.NeckCF
							if not isLobby or not value.Neck.C1:FuzzyEq(c1, 0.0001) then
								value.Neck.C1 = c1
							end
						end

						if player == Players.LocalPlayer and hrp then
							local distance = (CurrentCamera.CFrame.Position - hrp.Position).Magnitude
							if not (distance > 100) and value.LookAttachment then
								if playerState.Proning then
									value.HeadCopy.CanCollide = false
									value.LookAttachment.WorldPosition = RaycastUtil.CastNoneRay().Position
								else
									value.HeadCopy.CanCollide = false
									value.LookAttachment.WorldPosition = RaycastUtil.CastBaseRay().Position
								end
								FlashlightController:UpdatePlayerLookDirection(nil, player)
							end
						else
							if not isLobby or v3 then
								local yawGoal = valuesByKey[player].YawGoal or 0
								local lookGoal = valuesByKey[player].LookGoal or 0
								if not valuesByKey[player].LookAttachment then
									continue
								end
								valuesByKey[player].LookAttachment.CFrame = CFrame.Angles(lookGoal, yawGoal, 0)
									* CFrame.new(0, 0, -5)

								if value.Animator then
									value.Animator:SetLookPoint(valuesByKey[player].LookAttachment.WorldPosition)
									value.Animator:SetYaw(yawGoal)
								end

								FlashlightController:UpdatePlayerLookDirection(
									valuesByKey[player].LookAttachment.WorldPosition - valuesByKey[player].Head.Position,
									player
								)
							end

							local headCopy = value.HeadCopy

							if not hrp or not hrp:IsDescendantOf(workspace) then
								DestroyOffHandModel(value)
								DestroySecondaryModel(value)
								DestroyModel(value)
								value._promotedToEquipped = nil
								value._waitingForEquippedFrom = nil
								value._promotionTimestamp = nil
							else
								local equipped = playerState.Equipped
								local wepId = playerState.WepId
								local _worldModel = value.WorldModel

								local lastQuickSwapActive = value._lastQuickSwapActive or false
								local quickSwapActive = playerState.QuickSwapActive
								local secondaryEquipped = playerState.SecondaryEquipped

								if value._promotedToEquipped then
									local flag = false

									if
										equipped == value._promotedToEquipped
										or equipped ~= value._waitingForEquippedFrom
										or value._promotionTimestamp and os.clock() - value._promotionTimestamp > 2
									then
										flag = true
									end

									if flag then
										value._promotedToEquipped = nil
										value._waitingForEquippedFrom = nil
										value._promotionTimestamp = nil
									end
								end

								if
									lastQuickSwapActive
									and not quickSwapActive
									and (secondaryEquipped == false or secondaryEquipped == "")
									and value.SecondaryWorldModel
									and value.SecondaryWorldModel.Weapon
								then
									local equipped2 = value.SecondaryWorldModel.Equipped
									if equipped ~= equipped2 then
										DestroySecondaryModel(value)

										if value.WorldModel and value.WorldModel.Weapon then
											local model = value.WorldModel.Weapon.Viewmodel.Model
											local weapon = value.WorldModel.Weapon
											value.WorldModel.WeldedShoulders = value.WorldModel.WeldedShoulders or {}

											for _, shoulder in value.Shoulders do
												if not shoulder or not shoulder.Part1 then
													continue
												end
												if
													weapon.Config.ArmIgnores
													and weapon.Config.ArmIgnores[shoulder.Name]
												then
													continue
												end

												local child = model:FindFirstChild(shoulder.Part1.Name)
												if child then
													local found = false
													for _, weld in model:GetChildren() do
														if
															weld:IsA("Weld")
															and weld.Part0 == shoulder.Part1
															and weld.Part1 == child
														then
															found = true
															break
														end
													end

													if not found then
														local weld = Instance.new("Weld")
														weld.Part0 = shoulder.Part1
														weld.Part1 = child
														weld.C1 = child.Size.Y > 3 and CFrame.new(0, -1, 0)
															or CFrame.new()
														weld.Parent = model
													end

													local found2 = false
													for _, weldedShoulder in value.WorldModel.WeldedShoulders do
														if weldedShoulder == shoulder then
															found2 = true
															break
														end
													end
													if not found2 then
														table.insert(value.WorldModel.WeldedShoulders, shoulder)
													end
												end

												shoulder.Enabled = false
											end
										end
									else
										if value.WorldModel then
											DestroyModel(value)
										end

										value.WorldModel = value.SecondaryWorldModel
										value.SecondaryWorldModel = nil

										value._promotedToEquipped = value.WorldModel.Equipped
										value._waitingForEquippedFrom = equipped
										value._promotionTimestamp = os.clock()

										local model = value.WorldModel.Weapon.Viewmodel.Model
										local weapon = value.WorldModel.Weapon
										value.WorldModel.WeldedShoulders = value.WorldModel.WeldedShoulders or {}

										for _, shoulder in value.Shoulders do
											if not shoulder or not shoulder.Part1 then
												continue
											end
											if weapon.Config.ArmIgnores and weapon.Config.ArmIgnores[shoulder.Name] then
												continue
											end

											local found = false
											for _, weldedShoulder in value.WorldModel.WeldedShoulders do
												if weldedShoulder == shoulder then
													found = true
													break
												end
											end

											if not found then
												local child = model:FindFirstChild(shoulder.Part1.Name)
												if child then
													local weld = Instance.new("Weld")
													weld.Part0 = shoulder.Part1
													weld.Part1 = child
													weld.C1 = child.Size.Y > 3 and CFrame.new(0, -1, 0) or CFrame.new()
													weld.Parent = model
													table.insert(value.WorldModel.WeldedShoulders, shoulder)
												end
											end

											shoulder.Enabled = false
										end

										if not weapon.HRPWeld then
											model.HumanoidRootPart.Anchored = false
											local weld = Instance.new("Weld")
											weld.Part0 = model.HumanoidRootPart
											weld.Part1 = headCopy
											weld.C0 *= weapon.Config.ReplicationOffset or CFrame.new()
											weld.Parent = model
											weapon.HRPWeldBaseC1 = weld.C1
											weapon.HRPWeldBase = weld.C0
											weapon.HRPWeldBaseC0 = weld.C0
											weapon.HRPWeld = weld
										end

										weapon.IsMirrored = false
										weapon.IsSecondary = false
									end
								end
								value._lastQuickSwapActive = quickSwapActive

								if equipped and equipped ~= "" and headCopy then
									if not value.WorldModel then
										value.WorldModel = {}
									end

									local v4 = value._promotedToEquipped == nil
										and os.clock() >= (value.WorldModel.RetryAfter or 0)
										and (
											value.WorldModel.Equipped ~= equipped
											or value.WorldModel.Weapon
												and value.WorldModel.Weapon.WepId
												and value.WorldModel.Weapon.WepId ~= wepId
										)

									if v4 then
										if value.WorldModel then
											DestroyModel(value)
										end
										value.WorldModel.Equipped = equipped

										local quickSwapActive2 = playerState.QuickSwapActive
										local dualWieldActive = playerState.DualWieldActive
										local offHandActive = playerState.OffHandActive
										local worldModel = value.WorldModel
										value.WorldModel.Promise = GetWeapon(equipped, nil, player)
										value.WorldModel.Promise:andThen(function(weapon)
											if value.WorldModel ~= worldModel then
												weapon.Viewmodel:Destroy()
												return
											end
											weapon.WepId = wepId

											local model = weapon.Viewmodel.Model
											worldModel.Model = model
											model.HumanoidRootPart.Anchored = false

											local isAPistol = weapon.Config.IsAPistol
											local v
											if weapon.Config.BulletsPerShot and weapon.Config.BulletsPerShot >= 5 then
												v = true
											else
												v = false
											end

											local isMelee = weapon.Config.IsMelee

											local clone
											if weapon.Config.LODModel then
												clone = ReplicatedStorage.common.SharedResources.LOD[weapon.Config.LODModel]:Clone()
											elseif isAPistol then
												clone = ReplicatedStorage.common.SharedResources.LOD.DefaultPistol:Clone()
											elseif v then
												clone = ReplicatedStorage.common.SharedResources.LOD.DefaultShotgun:Clone()
											elseif isMelee then
												clone = ReplicatedStorage.common.SharedResources.LOD.DefaultKatana:Clone()
											else
												clone = ReplicatedStorage.common.SharedResources.LOD.DefaultRifle:Clone()
											end

											local weld = Instance.new("Weld")
											weld.Part0 = clone.Handle
											weld.Part1 = model.KeyParts.Handle
											weld.C0 *= weapon.Config.LODOffset or CFrame.new()
											weld.Parent = clone

											clone.Parent = nil

											local weld2 = Instance.new("Weld")
											weld2.Part0 = model.HumanoidRootPart
											weld2.Part1 = headCopy
											weld2.C0 *= weapon.Config.ReplicationOffset or CFrame.new()
											weld2.Parent = model

											weapon.HRPWeldBaseC1 = weld2.C1
											weapon.HRPWeldBase = weld2.C0
											weapon.HRPWeldBaseC0 = weld2.C0
											weapon.HRPWeld = weld2

											value.WorldModel.LowPolyModel = clone
											value.WorldModel.HighPolyModel = model.Weapon
											value.WorldModel.Attachments = model.Attachments

											local children = model.KeyParts:GetChildren()
											function value.WorldModel.HideKeyparts(flag)
												for _, part in children do
													if not part:IsA("BasePart") then
														part.Parent = if flag then nil else model.KeyParts
													end
												end
											end

											model.Parent = workspace.Ignore
											model["Left Arm"].Transparency = 1
											model["Right Arm"].Transparency = 1

											value.WorldModel.WeldedShoulders = {}

											for _, shoulder in value.Shoulders do
												if not shoulder or not shoulder.Part1 then
													continue
												end
												if
													weapon.Config.ArmIgnores
													and weapon.Config.ArmIgnores[shoulder.Name]
												then
													continue
												end

												local child = model:FindFirstChild(shoulder.Part1.Name)
												if not child then
													continue
												end

												local flag = shoulder.Name == "Left Shoulder"

												if (quickSwapActive2 or dualWieldActive or offHandActive) and flag then
													if shoulder then
														shoulder.Enabled = false
														table.insert(value.WorldModel.WeldedShoulders, shoulder)
													end
												else
													local weld3 = Instance.new("Weld")
													weld3.Part0 = shoulder.Part1
													weld3.Part1 = child

													weld3.C1 = child.Size.Y > 3 and CFrame.new(0, -1, 0) or CFrame.new()

													weld3.Parent = model

													shoulder.Enabled = false
													table.insert(value.WorldModel.WeldedShoulders, shoulder)
												end
											end
											value.WorldModel.Weapon = weapon

											weapon:Equip()
										end):catch(function(err)
											if value.WorldModel == worldModel then
												warn(
													"[ReplicationController] Failed to create world weapon "
														.. tostring(wepId) .. ": " .. tostring(err)
												)
												DestroyModel(value)
												value.WorldModel.RetryAfter = os.clock() + 2
											end
										end)
									elseif value.WorldModel and value.WorldModel.Weapon then
										local weapon = value.WorldModel.Weapon
										if playerState.Sprinting then
											if not weapon.Sprinting then
												weapon.Sprinting = true

												TweenService:Create(
													weapon.HRPWeld,
													TweenInfo.new(0.5, Enum.EasingStyle.Sine, Enum.EasingDirection.Out),
													{ C1 = weapon.HRPWeldBaseC1 * CFrame.Angles(-0.4, 0, 0) }
												):Play()
											end
										elseif weapon.Sprinting then
											weapon.Sprinting = false

											TweenService:Create(
												weapon.HRPWeld,
												TweenInfo.new(0.5, Enum.EasingStyle.Sine, Enum.EasingDirection.Out),
												{ C1 = weapon.HRPWeldBaseC1 }
											):Play()
										end

										if value.Animator and weapon.HRPWeldBaseC0 then
											local aimTwistAngle = value.Animator:GetAimTwistAngle()

											weapon.aimTwistAngle = aimTwistAngle

											local lookGoal = value.LookGoal or 0

											local alpha2 = math.clamp(lookGoal / (math.pi / 2), 0, 1)

											lookGoal *= playerState.Aiming and 0.8 or 0.5

											local v5 = if playerState.Proning then math.rad(90) else 0

											weapon.RecoilOffset = (weapon.RecoilOffset or CFrame.identity):Lerp(
												CFrame.identity,
												alpha
											)

											weapon.HRPWeldBase = weapon.HRPWeldBaseC0
												* weapon.RecoilOffset
												* (playerState.Proning and CFrame.new(0, -1, -1) or CFrame.new())
												* CFrame.new():Lerp(
													not playerState.Proning and CFrame.new(0, 0, -0.5) or CFrame.new(),
													alpha2
												)
												* CFrame.Angles(-v5, 0, 0)
												* CFrame.Angles(-lookGoal, 0, 0)
												* CFrame.Angles(0, not playerState.Proning and -aimTwistAngle or 0, 0)

											local now2 = os.clock()
											local v6 = weapon.LastShotTime and now2 - weapon.LastShotTime < 2
											local flag = not playerState.Aiming
												and not playerState.Sprinting
												and not v6
												and not playerState.Proning
												and not playerState.QuickSwapActive
												and not playerState.DualWieldActive
												and not playerState.OffHandActive

											weapon.GunRestAlpha = weapon.GunRestAlpha or 0
											local v7 = if flag then 1 else 0
											weapon.GunRestAlpha += (v7 - weapon.GunRestAlpha) * alpha * 0.3

											weapon.HRPWeldBase *= CFrame.new():Lerp(cframe5, weapon.GunRestAlpha)

											weapon.HRPWeld.C0 = weapon.HRPWeld.C0:Lerp(weapon.HRPWeldBase, alpha)
										end

										if playerState.Charging then
											value.WorldModel.Weapon:Charging()
										end
										if playerState.Blocking then
											value.WorldModel.Weapon:Blocking()
										elseif value.WorldModel.Weapon.Block then
											value.WorldModel.Weapon:StopBlocking()
										end
										local v5 = math.exp(base * -0.3) * 50 + 10
										if v3 and distanceFromCharacter <= v5 then
											value.WorldModel.Weapon.LowPolyMode = false
											value.WorldModel.HighPolyModel.Parent = value.WorldModel.Weapon.Viewmodel.Model
											value.WorldModel.Attachments.Parent = value.WorldModel.Weapon.Viewmodel.Model
											value.WorldModel.LowPolyModel.Parent = nil
											value.WorldModel.HideKeyparts(false)
										elseif distanceFromCharacter > 5 then
											value.WorldModel.Weapon.LowPolyMode = true
											if value.WorldModel.Weapon.Viewmodel.ViewmodelLoaded then
												value.WorldModel.Attachments.Parent = nil
											end
											value.WorldModel.HideKeyparts(true)
											value.WorldModel.HighPolyModel.Parent = nil
											value.WorldModel.LowPolyModel.Parent = value.WorldModel.Weapon.Viewmodel.Model
										end
									end
								elseif value.WorldModel then
									DestroyModel(value)
								end

								local secondaryEquipped2 = playerState.SecondaryEquipped
								local secondaryWepId = playerState.SecondaryWepId
								local quickSwapActive2 = playerState.QuickSwapActive
								local dualWieldActive = playerState.DualWieldActive

								local v4 = secondaryEquipped2
									and secondaryEquipped2 ~= ""
									and secondaryEquipped2 ~= false
								if value.SecondaryWorldModel then
									local _weapon = value.SecondaryWorldModel.Weapon
								end

								if v4 and headCopy then
									if not value.SecondaryWorldModel then
										value.SecondaryWorldModel = {}
									end

									local v5 = value.SecondaryWorldModel.Equipped ~= secondaryEquipped2
										or value.SecondaryWorldModel.Weapon
											and value.SecondaryWorldModel.Weapon.WepId
											and value.SecondaryWorldModel.Weapon.WepId ~= secondaryWepId
										or value.SecondaryWorldModel.Weapon
											and value.SecondaryWorldModel.Weapon.IsMirrored ~= dualWieldActive

									if v5 then
										if value.SecondaryWorldModel and value.SecondaryWorldModel.Weapon then
											DestroySecondaryModel(value)
											value.SecondaryWorldModel = {}
										end
										value.SecondaryWorldModel.Equipped = secondaryEquipped2

										local secondaryWorldModel = value.SecondaryWorldModel
										value.SecondaryWorldModel.Promise = GetWeapon(secondaryEquipped2, nil, player)
										value.SecondaryWorldModel.Promise:andThen(function(weapon)
											if value.SecondaryWorldModel ~= secondaryWorldModel then
												weapon.Viewmodel:Destroy()
												return
											end
											weapon.WepId = secondaryWepId
											weapon.IsSecondary = true
											weapon.IsMirrored = dualWieldActive

											local model = weapon.Viewmodel.Model
											model.HumanoidRootPart.Anchored = false

											local isAPistol = weapon.Config.IsAPistol
											local v
											if weapon.Config.BulletsPerShot and weapon.Config.BulletsPerShot >= 5 then
												v = true
											else
												v = false
											end

											local isMelee = weapon.Config.IsMelee

											local clone
											if weapon.Config.LODModel then
												clone = ReplicatedStorage.common.SharedResources.LOD[weapon.Config.LODModel]:Clone()
											elseif isAPistol then
												clone = ReplicatedStorage.common.SharedResources.LOD.DefaultPistol:Clone()
											elseif v then
												clone = ReplicatedStorage.common.SharedResources.LOD.DefaultShotgun:Clone()
											elseif isMelee then
												clone = ReplicatedStorage.common.SharedResources.LOD.DefaultKatana:Clone()
											else
												clone = ReplicatedStorage.common.SharedResources.LOD.DefaultRifle:Clone()
											end

											local weld = Instance.new("Weld")
											weld.Part0 = clone.Handle
											weld.Part1 = model.KeyParts.Handle
											weld.C0 *= weapon.Config.LODOffset or CFrame.new()
											weld.Parent = clone

											clone.Parent = nil

											local replicationOffset = weapon.Config.ReplicationOffset or CFrame.new()

											if dualWieldActive then
												model.HumanoidRootPart.Anchored = true
												weapon.HRPWeld = nil
												weapon.HRPWeldBaseC0 = replicationOffset
												weapon.HRPWeldBase = replicationOffset
												weapon.HeadRef = headCopy
											else
												local weld2 = Instance.new("Weld")
												weld2.Part0 = model.HumanoidRootPart
												weld2.Part1 = headCopy
												weld2.C0 *= replicationOffset
												weld2.Parent = model

												weapon.HRPWeldBaseC1 = weld2.C1
												weapon.HRPWeldBase = weld2.C0
												weapon.HRPWeldBaseC0 = weld2.C0
												weapon.HRPWeld = weld2
											end

											value.SecondaryWorldModel.LowPolyModel = clone
											value.SecondaryWorldModel.HighPolyModel = model.Weapon
											value.SecondaryWorldModel.Attachments = model.Attachments

											local children = model.KeyParts:GetChildren()
											function value.SecondaryWorldModel.HideKeyparts(flag)
												for _, part in children do
													if not part:IsA("BasePart") then
														part.Parent = if flag then nil else model.KeyParts
													end
												end
											end

											model.Parent = workspace.Ignore
											model["Left Arm"].Transparency = 1
											model["Right Arm"].Transparency = 1

											value.SecondaryWorldModel.WeldedShoulders = {}
											value.SecondaryWorldModel.ArmModel = nil
											if dualWieldActive then
												value.SecondaryWorldModel.ArmModel = CreateMirroredArmModel(model, player)
											else
												for _, shoulder in value.Shoulders do
													if
														not shoulder
														or shoulder.Name ~= "Left Shoulder"
														or not shoulder.Part1
														or weapon.Config.ArmIgnores
															and weapon.Config.ArmIgnores[shoulder.Name]
													then
														continue
													end

													local child = model:FindFirstChild(shoulder.Part1.Name)
													if child then
														local weld2 = Instance.new("Weld")
														weld2.Part0 = shoulder.Part1
														weld2.Part1 = child

														weld2.C1 = child.Size.Y > 3 and CFrame.new(0, -1, 0)
															or CFrame.new()

														weld2.Parent = model
														shoulder.Enabled = false
														table.insert(
															value.SecondaryWorldModel.WeldedShoulders,
															shoulder
														)
														break
													end
												end
											end

											value.SecondaryWorldModel.Weapon = weapon

											weapon:Equip()
										end)
									elseif value.SecondaryWorldModel and value.SecondaryWorldModel.Weapon then
										local weapon = value.SecondaryWorldModel.Weapon
										if weapon.HRPWeldBaseC0 then
											local cframe10 = CFrame.new()
											if dualWieldActive then
												cframe10 = cframe8
											elseif quickSwapActive2 then
												weapon.QuickSwapAlpha = weapon.QuickSwapAlpha or 0
												weapon.QuickSwapAlpha += (1 - weapon.QuickSwapAlpha) * alpha * 0.5
												cframe10 = CFrame.new()
													:Lerp(cframe6, weapon.QuickSwapAlpha)
											end

											local lookGoal = value.LookGoal or 0
											local alpha2 = math.clamp(lookGoal / (math.pi / 2), 0, 1)
											lookGoal *= playerState.Aiming and 0.8 or 0.5
											local v6 = if playerState.Proning then math.rad(90) else 0

											weapon.RecoilOffset = (weapon.RecoilOffset or CFrame.identity):Lerp(
												CFrame.identity,
												alpha
											)

											if quickSwapActive2 then
												weapon.HRPWeldBase = weapon.HRPWeldBaseC0 * cframe10
											else
												weapon.HRPWeldBase = weapon.HRPWeldBaseC0
													* cframe10
													* weapon.RecoilOffset
													* (playerState.Proning and CFrame.new(0, -1, -1) or CFrame.new())
													* CFrame.new():Lerp(
														not playerState.Proning and CFrame.new(0, 0, -0.5)
															or CFrame.new(),
														alpha2
													)
													* CFrame.Angles(-v6, 0, 0)
													* CFrame.Angles(-lookGoal, 0, 0)
											end

											if weapon.IsMirrored and weapon.HeadRef then
												local cframe11 = weapon.HeadRef.CFrame * weapon.HRPWeldBase
												local mirroredCFrame = GetMirroredCFrame(cframe11) -- inferred equivalent call

												weapon.Viewmodel.Model.HumanoidRootPart.CFrame = mirroredCFrame
											elseif weapon.HRPWeld then
												weapon.HRPWeld.C0 = weapon.HRPWeld.C0:Lerp(weapon.HRPWeldBase, alpha)
											end
										end

										local v6 = math.exp(base * -0.3) * 50 + 10
										if v3 and distanceFromCharacter <= v6 then
											value.SecondaryWorldModel.Weapon.LowPolyMode = false
											value.SecondaryWorldModel.HighPolyModel.Parent = value.SecondaryWorldModel.Weapon.Viewmodel.Model
											value.SecondaryWorldModel.Attachments.Parent = value.SecondaryWorldModel.Weapon.Viewmodel.Model
											value.SecondaryWorldModel.LowPolyModel.Parent = nil
											value.SecondaryWorldModel.HideKeyparts(false)
										elseif distanceFromCharacter > 5 then
											value.SecondaryWorldModel.Weapon.LowPolyMode = true
											if value.SecondaryWorldModel.Weapon.Viewmodel.ViewmodelLoaded then
												value.SecondaryWorldModel.Attachments.Parent = nil
											end
											value.SecondaryWorldModel.HideKeyparts(true)
											value.SecondaryWorldModel.HighPolyModel.Parent = nil
											value.SecondaryWorldModel.LowPolyModel.Parent = value.SecondaryWorldModel.Weapon.Viewmodel.Model
										end
									end

									if dualWieldActive and value.WorldModel and value.WorldModel.Weapon then
										local weapon = value.WorldModel.Weapon
										if weapon.HRPWeldBaseC0 and weapon.HRPWeldBase then
											local product = weapon.HRPWeldBase * cframe7
											weapon.HRPWeld.C0 = weapon.HRPWeld.C0:Lerp(product, alpha)
										end
									end
								elseif value.SecondaryWorldModel then
									DestroySecondaryModel(value)
								end

								local _offHandActive = playerState.OffHandActive
								local offHandEquipped = playerState.OffHandEquipped
								local offHandWepId = playerState.OffHandWepId

								if
									offHandEquipped
									and offHandEquipped ~= ""
									and offHandEquipped ~= false
									and headCopy
								then
									if not value.OffHandWorldModel then
										value.OffHandWorldModel = {}
									end

									local v5 = value.OffHandWorldModel.Equipped ~= offHandEquipped
										or value.OffHandWorldModel.Weapon
											and value.OffHandWorldModel.Weapon.WepId ~= offHandWepId

									if v5 then
										if value.OffHandWorldModel and value.OffHandWorldModel.Weapon then
											DestroyOffHandModel(value)
											value.OffHandWorldModel = {}
										end
										value.OffHandWorldModel.Equipped = offHandEquipped
										local offHandWorldModel = value.OffHandWorldModel
										value.OffHandWorldModel.Promise = GetWeapon(offHandEquipped, nil, player)
										value.OffHandWorldModel.Promise:andThen(function(weapon)
											if value.OffHandWorldModel ~= offHandWorldModel then
												weapon.Viewmodel:Destroy()
												return
											end
											weapon.WepId = offHandWepId
											weapon.IsOffHand = true

											local model = weapon.Viewmodel.Model
											model.HumanoidRootPart.Anchored = false

											local isAPistol = weapon.Config.IsAPistol
											local v = weapon.Config.BulletsPerShot and weapon.Config.BulletsPerShot >= 5
											local isMelee = weapon.Config.IsMelee

											local clone
											if weapon.Config.LODModel then
												clone = ReplicatedStorage.common.SharedResources.LOD[weapon.Config.LODModel]:Clone()
											elseif isAPistol then
												clone = ReplicatedStorage.common.SharedResources.LOD.DefaultPistol:Clone()
											elseif v then
												clone = ReplicatedStorage.common.SharedResources.LOD.DefaultShotgun:Clone()
											elseif isMelee then
												clone = ReplicatedStorage.common.SharedResources.LOD.DefaultKatana:Clone()
											else
												clone = ReplicatedStorage.common.SharedResources.LOD.DefaultRifle:Clone()
											end

											local weld = Instance.new("Weld")
											weld.Part0 = clone.Handle
											weld.Part1 = model.KeyParts.Handle
											weld.C0 *= weapon.Config.LODOffset or CFrame.new()
											weld.Parent = clone

											clone.Parent = nil

											local replicationOffset = weapon.Config.ReplicationOffset or CFrame.new()
											local weld2 = Instance.new("Weld")
											weld2.Part0 = model.HumanoidRootPart
											weld2.Part1 = headCopy
											weld2.C0 *= replicationOffset
											weld2.Parent = model

											weapon.HRPWeldBaseC1 = weld2.C1
											weapon.HRPWeldBase = weld2.C0
											weapon.HRPWeldBaseC0 = weld2.C0
											weapon.HRPWeld = weld2

											value.OffHandWorldModel.LowPolyModel = clone
											value.OffHandWorldModel.HighPolyModel = model.Weapon
											value.OffHandWorldModel.Attachments = model.Attachments

											local children = model.KeyParts:GetChildren()
											function value.OffHandWorldModel.HideKeyparts(flag)
												for _, part in children do
													if not part:IsA("BasePart") then
														part.Parent = if flag then nil else model.KeyParts
													end
												end
											end

											model.Parent = workspace.Ignore
											model["Left Arm"].Transparency = 1
											model["Right Arm"].Transparency = 1

											value.OffHandWorldModel.WeldedShoulders = {}
											for _, shoulder in value.Shoulders do
												if
													not shoulder
													or shoulder.Name ~= "Left Shoulder"
													or not shoulder.Part1
													or weapon.Config.ArmIgnores
														and weapon.Config.ArmIgnores[shoulder.Name]
												then
													continue
												end

												local child = model:FindFirstChild(shoulder.Part1.Name)
												if child then
													if
														value.WorldModel
														and value.WorldModel.Weapon
														and value.WorldModel.Weapon.Viewmodel
													then
														local model2 = value.WorldModel.Weapon.Viewmodel.Model
														if model2 then
															for _, weld3 in model2:GetChildren() do
																if
																	weld3:IsA("Weld")
																	and weld3.Part0 == shoulder.Part1
																then
																	weld3:Destroy()
																	break
																end
															end
														end
													end

													local weld3 = Instance.new("Weld")
													weld3.Part0 = shoulder.Part1
													weld3.Part1 = child

													weld3.C1 = child.Size.Y > 3 and CFrame.new(0, -1, 0) or CFrame.new()

													weld3.Parent = model
													shoulder.Enabled = false
													table.insert(value.OffHandWorldModel.WeldedShoulders, shoulder)
													break
												end
											end

											value.OffHandWorldModel.Weapon = weapon
											weapon:Equip()
										end)
									elseif value.OffHandWorldModel and value.OffHandWorldModel.Weapon then
										local weapon = value.OffHandWorldModel.Weapon
										if weapon.HRPWeldBaseC0 and weapon.HRPWeld then
											weapon.HRPWeldBase = weapon.HRPWeldBaseC0 * cframe9
											weapon.HRPWeld.C0 = weapon.HRPWeld.C0:Lerp(weapon.HRPWeldBase, alpha)
										end

										local v6 = math.exp(base * -0.3) * 50 + 10
										if v3 and distanceFromCharacter <= v6 then
											value.OffHandWorldModel.Weapon.LowPolyMode = false
											value.OffHandWorldModel.HighPolyModel.Parent = value.OffHandWorldModel.Weapon.Viewmodel.Model
											value.OffHandWorldModel.Attachments.Parent = value.OffHandWorldModel.Weapon.Viewmodel.Model
											value.OffHandWorldModel.LowPolyModel.Parent = nil
											value.OffHandWorldModel.HideKeyparts(false)
										elseif distanceFromCharacter > 5 then
											value.OffHandWorldModel.Weapon.LowPolyMode = true
											if value.OffHandWorldModel.Weapon.Viewmodel.ViewmodelLoaded then
												value.OffHandWorldModel.Attachments.Parent = nil
											end
											value.OffHandWorldModel.HideKeyparts(true)
											value.OffHandWorldModel.HighPolyModel.Parent = nil
											value.OffHandWorldModel.LowPolyModel.Parent = value.OffHandWorldModel.Weapon.Viewmodel.Model
										end
									end
								elseif value.OffHandWorldModel then
									DestroyOffHandModel(value)
								end
							end
						end
					end
				end
			else
				cleanPlayer(player)
			end
		end
	end)
end

function ReplicationController.GetPlayerLookDirection(_, key)
	local value = valuesByKey[key]
	if value and value.LookAttachment and value.Head then
		return (value.LookAttachment.WorldPosition - value.Head.Position).Unit
	end
	return nil
end

function GetWeapon(equipped, kind: string?, holder)
	return Promise.new(function(resolve)
		WepConfig:StreamViewmodel(equipped):andThen(function(instance)
			local clone = instance:Clone()

			clone.HumanoidRootPart.Anchored = true
			local attachmentData
			if kind and kind ~= "" then
				attachmentData = GunID:RetrieveAttachmentData(kind, holder)
			end
			local worldWeapon = WorldWeapon.new(equipped, clone, attachmentData)
			if worldWeapon then
				worldWeapon.Holder = holder
			end
			resolve(worldWeapon)
		end)
	end)
end

function DestroyModel(state)
	if state.WorldModel then
		local worldModel = state.WorldModel
		if worldModel.Promise then
			worldModel.Promise:cancel()
		end

		if worldModel.WeldedShoulders then
			for _, weldedShoulder in worldModel.WeldedShoulders do
				if weldedShoulder then
					weldedShoulder.Enabled = true
				end
			end
		else
			for _, shoulder in state.Shoulders do
				if shoulder then
					shoulder.Enabled = true
				end
			end
		end
		if worldModel.Weapon then
			worldModel.Weapon.Viewmodel:Destroy()
		elseif worldModel.Model then
			worldModel.Model:Destroy()
		end
		if worldModel.LowPolyModel then
			worldModel.LowPolyModel:Destroy()
		end
		state.WorldModel = {}
	end
end

function DestroySecondaryModel(value)
	if value.SecondaryWorldModel then
		if value.SecondaryWorldModel.Promise then
			value.SecondaryWorldModel.Promise:cancel()
		end

		if value.SecondaryWorldModel.WeldedShoulders then
			for _, weldedShoulder in value.SecondaryWorldModel.WeldedShoulders do
				if weldedShoulder then
					weldedShoulder.Enabled = true
				end
			end
		end

		if value.SecondaryWorldModel.ArmModel then
			value.SecondaryWorldModel.ArmModel:Destroy()
		end
		if value.SecondaryWorldModel.Weapon then
			value.SecondaryWorldModel.Weapon.Viewmodel:Destroy()
			value.SecondaryWorldModel.LowPolyModel:Destroy()
		end
		value.SecondaryWorldModel = nil
	end
end

function DestroyOffHandModel(state)
	if state.OffHandWorldModel then
		if state.OffHandWorldModel.Promise then
			state.OffHandWorldModel.Promise:cancel()
		end

		if state.WorldModel and state.WorldModel.Weapon and state.OffHandWorldModel.WeldedShoulders then
			local model = state.WorldModel.Weapon.Viewmodel.Model
			local weapon = state.WorldModel.Weapon
			state.WorldModel.WeldedShoulders = state.WorldModel.WeldedShoulders or {}

			for _, weldedShoulder in state.OffHandWorldModel.WeldedShoulders do
				if not weldedShoulder or not weldedShoulder.Part1 then
					continue
				end

				if weapon.Config.ArmIgnores and weapon.Config.ArmIgnores[weldedShoulder.Name] then
					weldedShoulder.Enabled = true
				else
					local child = model:FindFirstChild(weldedShoulder.Part1.Name)
					if child then
						local found = false
						for _, weld in model:GetChildren() do
							if weld:IsA("Weld") and weld.Part0 == weldedShoulder.Part1 and weld.Part1 == child then
								found = true
								break
							end
						end

						if not found then
							local weld = Instance.new("Weld")
							weld.Part0 = weldedShoulder.Part1
							weld.Part1 = child
							weld.C1 = child.Size.Y > 3 and CFrame.new(0, -1, 0) or CFrame.new()
							weld.Parent = model
						end

						local found2 = false
						for _, weldedShoulder2 in state.WorldModel.WeldedShoulders do
							if weldedShoulder2 == weldedShoulder then
								found2 = true
								break
							end
						end
						if not found2 then
							table.insert(state.WorldModel.WeldedShoulders, weldedShoulder)
						end
					else
						weldedShoulder.Enabled = true
					end

					weldedShoulder.Enabled = false
				end
			end
		elseif state.OffHandWorldModel.WeldedShoulders then
			for _, weldedShoulder in state.OffHandWorldModel.WeldedShoulders do
				if weldedShoulder then
					weldedShoulder.Enabled = true
				end
			end
		end
		if state.OffHandWorldModel.Weapon then
			state.OffHandWorldModel.Weapon.Viewmodel:Destroy()
			state.OffHandWorldModel.LowPolyModel:Destroy()
		end
		state.OffHandWorldModel = nil
	end
end

return ReplicationController