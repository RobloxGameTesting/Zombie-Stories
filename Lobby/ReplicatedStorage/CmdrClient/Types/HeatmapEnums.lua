local Util = require("../Shared/Util")

return function(registry)
	registry:RegisterType("heatmapMetric", Util.MakeEnumType("HeatmapMetric", { "samples", "visitors", "dwell" }))
	registry:RegisterType("heatmapLayer", Util.MakeEnumType("HeatmapLayer", { "move", "seat", "both" }))
	registry:RegisterType("heatmapPathColor", Util.MakeEnumType("HeatmapPathColor", { "route", "flat", "density" }))
end