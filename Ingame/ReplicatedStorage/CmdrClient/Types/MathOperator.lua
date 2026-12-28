-- 1 of 1 functions is the same as in cmdr 1.13.1 (evaera/Cmdr, MIT) and takes its names from there

return function(registry)
	registry:RegisterType("mathOperator", registry.Cmdr.Util.MakeEnumType("Math Operator", {
		{
			Name = "+",
			Perform = function(a, b)
				return a + b
			end,
		},
		{
			Name = "-",
			Perform = function(a, b)
				return a - b
			end,
		},
		{
			Name = "*",
			Perform = function(a, b)
				return a * b
			end,
		},
		{
			Name = "/",
			Perform = function(a, b)
				return a / b
			end,
		},
		{
			Name = "**",
			Perform = function(a, b)
				return a ^ b
			end,
		},
		{
			Name = "%",
			Perform = function(a, b)
				return a % b
			end,
		},
	}))
end