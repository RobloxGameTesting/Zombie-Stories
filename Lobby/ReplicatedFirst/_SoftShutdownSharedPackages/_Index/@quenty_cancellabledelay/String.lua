local String = {}

function String.trim(text: string, p: string?)
	if not p then
		return text:match("^%s*(.-)%s*$")
	end

	return text:match("^" .. p .. "*(.-)" .. p .. "*$")
end

function String.toCamelCase(text: string)
	text = text:lower()
	text = text:gsub("[ _](%a)", string.upper)
	text = text:gsub("^%a", string.upper)
	text = text:gsub("%p", "")

	return text
end

function String.uppercaseFirstLetter(text: string): (string, number)
	return text:gsub("^%a", string.upper)
end

function String.toLowerCamelCase(text: string)
	text = text:lower()
	text = text:gsub("[ _](%a)", string.upper)
	text = text:gsub("^%a", string.lower)
	text = text:gsub("%p", "")

	return text
end

function String.toPrivateCase(text: string): string
	return "_" .. text:sub(1, 1):lower() .. text:sub(2, #text)
end

function String.trimFront(text: string, value: string?): string
	value = value or "%s"
	return (text:gsub("^" .. value .. "*(.-)" .. value .. "*", "%1"))
end

function String.checkNumOfCharacterInString(text: string, pattern: string)
	local count = 0
	for _ in string.gmatch(text, pattern) do
		count += 1
	end
	return count
end

function String.isEmptyOrWhitespaceOrNil(value: string)
	return type(value) ~= "string" or value == "" or String.isWhitespace(value)
end

function String.isWhitespace(text: string): boolean
	return string.match(text, "[%s]+") == text
end

function String.elipseLimit(text: string, p: number)
	if p < #text then
		text = text:sub(1, p - 3) .. "..."
	end
	return text
end

function String.removePrefix(text: string, prefix: string): string
	if text:sub(1, #prefix) == prefix then
		return text:sub(#prefix + 1)
	end
	return text
end

function String.removePostfix(text: string, prefix: string): string
	if text:sub(-#prefix) == prefix then
		return text:sub(1, -#prefix - 1)
	end
	return text
end

function String.endsWith(text: string, prefix: string): boolean
	return text:sub(-#prefix) == prefix
end

function String.startsWith(text: string, prefix: string): boolean
	return text:sub(1, #prefix) == prefix
end

function String.addCommas(text)
	if type(text) == "number" then
		text = tostring(text)
	end

	local count = -1

	while count ~= 0 do
		text, count = string.gsub(text, "^(-?%d+)(%d%d%d)", "%1,%2")
	end

	return text
end

return String