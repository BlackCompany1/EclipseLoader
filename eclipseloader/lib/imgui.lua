local ffi = require 'ffi'
local mimgui = require 'mimgui'

local imgui = {
	_VERSION = '1.1.5',
	Process = false,
	ShowCursor = true,
	LockPlayer = false,
	RenderInMenu = false,
}

local VarMeta = { __imvar = true }
VarMeta.__index = VarMeta

local function newScalar(ctype, value, isBool)
	local obj = setmetatable({ v = value, _p = ffi.new(ctype .. '[1]'), _bool = isBool }, VarMeta)
	return obj
end

local function newArray(ctype, n, values)
	local v = {}
	for i = 1, n do v[i] = values[i] or 0 end
	return setmetatable({ v = v, _p = ffi.new(ctype .. '[?]', n), _n = n }, VarMeta)
end

function VarMeta:_push()
	local p = self._p
	if self._size then
		local s = tostring(self.v or '')
		local len = math.min(#s, self._size - 1)
		ffi.copy(p, s, len)
		p[len] = 0
	elseif self._n then
		for i = 1, self._n do p[i - 1] = tonumber(self.v[i]) or 0 end
	elseif self._bool then
		p[0] = self.v and true or false
	else
		p[0] = tonumber(self.v) or 0
	end
end

function VarMeta:_pull()
	local p = self._p
	if self._size then
		self.v = ffi.string(p)
	elseif self._n then
		for i = 1, self._n do self.v[i] = p[i - 1] end
	elseif self._bool then
		self.v = p[0] == true
	else
		self.v = tonumber(p[0])
	end
end

function imgui.ImBool(v) return newScalar('bool', v and true or false, true) end
function imgui.ImInt(v) return newScalar('int', math.floor(tonumber(v) or 0)) end
function imgui.ImFloat(v) return newScalar('float', tonumber(v) or 0) end
function imgui.ImFloat2(...) return newArray('float', 2, type(...) == 'table' and ... or { ... }) end
function imgui.ImFloat3(...) return newArray('float', 3, type(...) == 'table' and ... or { ... }) end
function imgui.ImFloat4(...) return newArray('float', 4, type(...) == 'table' and ... or { ... }) end
function imgui.ImInt2(...) return newArray('int', 2, type(...) == 'table' and ... or { ... }) end
function imgui.ImInt3(...) return newArray('int', 3, type(...) == 'table' and ... or { ... }) end
function imgui.ImInt4(...) return newArray('int', 4, type(...) == 'table' and ... or { ... }) end

function imgui.ImBuffer(a, b)
	local text, size = '', 256
	if type(a) == 'number' then size = a
	elseif type(a) == 'string' then
		text = a
		size = tonumber(b) or math.max(256, #a + 1)
	end
	size = math.max(1, math.floor(size))
	return setmetatable({ v = text, _p = ffi.new('char[?]', size), _size = size }, VarMeta)
end

local function isVar(a)
	return type(a) == 'table' and getmetatable(a) == VarMeta
end

local function finish(vars, ...)
	for i = 1, #vars do vars[i]:_pull() end
	return ...
end

local function wrap(fn)
	return function(...)
		local n = select('#', ...)
		local args
		local vars
		for i = 1, n do
			local a = select(i, ...)
			if isVar(a) then
				if not args then args = { ... } end
				a:_push()
				args[i] = a._p
				vars = vars or {}
				vars[#vars + 1] = a
			end
		end
		if not vars then return fn(...) end
		return finish(vars, fn(unpack(args, 1, n)))
	end
end

local function call(fn, var, ...)
	if isVar(var) then
		var:_push()
		return finish({ var }, fn(var._p, ...))
	end
	return fn(var, ...)
end

function imgui.InputText(label, buf, flags)
	if isVar(buf) then
		buf:_push()
		return finish({ buf }, mimgui.InputText(label, buf._p, buf._size, flags))
	end
	return mimgui.InputText(label, buf, nil, flags)
end

function imgui.InputTextMultiline(label, buf, size, flags)
	if isVar(buf) then
		buf:_push()
		return finish({ buf }, mimgui.InputTextMultiline(label, buf._p, buf._size, size, flags))
	end
	return mimgui.InputTextMultiline(label, buf, nil, size, flags)
end

function imgui.Combo(label, current, items, height)
	if type(items) == 'string' then
		return call(function(p) return mimgui.ComboStr(label, p, items, height) end, current)
	end
	return call(function(p) return mimgui.Combo(label, p, items, nil, height) end, current)
end

function imgui.ListBox(label, current, items, height)
	return call(function(p) return mimgui.ListBox(label, p, items, nil, height) end, current)
end

function imgui.InputFloat(label, v, step, stepFast, precision, flags)
	local format = precision
	if type(precision) == 'number' then
		format = precision < 0 and '%.3f' or ('%.' .. math.floor(precision) .. 'f')
	end
	return call(function(p) return mimgui.InputFloat(label, p, step, stepFast, format, flags) end, v)
end

-- Old MoonImGui scripts pass anything as the id (nil, boolean...): only a string is valid.
function imgui.Columns(count, id, border)
	if type(id) == 'boolean' and border == nil then border = id end
	if type(id) ~= 'string' then id = nil end
	return mimgui.Columns(count, id, border)
end

-- Pairs of first/last characters, zero-terminated, as ImGui expects.
function imgui.ImGlyphRanges(list)
	local n = #list - #list % 2
	local ranges = ffi.new('ImWchar[?]', n + 1)
	for i = 1, n do ranges[i - 1] = list[i] end
	return ranges
end

-- New ImGui sets *open to false while the popup is not open; MoonImGui left it alone.
-- Scripts pass their main window flag here, so the whole menu used to close at once.
function imgui.BeginPopupModal(name, open, flags)
	if not mimgui.IsPopupOpen(name) then
		return mimgui.BeginPopupModal(name, nil, flags)
	end
	return call(function(p) return mimgui.BeginPopupModal(name, p, flags) end, open)
end

local function makeEnum(source, aliases, missing)
	return setmetatable({}, { __index = function(t, k)
		local name = aliases and aliases[k] or k
		local v = rawget(source, name)
		if v == nil then return missing end
		return v
	end })
end

imgui.Col = makeEnum(mimgui.Col, {
	ChildWindowBg = 'ChildBg',
	ModalWindowDarkening = 'ModalWindowDimBg',
	Column = 'Separator',
	ColumnHovered = 'SeparatorHovered',
	ColumnActive = 'SeparatorActive',
}, -1)
imgui.StyleVar = makeEnum(mimgui.StyleVar, { ChildWindowRounding = 'ChildRounding' }, -1)

local styleAliases = { ChildWindowRounding = 'ChildRounding', AntiAliasedShapes = 'AntiAliasedFill' }
local colCount = mimgui.lib.mlig_ColCount()
local colorsProxy = setmetatable({}, {
	__index = function(t, i)
		if type(i) ~= 'number' or i < 0 or i >= colCount then return mimgui.ImVec4(0, 0, 0, 0) end
		return mimgui.GetStyle().Colors[i]
	end,
	__newindex = function(t, i, v)
		if type(i) ~= 'number' or i < 0 or i >= colCount then return end
		local c = mimgui.GetStyle().Colors
		c[i].x, c[i].y, c[i].z, c[i].w = v.x or v[1] or 0, v.y or v[2] or 0, v.z or v[3] or 0, v.w or v[4] or 1
	end,
})
local styleProxy = setmetatable({}, {
	__index = function(t, k)
		if k == 'Colors' then return colorsProxy end
		return mimgui.GetStyle()[styleAliases[k] or k]
	end,
	__newindex = function(t, k, v)
		mimgui.GetStyle()[styleAliases[k] or k] = v
	end,
})
function imgui.GetStyle() return styleProxy end

function imgui.PushStyleVar(idx, value)
	if idx == nil or idx < 0 then return end
	return mimgui.PushStyleVar(idx, value)
end

function imgui.PushStyleColor(idx, col)
	if idx == nil or idx < 0 then return end
	return mimgui.PushStyleColor(idx, col)
end

local ColorMeta = {}
ColorMeta.__index = ColorMeta

local function u8c(f) return math.floor(math.max(0, math.min(1, f)) * 255 + 0.5) end

function ColorMeta:GetVec4() return self.Value end
function ColorMeta:GetFloat4() return self.Value.x, self.Value.y, self.Value.z, self.Value.w end
function ColorMeta:GetU32()
	local v = self.Value
	return u8c(v.w) * 16777216 + u8c(v.z) * 65536 + u8c(v.y) * 256 + u8c(v.x)
end
function ColorMeta:GetRGBA()
	local v = self.Value
	return u8c(v.x) * 16777216 + u8c(v.y) * 65536 + u8c(v.z) * 256 + u8c(v.w)
end
function ColorMeta:GetARGB()
	local v = self.Value
	return u8c(v.w) * 16777216 + u8c(v.x) * 65536 + u8c(v.y) * 256 + u8c(v.z)
end
function ColorMeta:SetFloat4(r, g, b, a) self.Value = mimgui.ImVec4(r, g, b, a or 1) end

function imgui.ImColor(r, g, b, a)
	local value
	if type(r) == 'cdata' or type(r) == 'table' and r.x then
		value = mimgui.ImVec4(r.x, r.y, r.z, r.w)
	elseif type(r) == 'number' and g == nil then
		local u = r % 4294967296
		value = mimgui.ImVec4(u % 256 / 255, math.floor(u / 256) % 256 / 255, math.floor(u / 65536) % 256 / 255, math.floor(u / 16777216) % 256 / 255)
	elseif type(r) == 'number' and (r > 1 or (g or 0) > 1 or (b or 0) > 1 or (a or 0) > 1 or math.type and math.type(r) == 'integer') then
		value = mimgui.ImVec4(r / 255, g / 255, b / 255, (a or 255) / 255)
	else
		value = mimgui.ImVec4(r or 0, g or 0, b or 0, a or 1)
	end
	return setmetatable({ Value = value }, ColorMeta)
end

function imgui.RebuildFonts() end
function imgui.ShowTestWindow() end
function imgui.ShowStyleEditor() end
function imgui.ShowUserGuide() end
function imgui.ShowMetricsWindow() end

local reserved = { OnDrawFrame = true, BeforeDrawFrame = true }

setmetatable(imgui, { __index = function(t, k)
	if reserved[k] then return nil end
	local v = mimgui[k]
	if type(v) == 'function' then
		local w = wrap(v)
		rawset(t, k, w)
		return w
	end
	return v
end })

-- In MoonImGui the default font is the built-in one, whatever the script loads.
mimgui.KeepBaseFont = true

local frame
frame = mimgui.OnFrame(function()
	if frame then
		frame.HideCursor = not imgui.ShowCursor
		frame.LockPlayer = imgui.LockPlayer and true or false
	end
	return imgui.Process and true or false
end, function()
	local before = rawget(imgui, 'BeforeDrawFrame')
	if type(before) == 'function' then before() end
end, function()
	local draw = rawget(imgui, 'OnDrawFrame')
	if type(draw) == 'function' then draw() end
end)

return imgui
