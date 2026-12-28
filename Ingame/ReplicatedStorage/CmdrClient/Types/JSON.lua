local HttpService = game:GetService("HttpService")

return function(registry)
	registry:RegisterType("json", {
		Validate = function(value)
			return pcall(HttpService.JSONDecode, HttpService, value)
		end,

		Parse = function(json)
			return HttpService:JSONDecode(json)
		end,
	})
end