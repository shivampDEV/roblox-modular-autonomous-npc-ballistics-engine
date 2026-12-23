local module = {}

function module.pack512(A, B, C)
	local value = 0

	-- A goes in the lowest 8 bits
	value = bit32.bor(value, A)

	-- B goes above A → shift by 8
	value = bit32.bor(value, bit32.lshift(B, 9))

	-- C goes above B → shift by 8 + 10 = 18
	value = bit32.bor(value, bit32.lshift(C, 18))

	return value
end
function module.packPositionXYZ(x,y,z)
	return bit32.bor(
		y,
		bit32.lshift(x,8),
		bit32.lshift(z,20)
	)
end
function module.unpackPositionXYZ(value)
	local y = bit32.band(value, 0xFF) -- 8 bits
	local x = bit32.band(bit32.rshift(value, 8), 0xFFF) -- 12 bits
	local z = bit32.band(bit32.rshift(value, 20), 0xFFF) -- 12 bits
	return x, y, z
end

function module.unpack512(value)
	local a = bit32.band(value, 0x1FF)               -- 9 bits
	local b = bit32.band(bit32.rshift(value, 9), 0x1FF)
	local c = bit32.band(bit32.rshift(value, 18), 0x1FF)

	return (a), (b), (c)
end
function module.packOrientation(x,y,z)
	return module.pack512(x+180,y+180,z+180)
end
function module.unpackOrientation(value)
	local x,y,z = module.unpack512(value)
	return x-180,y-180,z-180
end

return module






