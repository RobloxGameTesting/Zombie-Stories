local TestHook = {}

TestHook.NAME = "HW26TestHook"
TestHook.LOG_SIZE = 200

function TestHook.Create(flag)
	if not flag then
		return nil
	end
	local v = { Handlers = {} }
	local clones = {}
	local count = 0

	function v.Log(kind, options)
		count += 1
		local clone = table.clone(options or {})
		local seq = count
		local now = os.clock()
		clone.Seq = seq
		clone.Time = now
		clone.Kind = kind
		clones[(count - 1) % TestHook.LOG_SIZE + 1] = clone
	end

	function v.Entries(p)
		p = math.max(tonumber(p) or 0, count - TestHook.LOG_SIZE)
		local clones2 = {}
		for i = p + 1, count do
			table.insert(clones2, clones[(i - 1) % TestHook.LOG_SIZE + 1])
		end
		return clones2
	end

	function v.Clear()
		table.clear(clones)
		count = 0
	end

	function v.Register(key, key2, p)
		v.Handlers[key] = v.Handlers[key] or {}
		v.Handlers[key][key2] = p
	end

	function v.Get(a, b)
		local handler = v.Handlers[a]
		return handler and handler[b]
	end

	function v.Expose(parent, dict)
		local child = parent:FindFirstChild(TestHook.NAME)
		if child then
			child:Destroy()
		end
		local bindableFunction = Instance.new("BindableFunction")
		bindableFunction.Name = TestHook.NAME
		function bindableFunction.OnInvoke(key, ...)
			local fn = dict[key]
			assert(fn, "HW26TestHook: unknown action " .. tostring(key))
			return fn(...)
		end
		bindableFunction.Parent = parent
		return bindableFunction
	end

	return v
end

return TestHook