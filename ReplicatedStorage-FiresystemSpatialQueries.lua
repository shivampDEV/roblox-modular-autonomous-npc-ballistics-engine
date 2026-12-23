local module = {
	["Hitboxes"] = {}
}

local run_service = game:GetService("RunService")

function module.IsThisPointNearLineOfFire(startPos:Vector3, endPos:Vector3, distance:number, point:Vector3)
	local direction = (endPos - startPos).Unit
	local b1 = startPos
	local b2 = point
	local numerator = (b1-b2)
	local multiplier = (direction/(-(direction*direction)-Vector3.new(1,1,1)))
	local x = numerator*multiplier
	if x.Magnitude < 0 then
		if math.abs((startPos-point).Magnitude) <= distance then
			return true
		end
		return false
	end
	local point_on_line = direction*x.Magnitude+b1
	if math.abs((point_on_line-point).Magnitude) <= distance then
		return true
	end
	return false
end

function module.CalculateVelocityWithEndDirection(startPosition:Vector3, endPosition:Vector3, gravity:number, t:number)
	local g = gravity
	
	local displacement = endPosition - startPosition
	
	local velocity = Vector3.new(
		displacement.X / t,
		(displacement.Y + 0.5 * g * t * t) / t,
		displacement.Z / t
	)
	return velocity.Magnitude, velocity+startPosition
	
end

function module.CalculateVelocityWithEndDirectionAndArcIntensity(startPosition:Vector3, endPosition:Vector3, gravity:number, t:number, arcIntensity:number)
	local a = -gravity
	local pe = endPosition
	local ps = startPosition
	local psy = startPosition.Y
	local pey = endPosition.Y

	local vx = ((pe*Vector3.new(1,0,1)-ps*Vector3.new(1,0,1)).Magnitude)/t
	local vy = math.sqrt(-arcIntensity*a)
	
	local initial_velocity = vx/(math.cos(math.atan(vy/vx)))

	local vectorMax = (pe*Vector3.new(1,0,1)-ps*Vector3.new(1,0,1))*Vector3.new(-math.sqrt(-arcIntensity*a)/a,0,-math.sqrt(-arcIntensity*a)/a)+Vector3.new(ps.X,psy+arcIntensity,ps.Z)

	return initial_velocity, vectorMax
end
function module.FireProjectileRayCast(startPosition:Vector3, endPosition:Vector3, speed:number, gravity:number, maxDistance:number, ignore, callbackFunction, updateFunction)
	local currentPos=startPosition
	local intialDirection=(endPosition-startPosition)
	local currentVelocity = intialDirection.Unit*speed
	local raycastParams = RaycastParams.new()
	raycastParams.FilterType=Enum.RaycastFilterType.Exclude
	raycastParams.FilterDescendantsInstances=ignore
	
	local connection
	local distance_travelled=0
	connection=run_service.Heartbeat:Connect(function(deltaTime)
		currentVelocity = currentVelocity + Vector3.new(0,-gravity,0)*deltaTime
		local displacement = currentVelocity*deltaTime
		local ray = workspace:Raycast(currentPos,displacement,raycastParams)
		local stepDistance=displacement.Magnitude
		if updateFunction then
			updateFunction(currentPos)
		end
		if ray then
			connection:Disconnect()
			if callbackFunction then
				callbackFunction(ray)
			end
		else
			currentPos=currentPos+displacement
		end
		if distance_travelled+stepDistance>=maxDistance then
			callbackFunction(ray)
			connection:Disconnect()
		else
			distance_travelled+=stepDistance
		end
		
	end)
end
function module.FireProjectileBlockCast(
	startPosition:Vector3, 
	endPosition:Vector3, 
	speed:number, 
	gravity:number, 
	maxDistance:number, 
	ignore, block:Vector3, 
	callbackFunction, 
	updateFunction
)
	
	local currentPos=startPosition
	local intialDirection=(endPosition-startPosition)
	local currentVelocity = intialDirection.Unit*speed
	local raycastParams = RaycastParams.new()
	raycastParams.FilterType=Enum.RaycastFilterType.Exclude
	raycastParams.FilterDescendantsInstances=ignore

	local connection
	local distance_travelled=0
	connection=run_service.Heartbeat:Connect(function(deltaTime)
		currentVelocity = currentVelocity + Vector3.new(0,-gravity,0)*deltaTime
		local displacement = currentVelocity*deltaTime
		local ray = workspace:Blockcast(CFrame.new(currentPos), block, displacement, raycastParams)
		local stepDistance=displacement.Magnitude
		if updateFunction then
			updateFunction(currentPos)
		end
		if ray then
			connection:Disconnect()
			if callbackFunction then
				callbackFunction(ray)
			end
		else
			currentPos=currentPos+displacement
		end
		if distance_travelled+stepDistance>=maxDistance then
			callbackFunction(ray)
			connection:Disconnect()
		else
			distance_travelled+=stepDistance
		end

	end)
end


return module
