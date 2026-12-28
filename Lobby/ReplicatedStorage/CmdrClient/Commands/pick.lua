-- 2 of 2 functions are the same as in cmdr 1.12.0 (evaera/Cmdr, MIT) and take their names from there

return {
	Name = "pick",
	Aliases = {},
	Description = "Picks a value out of a comma-separated list.",
	Group = "DefaultUtil",
	Args = {
		{
			Type = "integer",
			Name = "Index to pick",
			Description = "The index of the item you want to pick",
		},
		{
			Type = "string",
			Name = "CSV",
			Description = "The comma-separated list",
		},
	},

	Run = function(_, index, list)
		return list:split(",")[index] or ""
	end,
}