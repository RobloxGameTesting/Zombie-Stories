return {
	Name = "testbuy",
	Description = "Studio only: run a real receipt grant for a bundle (sinister = Classic Pumpkin Premium Bundle, umbra, axiom, fadeset, darkops, wasteland, pinkpack, ghilliepack, ...). Repeatable. Name a player to send it as a gift.",
	Group = "Debug",
	Args = {
		{
			Type = "string",
			Name = "product",
			Description = "snowdrift, sleighmaster, sinister, umbra, axiom, fadeset, darkops, wasteland, pinkpack, ghilliepack",
		},
		{
			Type = "player",
			Name = "recipient",
			Description = "Gift it to this player instead",
			Optional = true,
		},
	},
}