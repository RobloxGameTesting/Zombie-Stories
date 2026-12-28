local RunService = game:GetService("RunService")

local text = RunService:IsServer() and "[BridgeNet2:S]: " or "[BridgeNet2:C]: "

local Output = {}

function Output.silent(p: string)
	if RunService:IsStudio() then
		print(`{text}{p}`)
	end
end

function Output.log(p: string)
	print(`{text}{p}`)
end

function Output.logAssert(flag: boolean, message: string)
	if not flag then
		Output.log(message)
	end
end

function Output.warn(message: string)
	warn(`{text}{message}`)
end

function Output.warnAssert(flag: boolean, message: string)
	if not flag then
		Output.warn(message)
	end
end

function Output.typecheck(p: string, p2: string, p3: string, value)
	local typeName = typeof(value)

	if typeName ~= p then
		error(`{text}{p2} parameter {p3} takes {p}, got {typeName}`, 0)
	end
end

function Output.fatal(p: string)
	error(`{text}{p}`, 0)
end

function Output.fatalAssert(flag: boolean, message: string)
	if not flag then
		error(`{text}{message}`, 0)
	end
end

return Output