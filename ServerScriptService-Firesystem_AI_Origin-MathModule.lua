local module = {}
function module.calculateAngleTo(npc, subject:Vector3)
	local startPos = Vector2.new(npc.Position.X, npc.Position.Z)
	local targetPos = Vector2.new(subject.X, subject.Z)
	local toTarget = (targetPos-startPos).Unit
	local tankLook = Vector2.new(npc.CFrame.LookVector.X, npc.CFrame.LookVector.Z).Unit

	local angleRad = math.atan2(toTarget.Y, toTarget.X)-math.atan2(tankLook.Y, tankLook.X)
	local angleDeg = math.deg(angleRad)
	angleDeg = (angleDeg+180)%360 - 180

	return angleDeg
end

function module.calculateOffsetAngle(angle: number, offset:Vector3, pivotPoint:Vector3)
	local rotation = CFrame.Angles(0, math.rad(angle), 0)
	return CFrame.new(pivotPoint) * rotation * CFrame.new(offset)
end
return module
