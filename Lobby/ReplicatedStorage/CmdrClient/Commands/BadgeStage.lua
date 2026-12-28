return {
	Name = "badgestage",
	Aliases = {},
	Description = "Studio/test universe only: re-stages the item badge preview for Vaporwave HK21 (1122)",
	Group = "Debug",
	Args = {
		{
			Type = "string",
			Name = "surface",
			Description = "default (shop and loadout) | shop | loadout | inventory | trade | crate | all",
			Optional = true,
			Default = "all",
		},
	},
}