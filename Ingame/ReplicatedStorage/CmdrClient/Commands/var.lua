-- 2 of 2 functions are the same as in cmdr 1.12.0 (evaera/Cmdr, MIT) and take their names from there

return {
	Name = "var",
	Aliases = {},
	Description = "Gets a stored variable.",
	Group = "DefaultUtil",
	AutoExec = {
		'alias "init-edit|Edit your initialization script" edit ${var init} \\\\\n && var= init ||',
		'alias "init-run|Re-runs the initialization script manually." run-lines ${var init}',
		"init-run",
	},
	Args = {
		{
			Type = "storedKey",
			Name = "Key",
			Description = "The key to get, retrieved from your user data store. Keys prefixed with . are not saved. Keys prefixed with $ are game-wide. Keys prefixed with $. are game-wide and non-saved.",
		},
	},

	ClientRun = function(context, key)
		context:GetStore("vars_used")[key] = true
	end,
}