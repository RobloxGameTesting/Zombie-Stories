local LocalPlayer = game:GetService("Players").LocalPlayer
local LobbyPerfCrowd = require(script.Parent.LobbyPerfCrowd)
local LobbyWeaponEffects = require(script.Parent.LobbyWeaponEffects)

local LobbyMetrics = require(script.Parent.LobbyMetrics)

local function report(): string
	local lobbyCacheStatus, data = require(game.ReplicatedStorage.common.WepConfig):LobbyCacheStatus()
	local function cache(p, data) -- 2 equivalent calls inferred from this helper
		if not data then
			return p .. " pending"
		end
		return string.format(
			"%s %d models / %d instances / %d evictions",
			p,
			data.models,
			data.instances,
			data.evictions
		)
	end
	local function attr(attributeName): string -- 6 equivalent calls inferred from this helper
		return tostring(LocalPlayer:GetAttribute(attributeName) or "pending")
	end
	return table.concat({
		LobbyMetrics.Summary(),
		string.format(
			"Arrival prompt %s ms / playable %s ms (without input wait)",
			attr("LobbyPromptMs"), -- inferred equivalent call
			attr("LobbyPlayableMs") -- inferred equivalent call
		),

		string.format(
			"Process memory %.1f MB / sampled arrival peak %s MB",
			game:GetService("Stats"):GetTotalMemoryUsageMb(),
			attr("LobbyArrivalPeakMB") -- inferred equivalent call
		),
		cache("Sources", lobbyCacheStatus), -- inferred equivalent call
		cache("Prepared", data), -- inferred equivalent call

		string.format(
			"Display emitters %s/%s on / %s estimated particles avoided",
			attr("LobbyDisplayActive"), -- inferred equivalent call
			attr("LobbyDisplayTotal"), -- inferred equivalent call
			attr("LobbyDisplaySaved") -- inferred equivalent call
		),

		"Streaming " .. tostring(workspace.StreamingEnabled) .. " / severe pressure " .. tostring(LocalPlayer:GetAttribute("LobbySeverePressure")),
	}, "\n")
end

local function status(): string
	local lobbyHolsterCosmetics = workspace:FindFirstChild("Ignore")
		and workspace.Ignore:FindFirstChild("LobbyHolsterCosmetics")
	if not lobbyHolsterCosmetics then
		local holsterCosmeticClient = script.Parent:FindFirstChild("HolsterCosmeticClient")
		lobbyHolsterCosmetics = holsterCosmeticClient and holsterCosmeticClient:FindFirstChild("LobbyHolsterCosmetics")
	end
	local function attr(attributeName) -- 7 equivalent calls inferred from this helper
		return LocalPlayer:GetAttribute(attributeName) or "pending"
	end
	local function holster(attributeName) -- 7 equivalent calls inferred from this helper
		return lobbyHolsterCosmetics and lobbyHolsterCosmetics:GetAttribute(attributeName) or "pending"
	end
	local result = LobbyWeaponEffects.Update()
	local lobbySimulatedFPS = LocalPlayer:GetAttribute("LobbySimulatedFPS")
	return table.concat({
		string.format(
			"Tier %s / %s | FPS %s%s",
			attr("QualityTier"), -- inferred equivalent call
			attr("ResolvedQualityTier"), -- inferred equivalent call
			attr("LobbyMeasuredFPS"), -- inferred equivalent call
			if lobbySimulatedFPS then " (simulated " .. lobbySimulatedFPS .. ")" else ""
		),
		string.format(
			"Shadows %s casting / %s limit / %s tracked | room %s",
			attr("LobbyShadowCasting"), -- inferred equivalent call
			attr("LobbyShadowLimit"), -- inferred equivalent call
			attr("LobbyShadowTracked"), -- inferred equivalent call
			attr("LobbyCameraRoom") -- inferred equivalent call
		),

		string.format(
			"Effects %s | %d weapons | %.0f authored / %.0f allowed | caps %d weapon / %d global",
			result.mode,
			result.weapons,
			result.authored,
			result.allowed,
			result.caps.weapon,
			result.caps.global
		),
		string.format(
			"Holsters %s | %s model / %s effect players | crowd %d",
			holster("PerformanceTier"), -- inferred equivalent call
			holster("RemoteModelLimit"), -- inferred equivalent call
			holster("RemoteEffectLimit"), -- inferred equivalent call
			LobbyPerfCrowd.Count()
		),
		string.format(
			"Installed %s / pending %s / cache hits %s / last install %s s",
			holster("InstalledWeapons"), -- inferred equivalent call
			holster("PendingWeapons"), -- inferred equivalent call
			holster("CacheHits"), -- inferred equivalent call
			holster("LastInstallSeconds") -- inferred equivalent call
		),

		report(),
		LobbyPerfCrowd.Report(),
	}, "\n")
