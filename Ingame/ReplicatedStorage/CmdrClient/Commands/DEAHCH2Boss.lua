return {
	Name = "deahch2boss",
	Description = "Local Studio test: stage Equinox or Adversary without the paired office encounter.",
	Group = "Debug",
	Args = {
		{ Type = "string", Name = "boss", Description = "equinox | adversary" },
		{
			Type = "string",
			Name = "action",
			Description = "start | status | reset | hp (Equinox) | breakgun (Adversary) | Slash | Lunge | Frenzy | Shove | Cannon | Barrage | Hills | ChargedCannon",
			Optional = true,
			Default = "start",
		},
		{
			Type = "number",
			Name = "percent",
			Description = "Equinox HP percentage or Adversary shoulder (1 right, 2 left)",
			Optional = true,
		},
	},
}