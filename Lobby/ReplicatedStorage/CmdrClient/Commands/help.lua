local cmdrShared = game.ReplicatedStorage.common:WaitForChild("CmdrShared")
local PermissionsHandler = require(cmdrShared:WaitForChild("PermissionsHandler"))

return {
	Name = "help",
	Description = "Displays a list of all commands, or inspects one command.",
	Group = "Help",
	Args = {
		{
			Type = "command",
			Name = "Command",
			Description = "The command to view information on",
			Optional = true,
		},
	},

	ClientRun = function(object, p): string
		if p then
			local command = object.Cmdr.Registry:GetCommand(p)

			if PermissionsHandler:CanRun(object.Executor, command.Name) then
				object:Reply(("Command: %s"):format(command.Name), Color3.fromRGB(230, 126, 34))
				if command.Aliases and #command.Aliases > 0 then
					object:Reply(
						("Aliases: %s"):format(table.concat(command.Aliases, ", ")),
						Color3.fromRGB(230, 230, 230)
					)
				end
				object:Reply(command.Description, Color3.fromRGB(230, 230, 230))
				for i, arg in ipairs(command.Args) do
					object:Reply(
						("#%d %s%s: %s - %s"):format(
							i,
							arg.Name,
							arg.Optional == true and "?" or "",
							arg.Type,
							arg.Description
						)
					)
				end
			else
				local commandRank = PermissionsHandler:GetCommandRank(command.Name)
				object:Reply(
					("You don't have permission to run command '%s'. Min rank: %i"):format(command.Name, commandRank),
					Color3.fromRGB(230, 34, 34)
				)
			end
		else
			local commands = object.Cmdr.Registry:GetCommands()

			object:Reply(
				[[
Argument Shorthands
-------------------
.   Me/Self
*   All/Everyone
**  Others
?   Random
?N  List of N random values

Command List
-------------------]]
			)

			for _, command in pairs(commands) do
				if PermissionsHandler:CanRun(object.Executor, command.Name) then
					object:Reply(("%s - %s"):format(command.Name, command.Description))
				end
			end
		end
		return ""
	end,
}