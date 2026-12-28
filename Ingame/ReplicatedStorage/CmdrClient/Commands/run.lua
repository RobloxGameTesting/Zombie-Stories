-- 2 of 2 functions are the same as in cmdr 1.12.0 (evaera/Cmdr, MIT) and take their names from there

return {
	Name = "run",
	Aliases = { ">" },
	AutoExec = { 'alias "discard|Run a command and discard the output." replace ${run $1} .* \\"\\"' },
	Description = "Runs a given command string (replacing embedded commands).",
	Group = "DefaultUtil",
	Args = {
		{
			Type = "string",
			Name = "Command",
			Description = "The command string to run",
		},
	},

	Run = function(context, commandString)
		return context.Cmdr.Util.RunCommandString(context.Dispatcher, commandString)
	end,
}