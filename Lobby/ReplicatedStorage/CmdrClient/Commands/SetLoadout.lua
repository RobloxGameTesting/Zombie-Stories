return {
	Name = "setloadout",
	Aliases = { "loadout" },
	Description = "Replaces the target players' loadout with the given weapons (item IDs or names, comma-separated; quote names with spaces).",
	Group = "Debug",
	Args = {
		{
			Type = "players",
			Name = "targets",
			Description = "The players whose loadout to set",
		},
		{
			Type = "loadoutWeapons",
			Name = "weapons",
			Description = 'Item IDs or weapon names, e.g. 1165,2069,3045 or "SCAR-H,Corrupted CZ 75"',
		},
		{
			Type = "integer",
			Name = "equipSlot",
			Description = "Loadout slot to equip afterwards (default 1)",
			Optional = true,
		},
	},
}