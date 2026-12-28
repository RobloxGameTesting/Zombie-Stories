local Syntaxes = {}

local language = require("@self/language")
local keyword = language.keyword
local builtin = language.builtin
local libraries = language.libraries

local list = {
	{ "^[%c%s]*[%a_][%w_]*[%c%s]*", "var" },

	{ "^[%c%s]*0x[%da-fA-F]+[%c%s]*", "number" },
	{ "^[%c%s]*%d+%.?%d*[eE][%+%-]?%d+[%c%s]*", "number" },
	{ "^[%c%s]*%d+[%._]?[%d_eE]*[%c%s]*", "number" },

	{ "^[%c%s]*(['\"])%1[%c%s]*", "string" },
	{ "^[%c%s]*(['\"])[^\n]-([^\\]%1)[%c%s]*", "string" },
	{ "^[%c%s]*(['\"]).-\n[%c%s]*", "string" },
	{ "^[%c%s]*(['\"])[^\n]*[%c%s]*", "string" },
	{ "^[%c%s]*%[(=*)%[.-%]%1%][%c%s]*", "string" },
	{ "^[%c%s]*%[=*%[.-.*[%c%s]*", "string" },

	{ "^[%c%s]*%-%-%[(=*)%[.-%]%1%][%c%s]*", "comment" },
	{ "^[%c%s]*%-%-%[=*%[.-.*[%c%s]*", "comment" },
	{ "^[%c%s]*%-%-.-\n[%c%s]*", "comment" },
	{ "^[%c%s]*%-%-.*[%c%s]*", "comment" },

	{ "^[%c%s]*[:;<>/~%*%(%)%-={},%.#%^%+%%]+[%c%s]*", "operator" },
	{ "^[%c%s]*[%[%]]+[%c%s]*", "operator" },

	{ "^[%c%s]*[%z\1-\127\194-\244][\128-\191]+[%c%s]*", "iden" },

	{ "^.", "iden" },
}

function Syntaxes.scan(source: string)
	Syntaxes.finished = false

	local v = 1
	local len = #source
	local foundText = ""
	local text = ""
	local text2 = ""
	local v2 = ""

	return function()
		if v <= len then
			for _, item in ipairs(list) do
				local start, finish = string.find(source, item[1], v)
				if start then
					local text3 = string.sub(source, start, finish)
					v = finish + 1
					Syntaxes.finished = v > len

					local entry = item[2]
					local v3 = entry

					if entry == "var" then
						local text4 = string.gsub(text3, "[%c%s]+", "")

						v3 = keyword[text4] and "keyword" or builtin[text4] and "builtin" or "iden"

						if string.find(foundText, "%.[%s%c]*$") and v2 ~= "comment" then
							local text5 = string.gsub(text, "[%c%s]+", "")
							local library = libraries[text5]
							if library and library[text4] and not string.find(text2, "%.[%s%c]*$") then
								v3 = "builtin"
							else
								v3 = "iden"
							end
						end
					end

					text2 = text
					text = foundText
					foundText = text3
					v2 = v3
					return v3, text3
				end
			end
		end
	end
end

function Syntaxes.navigator()
	local v = {
		Source = "",
		TokenCache = table.create(50),
		_RealIndex = 0,
		_UserIndex = 0,
		_ScanThread = nil,
	}

	function v:Destroy()
		self.Source = nil
		self._RealIndex = nil
		self._UserIndex = nil
		self.TokenCache = nil
		self._ScanThread = nil
	end

	function v:SetSource(source)
		self.Source = source

		self._RealIndex = 0
		self._UserIndex = 0
		table.clear(self.TokenCache)

		self._ScanThread = coroutine.create(function()
			for k, v in Syntaxes.scan(self.Source) do
				self._RealIndex += 1
				self.TokenCache[self._RealIndex] = { k, v }
				coroutine.yield(k, v)
			end
		end)
	end

	function v.Next()
		v._UserIndex += 1

		if v._RealIndex >= v._UserIndex then
			return table.unpack(v.TokenCache[v._UserIndex])
		end
		if coroutine.status(v._ScanThread) == "dead" then
			return
		end
		local success, result, v2 = coroutine.resume(v._ScanThread)
		if success and result then
			return result, v2
		end
	end

	function v.Peek(x)
		local sum = v._UserIndex + x

		if sum <= v._RealIndex then
			if sum > 0 then
				return table.unpack(v.TokenCache[sum])
			end

			return
		end

		if coroutine.status(v._ScanThread) == "dead" then
			return
		end
		local count = sum - v._RealIndex

		local result, v2
		for _ = 1, count do
			local success
			success, result, v2 = coroutine.resume(v._ScanThread)
			if not success and not result then
				break
			end
		end

		return result, v2
	end

	return v
end

return Syntaxes