end

local function numberIn(text, lo, hi): number? -- 4 equivalent calls inferred from this helper
	local number = tonumber(text)
	return if number and number >= lo and number <= hi then number else nil
end

local function run(text, text2, text3)
	text = string.lower(text)
	text2 = text2 and string.lower(text2)
	text3 = text3 and string.lower(text3)
	if text == "status" and not text2 then
		return status()
	elseif text == "travel" and text2 and not text3 then
		local menu = LocalPlayer.PlayerGui:FindFirstChild("Menu")
		local modules = menu and menu:FindFirstChild("Modules")
		if not modules then
			return "Lobby menu is not ready."
		end
		return require(modules.LobbyFastTravelController).RequestTravel(text2)
	elseif text == "metrics" and not text2 then
		return report()
	elseif text == "metrics" and text2 == "reset" then
		LobbyMetrics.Reset()
		return "Frame samples cleared."
	elseif text == "reset" and not text2 then
		LobbyMetrics.Reset()
		LobbyPerfCrowd.Clear()
		for _, attributeName in { "LobbySimulatedFPS", "LobbyShadowOverride", "LobbyEffectOverride" } do
			LocalPlayer:SetAttribute(attributeName, nil)
		end
		return "Crowd cleared. FPS, shadows and effects set to auto."
	elseif text == "crowd" then
		local result = numberIn(text2, 0, 60) -- inferred equivalent call
		if
			result
			and result % 1 == 0
			and (result == 0 and not text3 or table.find({ "mixed", "stock", "heavy" }, text3))
		then
			return LobbyPerfCrowd.Stage(result, text3)
		end
		return "Use lobbyperf crowd <0-60> <mixed|stock|heavy>, or lobbyperf crowd 0."
	elseif text == "tier" and not text3 then
		local lobbyQualityTier = ({ auto = "Auto", high = "High", medium = "Medium", low = "Low" })[text2]
		if lobbyQualityTier then
			local Settings = require(game:GetService("ReplicatedStorage").common.Settings)
			if not Settings.SetLobbyQualityTier then
				return "Lobby quality settings are not ready."
			end
			Settings.SetLobbyQualityTier(lobbyQualityTier)
			return "Requested tier " .. lobbyQualityTier
		end
	elseif text == "fps" and not text3 then
		local lobbySimulatedFPS = numberIn(text2, 5, 240) -- inferred equivalent call
		if lobbySimulatedFPS or text2 == "auto" then
			LocalPlayer:SetAttribute("LobbySimulatedFPS", lobbySimulatedFPS)
			return "FPS " .. text2
		end
	elseif text == "shadows" and not text3 then
		local result = numberIn(text2, 0, 20) -- inferred equivalent call
		if text2 == "auto" or text2 == "all" or result and result % 1 == 0 then
			LocalPlayer:SetAttribute("LobbyShadowOverride", if text2 == "all" then text2 else result)
			return "Shadows " .. text2
		end
	elseif text == "effects" and not text3 then
		local result = numberIn(text2, 100, 20000) -- inferred equivalent call
		if text2 == "auto" or text2 == "off" or text2 == "uncapped" or result then
			LocalPlayer:SetAttribute("LobbyEffectOverride", if text2 ~= "auto" then result or text2 else nil)
			return "Effects " .. text2
		end
	end
	return "Use lobbyperf status, travel <runway|range|shop|trading|loadout|cargo|training>, metrics [reset], reset, tier <auto|high|medium|low>, fps <auto|5-240>, shadows <auto|all|0-20>, effects <auto|uncapped|off|100-20000>, or crowd <0-60> <mixed|stock|heavy>."
end

return { Run = run }