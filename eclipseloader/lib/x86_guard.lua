-- x86_guard: for scripts written for 32-bit GTA SA 1.0 / SA:MP.
-- Their hardcoded addresses mean nothing in the x64 game, so everything below 4 GB
-- is blocked: reads give 0, writes do nothing. Affects only the script that requires it.
local ffi = require 'ffi'
local LIMIT = 4294967296 -- 4 GB

-- The loader emulates SA:MP input info in one low-memory block; that block is legitimate.
local lowBlock = type(sampGetInputInfoPtr) == 'function' and sampGetInputInfoPtr() or 0

local function bad(a)
	if type(a) ~= 'number' or a >= LIMIT then return false end
	return not (lowBlock > 0 and a >= lowBlock and a < lowBlock + 4096)
end

local function guard(fn)
	return function(a, ...)
		if bad(a) then return 0 end
		return fn(a, ...)
	end
end

for _, name in ipairs({ 'readMemory', 'writeMemory', 'getStructElement', 'setStructElement', 'getStructFloatElement', 'setStructFloatElement' }) do
	if type(_G[name]) == 'function' then _G[name] = guard(_G[name]) end
end

local ok, memory = pcall(require, 'memory')
if ok and type(memory) == 'table' then
	for _, name in ipairs({ 'read', 'write', 'fill', 'copy', 'protect', 'unprotect', 'tostring' }) do
		if type(memory[name]) == 'function' then memory[name] = guard(memory[name]) end
	end
	for _, kind in ipairs({ 'int8', 'int16', 'int32', 'int64', 'uint8', 'uint16', 'uint32', 'uint64', 'float', 'double' }) do
		for _, prefix in ipairs({ 'get', 'set' }) do
			local name = prefix .. kind
			if type(memory[name]) == 'function' then memory[name] = guard(memory[name]) end
		end
	end
end

-- Offsets from samp.dll must never be applied to _trilogyMP.asi: base 0 keeps them blocked.
function sampGetBase() return 0 end

-- No SA:MP kill list here: hand out an empty one instead of a null pointer.
local emptyKillList = ffi.new('uint8_t[4096]')
-- Must be a plain number: setStructElement() does not accept cdata.
local emptyKillListAddr = tonumber(ffi.cast('uintptr_t', emptyKillList))
function sampGetKillInfoPtr() return emptyKillListAddr + 0 * emptyKillList[0] end

-- Calling a game function by a 32-bit address would crash the game.
local cast = ffi.cast
ffi.cast = function(ctype, value)
	if type(ctype) == 'string' and ctype:find('__thiscall', 1, true) and bad(value) then
		return function() return 0 end
	end
	return cast(ctype, value)
end

return true
