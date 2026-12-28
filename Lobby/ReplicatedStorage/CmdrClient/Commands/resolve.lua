-- 3 of 3 functions are the same as in cmdr 1.12.0 (evaera/Cmdr, MIT) and take their names from there

return {
	Name = "resolve",
	Aliases = {},
	Description = "Resolves Argument Value Operators into lists. E.g., resolve players * gives you a list of all players.",
	Group = "DefaultUtil",
	AutoExec = { 'alias "me|Displays your username" resolve players .' },
	Args = {
		{
			Type = "type",
			Name = "Type",
			Description = "The type for which to resolve",
		},
		function(context)
			if context:GetArgument(1):Validate() == false then
				return
			end

			return {
				Type = context:GetArgument(1):GetValue(),
				Name = "Argument Value Operator",
				Description = "The value operator to resolve. One of: * ** . ? ?N",
				Optional = true,
			}
		end,
	},

	Run = function(context): string
		return table.concat(context:GetArgument(2).RawSegments, ",")
	end,
}