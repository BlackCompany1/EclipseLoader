local inicfg = { _VERSION = '1.0' }

local function isAbsolute(path)
	return path:match('^%a:[\\/]') ~= nil or path:match('^[\\/][\\/]') ~= nil
end

local function configDir()
	return getWorkingDirectory() .. '\\config\\'
end

local function findConfig(file)
	if isAbsolute(file) then
		if doesFileExist(file) then return file end
		return nil
	end
	local dir = configDir()
	for _, path in ipairs({ dir .. file, dir .. file .. '.ini', file }) do
		if doesFileExist(path) then return path end
	end
	return nil
end

local function defaultFile()
	local s = thisScript and thisScript()
	local name = s and s.filename or 'script'
	return name .. '.ini'
end

local function convert(value)
	local trimmed = value:match('^%s*(.-)%s*$')
	if trimmed == 'true' then return true end
	if trimmed == 'false' then return false end
	local n = tonumber(trimmed)
	if n ~= nil then return n end
	local quoted = trimmed:match('^"(.*)"$')
	if quoted then return quoted end
	return trimmed
end

local function key(k)
	return tonumber(k) or k
end

local function parse(path)
	local f = io.open(path, 'r')
	if not f then return nil end
	local data = {}
	local section
	for line in f:lines() do
		line = line:gsub('\r$', '')
		local trimmed = line:match('^%s*(.-)%s*$')
		if trimmed ~= '' and not trimmed:match('^[;#]') then
			local name = trimmed:match('^%[(.-)%]$')
			if name then
				section = key(name)
				data[section] = data[section] or {}
			elseif section ~= nil then
				local k, v = trimmed:match('^(.-)%s*=%s*(.*)$')
				if k and k ~= '' then data[section][key(k)] = convert(v) end
			end
		end
	end
	f:close()
	return data
end

local function copy(t)
	if type(t) ~= 'table' then return t end
	local r = {}
	for k, v in pairs(t) do r[k] = copy(v) end
	return r
end

function inicfg.load(default, file)
	file = file or defaultFile()
	local path = findConfig(file)
	local data = path and parse(path)
	if not data then
		if default == nil then return nil end
		return copy(default)
	end
	if type(default) == 'table' then
		for sec, values in pairs(default) do
			if type(values) == 'table' then
				if type(data[sec]) ~= 'table' then data[sec] = {} end
				for k, v in pairs(values) do
					if data[sec][k] == nil then data[sec][k] = copy(v) end
				end
			end
		end
	end
	return data
end

local function sortedKeys(t)
	local keys = {}
	for k in pairs(t) do keys[#keys + 1] = k end
	table.sort(keys, function(a, b)
		if type(a) == type(b) then return a < b end
		return type(a) == 'number'
	end)
	return keys
end

function inicfg.save(data, file)
	assert(type(data) == 'table', 'inicfg.save: data must be a table')
	file = file or defaultFile()
	local path = findConfig(file)
	if not path then
		if isAbsolute(file) then
			path = file
			local dir = file:match('^(.*)[\\/]')
			if dir and not doesDirectoryExist(dir) then createDirectory(dir) end
		else
			if file:sub(-4):lower() ~= '.ini' then file = file .. '.ini' end
			local dir = configDir()
			if not doesDirectoryExist(dir) then createDirectory(dir) end
			path = dir .. file
			local sub = path:match('^(.*)[\\/]')
			if sub and not doesDirectoryExist(sub) then createDirectory(sub) end
		end
	end
	local f = io.open(path, 'w')
	if not f then return false end
	for _, sec in ipairs(sortedKeys(data)) do
		local values = data[sec]
		if type(values) == 'table' then
			f:write('[', tostring(sec), ']\n')
			for _, k in ipairs(sortedKeys(values)) do
				local v = values[k]
				if type(v) ~= 'table' and type(v) ~= 'function' then
					f:write(tostring(k), '=', tostring(v), '\n')
				end
			end
			f:write('\n')
		end
	end
	f:close()
	return true
end

return inicfg
