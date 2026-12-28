return {
	Name = "eventbuy",
	Description = "Buy a shop slot for a configured event in Studio or its test universe.",
	Group = "Debug",
	Args = {
		{ Type = "string", Name = "id", Description = "Event ID" },
		{ Type = "integer", Name = "slot", Description = "Event slot" },
	},
}