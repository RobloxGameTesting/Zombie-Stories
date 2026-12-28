-- 2 of 2 functions are the same as in cmdr 1.12.0 (evaera/Cmdr, MIT) and take their names from there

return {
	Name = "json-array-decode",
	Aliases = {},
	Description = "Decodes a JSON Array into a comma-separated list",
	Group = "DefaultUtil",
	Args = {
		{
			Type = "json",
			Name = "JSON",
			Description = "The JSON array.",
		},
	},

	ClientRun = function(_, value): string
		if type(value) ~= "table" then
			value = { value }
		end

		return table.concat(value, ",")
	end,
}