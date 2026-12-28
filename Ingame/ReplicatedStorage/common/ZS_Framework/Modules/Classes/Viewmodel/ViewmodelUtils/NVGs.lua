local NVGs = {}
NVGs.Offset = CFrame.new(0, 0, 500)

local MonetizationCatalog = require(game.ReplicatedStorage.common.ZS_Shared.Data.MonetizationCatalog)

local net = game.ReplicatedStorage.common:WaitForChild("Remotes"):WaitForChild("Net")

local LocalPlayer = game.Players.LocalPlayer
local v
local flag = false
local flag2 = false
local _now = tick()
local SoundService = game:GetService("SoundService")
local color = Color3.new(0.384314, 1, 0.94902)

local ambient
local count = 0

function NVGs.Init()
	if
		workspace:FindFirstChild("Values")
		and workspace.Values:FindFirstChild("IsLobby")
		and workspace.Values.IsLobby.Value == true
	then
		return
	end

	v = LocalPlayer:GetAttribute("HasNightVisionEntitlement") == true
	for _ = 1, 10 do
		if v then
			break
		end
		pcall(function()
			for _, gamePassId in ipairs(MonetizationCatalog.GetPassIds("NightVision")) do
				if game:GetService("MarketplaceService"):UserOwnsGamePassAsync(LocalPlayer.UserId, gamePassId) then
					v = true
					return
				end
			end
		end)
		if v then
			break
		end
	end
	local rankInGroup
	pcall(function()
		rankInGroup = LocalPlayer:GetRankInGroup(3532462)
	end)

	if rankInGroup and rankInGroup >= 254 then
		v = true
	end

	ambient = game.Lighting.Ambient
	game.Lighting.Changed:Connect(function()
		local lightingAmbient = game.Lighting.Ambient
		if lightingAmbient == color then
			return
		end

		ambient = lightingAmbient
		if flag then
			task.wait()
			if flag then
				game.Lighting.Ambient = color
			end
		end
	end)

	local function watchCharacter(character)
		local humanoid = character:WaitForChild("Humanoid", 5)
		if humanoid then
			humanoid.Died:Once(NVGs.Reset)
		end
	end
	LocalPlayer.CharacterAdded:Connect(watchCharacter)
	LocalPlayer.CharacterRemoving:Connect(NVGs.Reset)
	if LocalPlayer.Character then
		task.spawn(watchCharacter, LocalPlayer.Character)
	end
end

function NVGs.Reset()
	count += 1
	if not flag then
		return
	end
	flag = false
	flag2 = false
	NVGs.Offset = CFrame.new(0, 0, 500)
	game.Lighting.Ambient = ambient
end

function NVGs.GetBaseAmbient()
	if flag and ambient then
		return ambient
	end
	return game.Lighting.Ambient
end

function NVGs.ToggleActivate()
	if v then
		if flag then
			flag2 = true

			task.wait(0.1)
			NVGs.Offset = CFrame.new()
			flag = false
			game.Lighting.Ambient = ambient

			SoundService:PlayLocalSound(script.Parent.Parent.Resources.Sounds.Cloth)

			task.wait(0.5)

			NVGs.Offset = CFrame.new(0, 0, 500)
		else
			flag2 = true
			local thisCount = count

			task.wait(0.1)
			if thisCount ~= count then
				flag2 = false
				return
			end
			NVGs.Offset = CFrame.new()
			flag = true

			SoundService:PlayLocalSound(script.Parent.Parent.Resources.Sounds.Cloth)
			task.wait()
			if thisCount ~= count then
				return
			end
			game.Lighting.Ambient = color

			NVGs.Offset = CFrame.new(0, 0, 500)
			SoundService:PlayLocalSound(script.Parent.Parent.Resources.Sounds.Sound)
		end
		flag2 = false
	end
end

return NVGs