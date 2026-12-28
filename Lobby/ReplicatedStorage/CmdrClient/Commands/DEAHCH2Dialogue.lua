return {
	Name = "deahch2dialogue",
	Group = "Debug",
	Description = "Preview a Golden Hour subtitle or recording in the story panel.",
	Args = {
		{
			Type = "string",
			Name = "line",
			Optional = true,
			Default = "long",
			Description = "long | player | missing | shake | metal | wave | reset | a recording ID such as Voicemail.01",
		},
	},
}