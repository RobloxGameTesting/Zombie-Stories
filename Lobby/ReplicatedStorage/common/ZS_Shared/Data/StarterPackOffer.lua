local MonetizationCatalog = require(script.Parent.MonetizationCatalog)
local RunService = game:GetService("RunService")

local function formatNumber(zBucks)
	local text = tostring(math.max(0, math.floor(tonumber(zBucks) or 0)))
	while true do
		local replaced, count = string.gsub(text, "^(%-?%d+)(%d%d%d)", "%1,%2")
		text = replaced
		if count == 0 then
			return text
		end
	end
end

local StarterPackOffer = {
	OfferVersion = 3,
	DurationSeconds = 86400,
	ZBucks = 1000,
	RestrictedZBucksSince = 1794278594,

	FreeCrates = {
		Primary = 1,
		Secondary = 1,
		Melee = 1,
	},
	CrateRewards = {
		{ Name = "PRIMARY", ImageId = "rbxassetid://72839976474351" },
		{ Name = "SECONDARY", ImageId = "rbxassetid://80110776180934" },
		{ Name = "MELEE", ImageId = "rbxassetid://112880363964063" },
	},
	ImageId = 74853068251432,
	Name = "Starter Pack",
}

function StarterPackOffer.GetFormattedZBucks()
	return formatNumber(StarterPackOffer.ZBucks)
end

StarterPackOffer.Description = StarterPackOffer.GetFormattedZBucks()
	.. " Z$ + a free Primary, Secondary and Melee crate"

function StarterPackOffer.GetProductId()
	return MonetizationCatalog.GetProduct("StarterPack") or MonetizationCatalog.GetStudioTestProduct("StarterPack")
end

function StarterPackOffer.IsStudioPreview(): boolean
	return RunService:IsStudio()
end

function StarterPackOffer.GetRemainingSeconds(p, p2: number?)
	if not StarterPackOffer.GetProductId() then
		return 0
	end
	local isStudioPreview = StarterPackOffer.IsStudioPreview()
	if not p or p.StarterPackPurchased and not isStudioPreview then
		return if isStudioPreview then StarterPackOffer.DurationSeconds else 0
	end

	local starterPack = tonumber(p.StarterPack) or 0
	if starterPack <= 0 then
		return if isStudioPreview then StarterPackOffer.DurationSeconds else 0
	end

	local clamped = math.max(0, math.floor(starterPack + StarterPackOffer.DurationSeconds - (p2 or os.time())))
	return if isStudioPreview and clamped <= 0 then StarterPackOffer.DurationSeconds else clamped
end

function StarterPackOffer.IsActive(p, p2: number?): boolean
	return StarterPackOffer.GetRemainingSeconds(p, p2) > 0
end

function StarterPackOffer.ShouldRefresh(data, p: number?): boolean
	if not data or data.StarterPackPurchased then
		return false
	end

	local v = p or os.time()
	local starterPack = tonumber(data.StarterPack) or 0
	return starterPack <= 0
		or (tonumber(data.StarterPackOffer) or 1) < StarterPackOffer.OfferVersion
			and v - starterPack >= StarterPackOffer.DurationSeconds
end

return StarterPackOffer