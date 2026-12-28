local Parser = require(script.Parser)
local RichText = {
	Parse = Parser.Parse,
	Escape = Parser.Escape,
	IconRegistry = require(script.IconRegistry),
	ControlProvider = require(script.ControlProvider),
}
function RichText.new(a, b)
	return require(script.View).new(a, b)
end
function RichText.fromTextLabel(a, b)
	return require(script.LabelView).new(a, b)
end
return table.freeze(RichText)