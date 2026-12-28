return {
	Name = "xmasrig",
	Description = "Test a Christmas skin or outfit in a mission. Use 0 to restore your outfit. Example: xmasrig 1365 fitted C21",
	Group = "Debug",
	Args = {
		{ Type = "integer", Name = "itemId", Description = "Christmas weapon or Batch 1 outfit ID" },
		{
			Type = "string",
			Name = "preset",
			Description = "bare, fitted or kit1-kit10 (Batch 1 rail rotation)",
			Optional = true,
		},
		{
			Type = "string",
			Name = "charm",
			Description = "Optional charm ID C13-C17, C20-C22 or C24",
			Optional = true,
		},
	},
}