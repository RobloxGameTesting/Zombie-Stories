local Muzzle = {}

Muzzle["AR Suppressor"] = {
	ID = "MU0",
	UnlockLevel = 5,
	Alias = "Suppressor",
	Image = "rbxassetid://13833359599",
	Description = "Reduces spread and supppresses the gun. Slightly increases recoil.",
	Pros = { "Suppressed", "Decreased Spread [20%]", "Increased Equip Speed [20%]" },
	Cons = { "Decreased Aim Speed [20%]", "Increased Recoil [5%]" },
	Sort = 0,
	SharedModule = "Suppressor_Shared",
}

Muzzle["Osprey Suppressor"] = {
	ID = "MU1",
	UnlockLevel = 8,
	Alias = "Osprey",
	Image = "rbxassetid://13833360540",
	Description = "Reduces overall recoil, equip speed, and suppresses the weapon.",
	Pros = { "Suppressed", "Decreased Recoil [15%]", "Decreased Spread [10%]" },
	Cons = { "Decreased Damage [5%]", "Decreased Equip Speed [30%]" },
	Sort = 1,
	SharedModule = "Suppressor_Shared",
}

Muzzle["Light Suppressor"] = {
	ID = "MU2",
	UnlockLevel = 10,
	Alias = "Light Suppressor",
	Image = "rbxassetid://13833360213",
	Description = "A suppressor made of lightweight materials, its shape makes equipping a weapon a hassle but easier to aim.",
	Pros = { "Suppressed", "Decreased Spread [20%]", "Increased Aim Speed [80%]" },
	Cons = { "Decreased Equip Speed [30%]", "Increased Recoil [5%]" },
	Sort = 2,
	SharedModule = "Suppressor_Shared",
}
Muzzle["Shotgun Suppressor"] = {
	ID = "MU3",
	UnlockLevel = 10,
	Alias = "Shotgun OSP Supressor",
	Image = "rbxassetid://13833360540",
	Description = "Reduces overall recoil and suppresses the weapon. Reduces damage.",
	Pros = { "Suppressed", "Decreased Vertical Recoil [30%]", "Decreased Horizontal Recoil [60%]" },
	Cons = { "Decreased Damage [5%]", "Decreased Equip Speed [40%]" },
	Sort = 2,
	SharedModule = "Suppressor_Shared",
}

Muzzle["AR Muzzle Brake"] = {
	ID = "MU3",
	UnlockLevel = 12,
	Alias = "Muzzle Brake",
	Image = "rbxassetid://13833359146",
	Description = "Reduces vertical recoil. Adds horozonal recoil.",
	Pros = { "Decreased Vertical Recoil [35%]" },
	Cons = { "Increased Horizontal Recoil [20%]" },
	Sort = 50,
}

Muzzle["AR Compensator"] = {
	ID = "MU4",
	UnlockLevel = 15,
	Alias = "Compensator",
	Image = "rbxassetid://13833358323",
	Description = "TODO",
	Pros = { "Decreased Horizontal Recoil [30%]" },
	Cons = { "Slower ADS Speed [20%]" },
	Sort = 51,
}

Muzzle["Flash Hider"] = {
	ID = "MU5",
	UnlockLevel = 1,
	Image = "rbxassetid://13833359963",
	Description = "TODO",
	Pros = { "Decreased Muzzle Flash" },
	Cons = { "" },
	Sort = 52,
}

Muzzle["Pistol Muzzle Brake"] = {
	ID = "MU6",
	UnlockLevel = 5,
	Image = "rbxassetid://13833361392",
	Description = "TODO",
	Pros = { "Decreased Vertical Recoil [35%]" },
	Cons = { "Increased Horizontal Recoil [20%]" },
	Sort = 53,
}

Muzzle["Pistol Compensator"] = {
	ID = "MU7",
	UnlockLevel = 8,
	Image = "rbxassetid://13833361092",
	Description = "TODO",
	Pros = { "Decreased Horizontal Recoil [30%]" },
	Cons = { "Slower ADS Speed [20%]" },
	Sort = 54,
}

return Muzzle