return {
	Name = "xmasroll",
	Description = "Test lobby only. Spend 100 Snowflakes on the specified reward ID, Z$ amount or tier (e.g. jackpot). pity makes the next roll the guaranteed one, without rolling.",
	Group = "Debug",
	Args = {
		{
			Type = "string",
			Name = "reward",
			Description = "Spend 100 Snowflakes on the specified reward ID, Z$ amount or tier (e.g. jackpot). pity makes the next roll the guaranteed one, without rolling.",
		},
	},
}