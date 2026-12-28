local QualityTierPolicy = require(script.Parent.QualityTierPolicy)
local UserInputService = game:GetService("UserInputService")
local RenderStepped = game:GetService("RunService").RenderStepped

return function(instance, callback, p)
	local qualityTierPolicy = QualityTierPolicy.new()

	local flag = true
	local lobbyWorldCharactersHidden = workspace:GetAttribute("LobbyWorldCharactersHidden") == true
	local v = p.IsPresenting()
	local count = 0
	local sum = 0
	local function pause() -- 6 equivalent calls inferred from this helper
		count, sum = 0, 0
		qualityTierPolicy:Pause()
	end
	UserInputService.WindowFocused:Connect(function()
		flag = true
		pause() -- inferred equivalent call
	end)
	UserInputService.WindowFocusReleased:Connect(function()
		flag = false
		pause() -- inferred equivalent call
	end)
	workspace:GetAttributeChangedSignal("LobbyWorldCharactersHidden"):Connect(function()
		lobbyWorldCharactersHidden = workspace:GetAttribute("LobbyWorldCharactersHidden") == true
		pause() -- inferred equivalent call
	end)
	p.PresentingChanged:Connect(function(p)
		v = p
		pause() -- inferred equivalent call
	end)
	local function publish(p: number?)
		local qualityTier = callback()
		local v = UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled
		if qualityTier ~= qualityTierPolicy.request then
			pause() -- inferred equivalent call
		end
		local resolvedQualityTier = qualityTierPolicy:Resolve(qualityTier, v)
		if p then
			instance:SetAttribute("LobbyMeasuredFPS", math.round(p))
			resolvedQualityTier = qualityTierPolicy:Sample(
				qualityTier, v, p, sum, true, instance:GetAttribute("LobbySimulatedFPS")
			)
		end
		instance:SetAttribute("QualityTier", qualityTier)
		instance:SetAttribute("ResolvedQualityTier", resolvedQualityTier)
		instance:SetAttribute("LobbySeverePressure", qualityTierPolicy.severe)
	end
	RenderStepped:Connect(function(p)
		if not flag or lobbyWorldCharactersHidden or v then
			return
		end
		if p <= 0 or p > 0.5 or p ~= p then
			pause() -- inferred equivalent call
			return
		end
		count += 1
		sum += p
		if sum >= 1 then
			publish(count / sum)
			count, sum = 0, 0
		end
	end)
	return publish
end