return {
	Name = "deahch2cards",
	Description = "Fill the Golden Hour team keycard tray or preview a larger squad list.",
	Group = "Debug",
	Args = {
		{ Type = "string", Name = "action", Description = "fill | find | use | clear | squad" },
		{
			Type = "string",
			Name = "arg",
			Description = "Card id for find and use, or the number of preview teammates for squad",
			Optional = true,
		},
	},

	ClientRun = function(_, kind: string, p): string?
		if kind ~= "squad" then
			return nil
		end
		local count = tonumber(p)
		if not count or count % 1 ~= 0 or count < 0 or count > 30 then
			return "Use deahch2cards squad <0-30>"
		end
		local healthUI = game.Players.LocalPlayer.PlayerGui:FindFirstChild("HealthUI")
		local otherPlayers = healthUI and healthUI:FindFirstChild("OtherPlayers")
		local player = otherPlayers and otherPlayers:FindFirstChild("Player")
		if not player then
			return "The squad list is not available here"
		end
		for _, child in otherPlayers:GetChildren() do
			if child:GetAttribute("DEAHPreview") then
				child:Destroy()
			end
		end
		for i = 1, count do
			local playerClone = player:Clone()
			playerClone.Name = "Preview" .. i
			playerClone.Username.Text = "Teammate" .. i
			playerClone:SetAttribute("DEAHPreview", true)
			playerClone.Visible = true
			playerClone.Parent = otherPlayers
		end
		otherPlayers.Visible = count > 0 or #game.Players:GetPlayers() > 1
		return ("Previewing %d teammates"):format(count)
	end,
}