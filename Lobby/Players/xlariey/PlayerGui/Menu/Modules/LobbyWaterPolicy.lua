local LobbyWaterPolicy = {}

local class = {}
class.__index = class

local function waterForTier(tier): string -- 2 equivalent calls inferred from this helper
	return tier == "High" and "Terrain" or "Part"
end

function LobbyWaterPolicy.Resolve(data)
	if data.override == "Terrain" or data.override == "Part" then
		return data.override, false
	end

	local requestedTier = data.qualityTiersEnabled and data.requestedTier or nil
	if requestedTier == "High" or requestedTier == "Medium" or requestedTier == "Low" then
		return waterForTier(requestedTier), false -- inferred equivalent call
	end

	local consoleTier

	if data.touchEnabled and not data.keyboardEnabled then
		consoleTier = "Low"
	elseif data.tenFootInterface then
		consoleTier = data.consoleTier or "Medium"
	else
		local cpuLoad = tonumber(data.cpuLoad) or 0
		if cpuLoad >= 60 then
			consoleTier = "Low"
		elseif cpuLoad >= 35 then
			consoleTier = "Medium"
		else
			consoleTier = "High"
		end
	end

	return waterForTier(consoleTier), true -- inferred equivalent call
end

function LobbyWaterPolicy.NewFrameConfirm(duration, minimumFPS)
	return setmetatable({
		duration = duration,
		minimumFPS = minimumFPS,
		elapsed = 0,
		frames = 0,
		fps = nil,
		complete = false,
		downgrade = false,
	}, class)
end

function class:Sample(p: number)
	if self.complete or p <= 0 or p ~= p then
		return self.complete, self.downgrade
	end

	self.elapsed += p
	self.frames += 1
	if self.elapsed < self.duration then
		return false, false
	end

	self.fps = self.frames / self.elapsed
	self.complete = true
	self.downgrade = self.fps < self.minimumFPS
	return true, self.downgrade
end

return LobbyWaterPolicy