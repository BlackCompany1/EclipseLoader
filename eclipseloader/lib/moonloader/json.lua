local json = {}

local escapes = { ['"'] = '\\"', ['\\'] = '\\\\', ['\b'] = '\\b', ['\f'] = '\\f', ['\n'] = '\\n', ['\r'] = '\\r', ['\t'] = '\\t' }

local function escapeString(s)
	return '"' .. s:gsub('[%c"\\]', function(c)
		return escapes[c] or string.format('\\u%04x', c:byte())
	end) .. '"'
end

local function isArray(t)
	local n = 0
	for k in pairs(t) do
		if type(k) ~= 'number' or k <= 0 or k % 1 ~= 0 then return false end
		if k > n then n = k end
	end
	for i = 1, n do
		if t[i] == nil then return false end
	end
	return true, n
end

local encodeValue

local function encodeTable(t, stack)
	if stack[t] then error('circular reference') end
	stack[t] = true
	local out = {}
	local array, n = isArray(t)
	if array and (n > 0 or next(t) == nil) then
		for i = 1, n do out[i] = encodeValue(t[i], stack) end
		stack[t] = nil
		return '[' .. table.concat(out, ',') .. ']'
	end
	for k, v in pairs(t) do
		local tk = type(k)
		if tk ~= 'string' and tk ~= 'number' then error('invalid key type: ' .. tk) end
		if type(v) ~= 'function' and type(v) ~= 'userdata' and type(v) ~= 'thread' then
			out[#out + 1] = escapeString(tostring(k)) .. ':' .. encodeValue(v, stack)
		end
	end
	stack[t] = nil
	return '{' .. table.concat(out, ',') .. '}'
end

encodeValue = function(v, stack)
	local tv = type(v)
	if tv == 'nil' then return 'null' end
	if tv == 'boolean' then return v and 'true' or 'false' end
	if tv == 'number' then
		if v ~= v or v == math.huge or v == -math.huge then return 'null' end
		if v % 1 == 0 and v >= -2^53 and v <= 2^53 then return string.format('%d', v) end
		return string.format('%.14g', v)
	end
	if tv == 'string' then return escapeString(v) end
	if tv == 'table' then return encodeTable(v, stack) end
	error('cannot encode value of type ' .. tv)
end

local function codepointToUtf8(n)
	if n < 0x80 then return string.char(n) end
	if n < 0x800 then return string.char(0xC0 + math.floor(n / 0x40), 0x80 + n % 0x40) end
	if n < 0x10000 then
		return string.char(0xE0 + math.floor(n / 0x1000), 0x80 + math.floor(n / 0x40) % 0x40, 0x80 + n % 0x40)
	end
	return string.char(0xF0 + math.floor(n / 0x40000), 0x80 + math.floor(n / 0x1000) % 0x40, 0x80 + math.floor(n / 0x40) % 0x40, 0x80 + n % 0x40)
end

local decodeValue

local function skip(s, i)
	return s:find('[^ \t\r\n]', i) or #s + 1
end

local function decodeError(s, i, msg)
	error(string.format('%s at position %d', msg, i), 0)
end

local function decodeString(s, i)
	local out = {}
	local j = i + 1
	while true do
		local c = s:sub(j, j)
		if c == '' then decodeError(s, j, 'unterminated string') end
		if c == '"' then return table.concat(out), j + 1 end
		if c == '\\' then
			local e = s:sub(j + 1, j + 1)
			if e == 'u' then
				local hex = s:sub(j + 2, j + 5)
				local n = tonumber(hex, 16)
				if not n or #hex ~= 4 then decodeError(s, j, 'invalid unicode escape') end
				j = j + 6
				if n >= 0xD800 and n <= 0xDBFF and s:sub(j, j + 1) == '\\u' then
					local lo = tonumber(s:sub(j + 2, j + 5), 16)
					if lo and lo >= 0xDC00 and lo <= 0xDFFF then
						n = 0x10000 + (n - 0xD800) * 0x400 + (lo - 0xDC00)
						j = j + 6
					end
				end
				out[#out + 1] = codepointToUtf8(n)
			else
				local map = { b = '\b', f = '\f', n = '\n', r = '\r', t = '\t', ['"'] = '"', ['\\'] = '\\', ['/'] = '/' }
				if not map[e] then decodeError(s, j, 'invalid escape') end
				out[#out + 1] = map[e]
				j = j + 2
			end
		else
			local k = s:find('["\\]', j) or #s + 1
			out[#out + 1] = s:sub(j, k - 1)
			j = k
		end
	end
end

decodeValue = function(s, i)
	i = skip(s, i)
	local c = s:sub(i, i)
	if c == '{' then
		local t = {}
		i = skip(s, i + 1)
		if s:sub(i, i) == '}' then return t, i + 1 end
		while true do
			i = skip(s, i)
			if s:sub(i, i) ~= '"' then decodeError(s, i, 'expected string key') end
			local k
			k, i = decodeString(s, i)
			i = skip(s, i)
			if s:sub(i, i) ~= ':' then decodeError(s, i, "expected ':'") end
			t[k], i = decodeValue(s, i + 1)
			i = skip(s, i)
			local d = s:sub(i, i)
			if d == '}' then return t, i + 1 end
			if d ~= ',' then decodeError(s, i, "expected ',' or '}'") end
			i = i + 1
		end
	elseif c == '[' then
		local t = {}
		i = skip(s, i + 1)
		if s:sub(i, i) == ']' then return t, i + 1 end
		local n = 0
		while true do
			n = n + 1
			t[n], i = decodeValue(s, i)
			i = skip(s, i)
			local d = s:sub(i, i)
			if d == ']' then return t, i + 1 end
			if d ~= ',' then decodeError(s, i, "expected ',' or ']'") end
			i = i + 1
		end
	elseif c == '"' then
		return decodeString(s, i)
	elseif s:sub(i, i + 3) == 'true' then
		return true, i + 4
	elseif s:sub(i, i + 4) == 'false' then
		return false, i + 5
	elseif s:sub(i, i + 3) == 'null' then
		return nil, i + 4
	else
		local num = s:match('^-?%d+%.?%d*[eE]?[-+]?%d*', i)
		if not num or num == '' then decodeError(s, i, 'unexpected character') end
		local v = tonumber(num)
		if not v then decodeError(s, i, 'invalid number') end
		return v, i + #num
	end
end

function json.encode(v)
	local ok, res = pcall(encodeValue, v, {})
	if ok then return res end
	return nil, res
end

function json.decode(s)
	if type(s) ~= 'string' then return nil end
	local ok, res, pos = pcall(decodeValue, s, 1)
	if not ok then return nil, res end
	if skip(s, pos) <= #s then return nil, 'trailing garbage' end
	return res
end

return json
