local SkillModule = {
	ActivateType = "Holding",
	AmtUses = 3,
	UseDelay = 30,
	DropPlayer = {},
	DropPlayersUsed = {},
}
local RunService = game:GetService("RunService")
local CollectionService = game:GetService("CollectionService")
local HttpService = game:GetService("HttpService")
local redEvents = game.ReplicatedStorage.common.RedEvents

local ProgressionEvent = require(redEvents.General.ProgressionEvent)

if RunService:IsClient() then
	function SkillModule.Init(_, callback, _)
		local function udpText(a, b)
			callback("AMMO: " .. a .. " [" .. b .. "]")
		end
		return udpText
	end
elseif RunService:IsServer() then
	local function InteractSystemSanity(player, use): boolean -- 1 equivalent call inferred from this helper
		local character = player.Character
		if character then
			local humanoidRootPart = character:FindFirstChild("HumanoidRootPart")
			if
				humanoidRootPart
				and use.MinDist.Value >= (use.Position - humanoidRootPart.Position).Magnitude
				and use.Active.Value == true
			then
				return true
			end
		end

		return false
	end

	local ProgressionTracker = require("@game/ServerStorage/common/ProgressionTracker")
	local WepHandler = require("@game/ServerStorage/common/WepHandler")

	function SkillModule.SetupDrop(use, player, options): string
		local tacticalDropId = HttpService:GenerateGUID(false)
		CollectionService:AddTag(use, "TacticalDrop")
		use:SetAttribute("TacticalDropId", tacticalDropId)

		options = options or {}
		SkillModule.DropPlayer[use] = player
		SkillModule.DropPlayersUsed[use] = options

		use:WaitForChild("Used").OnServerEvent:connect(function(player2)
			if not options[player2] and InteractSystemSanity(player2, use) and player2.Character.HP.Value > 0 then -- inferred equivalent call
				options[player2] = true
				use.Ammo:Play()
				WepHandler:FillAmmo(player2)

				game.ReplicatedStorage.common.Remotes.Net:FireClient(player2, "GotAmmo")

				if player ~= player2 then
					ProgressionEvent:FireClient(player, {
						Type = "AddXPItem",
						Reason = "Resupplied " .. player2.Name,
						Color = Color3.fromRGB(137, 255, 124),
					})
					ProgressionTracker:UpdateXpItem(player, "Resupply", false, nil, function(p, p2)
						if not p then
							p = 0
						end
						if not p2 then
							p2 = 0
						end
						local v = p + 1
						return v, p2 + 10, v .. " Resupplies"
					end)
				end
			end
		end)

		return tacticalDropId
	end

	function SkillModule.Activate(player)
		local position
		local character = player.Character
		if character then
			local humanoidRootPart = character:FindFirstChild("HumanoidRootPart")
			if humanoidRootPart and player.Character.HP.Value > 0 then
				local humanoidRootPartPosition = humanoidRootPart.Position
				local ray = Ray.new(humanoidRootPartPosition, Vector3.new(0, -1000, 0))
				local part, position2 = workspace:FindPartOnRayWithIgnoreList(ray, {
					workspace.Ignore,
					character,
					workspace.InteractSystem,
				})
				if part and position2 then
					position = position2
				end
			end
		end
		if position then
			local resources = game:GetService("ServerStorage").SWEP_Resources.Skills.Ammo.Resources

			position += Vector3.new(0, 0.4, 0)
			local ammoClone = resources.Ammo:Clone()
			ammoClone:SetPrimaryPartCFrame(CFrame.new(position))

			ammoClone.Parent = workspace.Ignore

			local interactSystem = workspace.InteractSystem
			local useClone = resources.Use:Clone()
			useClone.CFrame = CFrame.new(position + Vector3.new(0, 1.5, 0))
			useClone.Use.TextLabel.Text = "Take Ammo"
			useClone.Active.Value = true

			useClone.Parent = interactSystem
			useClone.Drop:Play()

			SkillModule.SetupDrop(useClone, player)
		end
	end
end

return SkillModule