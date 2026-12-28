local loaded = require(script.Parent.loader).load(script)

local Table = loaded("Table")

return Table.readonly({
	REMOTE_EVENT_STORAGE_NAME = "RemoteEvents",
	REMOTE_FUNCTION_STORAGE_NAME = "RemoteFunctions",
})