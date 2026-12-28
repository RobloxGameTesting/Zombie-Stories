local EventRank = require(game:GetService("ReplicatedStorage").common.ZS_Shared.EventRank)
local View = require(script.Parent.View)

local ShopView = { NeedMoreText = View.NeedMoreText, BoughtCount = EventRank.BoughtCount }

function ShopView.Offer(p, p2, p3, flag, slot)
	local offer = View.Offer(p, p2, p3, nil, EventRank)
	offer.Owned = EventRank.BoughtCount(p3.Bought, p2.Slot)
	offer.Look = (not flag or slot == p2.Slot) and "Loading" or offer.Affordable and "Snowflake" or "Short"

	return offer
end

function ShopView.OwnedText(player)
	return "OWNED x" .. View.FormatInteger(player)
end

function ShopView.ConfirmText(p, p2): string
	return string.format('Purchase "%s"?\n%s Snowflakes', View.EscapeRichText(p), View.FormatInteger(p2.Price))
end

function ShopView.IsPurchasable(p): boolean
	return type(p.ProductId) == "number" and p.ProductId > 0
end

function ShopView.Bundle(p)
	return { PriceText = if ShopView.IsPurchasable(p) then nil else "COMING SOON" }
end

return ShopView