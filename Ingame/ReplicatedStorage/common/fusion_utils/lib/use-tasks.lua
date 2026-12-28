local types = require("./types")
return function(list, ...)
	for i = 1, select("#", ...) do
		table.insert(list, select(i, ...))
	end
	return ...
end