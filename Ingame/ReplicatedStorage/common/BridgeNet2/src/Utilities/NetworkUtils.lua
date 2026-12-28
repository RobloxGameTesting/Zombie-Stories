local HttpService = game:GetService("HttpService")

local Output = require("./Output")

local NetworkUtils = {}

function NetworkUtils.CreateUUID()
	return (string.gsub(HttpService:GenerateGUID(false), "-", ""))
end

function NetworkUtils.FromHex(text: string)
	return (string.gsub(text, "..", function(p)
		return string.char(tonumber(p, 16))
	end))
end

function NetworkUtils.ToHex(text: string)
	Output.fatalAssert(typeof(text) == "string", `ToHex takes string, got {text}`)

	return (string.gsub(text, ".", function(text)
		return string.format("%02X", string.byte(text))
	end))
end

function NetworkUtils.ToReadableHex(text: string): string
	Output.fatalAssert(typeof(text) == "string", `ToReadableHex takes string, got {text}`)

	return string.format(string.rep("%02X ", #text), string.byte(text, 1, -1))
end

function NetworkUtils.NumberToBestForm(p: number): number | string
	local text = tostring(p)
	if #text <= 7 then
		return text
	end
	return p
end

return NetworkUtils