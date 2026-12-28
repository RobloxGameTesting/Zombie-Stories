local Stock = {}

Stock["RPK Polymer Stock"] = {
	ID = "ST0",
	UnlockLevel = 15,
	Alias = "Polymer Stock",
	Image = "rbxassetid://9173132164",
	Description = "Polymer Stock",
	Pros = { "Faster Movement Speed", "Faster ADS Speed" },
	Cons = { "Increased Recoil" },
	Sort = 0,
}
Stock["Hera CQC Stock"] = {
	ID = "ST1",
	UnlockLevel = 15,
	Alias = "Hera CQB Stock",
	Image = "rbxassetid://73132716745899",
	Description = "Polymer Stock",
	Pros = { "Reduced Overall Recoil [-15%]" },
	Cons = { "Slower ADS Speed [-25%]", "Slower Equip Speed [-30%]" },
	Sort = 0,
}
Stock["TCM Badger Stock"] = {
	ID = "ST2",
	UnlockLevel = 20,
	Alias = "TCM Badger Stock",
	Image = "rbxassetid://132811419239480",
	Description = "Polymer Stock",
	Pros = { "Faster Overall Movement Speed [+5%]", "Faster ADS Speed [+10%]", "Faster Equip Speed [+10%]" },
	Cons = { "Increased Overall Recoil [25%]" },
	Sort = 0,
}
Stock["No Stock"] = {
	ID = "ST3",
	UnlockLevel = 30,
	Alias = "Remove Stock",
	Image = "rbxassetid://93788035408836",
	Description = "Polymer Stock",
	Pros = { "Faster Active Movement Speed [+10%]", "Faster ADS Speed [+15%]", "Faster Equip Speed [+25%]" },
	Cons = { "Increased Overall Recoil [+45%]" },
	Sort = 0,
}
return Stock