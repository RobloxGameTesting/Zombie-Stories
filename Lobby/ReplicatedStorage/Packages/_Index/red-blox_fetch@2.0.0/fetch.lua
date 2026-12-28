local HttpService = game:GetService("HttpService")

local Future = require(script.Parent.Future)

local function Json(value)
	return pcall(HttpService.JSONDecode, HttpService, value.Body)
end

return function(url: string, options)
	local options2 = options or {}
	local v
	if type(options2.Body) == "table" then
		v = HttpService:JSONEncode(options2.Body)
	else
		v = options2.Body
	end

	return Future.Try(function(options, body: string?)
		local async = HttpService:RequestAsync({
			Url = url,
			Method = options.Method or "GET",
			Headers = options.Headers or {},
			Body = body,
		})

		return {
			Body = async.Body,
			Headers = async.Headers,
			Status = async.StatusCode,
			StatusText = async.StatusMessage,
			Ok = async.Success,
			Url = url,
			Json = Json,
		}
	end, options2, v)
end