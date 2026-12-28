return {
	Name = "hw26setday",
	Description = "Advance the candy UTC day by the given offset (default +1).",
	Group = "Debug",
	Args = { { Type = "integer", Name = "days", Description = "Signed days to advance", Optional = true } },
}