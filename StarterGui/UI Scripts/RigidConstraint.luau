--UI rigid constraint

local part0 = script.Part0.Value

local part1 = script.Part1.Value

local offset = part1.AbsolutePosition - part0.AbsolutePosition

local function syncPosition()
	part1.Position = UDim2.fromOffset(
		part0.AbsolutePosition.X + offset.X,
		part0.AbsolutePosition.Y + offset.Y
	)
end

part0:GetPropertyChangedSignal("AbsolutePosition"):Connect(syncPosition)
