local module = {
	["Areas"] = {},
	["PositionsGiven"] = {}
}
function module.ConvertStringToBinary(str:string)
	return tonumber(str, 2)
end
function module.DidRayHitAPlayer(ray:Ray)
	
	for i, child in pairs(game.Players:GetPlayers()) do
		if child.Character ~= nil then
			if ray.Instance:IsDescendantOf(child.Character) then
				return true
			end
		end
	end
	return false
end
function module.SerializeRigTable(master_table)
	local __table__ = master_table
	
	-- GET AMOUNT OF NPC ALIVE
	local bfr = buffer.create(math.ceil(#master_table/8))
	
	for i=1, #master_table, 8 do
		local byteValue=0
		for bitIndex=0,7 do
			local targetIndex = i+bitIndex
			
			local npc = master_table[targetIndex]
			if not npc then
				break
			end
			if npc:FindFirstChild("Health") ~= nil then
				if npc.Health.Value > 0 then
					local bitMask = bit32.lshift(1,7-bitIndex)
					byteValue=bit32.bor(byteValue,bitMask)
				end
			end
		end
		local byteOffset = math.floor((i-1)/8)
		buffer.writeu8(bfr,byteOffset,byteValue)
	end
	return bfr
end
function module.IsRigTheClosest(rig, to:Vector3, leaderBoardLimit:number)
	
	local rigs = game.ServerStorage.ServerNPCs.SimulatedServerWorld:GetChildren()
	local closest=nil
	local iteration = 0
	for x=0, leaderBoardLimit-1, 1 do
		for i, child in pairs(rigs) do
			local pos = child.Position
			if closest==nil then
				closest=child
				iteration = i
			elseif math.abs((closest.Position-to).Magnitude) > math.abs((pos-to).Magnitude) then
				closest=child
				iteration = i
			end
		end
		if closest==rig then
			return true
		else
			rigs[iteration]=nil
			closest=nil
		end
	end
	return false
end
function module.getMagnitudeToClosestPlayer(position:Vector3)
	local players = game.Players
	
	local c = nil
	
	for i, player in pairs(players:GetChildren()) do
		local char = player.Character
		local humanoidRootPart = char
		if c == nil then
			c = math.abs((humanoidRootPart.Position-position).Magnitude)
			continue
		end
		if math.abs((humanoidRootPart.Position-position).Magnitude) < c then
			c = math.abs((humanoidRootPart.Position-position).Magnitude)
		end
	end
	return c
end
function module.AddAreaToDatabase(part)
	table.insert(module.Areas, part)
end
function module.rayCast(startVector, endVector, ignoreList)
	local raycast_params = RaycastParams.new()
	raycast_params.FilterType = Enum.RaycastFilterType.Exclude
	
	if ignoreList ~= nil then
		raycast_params.FilterDescendantsInstances = ignoreList
	end
	
	
	return workspace:Raycast(startVector, (endVector-startVector), raycast_params)
end
function module.IsPlayerInView(player, location, exclude)
	local condition = false
	if exclude == nil then
		exclude = {}
	end
	local character
	if player:IsA("Player") then
		if (player.Character == nil) then
			return false
		end
		character = player.Character
	else
		character = player
	end
	
	
	local ray = module.rayCast(location, character.HumanoidRootPart.Position, exclude)
	if ray == nil then
		
	else
		if ray.Instance:IsDescendantOf(character) then
			condition = true
		else
			
		end
	end
	
	local ray = module.rayCast(location, character["Head"].Position, exclude)
	if ray == nil then

	else
		if ray.Instance:IsDescendantOf(character) then
			condition = true
		else

		end
	end
	local ray = module.rayCast(location, character["Right Arm"].Position, exclude)
	if ray == nil then

	else
		if ray.Instance:IsDescendantOf(character) then
			condition = true
		else

		end
	end
	local ray = module.rayCast(location, character["Left Arm"].Position, exclude)
	if ray == nil then

	else
		if ray.Instance:IsDescendantOf(character) then
			condition = true
		else

		end
	end
	return condition
end
function module.GetClosestThingToThisLocation(location:Vector3, list)
	local closest = nil
	for i, child in pairs(list) do
		if closest == nil then
			closest = child
		else
			if math.abs((closest.Position-location).Magnitude) > math.abs((child.Position-location).Magnitude) then
				closest = child
			end
		end
	end
	return closest
end
function module.getRandomNode(type)
	if game.Workspace.Maps:FindFirstChild(type) == nil then
		return nil
	end
	local nodes = game.Workspace.Maps[type]:GetChildren()
	for i, node in pairs(nodes) do
		if node.Checked.Value == true then
			table.remove(nodes, i)
		end
	end
	if #nodes == 0 then
		return nil
	end
	local selected_node = nodes[math.random(1, #nodes)]
	selected_node.Checked.Value = true
	return selected_node
end
function module.getRandomWander(location:Vector3, exclude)
	if exclude == nil then
		exclude = {}
	end
	local acceptable_range = 10
	local part = Instance.new("Part")
	part.Anchored = true
	part.Size = Vector3.new(1, 1, 1)
	local ray = module.rayCast(location, location+Vector3.new(250, 0, 0), exclude)
	local foundRandomWander = false
	
	if ray == nil then
		
	elseif ray.Instance:IsA("BasePart") == false then
		
	
	else
		
		local pos = ray.Instance.Position
		local distance = math.abs((location-pos).Magnitude)
		part.Position = location
		part.Size = Vector3.new(distance, 1, distance)
		
		local overlap_params = OverlapParams.new()
		overlap_params.FilterType = Enum.RaycastFilterType.Exclude
		overlap_params.FilterDescendantsInstances = exclude
		local blockCast = workspace:GetPartsInPart(part, overlap_params)
		if (#blockCast == 0) then
		else
			module.AddAreaToDatabase(part)
			local list = blockCast
			local random_instance = module.GetClosestThingToThisLocation(location, list)
			local found_instance = false
			repeat
				local pos_of_random_instance = random_instance.Position
				local isInAnArea = false
				--[[
				for i, child in pairs(module.Areas) do
					local xmin = child.Position.X - child.Size.X
					local xmax = child.Position.X + child.Size.X
					local zmin = child.Position.Z - child.Size.Z
					local zmax = child.Position.Z + child.Size.Z
					local ymin = child.Position.Y - child.Size.Y
					local ymax = child.Position.Y + child.Size.Y
					
					if (pos_of_random_instance.X < xmax) and (pos_of_random_instance.X > xmin) and (pos_of_random_instance.Y < ymax) and (pos_of_random_instance.Y > ymin) and (pos_of_random_instance.Z < zmax) and (pos_of_random_instance.Z > zmax) then
						isInAnArea = true
					end
				end
				]]
				
				
				if isInAnArea == false then
					local unit1 = (random_instance.Position-location).Unit
					for y, positions in pairs(module.PositionsGiven) do
						if ((random_instance.Position+(unit1*3))-positions).Magnitude < acceptable_range then
							isInAnArea = true
						end
					end
				end
				if isInAnArea == true then
					table.remove(list, table.find(list, random_instance))
					if (#list == 0) then
						found_instance = nil
					else
						random_instance = module.GetClosestThingToThisLocation(location, list)
					end
				else
					found_instance = true
				end
			until found_instance == true or found_instance == nil
			if found_instance == true then
				local new_exclusion = exclude
				table.insert(new_exclusion, random_instance)
				local unit = (random_instance.Position-location).Unit
				local ray_instance = module.rayCast(location, random_instance.Position+(unit*3), new_exclusion)
				if ray_instance == nil then
					table.insert(module.PositionsGiven, (random_instance.Position+(unit*3)))
					return random_instance.Position+(unit*3)
				end
			end
		end
	end
	part.Size = Vector3.new(1, 1, 1)
	local ray = module.rayCast(location, location+Vector3.new(-250, 0, 0), exclude)
	local foundRandomWander = false
	
	if ray == nil then
		
	elseif ray.Instance:IsA("BasePart") == false then

	else
		local pos = ray.Instance.Position
		local distance = math.abs((location-pos).Magnitude)
		part.Position = location
		part.Size = Vector3.new(distance, 1, distance)

		local overlap_params = OverlapParams.new()
		overlap_params.FilterType = Enum.RaycastFilterType.Exclude
		overlap_params.FilterDescendantsInstances = exclude
		local blockCast = workspace:GetPartsInPart(part, overlap_params)
		
		if (#blockCast == 0) then
		else
			module.AddAreaToDatabase(part)
			local list = blockCast
			local random_instance = module.GetClosestThingToThisLocation(location, list)
			local found_instance = false
			repeat
				local pos_of_random_instance = random_instance.Position
				local isInAnArea = false
				--[[
				for i, child in pairs(module.Areas) do
					local xmin = child.Position.X - child.Size.X
					local xmax = child.Position.X + child.Size.X
					local zmin = child.Position.Z - child.Size.Z
					local zmax = child.Position.Z + child.Size.Z
					local ymin = child.Position.Y - child.Size.Y
					local ymax = child.Position.Y + child.Size.Y
					
					if (pos_of_random_instance.X < xmax) and (pos_of_random_instance.X > xmin) and (pos_of_random_instance.Y < ymax) and (pos_of_random_instance.Y > ymin) and (pos_of_random_instance.Z < zmax) and (pos_of_random_instance.Z > zmax) then
						isInAnArea = true
					end
				end
				]]
				if isInAnArea == false then
					local unit1 = (random_instance.Position-location).Unit
					for y, positions in pairs(module.PositionsGiven) do
						if ((random_instance.Position+(unit1*3))-positions).Magnitude < acceptable_range then
							isInAnArea = true
						end
					end
				end
				if isInAnArea == true then
					table.remove(list, table.find(list, random_instance))
					if (#list == 0) then
						found_instance = nil
					else
						random_instance = module.GetClosestThingToThisLocation(location, list)
					end
				else
					found_instance = true
				end
			until found_instance == true or found_instance == nil
			if found_instance == true then
				local new_exclusion = exclude
				table.insert(new_exclusion, random_instance)
				local unit = (random_instance.Position-location).Unit
				local ray_instance = module.rayCast(location, random_instance.Position+(unit*3), new_exclusion)
				if ray_instance == nil then
					table.insert(module.PositionsGiven, (random_instance.Position+(unit*3)))
					return random_instance.Position+(unit*3)
				end
			end
		end
	end
	part.Size = Vector3.new(1, 1, 1)
	local ray = module.rayCast(location, location+Vector3.new(0, 0, -250), exclude)
	local foundRandomWander = false
	
	if ray == nil then
		
	elseif ray.Instance:IsA("BasePart") == false then

	else
		local pos = ray.Instance.Position
		local distance = math.abs((location-pos).Magnitude)
		part.Position = location
		part.Size = Vector3.new(distance, 1, distance)

		local overlap_params = OverlapParams.new()
		overlap_params.FilterType = Enum.RaycastFilterType.Exclude
		overlap_params.FilterDescendantsInstances = exclude
		local blockCast = workspace:GetPartsInPart(part, overlap_params)
		if (#blockCast == 0) then
		else
			module.AddAreaToDatabase(part)
			local list = blockCast
			local random_instance = module.GetClosestThingToThisLocation(location, list)
			local found_instance = false
			repeat
				local pos_of_random_instance = random_instance.Position
				local isInAnArea = false
				--[[
				for i, child in pairs(module.Areas) do
					local xmin = child.Position.X - child.Size.X
					local xmax = child.Position.X + child.Size.X
					local zmin = child.Position.Z - child.Size.Z
					local zmax = child.Position.Z + child.Size.Z
					local ymin = child.Position.Y - child.Size.Y
					local ymax = child.Position.Y + child.Size.Y
					
					if (pos_of_random_instance.X < xmax) and (pos_of_random_instance.X > xmin) and (pos_of_random_instance.Y < ymax) and (pos_of_random_instance.Y > ymin) and (pos_of_random_instance.Z < zmax) and (pos_of_random_instance.Z > zmax) then
						isInAnArea = true
					end
				end
				]]
				if isInAnArea == false then
					local unit1 = (random_instance.Position-location).Unit
					for y, positions in pairs(module.PositionsGiven) do
						if ((random_instance.Position+(unit1*3))-positions).Magnitude < acceptable_range then
							isInAnArea = true
						end
					end
				end
				if isInAnArea == true then
					table.remove(list, table.find(list, random_instance))
					if (#list == 0) then
						found_instance = nil
					else
						random_instance = module.GetClosestThingToThisLocation(location, list)
					end
				else
					found_instance = true
				end
			until found_instance == true or found_instance == nil
			if found_instance == true then
				local new_exclusion = exclude
				table.insert(new_exclusion, random_instance)
				local unit = (random_instance.Position-location).Unit
				local ray_instance = module.rayCast(location, random_instance.Position+(unit*3), new_exclusion)
				if ray_instance == nil then
					table.insert(module.PositionsGiven, (random_instance.Position+(unit*3)))
					return random_instance.Position+(unit*3)
				end
			end
		end
	end
	part.Size = Vector3.new(1, 1, 1)
	local ray = module.rayCast(location, location+Vector3.new(0, 0, 250), exclude)
	local foundRandomWander = false
	
	if ray == nil then
		
	elseif ray.Instance:IsA("BasePart") == false then

	else
		local pos = ray.Instance.Position
		local distance = math.abs((location-pos).Magnitude)
		part.Position = location
		part.Size = Vector3.new(distance, 1, distance)

		local overlap_params = OverlapParams.new()
		overlap_params.FilterType = Enum.RaycastFilterType.Exclude
		overlap_params.FilterDescendantsInstances = exclude
		local blockCast = workspace:GetPartsInPart(part, overlap_params)
		if (#blockCast == 0) then
		else
			module.AddAreaToDatabase(part)
			local list = blockCast
			local random_instance = module.GetClosestThingToThisLocation(location, list)
			local found_instance = false
			repeat
				local pos_of_random_instance = random_instance.Position
				local isInAnArea = false
				--[[
				for i, child in pairs(module.Areas) do
					local xmin = child.Position.X - child.Size.X
					local xmax = child.Position.X + child.Size.X
					local zmin = child.Position.Z - child.Size.Z
					local zmax = child.Position.Z + child.Size.Z
					local ymin = child.Position.Y - child.Size.Y
					local ymax = child.Position.Y + child.Size.Y
					
					if (pos_of_random_instance.X < xmax) and (pos_of_random_instance.X > xmin) and (pos_of_random_instance.Y < ymax) and (pos_of_random_instance.Y > ymin) and (pos_of_random_instance.Z < zmax) and (pos_of_random_instance.Z > zmax) then
						isInAnArea = true
					end
				end
				]]
				if isInAnArea == false then
					local unit1 = (random_instance.Position-location).Unit
					for y, positions in pairs(module.PositionsGiven) do
						if ((random_instance.Position+(unit1*3))-positions).Magnitude < acceptable_range then
							isInAnArea = true
						end
					end
				end
				if isInAnArea == true then
					table.remove(list, table.find(list, random_instance))
					if (#list == 0) then
						found_instance = nil
					else
						random_instance = module.GetClosestThingToThisLocation(location, list)
					end
				else
					found_instance = true
				end
			until found_instance == true or found_instance == nil
			if found_instance == true then
				local new_exclusion = exclude
				table.insert(new_exclusion, random_instance)
				local unit = (random_instance.Position-location).Unit
				local ray_instance = module.rayCast(location, random_instance.Position+(unit*3), new_exclusion)
				if ray_instance == nil then
					table.insert(module.PositionsGiven, (random_instance.Position+(unit*3)))
					return random_instance.Position+(unit*3)
				end
			end
		end
	end
	part.Size = Vector3.new(1, 1, 1)
	local distance = 250
	part.Position = location
	part.Size = Vector3.new(distance, distance, distance)
	
	local overlap_params = OverlapParams.new()
	overlap_params.FilterType = Enum.RaycastFilterType.Exclude
	overlap_params.FilterDescendantsInstances = exclude
	local blockCast = workspace:GetPartsInPart(part, overlap_params)
	if (#blockCast == 0) then
	else
		
		local list = blockCast
		local random_instance = module.GetClosestThingToThisLocation(location, list)
		local found_instance = false
		repeat
			local pos_of_random_instance = random_instance.Position
			local isInAnArea = false
			--[[
				for i, child in pairs(module.Areas) do
					local xmin = child.Position.X - child.Size.X
					local xmax = child.Position.X + child.Size.X
					local zmin = child.Position.Z - child.Size.Z
					local zmax = child.Position.Z + child.Size.Z
					local ymin = child.Position.Y - child.Size.Y
					local ymax = child.Position.Y + child.Size.Y
					
					if (pos_of_random_instance.X < xmax) and (pos_of_random_instance.X > xmin) and (pos_of_random_instance.Y < ymax) and (pos_of_random_instance.Y > ymin) and (pos_of_random_instance.Z < zmax) and (pos_of_random_instance.Z > zmax) then
						isInAnArea = true
					end
				end
				]]
			if isInAnArea == false then
				local unit1 = (random_instance.Position-location).Unit
				for y, positions in pairs(module.PositionsGiven) do
					if ((random_instance.Position+(unit1*3))-positions).Magnitude < acceptable_range then
						isInAnArea = true
					end
				end
			end
			if isInAnArea == true then
				table.remove(list, table.find(list, random_instance))
				if (#list == 0) then
					found_instance = nil
				else
					random_instance = module.GetClosestThingToThisLocation(location, list)
				end
			else
				found_instance = true
			end
		until found_instance == true or found_instance == nil
		if found_instance == true then
			part.Position = location
			part.Size = Vector3.new(1, 1, 1) + Vector3.new(math.abs(random_instance.Position.X-location.X), math.abs(random_instance.Position.Y-location.Y), math.abs(random_instance.Position.Z-location.Z))
			module.AddAreaToDatabase(part)
			local new_exclusion = exclude
			table.insert(new_exclusion, random_instance)
			local unit = ((random_instance.Position*Vector3.new(1, 0, 1))-(location*Vector3.new(1, 0, 1))).Unit
			local ray_instance = module.rayCast(location, random_instance.Position+(unit*3), new_exclusion)
			if ray_instance == nil then
				table.insert(module.PositionsGiven, (random_instance.Position+(unit*3)))
				
				return random_instance.Position+(unit*3)
			end
		end
	end
	--[[
	local closestPlr = module.findClosestPlayer(location)
	local closestPos = closestPlr.Character.HumanoidRootPart.Position
	print(closestPos)
	local pos = Vector3.new(math.random(-closestPos.X, closestPos.X), math.random(-closestPos.Y, closestPos.Y), math.random(-closestPos.Z, closestPos.Z))
	local ray = module.rayCast(pos, (pos-Vector3.new(0, 250, 0)), exclude)
	table.insert(module.PositionsGiven, ray.Position)
	]]
	
	return nil
end
function module.findPlayersInView(location, exclude)
	if exclude == nil then
		exclude = {}
	end
	local players_in_view = {}
	local players = game.Players
	
	for i, player in pairs(players:GetChildren()) do
		if module.IsPlayerInView(player, location, exclude) == true then
			table.insert(players_in_view, player)
		end
	end
	return players_in_view
end

function module.findClosestPlayer(location, exclude, range, list)
	local players = game.Players:GetChildren()
	if list == nil then
	else
		players = list
	end
	local closest = nil
	local closest_mag = nil
	if exclude == nil then
		exclude = {}
	end
	for i, player in pairs(players) do
		if player.Character ~= nil then
			if table.find(exclude, tostring(player.Name)) ~= nil then
			else
				if (closest == nil) then
					closest = player
					closest_mag = (math.abs((location-player.Character.HumanoidRootPart.Position).Magnitude))
					if range ~= nil then
						print(range)
						if closest_mag > range then
							closest = nil
							closest_mag = nil
						end
					end
				else
					if (closest_mag > (math.abs((location-player.Character.HumanoidRootPart.Position).Magnitude))) then
						if range == nil then
							closest = player
							closest_mag = (math.abs((location-player.Character.HumanoidRootPart.Position).Magnitude))
						else
							if range ~= nil then
								if (math.abs((location-player.Character.HumanoidRootPart.Position).Magnitude)) < range then
									closest = player
									closest_mag = (math.abs((location-player.Character.HumanoidRootPart.Position).Magnitude))
								end
							end
							
						end
						
					end
				end
			end
			
		end
	end
	
	return closest
end

return module
