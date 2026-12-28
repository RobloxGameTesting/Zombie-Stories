-- 2 of 2 functions are the same as in cmdr 1.12.0 (evaera/Cmdr, MIT) and take their names from there

return {
	Name = "rand",
	Aliases = {},
	Description = "Returns a random number between min and max",
	Group = "DefaultUtil",
	Args = {
		{
			Type = "integer",
			Name = "First number",
			Description = "If second number is nil, random number is between 1 and this value. If second number is provided, number is between this number and the second number.",
		},
		{
			Type = "integer",
			Name = "Second number",
			Description = "The upper bound.",
			Optional = true,
		},
	},

	Run = function(_, min, max): string
		return tostring(max and math.random(min, max) or math.random(min))
	end,
}