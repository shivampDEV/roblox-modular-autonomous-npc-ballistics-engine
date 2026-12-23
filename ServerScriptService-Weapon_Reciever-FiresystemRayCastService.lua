local module = {
	["Hitboxes"] = {}
}
local run_service = game:GetService("RunService")
game.ServerStorage.ServerNPCs.SimulatedServerWorld.ChildAdded:Connect(function(child)
	if child:FindFirstChild("Main_Hitbox") ~= nil then
		for i, part in pairs(child:GetChildren()) do
			if tostring(part.Name) == "Main_Hitbox" then
				table.insert(module.Hitboxes, part)
			end
		end
	else
		table.insert(module.Hitboxes, child)
	end
end)
local function getAxis(v: Vector3, axis: number)
	if axis == 1 then
		return v.X
	elseif axis == 2 then
		return v.Y
	else
		return v.Z
	end
end
function module.DoesRayIntersect(rayOrigin: Vector3, rayDir: Vector3, boxCenter: Vector3, boxSize: Vector3)
	local boxMin = boxCenter - boxSize/2
	local boxMax = boxCenter + boxSize/2

	local tMin = -math.huge
	local tMax = math.huge

	-- helper to get axis component

	for i = 1, 3 do
		local origin = getAxis(rayOrigin, i)
		local direction = getAxis(rayDir, i)
		local minB = getAxis(boxMin, i)
		local maxB = getAxis(boxMax, i)

		if math.abs(direction) < 1e-6 then
			if origin < minB or origin > maxB then
				return false
			end
		else
			local t1 = (minB - origin) / direction
			local t2 = (maxB - origin) / direction

			tMin = math.max(tMin, math.min(t1, t2))
			tMax = math.min(tMax, math.max(t1, t2))

			if tMax < tMin then
				return false
			end
		end
	end

	return true
end


function module.FireProjectileRayCastServer(startPosition:Vector3, endPosition:Vector3, speed:number, gravity:number, maxDistance:number, ignore, callbackFunction, updateFunction)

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
		for i, hitbox in pairs(module.Hitboxes) do
			if module.DoesRayIntersect(currentPos, displacement, hitbox.Position, hitbox.Size) then
				callbackFunction({["Instance"] = hitbox, ["Position"]=hitbox.Position})
				connection:Disconnect()
			end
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
