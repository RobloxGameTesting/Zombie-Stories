local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ItemData = require(ReplicatedStorage.common.ItemData)

local DailyRewardData = {}

DailyRewardData.Enabled = true
DailyRewardData.CrateValues = { Primary = 1000, MythicalPrimary = 5000 }
DailyRewardData.Days = {
	{ Kind = "ZBucks", Amount = 500, ImageId = "rbxassetid://4936288857" },
	{ Kind = "Crate", Amount = 1, CrateId = "Primary", Label = "PRIMARY CRATE" },
	{ Kind = "ZBucks", Amount = 1500, ImageId = "rbxassetid://4936350857" },
	{ Kind = "Crate", Amount = 2, CrateId = "Primary", Label = "2 PRIMARY CRATES" },
	{ Kind = "ZBucks", Amount = 2500, ImageId = "rbxassetid://4936401476" },
	{ Kind = "Crate", Amount = 3, CrateId = "Primary", Label = "3 PRIMARY CRATES" },
	{ Kind = "Crate", Amount = 1, CrateId = "MythicalPrimary", Label = "MYTHICAL CRATE" },
}

function DailyRewardData.FormatNumber(amount)
	local text = tostring(math.floor(tonumber(amount) or 0))

	repeat
		local count
		text, count = string.gsub(text, "^(-?%d+)(%d%d%d)", "%1,%2")
	until count == 0
	return text
end

function DailyRewardData.GetImage(day)
	if day.Kind == "Crate" then
		local lootBox = ItemData.LootBoxes[day.CrateId]
		return lootBox and lootBox.ImageId or ""
	end
	return day.ImageId or ""
end

function DailyRewardData.GetLabel(props)
	if props.Label then
		return props.Label
	end
	if props.Kind == "Crate" then
		local amount = props.Amount or 1
		local text = string.upper((props.CrateId or "Reward") .. " Crate")
		return if amount > 1 then amount .. " " .. text .. "S" else text
	end
	return DailyRewardData.FormatNumber(props.Amount) .. " Z$"
end

function DailyRewardData.GetValue(options)
	if options.Kind == "Crate" then
		return (DailyRewardData.CrateValues[options.CrateId] or 0) * (options.Amount or 1)
	end
	return options.Amount or 0
end

function DailyRewardData.GetClaimNotice(data)
	local amount = data.Amount or 1
	local label = string.lower(DailyRewardData.GetLabel(data))
	if amount > 1 then
		label = string.gsub(label, "^%d+ ", "")
		return "Open your " .. amount .. " free " .. label .. " at the shop."
	end
	return "Open your free " .. label .. " at the shop."
end

function DailyRewardData.IsFinalDay(p): boolean
	return p == #DailyRewardData.Days
end

function DailyRewardData.GetWeek(p): number
	return math.floor((tonumber(p) or 0) / #DailyRewardData.Days) + 1
end

function DailyRewardData.BuildRewardList()
	local rewardList = {}
	for i, day in ipairs(DailyRewardData.Days) do
		rewardList[i] = {
			Kind = day.Kind,
			Amount = day.Amount,
			CrateId = day.CrateId,
			ImageId = DailyRewardData.GetImage(day),
			Label = DailyRewardData.GetLabel(day),
		}
	end
	return rewardList
end

return DailyRewardData