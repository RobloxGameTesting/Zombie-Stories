return {
	Name = "eventgive",
	Description = "Give yourself event currency in your balance or pending rewards.",
	Group = "Debug",
	Args = {
		{ Type = "string", Name = "id", Description = "Event ID" },
		{ Type = "integer", Name = "amount", Description = "Positive currency amount" },
		{
			Type = "string",
			Name = "destination",
			Description = "balance or pending",
			Optional = true,
		},
	},
}