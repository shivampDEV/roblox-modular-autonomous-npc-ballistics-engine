--!native

local rig_folder = game.ServerStorage.Rigs
local tools = game.ServerStorage.Tools
local client_render_firesystem = game.ReplicatedStorage:FindFirstChild("FireSystem_Client_AI", true)
local bullet_whizz = game.ReplicatedStorage.Gun_Events:FindFirstChild("Bullet_Whizz", true)
local termination_events = {
	["Server"] = game.ReplicatedStorage.TerminationEvents.FireSystemInvokeReset,
	["Client"] = game.ReplicatedStorage.TerminationEvents.FireSystemInvokeResetClient
}
local master_table = {}
--UPDATE HERE
local rigs = {
	["Bot"] = game.ServerStorage.HitBoxes.Rig_HitboxB4,
	["Tank"] = game.ServerStorage.HitBoxes.Tank_Hitbox,
	["SpiderMech"] = game.ServerStorage.HitBoxes.SpiderMechHitbox,
	["Cerberus"] = game.ServerStorage.HitBoxes.Cerberus_Hitbox,
	["Drone"] = game.ServerStorage.HitBoxes.DroneHitbox,
	["ExplosiveDrone"] = game.ServerStorage.HitBoxes.ExplosiveDroneHitbox,
	["Rusher"] = game.ServerStorage.HitBoxes.Rusher_Hitbox,
	["Sniper"] = game.ServerStorage.HitBoxes.Sniper_HitboxB4,
	["Cyborg"] = game.ServerStorage.HitBoxes.Cyborg_Hitbox,
	["Musketeer"] = game.ServerStorage.HitBoxes.Musketeer_HitboxB4,
	["HeavyGunner"] = game.ServerStorage.HitBoxes.HeavyGunner_HitboxB4
}
local assets = {
	["pathIDs"] = {},
	["Completed"] = {},
	["iteration"] = 0
}
local services = {
	["pathfinding"] = game:GetService("PathfindingService"),
	["support"] = require(script.Support),
	["runService"] = game:GetService("RunService"),
	["collectionService"] = game:GetService("CollectionService"),
	["__math__"] = require(script.MathModule),
	["FireSystemSpatialQueries"] = require(game.ReplicatedStorage.FiresystemSpatialQueries)
}
const spawn_ai_event = game.ReplicatedStorage:FindFirstChild("SpawnAI", true)
const tween_service = game:GetService("TweenService")
local function checkIfGround(position:Vector3, range:number)
	local players = game.Players:GetChildren()
	local ignore_player_list = {}
	for i, player in pairs(players) do
		table.insert(ignore_player_list, player.Character)
	end
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.FilterDescendantsInstances = ignore_player_list
	params.IgnoreWater = true
	params.RespectCanCollide = true
	local ray = workspace:Raycast(position, Vector3.new(0, -range, 0), params)
	if ray then
		return true
	end
	return false
end
local function move(ai:BasePart, destination:Vector3, pathID)
	local MOVE_SPEED = 16
	if ai.Speed ~= nil then
		MOVE_SPEED = ai.Speed.Value
	end

	local TICK_RATE = 0.05
	local Y_OFFSET = ai.Size.Y/2
	destination = destination+Vector3.new(0,Y_OFFSET,0)
	local arrived = false
	local ARRIVAL_DISTANCE = 1.5
	local cframe_dest = CFrame.new(destination)*ai.CFrame.Rotation
	if math.abs((ai.Position-destination).Magnitude) > 0.5 then
		cframe_dest = CFrame.new(destination) * CFrame.lookAt(ai.Position*Vector3.new(1,0,1), destination*Vector3.new(1,0,1)).Rotation
	end
	local t = tween_service:Create(ai, TweenInfo.new(math.abs((ai.Position-destination).Magnitude)/MOVE_SPEED), {CFrame=cframe_dest})
	t:Play()
	local __t__ = task.delay(5, function()
		if not arrived then
			arrived = "TIMEOUT"
		end
	end)
	repeat
		task.wait()
	until t.PlaybackState == Enum.PlaybackState.Completed or t.PlaybackState == Enum.PlaybackState.Cancelled or arrived =="TIMEOUT" or table.find(assets.pathIDs, pathID) ~= nil
	t:Cancel()
	task.cancel(__t__)

	if arrived == "TIMEOUT" then
		return nil
	elseif (table.find(assets.pathIDs, pathID) ~= nil) then
		return nil
	end

	return true

end

local function followPath(ai:BasePart, destination:Vector3, path:Path, id: number, how_Far_Target_Can_Be_From_Last_WayPoint:number, target, distanceFromPlayerToRig:number)
	
	
	local success, er = pcall(function()
		path:ComputeAsync(ai.Position, destination)
	end)
	
	if not success then
		table.insert(assets.Completed, id)
		warn(er)
	end
	if target ~= nil then
		if not ai.Target then
			table.insert(assets.Completed, id)
			return
		end
		ai.Target.Value = tostring(target.Name)
	end
	--[[if target == nil then
		table.insert(assets.Completed, id)
		return
	end]]
	if target ~= nil then
		if target:IsA("Player") then
			target = target.Character
		end
	end
	----------------------------------------------------------------------------------
	local suc, err = pcall(function()
		
		if success and path.Status == Enum.PathStatus.Success then
			local waypoints = path:GetWaypoints()
			
			local nextWaypointIndex = -100
			local blockedConnection
			local reachedConnection
			
			blockedConnection = path.Blocked:Connect(function(blockedWaypointIndex)
				if (blockedWaypointIndex >= nextWaypointIndex) then
					local success, er = pcall(function()
						path:ComputeAsync(ai.Position, destination)
					end)
					blockedConnection:Disconnect()
					return followPath(ai, target.HumanoidRootPart.Position, path, id, how_Far_Target_Can_Be_From_Last_WayPoint, target, distanceFromPlayerToRig)
				end
			end) -- NEEDED

			if distanceFromPlayerToRig ~= nil and target ~= nil then -- NEEDED
				-- Needed View
				if math.abs((ai.Position - target.HumanoidRootPart.Position).Magnitude) < (distanceFromPlayerToRig) then
					
					if target:FindFirstChild("Target") ~= nil then
						if (services.support.IsPlayerInView(target, ai.Position+Vector3.new(0,3,0), {ai, game.Workspace.Misc.Rigs})) == true then
							
							blockedConnection:Disconnect()

							table.insert(assets.Completed, id)
							return
						end
					else
						if (services.support.IsPlayerInView(game.Players:FindFirstChild(tostring(target.Name)), ai.Position+Vector3.new(0,3,0), {ai, game.Workspace.Misc.Rigs, game.Workspace.Camera, game.ServerStorage.ServerNPCs})) == true then
							
							blockedConnection:Disconnect()

							table.insert(assets.Completed, id)
							return
						end
					end
				end
			end
			local once = false
			while nextWaypointIndex<=#waypoints do
				if once == false and #waypoints ~= 1 then
					nextWaypointIndex = 2
					once = true
				end
				reachedConnection = move(ai, waypoints[nextWaypointIndex].Position, id) -- Moves part
				if reachedConnection == true then
					nextWaypointIndex += 1	
				end
				if reachedConnection == nil then
					blockedConnection:Disconnect()
					table.insert(assets.Completed, id)
					return
				end
				if reachedConnection == true then
					if nextWaypointIndex>#waypoints then
						blockedConnection:Disconnect()
						table.insert(assets.Completed, id)
						return
					end
					if distanceFromPlayerToRig ~= nil and target ~= nil then
						if math.abs((ai.Position - target.HumanoidRootPart.Position).Magnitude) < (distanceFromPlayerToRig) then
							-- Needed View
							if target:FindFirstChild("Target") ~= nil then
								if (services.support.IsPlayerInView(target, ai.Position+Vector3.new(0,3,0), {ai, game.Workspace.Misc.Rigs})) == true then
									blockedConnection:Disconnect()
									table.insert(assets.Completed, id)
									return
								end
							else
								if (services.support.IsPlayerInView(target, ai.Position+Vector3.new(0,3,0), {ai, game.Workspace.Misc.Rigs,game.Workspace.Camera, game.ServerStorage.ServerNPCs})) == true then
									blockedConnection:Disconnect()

									table.insert(assets.Completed, id)
									return
								end
							end
						end
					end
					if (table.find(assets.pathIDs, id) ~= nil) then
						blockedConnection:Disconnect()
						table.insert(assets.Completed, id)
						return
					end
				else
					blockedConnection:Disconnect()
					table.insert(assets.Completed, id)
					return

				end
				if target ~= nil then
					if waypoints[#waypoints] == nil then

						blockedConnection:Disconnect()
						table.insert(assets.Completed, id)
						return
					end
					if math.abs((waypoints[#waypoints].Position*Vector3.new(1,0,1) - target.HumanoidRootPart.Position*Vector3.new(1,0,1)).Magnitude) > how_Far_Target_Can_Be_From_Last_WayPoint then
						blockedConnection:Disconnect()
						if ai.Settings.TargetPlayersInView.Value == false then
							break
							--return followPath(ai, target.HumanoidRootPart.Position, path, id, how_Far_Target_Can_Be_From_Last_WayPoint, target, distanceFromPlayerToRig)
						end
						if target:FindFirstChild("Target") ~= nil then
							if (services.support.IsPlayerInView(target, ai.Position+Vector3.new(0,3,0), {ai, game.Workspace.Misc.Rigs})) == true then
								break
								--return followPath(ai, target.HumanoidRootPart.Position, path, id, how_Far_Target_Can_Be_From_Last_WayPoint, target, distanceFromPlayerToRig)
							else
								table.insert(assets.Completed, id)
								return
							end
						else
							if (services.support.IsPlayerInView(target, ai.Position+Vector3.new(0,3,0), {ai, game.Workspace.Misc.Rigs, game.Workspace.Camera, game.ServerStorage.ServerNPCs})) == true then
								break
								--followPath(ai, target.HumanoidRootPart.Position, path, id, how_Far_Target_Can_Be_From_Last_WayPoint, target, distanceFromPlayerToRig)
							else
								table.insert(assets.Completed, id)
								return
							end
						end
					end
				end
			end
			blockedConnection:Disconnect()
			table.insert(assets.Completed, id)
			return
		else
			table.insert(assets.Completed, id)
			return
		end
	end)
	if not suc then
		table.insert(assets.Completed, id)
		warn(err)
	end
end
local function cancelPath(iteration)
	table.insert(assets.pathIDs, iteration)
	
end
--Fire_Event
local current_base_event = game.ReplicatedStorage:FindFirstChild("System_Gun", true)
local current_base_event_button = game.ReplicatedStorage:FindFirstChild("System_Gun_Button", true)
local current_base_event_button_invoke = game.ReplicatedStorage:FindFirstChild("System_Gun_Button_Invoke", true)
local bullet = game.ServerStorage:FindFirstChild("Bullet", true)
local info_event = game.ReplicatedStorage:FindFirstChild("System_Info_Gun", true)
local scope_event = game.ReplicatedStorage:FindFirstChild("Scope_Event", true)
local reload_event = game.ReplicatedStorage.Gun_Events:FindFirstChild("System_Gun_Reload", true)
local __multiplier__ = 1.5
local render_particle_event = game.ReplicatedStorage.Gun_Events:FindFirstChild("Render_Particles", true)
local __pvp__ = game.ServerScriptService.Weapons.PvP
local global_settings = {
	["Hit_Chance"]=.25,
	["RNG"] = {
		["Effective"] = 6,
		["Current Count"] = 0,
		["Changed?"] = false
	}
}
services.runService.Heartbeat:Connect(function()
	if global_settings.RNG["Changed?"]==true and global_settings.RNG["Current Count"]>0 then 
		global_settings.RNG["Changed?"]=false
		global_settings.Hit_Chance=.25
	end
	if global_settings.RNG["Current Count"]>=global_settings.RNG.Effective then
		global_settings.Hit_Chance = 0
		global_settings.RNG["Current Count"]=0
		global_settings.RNG["Changed?"]=true
	end
end)
local function weaponFired(char, gun_name)
	
	
	local tool_clone = char:FindFirstChild(tostring(gun_name))
	local isMelee = (tool_clone:FindFirstChild("Melee")~=nil)
	local ai=char
	local serial_id = tonumber(ai.Name)
	if ai.Target.Value == nil or ai.Target == "" then
		return
	else
		
		local target = game.Players:FindFirstChild(tostring(ai.Target.Value))
		
		if target == nil then
			return
		end
		if target.Character == nil then
			return
		end
		if target.Character.Humanoid.Health <= 0 then
			return
		end
		if target == nil then
			return
		end
		if target.Character == nil then
			return
		end
		if target.Character.HumanoidRootPart == nil then
			return
		end
		local prediction = Vector3.new(0, 0, 0)
		
		local hum_rootpart = target.Character.HumanoidRootPart.Position
		local subject = hum_rootpart
				--[[if math.abs(dot_product) >= 0.1  then
					hum_rootpart = target.Character.HumanoidRootPart.Position
				end
				subject = hum_rootpart
				print(target.Character.Humanoid.MoveDirection:Dot(target.Character.HumanoidRootPart.CFrame.RightVector))
				if target.Character.Humanoid:GetState() == Enum.HumanoidStateType.Running then
					
					if (target.Character.Humanoid.MoveDirection:Dot(target.Character.HumanoidRootPart.CFrame.RightVector)) < -.9 then
						
						subject = subject - target.Character.HumanoidRootPart.CFrame.RightVector*2
					elseif (target.Character.Humanoid.MoveDirection:Dot(target.Character.HumanoidRootPart.CFrame.RightVector)) > .9 then
						subject = subject + target.Character.HumanoidRootPart.CFrame.RightVector*2

					end
					
					
					
				end
				]]

		--[[local s, e = pcall(function()
			local diff = (subject + (prediction))-ai["Right Arm"].Position
			local angle = math.atan2(diff.X, diff.Z)
			local align_orientation = ai.HumanoidRootPart:FindFirstChild("AlignOrientation")
			align_orientation.CFrame = CFrame.Angles(0, angle+math.rad(180), 0)

			--local unit = math.abs((target.Character.HumanoidRootPart.CFrame.LookVector*Vector3.new(1, 0, 0)).X)
			local unit = math.abs((target.Character.HumanoidRootPart.Position-ai.HumanoidRootPart.Position).Magnitude)
			local difference = (((target.Character.HumanoidRootPart.Position-ai.HumanoidRootPart.Position)*Vector3.new(0, 1, 0)).Y)

			local calculated_angle = (math.atan(difference/unit))

			--script.Parent.Torso["Right Shoulder"].C0 = CFrame.new(Vector3.new(1, 0.5, 0))*CFrame.Angles(0, math.rad(90), math.rad(90)+calculated_angle)
			--script.Parent.Torso["Left Shoulder"].C0 = CFrame.new(Vector3.new(-1, 0.5, 0))*CFrame.Angles(0, math.rad(-90), -math.rad(90)-calculated_angle)
			ai.Torso["Right Shoulder"].C0 = CFrame.new(Vector3.new(1, 0.5, 0))*CFrame.Angles(0, math.rad(90), calculated_angle)
			--ai.Torso["Left Shoulder"].C0 = CFrame.new(Vector3.new(-1, 0.5, 0))*CFrame.Angles(0, math.rad(-90), -calculated_angle)
			--ai.Torso["Neck"].C0 = CFrame.new(Vector3.new(0, 1, 0))*CFrame.Angles((calculated_angle/3)+math.rad(90), math.rad(180), 0)

		end)
		if not s then
			warn(e)
		end]]

	end
	
	---------------------------------------------------
	-- Needed View
	local closest_player_in_view = services.support.findPlayersInView(ai.Position, {ai, game.Workspace.Camera, game.ServerStorage.ServerNPCs, game.Workspace.Misc.Rigs})
	for p, PLR in pairs(closest_player_in_view) do
		if not PLR.Character then
			table.remove(closest_player_in_view, table.find(closest_player_in_view, PLR))
			continue
		end
		if not PLR.Character:FindFirstChild("Humanoid") then
			table.remove(closest_player_in_view, table.find(closest_player_in_view, PLR))
			continue
		end
		if PLR.Character.Humanoid.Health <= 1 then
			table.remove(closest_player_in_view, table.find(closest_player_in_view, PLR))
			continue
		end
	end
	local closest_player = services.support.findClosestPlayer(ai.Position, nil, nil, closest_player_in_view)
	--WORKS
	if closest_player == nil then
		return
	end
	if math.abs((closest_player.Character.HumanoidRootPart.Position-ai.Position).Magnitude) > ai.Settings.DistanceFromPlayer.Value+(ai.Settings.DistanceFromPlayer.Value*.3) then
		return
	end
	if isMelee == true then
		local systemValues = tool_clone:FindFirstChild("SystemValues")
		if systemValues.Fired.Value == "True" then
			return
		end
		--[[local currentAnimationSwing = tool_clone.Melee.Animation.Value
		
		local anim_folder = game.ServerStorage.Animations["Gun Animation"][tostring(tool_clone.Name)][tostring(currentAnimationSwing)]

		local anim = char.Humanoid.Animator:LoadAnimation(anim_folder)
		anim.Priority = Enum.AnimationPriority.Action3
		anim.Looped = false
		anim:Play()
		task.spawn(function()
			task.wait(.2)
			local bf = Instance.new("BodyForce")
			local hrp = char.HumanoidRootPart

			bf.Force = (hrp.CFrame.LookVector)*hrp:GetMass()*30*game.Workspace.Gravity

			bf.Parent = hrp
			game.Debris:AddItem(bf, .1)
		end)]]

		task.spawn(function()
			systemValues.Fired.Value = "True"
			task.wait(tool_clone.Settings.Debounce.Value)
			systemValues.Fired.Value = "False"
		end)
		
		return
	end
	ai.CFrame = CFrame.lookAt(ai.Position, (closest_player.Character.HumanoidRootPart.Position*Vector3.new(1,0,1))+(ai.Position*Vector3.new(0,1,0)))
	local barrel_lookvector = (closest_player.Character.HumanoidRootPart.Position-ai.Position).Unit
	
	local ray = services.support.rayCast(ai.Position+ai.CFrame.RightVector, (barrel_lookvector*250)+ai.Position+ai.CFrame.RightVector, {ai, game.ServerStorage.ServerNPCs, game.Workspace.Camera, game.Workspace.Misc.Rigs})
	
	if ray == nil then

	else
		if closest_player == nil then
			return
		end
		if closest_player.Character == nil then
			return
		end
		if closest_player.Character.Humanoid.Health <= 0 then
			return
		end

		if ray.Instance:IsDescendantOf(closest_player.Character) then

		else
			return
		end
	end	
	
	
	
	
	
	
	
	
	
	
	local suc, err = pcall(function()
		local gun = char:FindFirstChild(gun_name, true)
		ai.CFrame = CFrame.lookAt(ai.Position, (closest_player.Character.HumanoidRootPart.Position*Vector3.new(1,0,1))+(ai.Position*Vector3.new(0,1,0)))
		local CFrame_Barrel = CFrame.lookAt(ai.Position+(ai.CFrame.RightVector*Vector3.new(2,2,2))+(ai.CFrame.UpVector), closest_player.Character.HumanoidRootPart.Position)
		local systemValues = gun:FindFirstChild("SystemValues")
		if (tostring(systemValues.Fired.Value) == "True") then
			return
		end
		if tonumber(systemValues.CurrentAmmo.Value) < 1 and not(systemValues.Reloading.Value == "Reloading") then
			systemValues.Reloading.Value = "True"
			
			if tonumber(systemValues.Mags.Value) < 1 then
				
			else
				systemValues.Reloading.Value = "Reloading"
				--local anim = char.Humanoid.Animator:LoadAnimation(game.ServerStorage.Animations["Gun Animation"]:FindFirstChild(tostring(gun_name), true).Reload_Animation)
				--anim.Priority = Enum.AnimationPriority.Action3
				--anim:Play()
				wait(gun.Settings.ReloadTime.Value)
				systemValues.Mags.Value = tostring(tonumber(systemValues.Mags.Value) - 1)
				systemValues.CurrentAmmo.Value = tostring(systemValues.MaxAmmo.Value)
				systemValues.Reloading.Value = "False"
				
			end
		elseif (tonumber(systemValues.CurrentAmmo.Value) > 0) and not(systemValues.Reloading.Value == "Reloading") then
			task.spawn(function()
				systemValues.Fired.Value = "True"
				task.wait(gun.Settings.Debounce.Value)
				systemValues.Fired.Value = "False"
			end)
		--[[local clone = bullet:Clone()
		clone.Name = tostring(player.Name)
		clone.Parent = game.Workspace.Bullets
		clone.Anchored = true
		clone.Damage.Value = gun.Settings.Damage.Value
		clone.CFrame = CFrame_Barrel + Vector3.new(0, math.random(-gun.Settings.Spread.Value, (gun.Settings.Spread.Value)), math.random(-gun.Settings.Spread.Value, (gun.Settings.Spread.Value)))
		clone.Velocity = clone.CFrame.LookVector * gun.Settings.VelocityVal.Value + Vector3.new(0, gun.Settings.VelocityVal.Value/20, 0)
		clone.Anchored = false
		]]
			--systemValues.CurrentAmmo.Value = tostring(tonumber(systemValues.CurrentAmmo.Value) - 1)
			
			global_settings.RNG["Current Count"]+=1
			
			local barrel = ai
			local max = 100
			local chance = math.random(1, max)/100
			if chance > global_settings.Hit_Chance then
				
			else
				if chance-(max-global_settings.Hit_Chance) < 0 then
					CFrame_Barrel = CFrame_Barrel*CFrame.Angles(math.rad(math.random(1,20)), math.rad(math.random(1,20)), math.rad(0))
				else
					CFrame_Barrel = CFrame_Barrel*CFrame.Angles(-math.rad(math.random(1,20)), -math.rad(math.random(1,20)), math.rad(0))
				end
			end
			
			local unit = (CFrame_Barrel.LookVector*400)+barrel.Position
			local ray
			local previous_barrel_pos = barrel.Position
			local previous_character_pos = game.Players:FindFirstChild(ai.Target.Value).Character.HumanoidRootPart.Position
			
			local target = game.Players:FindFirstChild(tostring(ai.Target.Value))
			local function hit(ray)
				if ray==nil then
					return
				end
				if (ray.Instance:IsA("Terrain")) then
				else



					local foundCharacter = false
					local p = nil

					for i, plr in pairs(game.Players:GetChildren()) do

						if ray.Instance:IsDescendantOf(plr.Character) then
							if plr.Character.Humanoid.Health > 0 then
								local hum = plr.Character.Humanoid




								if ray.Instance == plr.Character.Head then
									if hum.Health - (gun.Settings.Damage.Value*__multiplier__) <=0 then
										hum.Health = 1
									else
										hum:TakeDamage(gun.Settings.Damage.Value*__multiplier__)
									end
									
								else
									if hum.Health - (gun.Settings.Damage.Value) <=0 then
										hum.Health = 1
									else
										hum:TakeDamage(gun.Settings.Damage.Value)
									end
									
								end

								foundCharacter = true
								p=plr
							end

						end
					end
					if p~=nil then
						if target==nil then
						else
							if tostring(p.Name)==tostring(target.Name) then
								bullet_whizz:FireClient(target)
							end
						end
					end
					if (foundCharacter == false) then
						for i, character in pairs(game.Workspace:GetDescendants()) do
							if character:FindFirstChild("Humanoid") ~= nil then
								if ray.Instance:IsDescendantOf(character) then
									if character.Humanoid.Health > 0 then
										local suc, err = pcall(function()
											local hum = character.Humanoid


											if character.Head ~= nil then
												if ray.Instance == character.Head then
													if hum.Health - (gun.Settings.Damage.Value*__multiplier__) <=0 then
														hum.Health = 1
													else
														hum:TakeDamage(gun.Settings.Damage.Value*__multiplier__)
													end
													
												else
													if hum.Health - (gun.Settings.Damage.Value) <=0 then
														hum.Health = 1
													else
														hum:TakeDamage(gun.Settings.Damage.Value)
													end
													
												end
											end
										end)

										foundCharacter = true

									end
								end
							end
						end
					end
				end
			end
			
			if (__pvp__.Value == true) then
				local ig={char, game.Workspace.Camera, game.Workspace.Bullets, game.Workspace.Camera_Angles, game.Workspace.Misc.Rigs, game.ServerStorage.ServerNPCs}
				
				render_particle_event:FireAllClients(previous_barrel_pos, previous_character_pos, nil, nil, nil, serial_id, ig)
				
				--ray = services.support.rayCast(previous_barrel_pos, previous_character_pos, {char, game.Workspace.Camera, game.Workspace.Bullets, game.Workspace.Camera_Angles, game.Workspace.Misc.Rigs})
				services.FireSystemSpatialQueries.FireProjectileRayCast(previous_barrel_pos, previous_character_pos, 250, 0, 200, ig, hit)
			else
				local player_table = {char, game.Workspace.Bullets, game.Workspace.Camera_Angles, game.Workspace.Camera, game.ServerStorage.ServerNPCs}
				for z, plrInstance in pairs(game.Players:GetChildren()) do
					if (plrInstance.Character ~= nil and tostring(plrInstance.Name) ~= tostring(char.Name)) then
						table.insert(player_table, plrInstance.Character)
					end

				end
				
				render_particle_event:FireAllClients(previous_barrel_pos, previous_character_pos, nil, nil, nil, serial_id, player_table)
				
				--ray = services.support.rayCast(previous_barrel_pos, previous_character_pos, player_table)
				services.FireSystemSpatialQueries.FireProjectileRayCast(previous_barrel_pos, previous_character_pos, 250, 0, 200, player_table, hit)
			end
			
			
			
		end
	end)
	if not suc then
		warn(err)
	end
end


--Main Function
local SerializationLibary = require(game.ReplicatedStorage.SerializationLibrary)
local npc_DB = require(game.ReplicatedStorage.FireSystemNPC_DB)
local packed_before = {}
local function serializeData(data)
	if data ~= nil then
	else
		return buffer.create(1)
	end
	local count = 0
	local i = 0
	local max = #data
	local index = 1
	
	for i, npc_data in pairs(data) do
		if npc_DB.doesNpcExist(i) == false then
			
			if npc_data[9] ~= nil then
				npc_DB.setNpc(i, true, npc_data[9])
				npc_DB.setNpcHealth(i,npc_data[8])
				npc_DB.giveNpcTool(i,npc_data[7])
			else
				npc_DB.setNpc(i)
				npc_DB.setNpcHealth(i,npc_data[8])
				npc_DB.giveNpcTool(i,npc_data[7])
			end
			
			
		else
			if npc_data[8]<=0 then
				npc_DB.setNpcHealth(i,npc_data[8])
				continue
			end
			if npc_DB.getNpcSettings(i).Health ~= npc_data[8] then
				npc_DB.setNpcHealth(i,npc_data[8])
				
			end
		end
		if npc_data[8] <= 0 then
			npc_DB.setNpcHealth(i, 0)

			continue
		end
		count += 1
	end
	
	local size = 5
	local bfr = buffer.create(count*size)
	local ref_count = 1
	for i, npc_data in pairs(data) do
		local base = (ref_count-1)*size
		
		if npc_data[8] <= 0 then
			continue
		end
		ref_count += 1
		
		local rightShoulderC0_DegreeVariant = math.floor((npc_data[6])+180/2) -- 8 bit = 1 bytes
		buffer.writeu8(bfr, base, rightShoulderC0_DegreeVariant)
		local packedPosition = SerializationLibary.packPositionXYZ(npc_data[1],npc_data[2],npc_data[3]) -- 32 bit = 4 bytes
		buffer.writeu32(bfr, base+1, packedPosition)
		-- Total 5 bytes per NPC
	end
	return bfr
end

local function packData_load()
	local data = {}
	
	local s,e = pcall(function()
		
		for i, npc in ipairs(master_table) do
			
			if npc == nil then
				continue
			end
			if npc:FindFirstChild("SpecialRig") ~= nil then
				
				if npc:FindFirstChild("Health") ~= nil then
					if npc.Health.Value <= 0 then
						local npc_position = npc.Position
						data[i] = {}
						data[i][1] = math.round(npc_position.X)
						data[i][2] = math.round(npc_position.Y)
						data[i][3] = math.round(npc_position.Z) 
						data[i][4] = 20
						data[i][5] = {}
						data[i][6] = math.round(math.deg(20))
						data[i][7] = nil
						data[i][8] = npc.Health.Value
						data[i][9] = npc.SpecialRig.Value
						continue
					end
					
					local npc_position = npc.Position
					data[i] = {}
					data[i][1] = math.round(npc_position.X)
					data[i][2] = math.round(npc_position.Y)
					data[i][3] = math.round(npc_position.Z) 
					data[i][4] = nil
					data[i][5] = {}
					data[i][6] = math.round(math.deg(0))

					data[i][7] = nil
					data[i][8] = npc.Health.Value
					data[i][9] = npc.SpecialRig.Value
					continue
				end
			end
			if npc:FindFirstChild("Health") == nil then
				data[i] = {}
				data[i][1] = 0
				data[i][2] = 0
				data[i][3] = 0
				data[i][4] = 20
				data[i][5] = {}
				data[i][6] = math.round(math.deg(20))
				data[i][7] = nil
				data[i][8] = 0
				continue
			end
			if npc.Health.Value <= 0 then
				local npc_position = npc.Position
				data[i] = {}
				data[i][1] = math.round(npc_position.X)
				data[i][2] = math.round(npc_position.Y)
				data[i][3] = math.round(npc_position.Z) 
				data[i][4] = 20
				data[i][5] = {}
				data[i][6] = math.round(math.deg(20))
				data[i][7] = nil
				data[i][8] = npc.Health.Value
				
				continue
			end
			local npc_position = npc.Position
			
			
			
			local target = game.Players:FindFirstChild((tostring(npc.Target.Value)))
			local calculated_angle = 0
			if target ~= nil then
				local unit = math.abs((target.Character.HumanoidRootPart.Position-npc.Position).Magnitude)
				local difference = (((target.Character.HumanoidRootPart.Position-npc.Position)*Vector3.new(0, 1, 0)).Y)

				calculated_angle = (math.atan(difference/unit))
			end
			
			if npc:FindFirstChildWhichIsA("Tool") == nil then
				repeat task.wait(.1) until npc:FindFirstChildWhichIsA("Tool") ~= nil
			end
			data[i] = {}
			data[i][1] = math.round(npc_position.X)
			data[i][2] = math.round(npc_position.Y)
			data[i][3] = math.round(npc_position.Z) 
			data[i][4] = nil
			data[i][5] = {}
			data[i][6] = math.round(math.deg(calculated_angle))
			
			data[i][7] = tostring((npc:FindFirstChildWhichIsA("Tool").Name))
			data[i][8] = npc.Health.Value
		end
	end)
	if not s then
		warn(e)
		return {}
	end
	return data
end
local function getNPCTrackerInformation()
	 return services.support.SerializeRigTable(master_table)
end

termination_events.Server.Event:Connect(function()
	local s, e = pcall(function()
		table.clear(master_table)
	end)
	if not s then
		local s_,e_=pcall(function()
			table.clear(master_table)
		end)
		if not s_ then
			warn(e_)
		end
	end
	for i, __hitbox__ in pairs(game.ServerStorage.ServerNPCs.SimulatedServerWorld:GetChildren()) do
		if __hitbox__ then
			if __hitbox__.Health then
				__hitbox__.Health.Value = 0
			end
		end
	end
	for i, folder in pairs(game.ReplicatedStorage.FireSystemNPC_DB:GetChildren()) do
		game.Debris:AddItem(folder, .1)
	end
	termination_events.Client:FireAllClients()
	task.wait()
	termination_events.Client:FireAllClients()
	task.wait(3)
	termination_events.Client:FireAllClients()
	task.wait()
	termination_events.Client:FireAllClients()
	task.wait()
end)



local behavior_tree = {}

local num = 0

local function spawnRig(name, location:CFrame, tool, behavior, parameters)

	local ai = rigs[name]:Clone() --
	ai.CFrame = location
	
	ai.Parent = game.ServerStorage.ServerNPCs.SimulatedServerWorld
	--services.collectionService:AddTag(ai, "NPC")
	
	num += 1
	local ai_num = num
	
	ai.Name = ai_num
	ai:AddTag(tostring(ai_num))
	ai:AddTag("NPC")
	
	local isWeaponAMelee = (tools:FindFirstChild(tostring(tool)):FindFirstChild("Melee") ~= nil)
	if ai:FindFirstChild("SpecialRig") ~= nil then
		if npc_DB.doesNpcExist(num) == false then
			npc_DB.setNpc(num, true, ai.SpecialRig.Value)
			npc_DB.setNpcHealth(num, ai.Health.Value)
			npc_DB.giveNpcTool(num, tool)
		end
	end
	if npc_DB.doesNpcExist(num) == false then
		npc_DB.setNpc(num)
		npc_DB.setNpcHealth(num, ai.Health.Value)
		npc_DB.giveNpcTool(num, tool)
	end
	master_table[ai_num] = ai
	
	--initAnimation(ai)
	local tool_clone = tools:FindFirstChild(tostring(tool))
	local copied_tool_settings = {
		tool_clone.Settings:Clone(),
		tool_clone.SystemValues:Clone()
	}
	
	ai:FindFirstChildWhichIsA("Tool").Name = tostring(tool)
	copied_tool_settings[1].Parent = ai:FindFirstChildWhichIsA("Tool")
	copied_tool_settings[2].Parent = ai:FindFirstChildWhichIsA("Tool")
	tool_clone = ai:FindFirstChildWhichIsA("Tool")
	if tool_clone:FindFirstChild("Melee") ~= nil then
		local m_12 = Instance.new("Folder")
		m_12.Name = "Melee"
		m_12.Parent = ai
	end
	repeat task.wait(0.1) until tool_clone.Settings ~= nil
	repeat task.wait(0.1) until tool_clone.Settings.Damage ~= nil

	tool_clone.Settings.Damage.Value = tool_clone.Settings.Damage.Value/12
	tool_clone.Settings.Debounce.Value = tool_clone.Settings.Debounce.Value*2
	tool_clone.SystemValues.WaitTime.Value = tool_clone.SystemValues.WaitTime.Value*2

	--client_render_firesystem:FireAllClients(ai)
	
	ai.Health.Changed:Connect(function()
		npc_DB.setNpcHealth(num, ai.Health.Value)
		
		if ai.Health.Value <= 0 then
			for i, tag in pairs(services.collectionService:GetTags(ai)) do
				if tostring("NPC") == tag then
					continue
				else
					if tag == nil then
					else

						--npc_DB.removeNpc(tonumber(tag))
						--table.remove(master_table, tonumber(tag))
						services.collectionService:RemoveTag(ai, "NPC")
					end
				end
			end
			task.wait(10)
			ai:Destroy()
		end
		

	end)
	task.wait(3)
	
	if parameters ~= nil then
		behavior_tree[behavior](ai, tool_clone, parameters)
		return
	end
	behavior_tree[behavior](ai, tool_clone)
	return

end










-- BEHAVIORS
--UPDATE HERE
behavior_tree["Cerberus"] = function(ai, tool_clone, parameter) -- Behavior Cerberus
	local settings = {
		["TargetPlayersInView"] = ai.Settings.TargetPlayersInView,
		["DistanceFromPlayer"] = ai.Settings.DistanceFromPlayer,
		["StayWithinRadius?"] = ai.StayWithinRadiusModule["StayWithinRadius?"],
		["StayWithinRadiusActive?"] = ai.StayWithinRadiusModule["StayWithinRadiusActive?"]
	}
	local __offset__ = ai.TurretBarrel.Position-ai.Position
	local special_path = services.pathfinding:CreatePath({
		WaypointSpacing = 5,
		AgentRadius = 5,
		AgentHeight = 5,
		AgentCanJump = false,
		AgentCanClimb = false,
		CollisionGroup = "Path"
	})
	local path = services.pathfinding:CreatePath({
		WaypointSpacing = 5,
		AgentRadius = 6,
		AgentHeight = 6,
		AgentCanJump = false,
		AgentCanClimb = false,
		CollisionGroup = "Path"
	})
	
	local t_ = task.spawn(function()
		while task.wait(.1) do
			settings.DistanceFromPlayer.Value = 50
			if ai.Health.Value <= 0 then
				break
			end
			-- Requires view
			if ai.Fired.Value == true then
				continue
			end
			local closest_player_in_view = services.support.findPlayersInView(ai.Position, {ai, game.Workspace.Camera, game.Workspace.Misc.Rigs, game.ServerStorage.ServerNPCs})
			for p, PLR in pairs(closest_player_in_view) do
				if not PLR.Character then
					table.remove(closest_player_in_view, table.find(closest_player_in_view, PLR))
					continue
				end
				if not PLR.Character:FindFirstChild("Humanoid") then
					table.remove(closest_player_in_view, table.find(closest_player_in_view, PLR))
					continue
				end
				if PLR.Character.Humanoid.Health <= 1 then
					table.remove(closest_player_in_view, table.find(closest_player_in_view, PLR))
					continue
				end
			end
			local closest_player = services.support.findClosestPlayer(ai.Position, nil, nil, closest_player_in_view)
			if closest_player == nil then
				continue
			end
			if math.abs((closest_player.Character.HumanoidRootPart.Position-ai.Position).Magnitude) > ai.Settings.DistanceFromPlayer.Value+(ai.Settings.DistanceFromPlayer.Value*1) then
				continue
			end
			if services.support.IsRigTheClosest(ai, closest_player.Character.HumanoidRootPart.Position, 15) then
				ai.Target.Value = tostring(closest_player.Name)
				
				local prevRayPosOfChar = closest_player.Character.HumanoidRootPart.Position
				local position_of_ray_start = ai.TurretBarrel.Position
				ai.Fired.Value = true
				local function hit(ray:Ray)
					if ray==nil then
						return
					end
					local dist = 10
					local pos = ray.Position
					local dmg = 10
					for _, child in pairs(game.Players:GetChildren()) do
						if child.Character then
							local char = child.Character
							if char.HumanoidRootPart and char.Humanoid then
								local hrp = char.HumanoidRootPart
								local hum = char.Humanoid
								if hum.Health <= 1 then
									continue
								end
								if math.abs((hrp.Position-pos).Magnitude) <= dist then
									if hum.Health - dmg <= 1 then
										hum.Health = 1
									else
										hum.Health -= dmg
									end
								end
							end
						end
					end
				end
				
				prevRayPosOfChar = closest_player.Character.HumanoidRootPart.Position
				local velocity, endPos = services.FireSystemSpatialQueries.CalculateVelocityWithEndDirection(position_of_ray_start, prevRayPosOfChar, 9.8, 1)
				
				services.FireSystemSpatialQueries.FireProjectileBlockCast(position_of_ray_start, endPos, velocity, 9.8, 400, {ai, game.Workspace.Camera, game.ServerStorage.ServerNPCs},Vector3.new(2,2,2), hit)
				local serial_id = tostring(ai.Name)
				local variant = "Fireball"
				render_particle_event:FireAllClients(position_of_ray_start, prevRayPosOfChar, true, nil, prevRayPosOfChar, serial_id, nil, nil, variant)
				
				task.wait(.5)
				prevRayPosOfChar = closest_player.Character.HumanoidRootPart.Position
				local velocity, endPos = services.FireSystemSpatialQueries.CalculateVelocityWithEndDirection(position_of_ray_start, prevRayPosOfChar, 9.8, 1)

				services.FireSystemSpatialQueries.FireProjectileBlockCast(position_of_ray_start, endPos, velocity, 9.8, 400, {ai, game.Workspace.Camera, game.ServerStorage.ServerNPCs},Vector3.new(2,2,2), hit)
				local serial_id = tostring(ai.Name)
				local variant = "Fireball"
				render_particle_event:FireAllClients(position_of_ray_start, prevRayPosOfChar, true, nil, prevRayPosOfChar, serial_id, nil, nil, variant)

				task.wait(.5)
				prevRayPosOfChar = closest_player.Character.HumanoidRootPart.Position
				local velocity, endPos = services.FireSystemSpatialQueries.CalculateVelocityWithEndDirection(position_of_ray_start, prevRayPosOfChar, 9.8, 1)

				services.FireSystemSpatialQueries.FireProjectileBlockCast(position_of_ray_start, endPos, velocity, 9.8, 400, {ai, game.Workspace.Camera, game.ServerStorage.ServerNPCs},Vector3.new(2,2,2), hit)
				local serial_id = tostring(ai.Name)
				local variant = "Fireball"
				render_particle_event:FireAllClients(position_of_ray_start, prevRayPosOfChar, true, nil, prevRayPosOfChar, serial_id, nil, nil, variant)

				settings.DistanceFromPlayer.Value = 17.5
				task.wait(5)
				local serial_id = tostring(ai.Name)
				local variant = "Stomp"
				render_particle_event:FireAllClients(nil, prevRayPosOfChar, true, nil, ai.Position, serial_id, nil, nil, variant)

				local dist = 20
				local pos = ai.Position
				for _, child in pairs(game.Players:GetChildren()) do
					if child.Character then
						local char = child.Character
						if char.HumanoidRootPart and char.Humanoid then
							local hrp = char.HumanoidRootPart
							local hum = char.Humanoid
							if hum.Health <= 1 then
								continue
							end
							if math.abs((hrp.Position-pos).Magnitude) <= dist then
								if hum.Health - 30 <= 1 then
									hum.Health = 1
								else
									hum.Health -= 30
								end
							end
						end
					end
				end
				task.wait(1)
				
				settings.DistanceFromPlayer.Value = 15
				task.wait(3)
				settings.DistanceFromPlayer.Value = 1000
				task.wait(3)
				for i=1,45 do
					local range = 55
					local pos_start = Vector3.new(math.random(-range, range),100,math.random(-range, range))+ai.Position
					services.FireSystemSpatialQueries.FireProjectileBlockCast(pos_start, pos_start*Vector3.new(1,0,1), velocity, 9.8, 400, {ai, game.Workspace.Camera, game.ServerStorage.ServerNPCs},Vector3.new(6,4,6), hit)
					local serial_id = tostring(ai.Name)
					local variant = "Pillars"
					render_particle_event:FireAllClients(pos_start, pos_start*Vector3.new(1,0,1), true, nil, pos_start, serial_id, nil, nil, variant)

					task.wait(.1)
				end
				task.wait(3)
				settings.DistanceFromPlayer.Value = 50
				task.wait(3)
				ai.Fired.Value = false
			else
				ai.Target.Value = ""
				task.wait(3)
			end
		end
	end)
	ai.Health.Changed:Connect(function()
		if ai.Health.Value<=0 then
			task.cancel(t_)
		end
	end)
	
	
	
	
	
	--MOVEMENT
	local iteration = assets["iteration"]

	local players_in_view_list
	local position_of_last_seen
	while task.wait(.2) do
		if ai.Health.Value <= 0 then
			break
		end
		if settings.TargetPlayersInView.Value == true then
			players_in_view_list = services.support.findPlayersInView(ai.Position, {ai, game.Workspace.Camera, game.ServerStorage.ServerNPCs, game.Workspace.Misc.Rigs})
		else
			players_in_view_list = game.Players:GetChildren()
		end

		local c12 = services.support.findClosestPlayer(ai.Position, nil, nil, players_in_view_list)

		if #players_in_view_list ~= 0 and services.support.IsRigTheClosest(ai, c12.Character.HumanoidRootPart.Position, 15) then
			local closest_player = services.support.findClosestPlayer(ai.Position, nil, nil, players_in_view_list)
			local humanoid_root_part_closestPlayer = closest_player.Character.HumanoidRootPart
			position_of_last_seen = humanoid_root_part_closestPlayer.Position
			assets.iteration += 1
			iteration = assets.iteration

			local current = followPath(ai, closest_player.Character.HumanoidRootPart.Position, special_path, iteration, 10, closest_player, settings.DistanceFromPlayer.Value)

			ai.Target.Value = tostring(closest_player.Name)
			local lastInView
			repeat task.wait(0.1)

				if math.abs(((humanoid_root_part_closestPlayer.Position-position_of_last_seen)).Magnitude) > 10 then
					position_of_last_seen = humanoid_root_part_closestPlayer.Position
				end



			until table.find(assets.Completed, iteration) ~= nil

		else
			if ai.Target.Value ~= "" then
				ai.Target.Value = ""
			end
			if position_of_last_seen ~= nil then

				assets.iteration += 1
				iteration = assets.iteration

				local current = followPath(ai, position_of_last_seen, special_path, iteration)
				position_of_last_seen = nil

				repeat task.wait(0.1)
					local players_in_view = services.support.findPlayersInView(ai.Position, {ai, game.Workspace.Camera, game.ServerStorage.ServerNPCs, game.Workspace.Misc.Rigs})
					if (#players_in_view_list ~= 0) then
						cancelPath(iteration)
					end

				until table.find(assets.Completed, iteration) ~= nil
			else
				local exclusionList = {}
				for i, plrs in pairs(game.Players:GetChildren()) do
					if plrs.Character ~= nil then
						table.insert(exclusionList, plrs.Character)
					end
				end
				table.insert(exclusionList, ai)
				if settings["StayWithinRadiusActive?"].Value == true then
					if math.abs((settings["StayWithinRadius?"].Value-ai.Position).Magnitude) >= 25 then
						assets.iteration += 1
						iteration = assets.iteration
						local current = followPath(ai, settings["StayWithinRadius?"].Value, path, iteration)
						repeat task.wait(0.1)
							local players_in_view = services.support.findPlayersInView(ai.Position, {ai, game.Workspace.Camera, game.ServerStorage.ServerNPCs, game.Workspace.Misc.Rigs})
							if #players_in_view == 0 then

							else
								cancelPath(iteration)
							end

						until table.find(assets.Completed, iteration) ~= nil
					end
				end

			end
		end

	end
end
behavior_tree["HeavyGunner"] = function(ai, tool_clone, parameter)
	local settings = {
		["TargetPlayersInView"] = ai.Settings.TargetPlayersInView,
		["DistanceFromPlayer"] = ai.Settings.DistanceFromPlayer,
		["StayWithinRadius?"] = ai.StayWithinRadiusModule["StayWithinRadius?"],
		["StayWithinRadiusActive?"] = ai.StayWithinRadiusModule["StayWithinRadiusActive?"]
	}

	local special_path = services.pathfinding:CreatePath({
		WaypointSpacing = 5,
		AgentRadius = 5,
		AgentHeight = 5,
		AgentCanJump = false,
		AgentCanClimb = false,
		CollisionGroup = "Path"
	})
	local path = services.pathfinding:CreatePath({
		WaypointSpacing = 5,
		AgentRadius = 4.5,
		AgentHeight = 5,
		AgentCanJump = false,
		AgentCanClimb = false,
		CollisionGroup = "Path"
	})

	local t_ = task.spawn(function()
		while task.wait(.5) do
			if ai.Health.Value <= 0 then
				break
			end
			-- Requires view
			if ai.Fired.Value == true then
				continue
			end
			local closest_player_in_view = services.support.findPlayersInView(ai.Position, {ai, game.Workspace.Camera, game.Workspace.Misc.Rigs, game.ServerStorage.ServerNPCs})
			for p, PLR in pairs(closest_player_in_view) do
				if not PLR.Character then
					table.remove(closest_player_in_view, table.find(closest_player_in_view, PLR))
					continue
				end
				if not PLR.Character:FindFirstChild("Humanoid") then
					table.remove(closest_player_in_view, table.find(closest_player_in_view, PLR))
					continue
				end
				if PLR.Character.Humanoid.Health <= 1 then
					table.remove(closest_player_in_view, table.find(closest_player_in_view, PLR))
					continue
				end
			end
			local closest_player = services.support.findClosestPlayer(ai.Position, nil, nil, closest_player_in_view)
			if closest_player == nil then
				continue
			end
			
			if math.abs((closest_player.Character.HumanoidRootPart.Position-ai.Position).Magnitude) > 80 then
				continue
			end
			if services.support.IsRigTheClosest(ai, closest_player.Character.HumanoidRootPart.Position, 15) then
				ai.Target.Value = tostring(closest_player.Name)
				local inaccurate = Vector3.new(0,0,0)
				if  math.abs((closest_player.Character.HumanoidRootPart.Position-ai.Position).Magnitude) > ai.Settings.DistanceFromPlayer.Value*2.3 then
					local magnitude_of_inaccuracy = (math.abs((closest_player.Character.HumanoidRootPart.Position-ai.Position).Magnitude))/2
					inaccurate = Vector3.new(math.random(-magnitude_of_inaccuracy, magnitude_of_inaccuracy), math.random(-magnitude_of_inaccuracy, magnitude_of_inaccuracy), math.random(-magnitude_of_inaccuracy, magnitude_of_inaccuracy))
				end
				ai.Fired.Value = true
				local function hit(ray)

					if ray==nil then
						return
					end

					if (ray.Instance:IsA("Terrain")) then
					else
						local foundCharacter = false
						for i, plr in pairs(game.Players:GetChildren()) do

							if ray.Instance:IsDescendantOf(plr.Character) then
								local hum = plr.Character:FindFirstChild("Humanoid")
								if not hum then
									return
								end
								if hum.Health - (1) <=0 then
									hum.Health = 1
								else
									hum:TakeDamage(0.5)
								end

							end
						end

						if (foundCharacter == false) then
							for i, character in pairs(game.Workspace:GetDescendants()) do
								if character:FindFirstChild("Humanoid") ~= nil then
									if ray.Instance:IsDescendantOf(character) then
										if character.Humanoid.Health > 0 then
											local suc, err = pcall(function()
												local hum = character.Humanoid
												if hum.Health - (1) <=0 then
													hum.Health = 1
												else
													hum:TakeDamage(0.5)
												end

											end)

											foundCharacter = true

										end
									end
								end
							end
						end
					end
				end
				local serial_id = tostring(ai.Name)
				render_particle_event:FireAllClients(Vector3.new(1,1,1), nil, true, nil, nil, serial_id, nil, nil, "poweringUp")
				task.wait(5)
				ai.Speed.Value = 1
				local check = 0
				while task.wait(.075) do
					check+=1
					if check>40 then
						closest_player_in_view = services.support.findPlayersInView(ai.Position, {ai, game.Workspace.Camera, game.Workspace.Misc.Rigs, game.ServerStorage.ServerNPCs})
						if #closest_player_in_view==0 then
							break
						end
						for p, PLR in pairs(closest_player_in_view) do
							if not PLR.Character then
								table.remove(closest_player_in_view, table.find(closest_player_in_view, PLR))
								continue
							end
							if not PLR.Character:FindFirstChild("Humanoid") then
								table.remove(closest_player_in_view, table.find(closest_player_in_view, PLR))
								continue
							end
							if PLR.Character.Humanoid.Health <= 1 then
								table.remove(closest_player_in_view, table.find(closest_player_in_view, PLR))
								continue
							end
						end
						closest_player = services.support.findClosestPlayer(ai.Position, nil, nil, closest_player_in_view)
						if math.abs((closest_player.Character.HumanoidRootPart.Position-ai.Position).Magnitude) > 80 then
							break
						end
						if services.support.IsRigTheClosest(ai, closest_player.Character.HumanoidRootPart.Position, 15) then
						else
							break
						end
						check=0
					end
					local prevRayPosOfChar = closest_player.Character.HumanoidRootPart.Position
					local position_of_ray_start = ai.Position
					local calculatedBackVector = (prevRayPosOfChar-position_of_ray_start).Unit*0.1
					local ray = game.Workspace:Raycast(ai.Position, calculatedBackVector, RaycastParams.new())
					
					if not ray then
						ai.Position=ai.Position-calculatedBackVector*Vector3.new(1,0,1)
					end
					services.FireSystemSpatialQueries.FireProjectileRayCast(position_of_ray_start, prevRayPosOfChar, 250, 0, 400, {ai, game.Workspace.Camera, game.ServerStorage.ServerNPCs}, hit)
					
					render_particle_event:FireAllClients(position_of_ray_start, prevRayPosOfChar, true, nil, prevRayPosOfChar, serial_id)
				end
				
				render_particle_event:FireAllClients(Vector3.new(1,1,1), nil, true, nil, nil, serial_id, nil, nil, "poweringDown")
				task.wait(.5)
				ai.Speed.Value = 20
				ai.Fired.Value = false
			else
				
				ai.Target.Value = ""
				task.wait(1)
				break
			end
		end
	end)
	ai.Health.Changed:Connect(function()
		if ai.Health.Value<=0 then
			task.cancel(t_)
		end
	end)
	--MOVEMENT SYSTEM

	local iteration = assets["iteration"]

	local players_in_view_list
	local position_of_last_seen
	while task.wait(.2) do
		if ai.Health.Value <= 0 then
			break
		end
		if settings.TargetPlayersInView.Value == true then
			players_in_view_list = services.support.findPlayersInView(ai.Position, {ai, game.Workspace.Camera, game.ServerStorage.ServerNPCs, game.Workspace.Misc.Rigs})
		else
			players_in_view_list = game.Players:GetChildren()
		end

		local c12 = services.support.findClosestPlayer(ai.Position, nil, nil, players_in_view_list)

		if #players_in_view_list ~= 0 and services.support.IsRigTheClosest(ai, c12.Character.HumanoidRootPart.Position, 15) then
			local closest_player = services.support.findClosestPlayer(ai.Position, nil, nil, players_in_view_list)
			local humanoid_root_part_closestPlayer = closest_player.Character.HumanoidRootPart
			position_of_last_seen = humanoid_root_part_closestPlayer.Position
			assets.iteration += 1
			iteration = assets.iteration

			local current = followPath(ai, closest_player.Character.HumanoidRootPart.Position, special_path, iteration, 10, closest_player, settings.DistanceFromPlayer.Value)

			ai.Target.Value = tostring(closest_player.Name)
			local lastInView
			repeat task.wait(0.1)

				if math.abs(((humanoid_root_part_closestPlayer.Position-position_of_last_seen)).Magnitude) > 10 then
					position_of_last_seen = humanoid_root_part_closestPlayer.Position
				end



			until table.find(assets.Completed, iteration) ~= nil

		else
			if ai.Target.Value ~= "" then
				ai.Target.Value = ""
			end
			if position_of_last_seen ~= nil then

				assets.iteration += 1
				iteration = assets.iteration

				local current = followPath(ai, position_of_last_seen, special_path, iteration)
				position_of_last_seen = nil

				repeat task.wait(0.1)
					local players_in_view = services.support.findPlayersInView(ai.Position, {ai, game.Workspace.Camera, game.ServerStorage.ServerNPCs, game.Workspace.Misc.Rigs})
					if (#players_in_view_list ~= 0) then
						cancelPath(iteration)
					end

				until table.find(assets.Completed, iteration) ~= nil
			else
				local exclusionList = {}
				for i, plrs in pairs(game.Players:GetChildren()) do
					if plrs.Character ~= nil then
						table.insert(exclusionList, plrs.Character)
					end
				end
				table.insert(exclusionList, ai)
				if settings["StayWithinRadiusActive?"].Value == true then
					if math.abs((settings["StayWithinRadius?"].Value-ai.Position).Magnitude) >= 25 then
						assets.iteration += 1
						iteration = assets.iteration
						local current = followPath(ai, settings["StayWithinRadius?"].Value, path, iteration)
						repeat task.wait(0.1)
							local players_in_view = services.support.findPlayersInView(ai.Position, {ai, game.Workspace.Camera, game.ServerStorage.ServerNPCs, game.Workspace.Misc.Rigs})
							if #players_in_view == 0 then

							else
								cancelPath(iteration)
							end

						until table.find(assets.Completed, iteration) ~= nil
					end
				end

			end
		end
	end
end
behavior_tree["Musketeer"] = function(ai, tool_clone, parameter)
	local settings = {
		["TargetPlayersInView"] = ai.Settings.TargetPlayersInView,
		["DistanceFromPlayer"] = ai.Settings.DistanceFromPlayer,
		["StayWithinRadius?"] = ai.StayWithinRadiusModule["StayWithinRadius?"],
		["StayWithinRadiusActive?"] = ai.StayWithinRadiusModule["StayWithinRadiusActive?"]
	}

	local special_path = services.pathfinding:CreatePath({
		WaypointSpacing = 5,
		AgentRadius = 5,
		AgentHeight = 5,
		AgentCanJump = false,
		AgentCanClimb = false,
		CollisionGroup = "Path"
	})
	local path = services.pathfinding:CreatePath({
		WaypointSpacing = 5,
		AgentRadius = 4.5,
		AgentHeight = 5,
		AgentCanJump = false,
		AgentCanClimb = false,
		CollisionGroup = "Path"
	})
	
	local t_ = task.spawn(function()
		while task.wait(2) do
			if ai.Health.Value <= 0 then
				break
			end
			-- Requires view
			if ai.Fired.Value == true then
				continue
			end
			local closest_player_in_view = services.support.findPlayersInView(ai.Position, {ai, game.Workspace.Camera, game.Workspace.Misc.Rigs, game.ServerStorage.ServerNPCs})
			for p, PLR in pairs(closest_player_in_view) do
				if not PLR.Character then
					table.remove(closest_player_in_view, table.find(closest_player_in_view, PLR))
					continue
				end
				if not PLR.Character:FindFirstChild("Humanoid") then
					table.remove(closest_player_in_view, table.find(closest_player_in_view, PLR))
					continue
				end
				if PLR.Character.Humanoid.Health <= 1 then
					table.remove(closest_player_in_view, table.find(closest_player_in_view, PLR))
					continue
				end
			end
			local closest_player = services.support.findClosestPlayer(ai.Position, nil, nil, closest_player_in_view)
			if closest_player == nil then
				continue
			end
			if math.abs((closest_player.Character.HumanoidRootPart.Position-ai.Position).Magnitude) > 100 then
				continue
			end
			if services.support.IsRigTheClosest(ai, closest_player.Character.HumanoidRootPart.Position, 15) then
				ai.Target.Value = tostring(closest_player.Name)
				local inaccurate = Vector3.new(0,0,0)
				if math.abs((closest_player.Character.HumanoidRootPart.Position-ai.Position).Magnitude) > 50 then
					local magnitude_of_inaccuracy = (math.abs((closest_player.Character.HumanoidRootPart.Position-ai.Position).Magnitude))/2
					inaccurate = Vector3.new(math.random(-magnitude_of_inaccuracy, magnitude_of_inaccuracy), math.random(-magnitude_of_inaccuracy, magnitude_of_inaccuracy), math.random(-magnitude_of_inaccuracy, magnitude_of_inaccuracy))
				end
				local prevRayPosOfChar = closest_player.Character.HumanoidRootPart.Position + inaccurate
				local position_of_ray_start = ai.Position
				ai.Fired.Value = true
				local __active__ = true
				local function hit(ray)
					if __active__==false then
						return
					end
					if ray==nil then
						return
					end
					local dmg = 12.5
					if (ray.Instance:IsA("Terrain")) then
					else
						local foundCharacter = false
						for i, plr in pairs(game.Players:GetChildren()) do

							if ray.Instance:IsDescendantOf(plr.Character) then
								local hum = plr.Character:FindFirstChild("Humanoid")
								if not hum then
									return
								end
								if hum.Health - (dmg) <=0 then
									hum.Health = 1
								else
									hum:TakeDamage(dmg)
								end

							end
						end

						if (foundCharacter == false) then
							for i, character in pairs(game.Workspace:GetDescendants()) do
								if character:FindFirstChild("Humanoid") ~= nil then
									if ray.Instance:IsDescendantOf(character) then
										if character.Humanoid.Health > 0 then
											local suc, err = pcall(function()
												local hum = character.Humanoid
												if hum.Health - (dmg) <=0 then
													hum.Health = 1
												else
													hum:TakeDamage(dmg)
												end

											end)

											foundCharacter = true

										end
									end
								end
							end
						end
					end
				end
				settings.DistanceFromPlayer.Value=10000
				task.wait(2)
				local function upd(pos)
					if checkIfGround(pos, 3.15) == false or __active__==false then
						__active__=false
						return
					end
					ai.CFrame = CFrame.new((pos*Vector3.new(1,0,1)+ai.Position*Vector3.new(0,1,0)))
				end
				__active__=true
				
				position_of_ray_start = ai.Position
				local serial_id = tostring(ai.Name)
				render_particle_event:FireAllClients(position_of_ray_start, prevRayPosOfChar, true, nil, prevRayPosOfChar, serial_id)
				services.FireSystemSpatialQueries.FireProjectileRayCast(position_of_ray_start, closest_player.Character.HumanoidRootPart.Position*Vector3.new(1,0,1)+position_of_ray_start*Vector3.new(0,1,0), 50, 0, 80, {ai, game.Workspace.Camera, game.ServerStorage.ServerNPCs}, hit, upd)
				

				task.wait(3.5)
				__active__=true
				position_of_ray_start = ai.Position
				local serial_id = tostring(ai.Name)
				render_particle_event:FireAllClients(position_of_ray_start, prevRayPosOfChar, true, nil, prevRayPosOfChar, serial_id)
				services.FireSystemSpatialQueries.FireProjectileRayCast(position_of_ray_start, closest_player.Character.HumanoidRootPart.Position*Vector3.new(1,0,1)+position_of_ray_start*Vector3.new(0,1,0), 75, 0, 80, {ai, game.Workspace.Camera, game.ServerStorage.ServerNPCs}, hit, upd)
				
				task.wait(3)
				__active__=true
				position_of_ray_start = ai.Position
				local serial_id = tostring(ai.Name)
				render_particle_event:FireAllClients(position_of_ray_start, prevRayPosOfChar, true, nil, prevRayPosOfChar, serial_id)
				services.FireSystemSpatialQueries.FireProjectileRayCast(position_of_ray_start, closest_player.Character.HumanoidRootPart.Position*Vector3.new(1,0,1)+position_of_ray_start*Vector3.new(0,1,0), 100, 0, 80, {ai, game.Workspace.Camera, game.ServerStorage.ServerNPCs}, hit, upd)
				
				task.wait(2.75)
				__active__=true
				position_of_ray_start = ai.Position
				local serial_id = tostring(ai.Name)
				render_particle_event:FireAllClients(position_of_ray_start, prevRayPosOfChar, true, nil, prevRayPosOfChar, serial_id)
				services.FireSystemSpatialQueries.FireProjectileRayCast(position_of_ray_start, closest_player.Character.HumanoidRootPart.Position*Vector3.new(1,0,1)+position_of_ray_start*Vector3.new(0,1,0), 150, 0, 80, {ai, game.Workspace.Camera, game.ServerStorage.ServerNPCs}, hit, upd)

				task.wait(3)
				settings.DistanceFromPlayer.Value=10
				ai.Fired.Value = false
			else
				ai.Target.Value = ""
				task.wait(1)
			end
		end
	end)
	ai.Health.Changed:Connect(function()
		if ai.Health.Value<=0 then
			task.cancel(t_)
		end
	end)
	
	
	
	--MOVEMENT SYSTEM

	local iteration = assets["iteration"]

	local players_in_view_list
	local position_of_last_seen
	while task.wait(.2) do
		if ai.Health.Value <= 0 then
			break
		end
		if settings.TargetPlayersInView.Value == true then
			players_in_view_list = services.support.findPlayersInView(ai.Position, {ai, game.Workspace.Camera, game.ServerStorage.ServerNPCs, game.Workspace.Misc.Rigs})
		else
			players_in_view_list = game.Players:GetChildren()
		end

		local c12 = services.support.findClosestPlayer(ai.Position, nil, nil, players_in_view_list)

		if #players_in_view_list ~= 0 and services.support.IsRigTheClosest(ai, c12.Character.HumanoidRootPart.Position, 15) then
			local closest_player = services.support.findClosestPlayer(ai.Position, nil, nil, players_in_view_list)
			local humanoid_root_part_closestPlayer = closest_player.Character.HumanoidRootPart
			position_of_last_seen = humanoid_root_part_closestPlayer.Position
			assets.iteration += 1
			iteration = assets.iteration

			local current = followPath(ai, closest_player.Character.HumanoidRootPart.Position, special_path, iteration, 10, closest_player, settings.DistanceFromPlayer.Value)

			ai.Target.Value = tostring(closest_player.Name)
			local lastInView
			repeat task.wait(0.1)

				if math.abs(((humanoid_root_part_closestPlayer.Position-position_of_last_seen)).Magnitude) > 10 then
					position_of_last_seen = humanoid_root_part_closestPlayer.Position
				end



			until table.find(assets.Completed, iteration) ~= nil

		else
			if ai.Target.Value ~= "" then
				ai.Target.Value = ""
			end
			if position_of_last_seen ~= nil then

				assets.iteration += 1
				iteration = assets.iteration

				local current = followPath(ai, position_of_last_seen, special_path, iteration)
				position_of_last_seen = nil

				repeat task.wait(0.1)
					local players_in_view = services.support.findPlayersInView(ai.Position, {ai, game.Workspace.Camera, game.ServerStorage.ServerNPCs, game.Workspace.Misc.Rigs})
					if (#players_in_view_list ~= 0) then
						cancelPath(iteration)
					end

				until table.find(assets.Completed, iteration) ~= nil
			else
				local exclusionList = {}
				for i, plrs in pairs(game.Players:GetChildren()) do
					if plrs.Character ~= nil then
						table.insert(exclusionList, plrs.Character)
					end
				end
				table.insert(exclusionList, ai)
				if settings["StayWithinRadiusActive?"].Value == true then
					if math.abs((settings["StayWithinRadius?"].Value-ai.Position).Magnitude) >= 25 then
						assets.iteration += 1
						iteration = assets.iteration
						local current = followPath(ai, settings["StayWithinRadius?"].Value, path, iteration)
						repeat task.wait(0.1)
							local players_in_view = services.support.findPlayersInView(ai.Position, {ai, game.Workspace.Camera, game.ServerStorage.ServerNPCs, game.Workspace.Misc.Rigs})
							if #players_in_view == 0 then

							else
								cancelPath(iteration)
							end

						until table.find(assets.Completed, iteration) ~= nil
					end
				end

			end
		end
	end
end
behavior_tree["Rusher"] = function(ai, tool_clone, parameter)
	
	local settings = {
		["TargetPlayersInView"] = ai.Settings.TargetPlayersInView,
		["DistanceFromPlayer"] = ai.Settings.DistanceFromPlayer,
		["StayWithinRadius?"] = ai.StayWithinRadiusModule["StayWithinRadius?"],
		["StayWithinRadiusActive?"] = ai.StayWithinRadiusModule["StayWithinRadiusActive?"]
	}
	
	local special_path = services.pathfinding:CreatePath({
		WaypointSpacing = 5,
		AgentRadius = 5,
		AgentHeight = 5,
		AgentCanJump = false,
		AgentCanClimb = false,
		CollisionGroup = "Path"
	})
	local path = services.pathfinding:CreatePath({
		WaypointSpacing = 5,
		AgentRadius = 6,
		AgentHeight = 6,
		AgentCanJump = false,
		AgentCanClimb = false,
		CollisionGroup = "Path"
	})
	local t_ = task.spawn(function()
		while task.wait(.1) do
			if ai.Health.Value <= 0 then
				break
			end
			-- Requires view
			if ai.Fired.Value == true then
				continue
			end
			local closest_player_in_view = services.support.findPlayersInView(ai.Position, {ai, game.Workspace.Camera, game.Workspace.Misc.Rigs, game.ServerStorage.ServerNPCs})
			for p, PLR in pairs(closest_player_in_view) do
				if not PLR.Character then
					table.remove(closest_player_in_view, table.find(closest_player_in_view, PLR))
					continue
				end
				if not PLR.Character:FindFirstChild("Humanoid") then
					table.remove(closest_player_in_view, table.find(closest_player_in_view, PLR))
					continue
				end
				if PLR.Character.Humanoid.Health <= 1 then
					table.remove(closest_player_in_view, table.find(closest_player_in_view, PLR))
					continue
				end
			end
			local closest_player = services.support.findClosestPlayer(ai.Position, nil, nil, closest_player_in_view)
			if closest_player == nil then
				continue
			end
			if math.abs((closest_player.Character.HumanoidRootPart.Position-ai.Position).Magnitude) > ai.Settings.DistanceFromPlayer.Value+(ai.Settings.DistanceFromPlayer.Value*1) then
				continue
			end
			if services.support.IsRigTheClosest(ai, closest_player.Character.HumanoidRootPart.Position, 15) then
				ai.Target.Value = tostring(closest_player.Name)
				local inaccurate = Vector3.new(0,0,0)
				if  math.abs((closest_player.Character.HumanoidRootPart.Position-ai.Position).Magnitude) > ai.Settings.DistanceFromPlayer.Value*2.3 then
					local magnitude_of_inaccuracy = (math.abs((closest_player.Character.HumanoidRootPart.Position-ai.Position).Magnitude))/2
					inaccurate = Vector3.new(math.random(-magnitude_of_inaccuracy, magnitude_of_inaccuracy), math.random(-magnitude_of_inaccuracy, magnitude_of_inaccuracy), math.random(-magnitude_of_inaccuracy, magnitude_of_inaccuracy))
				end
				local prevRayPosOfChar = closest_player.Character.HumanoidRootPart.Position + inaccurate
				local position_of_ray_start = ai.TurretBarrel.Position
				ai.Fired.Value = true
				local serial_id = tostring(ai.Name)
				render_particle_event:FireAllClients(position_of_ray_start, prevRayPosOfChar, true, nil, prevRayPosOfChar, serial_id)

				task.wait(1.5)
				local dist = 15
				local pos = ai.Position
				local dmg = 40
				for _, child in pairs(game.Players:GetChildren()) do
					if child.Character then
						local char = child.Character
						if char.HumanoidRootPart and char.Humanoid then
							local hrp = char.HumanoidRootPart
							local hum = char.Humanoid
							if hum.Health <= 1 then
								continue
							end
							if math.abs((hrp.Position-pos).Magnitude) <= dist then
								if hum.Health - dmg <= 1 then
									hum.Health = 1
								else
									hum.Health -= dmg
								end
							end
						end
					end
				end
				settings.DistanceFromPlayer.Value = 10000
				task.wait(10)
				ai.Fired.Value = false
				settings.DistanceFromPlayer.Value = 5
			else
				ai.Target.Value = ""
				task.wait(1)
			end
		end
	end)
	ai.Health.Changed:Connect(function()
		if ai.Health.Value<=0 then
			task.cancel(t_)
		end
	end)
	--MOVEMENT SYSTEM

	local iteration = assets["iteration"]

	local players_in_view_list
	local position_of_last_seen
	while task.wait(.2) do
		if ai.Health.Value <= 0 then
			break
		end
		if settings.TargetPlayersInView.Value == true then
			players_in_view_list = services.support.findPlayersInView(ai.Position, {ai, game.Workspace.Camera, game.ServerStorage.ServerNPCs, game.Workspace.Misc.Rigs})
		else
			players_in_view_list = game.Players:GetChildren()
		end
		
		local c12 = services.support.findClosestPlayer(ai.Position, nil, nil, players_in_view_list)

		if #players_in_view_list ~= 0 and services.support.IsRigTheClosest(ai, c12.Character.HumanoidRootPart.Position, 15) then
			local closest_player = services.support.findClosestPlayer(ai.Position, nil, nil, players_in_view_list)
			local humanoid_root_part_closestPlayer = closest_player.Character.HumanoidRootPart
			position_of_last_seen = humanoid_root_part_closestPlayer.Position
			assets.iteration += 1
			iteration = assets.iteration
			
			local current = followPath(ai, closest_player.Character.HumanoidRootPart.Position, special_path, iteration, 10, closest_player, settings.DistanceFromPlayer.Value)

			ai.Target.Value = tostring(closest_player.Name)
			local lastInView
			repeat task.wait(0.1)

				if math.abs(((humanoid_root_part_closestPlayer.Position-position_of_last_seen)).Magnitude) > 10 then
					position_of_last_seen = humanoid_root_part_closestPlayer.Position
				end



			until table.find(assets.Completed, iteration) ~= nil

		else
			if ai.Target.Value ~= "" then
				ai.Target.Value = ""
			end
			if position_of_last_seen ~= nil then

				assets.iteration += 1
				iteration = assets.iteration

				local current = followPath(ai, position_of_last_seen, special_path, iteration)
				position_of_last_seen = nil

				repeat task.wait(0.1)
					local players_in_view = services.support.findPlayersInView(ai.Position, {ai, game.Workspace.Camera, game.ServerStorage.ServerNPCs, game.Workspace.Misc.Rigs})
					if (#players_in_view_list ~= 0) then
						cancelPath(iteration)
					end

				until table.find(assets.Completed, iteration) ~= nil
			else
				local exclusionList = {}
				for i, plrs in pairs(game.Players:GetChildren()) do
					if plrs.Character ~= nil then
						table.insert(exclusionList, plrs.Character)
					end
				end
				table.insert(exclusionList, ai)
				if settings["StayWithinRadiusActive?"].Value == true then
					if math.abs((settings["StayWithinRadius?"].Value-ai.Position).Magnitude) >= 25 then
						assets.iteration += 1
						iteration = assets.iteration
						local current = followPath(ai, settings["StayWithinRadius?"].Value, path, iteration)
						repeat task.wait(0.1)
							local players_in_view = services.support.findPlayersInView(ai.Position, {ai, game.Workspace.Camera, game.ServerStorage.ServerNPCs, game.Workspace.Misc.Rigs})
							if #players_in_view == 0 then

							else
								cancelPath(iteration)
							end

						until table.find(assets.Completed, iteration) ~= nil
					end
				end

			end
		end
	end
end
behavior_tree["Cyborg"] = function(ai, tool_clone, parameter)
	local settings = {
		["TargetPlayersInView"] = ai.Settings.TargetPlayersInView,
		["DistanceFromPlayer"] = ai.Settings.DistanceFromPlayer,
		["StayWithinRadius?"] = ai.StayWithinRadiusModule["StayWithinRadius?"],
		["StayWithinRadiusActive?"] = ai.StayWithinRadiusModule["StayWithinRadiusActive?"]
	}
	local special_path = services.pathfinding:CreatePath({
		WaypointSpacing = 5,
		AgentRadius = 5,
		AgentHeight = 5,
		AgentCanJump = false,
		AgentCanClimb = false,
		CollisionGroup = "Path"
	})
	local path = services.pathfinding:CreatePath({
		WaypointSpacing = 5,
		AgentRadius = 6,
		AgentHeight = 6,
		AgentCanJump = false,
		AgentCanClimb = false,
		CollisionGroup = "Path"
	})
	local t_ = task.spawn(function()
		while task.wait(.1) do
			settings.DistanceFromPlayer.Value = 50
			if ai.Health.Value <= 0 then
				break
			end
			-- Requires view
			if ai.Fired.Value == true then
				continue
			end
			local closest_player_in_view = services.support.findPlayersInView(ai.Position, {ai, game.Workspace.Camera, game.Workspace.Misc.Rigs, game.ServerStorage.ServerNPCs})
			for p, PLR in pairs(closest_player_in_view) do
				if not PLR.Character then
					table.remove(closest_player_in_view, table.find(closest_player_in_view, PLR))
					continue
				end
				if not PLR.Character:FindFirstChild("Humanoid") then
					table.remove(closest_player_in_view, table.find(closest_player_in_view, PLR))
					continue
				end
				if PLR.Character.Humanoid.Health <= 1 then
					table.remove(closest_player_in_view, table.find(closest_player_in_view, PLR))
					continue
				end
			end
			local closest_player = services.support.findClosestPlayer(ai.Position, nil, nil, closest_player_in_view)
			if closest_player == nil then
				continue
			end
			if math.abs((closest_player.Character.HumanoidRootPart.Position-ai.Position).Magnitude) > ai.Settings.DistanceFromPlayer.Value+(ai.Settings.DistanceFromPlayer.Value*1) then
				continue
			end
			if services.support.IsRigTheClosest(ai, closest_player.Character.HumanoidRootPart.Position, 15) then
				ai.Target.Value = tostring(closest_player.Name)

				local prevRayPosOfChar = closest_player.Character.HumanoidRootPart.Position
				local position_of_ray_start = ai.Position
				ai.Fired.Value = true
				local function hit(ray:Ray)
					if ray==nil then
						return
					end
					local dist = 10
					local pos = ray.Position
					local dmg = 18
					for _, child in pairs(game.Players:GetChildren()) do
						if child.Character then
							local char = child.Character
							if char.HumanoidRootPart and char.Humanoid then
								local hrp = char.HumanoidRootPart
								local hum = char.Humanoid
								if hum.Health <= 1 then
									continue
								end
								if math.abs((hrp.Position-pos).Magnitude) <= dist then
									if hum.Health - dmg <= 1 then
										hum.Health = 1
									else
										hum.Health -= dmg
									end
								end
							end
						end
					end
				end
				local __time__ = 0.75
				for i=1, 10, 1 do
					prevRayPosOfChar = closest_player.Character.HumanoidRootPart.Position
					local velocity, endPos = services.FireSystemSpatialQueries.CalculateVelocityWithEndDirection(position_of_ray_start, prevRayPosOfChar, 9.8, __time__)

					services.FireSystemSpatialQueries.FireProjectileBlockCast(position_of_ray_start, endPos, velocity, 9.8, 400, {ai, game.Workspace.Camera, game.ServerStorage.ServerNPCs},Vector3.new(2,2,2), hit)
					local serial_id = tostring(ai.Name)
					local variant = "RFireball"
					render_particle_event:FireAllClients(position_of_ray_start, prevRayPosOfChar, true, nil, prevRayPosOfChar, serial_id, nil, nil, variant)

					task.wait(.5)
					prevRayPosOfChar = closest_player.Character.HumanoidRootPart.Position
					local velocity, endPos = services.FireSystemSpatialQueries.CalculateVelocityWithEndDirection(position_of_ray_start, prevRayPosOfChar, 9.8, __time__)

					services.FireSystemSpatialQueries.FireProjectileBlockCast(position_of_ray_start, endPos, velocity, 9.8, 400, {ai, game.Workspace.Camera, game.ServerStorage.ServerNPCs},Vector3.new(2,2,2), hit)
					local serial_id = tostring(ai.Name)
					local variant = "LFireball"
					render_particle_event:FireAllClients(position_of_ray_start, prevRayPosOfChar, true, nil, prevRayPosOfChar, serial_id, nil, nil, variant)

					task.wait(.5)
				end
				
				settings.DistanceFromPlayer.Value = 5
				task.wait(3.5)
				settings.DistanceFromPlayer.Value = 100000
				local serial_id = tostring(ai.Name)
				local variant = "AOE"
				task.wait(3.5)
				render_particle_event:FireAllClients(nil, prevRayPosOfChar, true, nil, ai.Position, serial_id, nil, nil, variant)
				
				local dist = 80
				local pos = ai.Position
				local __count__ = 0
				while task.wait(0.1) do
					for _, child in pairs(game.Players:GetChildren()) do
						if child.Character then
							local char = child.Character
							if char.HumanoidRootPart and char.Humanoid then
								local hrp = char.HumanoidRootPart
								local hum = char.Humanoid
								if hum.Health <= 1 then
									continue
								end
								if math.abs((hrp.Position-pos).Magnitude) <= dist then
									if hum.Health - 1.5 <= 1 then
										hum.Health = 1
									else
										hum.Health -= 1.5
									end
								end
							end
						end
					end
					__count__+=1
					if __count__>50 then
						break
					end
				end

				settings.DistanceFromPlayer.Value = 25
				task.wait(3)
				ai.Fired.Value = false
			else
				ai.Target.Value = ""
				task.wait(3)
			end
		end
	end)
	ai.Health.Changed:Connect(function()
		if ai.Health.Value<=0 then
			task.cancel(t_)
		end
	end)
	
	--MOVEMENT SYSTEM

	local iteration = assets["iteration"]

	local players_in_view_list
	local position_of_last_seen
	while task.wait(.2) do
		if ai.Health.Value <= 0 then
			break
		end
		if settings.TargetPlayersInView.Value == true then
			players_in_view_list = services.support.findPlayersInView(ai.Position, {ai, game.Workspace.Camera, game.ServerStorage.ServerNPCs, game.Workspace.Misc.Rigs})
		else
			players_in_view_list = game.Players:GetChildren()
		end

		local c12 = services.support.findClosestPlayer(ai.Position, nil, nil, players_in_view_list)

		if #players_in_view_list ~= 0 and services.support.IsRigTheClosest(ai, c12.Character.HumanoidRootPart.Position, 15) then
			local closest_player = services.support.findClosestPlayer(ai.Position, nil, nil, players_in_view_list)
			local humanoid_root_part_closestPlayer = closest_player.Character.HumanoidRootPart
			position_of_last_seen = humanoid_root_part_closestPlayer.Position
			assets.iteration += 1
			iteration = assets.iteration

			local current = followPath(ai, closest_player.Character.HumanoidRootPart.Position, special_path, iteration, 10, closest_player, settings.DistanceFromPlayer.Value)

			ai.Target.Value = tostring(closest_player.Name)
			local lastInView
			repeat task.wait(0.1)

				if math.abs(((humanoid_root_part_closestPlayer.Position-position_of_last_seen)).Magnitude) > 10 then
					position_of_last_seen = humanoid_root_part_closestPlayer.Position
				end



			until table.find(assets.Completed, iteration) ~= nil

		else
			if ai.Target.Value ~= "" then
				ai.Target.Value = ""
			end
			if position_of_last_seen ~= nil then

				assets.iteration += 1
				iteration = assets.iteration

				local current = followPath(ai, position_of_last_seen, special_path, iteration)
				position_of_last_seen = nil

				repeat task.wait(0.1)
					local players_in_view = services.support.findPlayersInView(ai.Position, {ai, game.Workspace.Camera, game.ServerStorage.ServerNPCs, game.Workspace.Misc.Rigs})
					if (#players_in_view_list ~= 0) then
						cancelPath(iteration)
					end

				until table.find(assets.Completed, iteration) ~= nil
			else
				local exclusionList = {}
				for i, plrs in pairs(game.Players:GetChildren()) do
					if plrs.Character ~= nil then
						table.insert(exclusionList, plrs.Character)
					end
				end
				table.insert(exclusionList, ai)
				if settings["StayWithinRadiusActive?"].Value == true then
					if math.abs((settings["StayWithinRadius?"].Value-ai.Position).Magnitude) >= 25 then
						assets.iteration += 1
						iteration = assets.iteration
						local current = followPath(ai, settings["StayWithinRadius?"].Value, path, iteration)
						repeat task.wait(0.1)
							local players_in_view = services.support.findPlayersInView(ai.Position, {ai, game.Workspace.Camera, game.ServerStorage.ServerNPCs, game.Workspace.Misc.Rigs})
							if #players_in_view == 0 then

							else
								cancelPath(iteration)
							end

						until table.find(assets.Completed, iteration) ~= nil
					end
				end

			end
		end
	end
end
behavior_tree["SpiderMech"] = function(ai, tool_clone, parameter) --SpiderMech Behavior
	local __offset__ = ai.TurretBarrel.Position-ai.Position
	local settings = {
		["TargetPlayersInView"] = ai.Settings.TargetPlayersInView,
		["DistanceFromPlayer"] = ai.Settings.DistanceFromPlayer,
		["StayWithinRadius?"] = ai.StayWithinRadiusModule["StayWithinRadius?"],
		["StayWithinRadiusActive?"] = ai.StayWithinRadiusModule["StayWithinRadiusActive?"]
	}
	local special_path = services.pathfinding:CreatePath({
		WaypointSpacing = 5,
		AgentRadius = 5,
		AgentHeight = 5,
		AgentCanJump = false,
		AgentCanClimb = false,
		CollisionGroup = "Path"
	})
	local path = services.pathfinding:CreatePath({
		WaypointSpacing = 5,
		AgentRadius = 4.5,
		AgentHeight = 5,
		AgentCanJump = false,
		AgentCanClimb = false,
		CollisionGroup = "Path"
	})
	local t_ = task.spawn(function()

		while task.wait(.25) do
			if ai.Health.Value <= 0 then
				break
			end
			-- Requires view
			if ai.Fired.Value == true then
				continue
			end

			local closest_player_in_view = services.support.findPlayersInView(ai.Position, {ai, game.Workspace.Camera, game.Workspace.Misc.Rigs, game.ServerStorage.ServerNPCs})
			for p, PLR in pairs(closest_player_in_view) do
				if not PLR.Character then
					table.remove(closest_player_in_view, table.find(closest_player_in_view, PLR))
					continue
				end
				if not PLR.Character:FindFirstChild("Humanoid") then
					table.remove(closest_player_in_view, table.find(closest_player_in_view, PLR))
					continue
				end
				if PLR.Character.Humanoid.Health <= 1 then
					table.remove(closest_player_in_view, table.find(closest_player_in_view, PLR))
					continue
				end
			end
			local closest_player = services.support.findClosestPlayer(ai.Position, nil, nil, closest_player_in_view)
			if closest_player == nil then
				continue
			end

			if math.abs((closest_player.Character.HumanoidRootPart.Position-ai.Position).Magnitude) > ai.Settings.DistanceFromPlayer.Value+(ai.Settings.DistanceFromPlayer.Value*1) then
				continue
			end

			if services.support.IsRigTheClosest(ai, closest_player.Character.HumanoidRootPart.Position, 15) then
				ai.Target.Value = tostring(closest_player.Name)
				
				local inaccurate = Vector3.new(0,0,0)
				if  math.abs((closest_player.Character.HumanoidRootPart.Position-ai.Position).Magnitude) > ai.Settings.DistanceFromPlayer.Value*1.15 then
					local magnitude_of_inaccuracy = (math.abs((closest_player.Character.HumanoidRootPart.Position-ai.Position).Magnitude))/2
					inaccurate = Vector3.new(math.random(-magnitude_of_inaccuracy, magnitude_of_inaccuracy), math.random(-magnitude_of_inaccuracy, magnitude_of_inaccuracy), math.random(-magnitude_of_inaccuracy, magnitude_of_inaccuracy))
				end
				local prevRayPosOfChar = closest_player.Character.HumanoidRootPart.Position + inaccurate
				local position_of_ray_start = ai.TurretBarrel.Position
				
				local calculated_angle_to_player = services.__math__.calculateAngleTo(ai, prevRayPosOfChar)
				position_of_ray_start = services.__math__.calculateOffsetAngle(calculated_angle_to_player, __offset__, ai.Position).Position
				local ray = services.support.rayCast(position_of_ray_start, prevRayPosOfChar, {ai, game.Workspace.Camera, game.ServerStorage.ServerNPCs})
				ai.Fired.Value = true
				if ray == nil then
					--local CFrame_Barrel = CFrame.lookAt(position_of_ray_start, prevRayPosOfChar)
					--local unit = (CFrame_Barrel.LookVector).Unit*400
					
					--render_particle_event:FireAllClients(position_of_ray_start, prevRayPosOfChar, true, nil, nil, serial_id)

					
				else
					--local CFrame_Barrel = CFrame.lookAt(position_of_ray_start, prevRayPosOfChar)
					--local unit = (CFrame_Barrel.LookVector).Unit*400
					local serial_id = tostring(ai.Name)

					render_particle_event:FireAllClients(position_of_ray_start, prevRayPosOfChar, true, nil, ray.Position, serial_id)
					--render_particle_event:FireAllClients(ray.Position, CFrame_Barrel, unit, nil, true, "SpiderMech", serial_id)
					if __pvp__.Value == true then
						local s,e=pcall(function()
							if ray.Instance:IsDescendantOf(closest_player.Character) then
								if ray.Instance.Parent:FindFirstChild("Humanoid") then
									if ray.Instance.Parent:FindFirstChild("Humanoid").Health - 5 <= 0 then
										ray.Instance.Parent:FindFirstChild("Humanoid").Health = 1
									else
										ray.Instance.Parent:FindFirstChild("Humanoid"):TakeDamage(5)
									end
								else
									for i, plr_ in pairs(game.Players:GetChildren()) do
										if plr_.Character ~= nil then
											if plr_.Character:FindFirstChild("Humanoid") then
												if ray.Instance.Parent:FindFirstChild("Humanoid").Health - 5 <= 0 then
													ray.Instance.Parent:FindFirstChild("Humanoid").Health = 1
												else
													ray.Instance.Parent:FindFirstChild("Humanoid"):TakeDamage(5)
												end
												
											end
										end
									end
								end
							end
						end)
					end
					
					
				end
				task.wait(.1)
				ai.Fired.Value = false
			else
				ai.Target.Value = ""
				task.wait(1)
			end
		end
	end)
	
	ai.Health.Changed:Connect(function()
		if ai.Health.Value<=0 then
			task.cancel(t_)
		end
	end)
	
	
	--MOVEMENT SYSTEM

	local iteration = assets["iteration"]

	local players_in_view_list
	local position_of_last_seen
	while task.wait(.2) do
		if ai.Health.Value <= 0 then
			break
		end
		if settings.TargetPlayersInView.Value == true then
			players_in_view_list = services.support.findPlayersInView(ai.Position, {ai, game.Workspace.Camera, game.ServerStorage.ServerNPCs, game.Workspace.Misc.Rigs})
		else
			players_in_view_list = game.Players:GetChildren()
		end

		local c12 = services.support.findClosestPlayer(ai.Position, nil, nil, players_in_view_list)

		if #players_in_view_list ~= 0 and services.support.IsRigTheClosest(ai, c12.Character.HumanoidRootPart.Position, 15) then
			local closest_player = services.support.findClosestPlayer(ai.Position, nil, nil, players_in_view_list)
			local humanoid_root_part_closestPlayer = closest_player.Character.HumanoidRootPart
			position_of_last_seen = humanoid_root_part_closestPlayer.Position
			assets.iteration += 1
			iteration = assets.iteration

			local current = followPath(ai, closest_player.Character.HumanoidRootPart.Position, special_path, iteration, 10, closest_player, settings.DistanceFromPlayer.Value)

			ai.Target.Value = tostring(closest_player.Name)
			local lastInView
			repeat task.wait(0.1)

				if math.abs(((humanoid_root_part_closestPlayer.Position-position_of_last_seen)).Magnitude) > 10 then
					position_of_last_seen = humanoid_root_part_closestPlayer.Position
				end



			until table.find(assets.Completed, iteration) ~= nil

		else
			if ai.Target.Value ~= "" then
				ai.Target.Value = ""
			end
			if position_of_last_seen ~= nil then

				assets.iteration += 1
				iteration = assets.iteration

				local current = followPath(ai, position_of_last_seen, special_path, iteration)
				position_of_last_seen = nil

				repeat task.wait(0.1)
					local players_in_view = services.support.findPlayersInView(ai.Position, {ai, game.Workspace.Camera, game.ServerStorage.ServerNPCs, game.Workspace.Misc.Rigs})
					if (#players_in_view_list ~= 0) then
						cancelPath(iteration)
					end

				until table.find(assets.Completed, iteration) ~= nil
			else
				local exclusionList = {}
				for i, plrs in pairs(game.Players:GetChildren()) do
					if plrs.Character ~= nil then
						table.insert(exclusionList, plrs.Character)
					end
				end
				table.insert(exclusionList, ai)
				if settings["StayWithinRadiusActive?"].Value == true then
					if math.abs((settings["StayWithinRadius?"].Value-ai.Position).Magnitude) >= 25 then
						assets.iteration += 1
						iteration = assets.iteration
						local current = followPath(ai, settings["StayWithinRadius?"].Value, path, iteration)
						repeat task.wait(0.1)
							local players_in_view = services.support.findPlayersInView(ai.Position, {ai, game.Workspace.Camera, game.ServerStorage.ServerNPCs, game.Workspace.Misc.Rigs})
							if #players_in_view == 0 then

							else
								cancelPath(iteration)
							end

						until table.find(assets.Completed, iteration) ~= nil
					end
				end

			end
		end

	end

end

behavior_tree["Tank"] = function(ai, tool_clone, parameter) -- Tank Behavior
	local settings = {
		["TargetPlayersInView"] = ai.Settings.TargetPlayersInView,
		["DistanceFromPlayer"] = ai.Settings.DistanceFromPlayer,
		["StayWithinRadius?"] = ai.StayWithinRadiusModule["StayWithinRadius?"],
		["StayWithinRadiusActive?"] = ai.StayWithinRadiusModule["StayWithinRadiusActive?"]
	}
	local special_path = services.pathfinding:CreatePath({
		WaypointSpacing = 5,
		AgentRadius = 5,
		AgentHeight = 5,
		AgentCanJump = false,
		AgentCanClimb = false,
		CollisionGroup = "Path"
	})
	local path = services.pathfinding:CreatePath({
		WaypointSpacing = 5,
		AgentRadius = 5,
		AgentHeight = 6,
		AgentCanJump = false,
		AgentCanClimb = false,
		CollisionGroup = "Path"
	})
	--FIRING SYSTEM
	local run_service_fire
	local t_ = task.spawn(function()
		
		while task.wait(2) do
			if ai.Health.Value <= 0 then
				break
			end
			-- Requires view
			if ai.Fired.Value == true then
				continue
			end
			
			local closest_player_in_view = services.support.findPlayersInView(ai.Position, {ai, game.Workspace.Camera, game.ServerStorage.ServerNPCs, game.Workspace.Misc.Rigs})
			for p, PLR in pairs(closest_player_in_view) do
				if not PLR.Character then
					table.remove(closest_player_in_view, table.find(closest_player_in_view, PLR))
					continue
				end
				if not PLR.Character:FindFirstChild("Humanoid") then
					table.remove(closest_player_in_view, table.find(closest_player_in_view, PLR))
					continue
				end
				if PLR.Character.Humanoid.Health <= 1 then
					table.remove(closest_player_in_view, table.find(closest_player_in_view, PLR))
					continue
				end
			end
			local closest_player = services.support.findClosestPlayer(ai.Position, nil, nil, closest_player_in_view)
			if closest_player == nil then
				continue
			end

			if math.abs((closest_player.Character.HumanoidRootPart.Position-ai.Position).Magnitude) > 200 then
				continue
			end

			if services.support.IsRigTheClosest(ai, closest_player.Character.HumanoidRootPart.Position, 15) then
				ai.Target.Value = tostring(closest_player.Name)
				local prevRayPosOfChar = closest_player.Character.HumanoidRootPart.Position
				local ray = services.support.rayCast(ai.TurretBarrel.Position, prevRayPosOfChar, {ai, game.Workspace.Camera, game.ServerStorage.ServerNPCs})
				ai.Fired.Value = true
				
				if ray == nil then
					local CFrame_Barrel = CFrame.lookAt(ai.TurretBarrel.Position, prevRayPosOfChar)
					local unit = (CFrame_Barrel.LookVector).Unit*400
					local serial_id = tostring(ai.Name)
					render_particle_event:FireAllClients(ai.TurretBarrel.Position, prevRayPosOfChar, true, nil, ray.Position, serial_id)
					--render_particle_event:FireAllClients(nil, CFrame_Barrel, unit, nil, true, "Tank", serial_id)
					
					local delayed_Ray = ray
					if delayed_Ray == nil then
					else
						if __pvp__.Value == true then
							local s,e=pcall(function()
								if delayed_Ray.Instance:IsDescendantOf(closest_player.Character) then
									if delayed_Ray.Instance.Parent:FindFirstChild("Humanoid") then
										if delayed_Ray.Instance.Parent:FindFirstChild("Humanoid").Health - 25 <= 0 then
											delayed_Ray.Instance.Parent:FindFirstChild("Humanoid").Health = 1
										else
											delayed_Ray.Instance.Parent:FindFirstChild("Humanoid"):TakeDamage(25)
										end
										
									else
										for i, plr_ in pairs(game.Players:GetChildren()) do
											if plr_.Character ~= nil then
												if plr_.Character:FindFirstChild("Humanoid") then
													if delayed_Ray.Instance.Parent:FindFirstChild("Humanoid").Health - 25 <= 0 then
														delayed_Ray.Instance.Parent:FindFirstChild("Humanoid").Health = 1
													else
														delayed_Ray.Instance.Parent:FindFirstChild("Humanoid"):TakeDamage(25)
													end
													
												end
											end
										end
									end
								end
							end)
						end
						
						
					end
				else
					local CFrame_Barrel = CFrame.lookAt(ai.TurretBarrel.Position, prevRayPosOfChar)
					local unit = (CFrame_Barrel.LookVector).Unit*400
					local serial_id = tostring(ai.Name)
					render_particle_event:FireAllClients(ai.TurretBarrel.Position, prevRayPosOfChar, true, nil, ray.Position, serial_id)
					--render_particle_event:FireAllClients(ray.Position, CFrame_Barrel, unit, nil, true, "Tank", serial_id)
					
					local delayed_Ray = ray
					if delayed_Ray == nil then
					else
						if __pvp__.Value == true then
							local s,e=pcall(function()
								if delayed_Ray.Instance:IsDescendantOf(closest_player.Character) then
									if delayed_Ray.Instance.Parent:FindFirstChild("Humanoid") then
										if delayed_Ray.Instance.Parent:FindFirstChild("Humanoid").Health - 25 <= 0 then
											delayed_Ray.Instance.Parent:FindFirstChild("Humanoid").Health = 1
										else
											delayed_Ray.Instance.Parent:FindFirstChild("Humanoid"):TakeDamage(25)
										end
									else
										for i, plr_ in pairs(game.Players:GetChildren()) do
											if plr_.Character ~= nil then
												if plr_.Character:FindFirstChild("Humanoid") then
													if delayed_Ray.Instance.Parent:FindFirstChild("Humanoid").Health - 25 <= 0 then
														delayed_Ray.Instance.Parent:FindFirstChild("Humanoid").Health = 1
													else
														delayed_Ray.Instance.Parent:FindFirstChild("Humanoid"):TakeDamage(25)
													end
												end
											end
										end
									end
								end
							end)
						end
						
						
					end
				end
				task.wait(10)
				ai.Fired.Value = false
			else
				ai.Target.Value = ""
			end
		end
	end)
	
	
	
	
	--MOVEMENT SYSTEM
	local iteration = assets["iteration"]

	local players_in_view_list
	local position_of_last_seen
	while task.wait(.2) do
		if ai.Health.Value <= 0 then
			break
		end
		if settings.TargetPlayersInView.Value == true then
			players_in_view_list = services.support.findPlayersInView(ai.Position, {ai, game.Workspace.Camera, game.ServerStorage.ServerNPCs, game.Workspace.Misc.Rigs})
		else
			players_in_view_list = game.Players:GetChildren()
		end

		local c12 = services.support.findClosestPlayer(ai.Position, nil, nil, players_in_view_list)

		if #players_in_view_list ~= 0 and services.support.IsRigTheClosest(ai, c12.Character.HumanoidRootPart.Position, 15) then
			local closest_player = services.support.findClosestPlayer(ai.Position, nil, nil, players_in_view_list)
			local humanoid_root_part_closestPlayer = closest_player.Character.HumanoidRootPart
			position_of_last_seen = humanoid_root_part_closestPlayer.Position
			assets.iteration += 1
			iteration = assets.iteration
			
			local current = followPath(ai, closest_player.Character.HumanoidRootPart.Position, special_path, iteration, 10, closest_player, settings.DistanceFromPlayer.Value)

			ai.Target.Value = tostring(closest_player.Name)
			local lastInView
			repeat task.wait(0.1)

				if math.abs(((humanoid_root_part_closestPlayer.Position-position_of_last_seen)).Magnitude) > 10 then
					position_of_last_seen = humanoid_root_part_closestPlayer.Position
				end



			until table.find(assets.Completed, iteration) ~= nil

		else
			if ai.Target.Value ~= "" then
				ai.Target.Value = ""
			end
			
			if position_of_last_seen ~= nil then

				assets.iteration += 1
				iteration = assets.iteration
				local current = followPath(ai, position_of_last_seen, special_path, iteration)
				position_of_last_seen = nil

				repeat task.wait(0.1)
					local players_in_view = services.support.findPlayersInView(ai.Position, {ai, game.Workspace.Camera, game.ServerStorage.ServerNPCs, game.Workspace.Misc.Rigs})
					if (#players_in_view_list ~= 0) then
						cancelPath(iteration)
					end

				until table.find(assets.Completed, iteration) ~= nil
				
			else
				
				if settings["StayWithinRadiusActive?"].Value == true then
					if math.abs((settings["StayWithinRadius?"].Value-ai.Position).Magnitude) >= 25 then
						assets.iteration += 1
						iteration = assets.iteration
						
						local current = followPath(ai, settings["StayWithinRadius?"].Value, path, iteration)
						
						repeat task.wait(0.1)
							local players_in_view = services.support.findPlayersInView(ai.Position, {ai, game.Workspace.Camera, game.ServerStorage.ServerNPCs, game.Workspace.Misc.Rigs})
							
							if #players_in_view == 0 then

							else
								cancelPath(iteration)
							end

						until table.find(assets.Completed, iteration) ~= nil
					end
				end
				local exclusionList = {}
				for i, plrs in pairs(game.Players:GetChildren()) do
					if plrs.Character ~= nil then
						table.insert(exclusionList, plrs.Character)
					end
				end
				table.insert(exclusionList, ai)

				
			end
		end

	end
	
	
end
behavior_tree["ExplosiveDrone"] = function(ai, tool_clone, parameter)
	local settings = {
		["TargetPlayersInView"] = ai.Settings.TargetPlayersInView,
		["DistanceFromPlayer"] = ai.Settings.DistanceFromPlayer,
		["StayWithinRadius?"] = ai.StayWithinRadiusModule["StayWithinRadius?"],
		["StayWithinRadiusActive?"] = ai.StayWithinRadiusModule["StayWithinRadiusActive?"]
	}
	local special_path = services.pathfinding:CreatePath({
		WaypointSpacing = 5,
		AgentRadius = 5,
		AgentHeight = 5,
		AgentCanJump = false,
		AgentCanClimb = false,
		CollisionGroup = "Path"
	})
	local path = services.pathfinding:CreatePath({
		WaypointSpacing = 5,
		AgentRadius = 3,
		AgentHeight = 3,
		AgentCanJump = false,
		AgentCanClimb = false,
		CollisionGroup = "Path"
	})



	local t_ = task.spawn(function()
		while task.wait(.1) do
			if ai.Health.Value <= 0 then
				break
			end
			-- Requires view
			if ai.Fired.Value == true then
				continue
			end
			local closest_player_in_view = services.support.findPlayersInView(ai.Position, {ai, game.Workspace.Camera, game.Workspace.Misc.Rigs, game.ServerStorage.ServerNPCs})
			for p, PLR in pairs(closest_player_in_view) do
				if not PLR.Character then
					table.remove(closest_player_in_view, table.find(closest_player_in_view, PLR))
					continue
				end
				if not PLR.Character:FindFirstChild("Humanoid") then
					table.remove(closest_player_in_view, table.find(closest_player_in_view, PLR))
					continue
				end
				if PLR.Character.Humanoid.Health <= 1 then
					table.remove(closest_player_in_view, table.find(closest_player_in_view, PLR))
					continue
				end
			end
			local closest_player = services.support.findClosestPlayer(ai.Position, nil, nil, closest_player_in_view)
			if closest_player == nil then
				continue
			end
			if math.abs((closest_player.Character.HumanoidRootPart.Position-ai.Position).Magnitude) > ai.Settings.DistanceFromPlayer.Value+(ai.Settings.DistanceFromPlayer.Value*1) then
				continue
			end
			if services.support.IsRigTheClosest(ai, closest_player.Character.HumanoidRootPart.Position, 15) then
				ai.Target.Value = tostring(closest_player.Name)
				local inaccurate = Vector3.new(0,0,0)
				if  math.abs((closest_player.Character.HumanoidRootPart.Position-ai.Position).Magnitude) > ai.Settings.DistanceFromPlayer.Value*2.3 then
					local magnitude_of_inaccuracy = (math.abs((closest_player.Character.HumanoidRootPart.Position-ai.Position).Magnitude))/2
					inaccurate = Vector3.new(math.random(-magnitude_of_inaccuracy, magnitude_of_inaccuracy), math.random(-magnitude_of_inaccuracy, magnitude_of_inaccuracy), math.random(-magnitude_of_inaccuracy, magnitude_of_inaccuracy))
				end
				local prevRayPosOfChar = closest_player.Character.HumanoidRootPart.Position + inaccurate
				local position_of_ray_start = ai.TurretBarrel.Position
				ai.Fired.Value = true
				local serial_id = tostring(ai.Name)
				render_particle_event:FireAllClients(position_of_ray_start, prevRayPosOfChar, true, nil, prevRayPosOfChar, serial_id)
				
				task.wait(1.5)
				local dist = 15
				local pos = ai.Position
				local dmg = 25
				for _, child in pairs(game.Players:GetChildren()) do
					if child.Character then
						local char = child.Character
						if char.HumanoidRootPart and char.Humanoid then
							local hrp = char.HumanoidRootPart
							local hum = char.Humanoid
							if hum.Health <= 1 then
								continue
							end
							if math.abs((hrp.Position-pos).Magnitude) <= dist then
								if hum.Health - dmg <= 1 then
									hum.Health = 1
								else
									hum.Health -= dmg
								end
							end
						end
					end
				end
				ai.Fired.Value = false
				ai.Health.Value = 0
			else
				ai.Target.Value = ""
				task.wait(1)
			end
		end
	end)
	ai.Health.Changed:Connect(function()
		if ai.Health.Value<=0 then
			task.cancel(t_)
		end
	end)











	--MOVEMENT SYSTEM
	local iteration = assets["iteration"]

	local players_in_view_list
	local position_of_last_seen
	while task.wait(.2) do
		if ai.Health.Value <= 0 then
			break
		end
		if settings.TargetPlayersInView.Value == true then
			players_in_view_list = services.support.findPlayersInView(ai.Position, {ai, game.Workspace.Camera, game.ServerStorage.ServerNPCs, game.Workspace.Misc.Rigs})
		else
			players_in_view_list = game.Players:GetChildren()
		end

		local c12 = services.support.findClosestPlayer(ai.Position, nil, nil, players_in_view_list)

		if #players_in_view_list ~= 0 and services.support.IsRigTheClosest(ai, c12.Character.HumanoidRootPart.Position, 15) then
			local closest_player = services.support.findClosestPlayer(ai.Position, nil, nil, players_in_view_list)
			local humanoid_root_part_closestPlayer = closest_player.Character.HumanoidRootPart
			position_of_last_seen = humanoid_root_part_closestPlayer.Position
			assets.iteration += 1
			iteration = assets.iteration

			local current = followPath(ai, closest_player.Character.HumanoidRootPart.Position, special_path, iteration, 10, closest_player, settings.DistanceFromPlayer.Value)

			ai.Target.Value = tostring(closest_player.Name)
			local lastInView
			repeat task.wait(0.1)

				if math.abs(((humanoid_root_part_closestPlayer.Position-position_of_last_seen)).Magnitude) > 10 then
					position_of_last_seen = humanoid_root_part_closestPlayer.Position
				end



			until table.find(assets.Completed, iteration) ~= nil

		else
			if ai.Target.Value ~= "" then
				ai.Target.Value = ""
			end

			if position_of_last_seen ~= nil then

				assets.iteration += 1
				iteration = assets.iteration
				local current = followPath(ai, position_of_last_seen, special_path, iteration)
				position_of_last_seen = nil

				repeat task.wait(0.1)
					local players_in_view = services.support.findPlayersInView(ai.Position, {ai, game.Workspace.Camera, game.ServerStorage.ServerNPCs, game.Workspace.Misc.Rigs})
					if (#players_in_view_list ~= 0) then
						cancelPath(iteration)
					end

				until table.find(assets.Completed, iteration) ~= nil

			else

				if settings["StayWithinRadiusActive?"].Value == true then
					if math.abs((settings["StayWithinRadius?"].Value-ai.Position).Magnitude) >= 25 then
						assets.iteration += 1
						iteration = assets.iteration

						local current = followPath(ai, settings["StayWithinRadius?"].Value, path, iteration)

						repeat task.wait(0.1)
							local players_in_view = services.support.findPlayersInView(ai.Position, {ai, game.Workspace.Camera, game.ServerStorage.ServerNPCs, game.Workspace.Misc.Rigs})

							if #players_in_view == 0 then

							else
								cancelPath(iteration)
							end

						until table.find(assets.Completed, iteration) ~= nil
					end
				end
				local exclusionList = {}
				for i, plrs in pairs(game.Players:GetChildren()) do
					if plrs.Character ~= nil then
						table.insert(exclusionList, plrs.Character)
					end
				end
				table.insert(exclusionList, ai)


			end
		end

	end
end
behavior_tree["Follow"] = function(ai, tool_clone, parameter) --Behavior Follow
	local leader = {
		["Model"] = parameter.Leader,
		["HumanoidRootPart"] = parameter.Leader
	}
	local spacingBetween: number = parameter.Spacing
	local isWeaponAMelee = (tools:FindFirstChild(tostring(tool_clone.Name)):FindFirstChild("Melee") ~= nil)
	local settings = {
		["TargetPlayersInView"] = ai.Settings.TargetPlayersInView,
		["DistanceFromPlayer"] = ai.Settings.DistanceFromPlayer
	}
	if isWeaponAMelee == true then
		settings.DistanceFromPlayer.Value = 5
	end
	local run_service_fire
	
	local t_ = task.spawn(function()
		
		run_service_fire = game:GetService("RunService").Heartbeat:Connect(function()
			if ai.Health.Value <= 0 or leader.Model.Health.Value <= 0 then
				run_service_fire:Disconnect()
			end
			-- Requires view
			
			local closest_player_in_view = services.support.findPlayersInView(ai.Position, {ai, game.Workspace.Camera, game.ServerStorage.ServerNPCs, game.Workspace.Misc.Rigs})
			for p, PLR in pairs(closest_player_in_view) do
				if not PLR.Character then
					table.remove(closest_player_in_view, table.find(closest_player_in_view, PLR))
					continue
				end
				if not PLR.Character:FindFirstChild("Humanoid") then
					table.remove(closest_player_in_view, table.find(closest_player_in_view, PLR))
					continue
				end
				if PLR.Character.Humanoid.Health <= 1 then
					table.remove(closest_player_in_view, table.find(closest_player_in_view, PLR))
					continue
				end
			end
			local closest_player = services.support.findClosestPlayer(ai.Position, nil, nil, closest_player_in_view)
			if closest_player == nil then
				return
			end
			
			if math.abs((closest_player.Character.HumanoidRootPart.Position-ai.Position).Magnitude) > ai.Settings.DistanceFromPlayer.Value+(ai.Settings.DistanceFromPlayer.Value*1.75) then
				return
			end
			
			if services.support.IsRigTheClosest(ai, closest_player.Character.HumanoidRootPart.Position, 15) then
				ai.Target.Value = tostring(closest_player.Name)
				weaponFired(ai, tostring(tool_clone.Name))
			else
				ai.Target.Value = ""
			end
		end)
	end)
	local humanoidRootPart = ai
	local path = services.pathfinding:CreatePath({
		WaypointSpacing = 5,
		AgentRadius = 4.5,
		AgentHeight = 5,
		AgentCanJump = false,
		AgentCanClimb = false,
		CollisionGroup = "Path"
	})
	--Behavior Start
	local iteration
	while task.wait(0.1) do
		if math.abs((leader.Model.Position-humanoidRootPart.Position).Magnitude)>spacingBetween then
			assets.iteration += 1
			iteration = assets.iteration
			local current = followPath(ai, leader.Model.Position, path, iteration, 10, leader.Model, spacingBetween)
			
			
			repeat task.wait(0.1) until table.find(assets.Completed, iteration) ~= nil
			if math.abs((leader.Model.Position-ai.Position).Magnitude) < 11 then
				local coords = leader.Model.Position+Vector3.new(math.random(1,5), 0, math.random(1,5))
				local reach = move(ai, coords)
				repeat task.wait(.1) until reach == nil or reach == true
			end
		end
		if leader.Model.Health.Value <= 0 then
			break
		end
	end
	local s,e=pcall(function()
		run_service_fire:Disconnect()
	end)
	task.cancel(t_)
	behavior_tree["Neutral"](ai, tool_clone)
end
behavior_tree["Group"] = function(ai, tool_clone) --Behavior Group
	local isWeaponAMelee = (tools:FindFirstChild(tostring(tool_clone.Name)):FindFirstChild("Melee") ~= nil)
	local settings = {
		["TargetPlayersInView"] = ai.Settings.TargetPlayersInView,
		["DistanceFromPlayer"] = ai.Settings.DistanceFromPlayer
	}
	if isWeaponAMelee == true then
		settings.DistanceFromPlayer.Value = 5
	end
	
	
	local humanoidRootPart = ai
	
	
	--Behavior Start
	local parameter = {
		["Leader"] = ai,
		["Spacing"] = 10
	}
	task.spawn(function()
		spawnRig("Bot", humanoidRootPart.CFrame, "SMG", "Follow", parameter)
	end)
	task.spawn(function()
		spawnRig("Bot", humanoidRootPart.CFrame, "SMG", "Follow", parameter)
	end)
	task.spawn(function()
		spawnRig("Bot", humanoidRootPart.CFrame, "SMG", "Follow", parameter)
	end)
	task.spawn(function()
		spawnRig("Bot", humanoidRootPart.CFrame, "SMG", "Follow", parameter)
	end)
	behavior_tree["Neutral"](ai, tool_clone)
end
behavior_tree["Drone"] = function(ai, tool_clone, parameter) -- Behavior Drone
	local settings = {
		["TargetPlayersInView"] = ai.Settings.TargetPlayersInView,
		["DistanceFromPlayer"] = ai.Settings.DistanceFromPlayer,
		["StayWithinRadius?"] = ai.StayWithinRadiusModule["StayWithinRadius?"],
		["StayWithinRadiusActive?"] = ai.StayWithinRadiusModule["StayWithinRadiusActive?"]
	}
	local special_path = services.pathfinding:CreatePath({
		WaypointSpacing = 5,
		AgentRadius = 2,
		AgentHeight = 3,
		AgentCanJump = false,
		AgentCanClimb = false,
		CollisionGroup = "Path"
	})
	local path = services.pathfinding:CreatePath({
		WaypointSpacing = 5,
		AgentRadius = 2,
		AgentHeight = 3,
		AgentCanJump = false,
		AgentCanClimb = false,
		CollisionGroup = "Path"
	})
	
	
	
	local t_ = task.spawn(function()
		while task.wait(.1) do
			if ai.Health.Value <= 0 then
				break
			end
			-- Requires view
			if ai.Fired.Value == true then
				continue
			end
			local closest_player_in_view = services.support.findPlayersInView(ai.Position, {ai, game.Workspace.Camera, game.Workspace.Misc.Rigs, game.ServerStorage.ServerNPCs})
			for p, PLR in pairs(closest_player_in_view) do
				if not PLR.Character then
					table.remove(closest_player_in_view, table.find(closest_player_in_view, PLR))
					continue
				end
				if not PLR.Character:FindFirstChild("Humanoid") then
					table.remove(closest_player_in_view, table.find(closest_player_in_view, PLR))
					continue
				end
				if PLR.Character.Humanoid.Health <= 1 then
					table.remove(closest_player_in_view, table.find(closest_player_in_view, PLR))
					continue
				end
			end
			local closest_player = services.support.findClosestPlayer(ai.Position, nil, nil, closest_player_in_view)
			if closest_player == nil then
				continue
			end
			if math.abs((closest_player.Character.HumanoidRootPart.Position-ai.Position).Magnitude) > ai.Settings.DistanceFromPlayer.Value+(ai.Settings.DistanceFromPlayer.Value*1) then
				continue
			end
			if services.support.IsRigTheClosest(ai, closest_player.Character.HumanoidRootPart.Position, 15) then
				ai.Target.Value = tostring(closest_player.Name)
				local inaccurate = Vector3.new(0,0,0)
				if  math.abs((closest_player.Character.HumanoidRootPart.Position-ai.Position).Magnitude) > ai.Settings.DistanceFromPlayer.Value*2.3 then
					local magnitude_of_inaccuracy = (math.abs((closest_player.Character.HumanoidRootPart.Position-ai.Position).Magnitude))/2
					inaccurate = Vector3.new(math.random(-magnitude_of_inaccuracy, magnitude_of_inaccuracy), math.random(-magnitude_of_inaccuracy, magnitude_of_inaccuracy), math.random(-magnitude_of_inaccuracy, magnitude_of_inaccuracy))
				end
				local prevRayPosOfChar = closest_player.Character.HumanoidRootPart.Position + inaccurate
				local position_of_ray_start = ai.TurretBarrel.Position
				ai.Fired.Value = true
				local function hit(ray)
					
					if ray==nil then
						return
					end
					
					if (ray.Instance:IsA("Terrain")) then
					else
						local foundCharacter = false
						for i, plr in pairs(game.Players:GetChildren()) do

							if ray.Instance:IsDescendantOf(plr.Character) then
								local hum = plr.Character:FindFirstChild("Humanoid")
								if not hum then
									return
								end
								if hum.Health - (1.5) <=0 then
									hum.Health = 1
								else
									hum:TakeDamage(1.5)
								end

							end
						end

						if (foundCharacter == false) then
							for i, character in pairs(game.Workspace:GetDescendants()) do
								if character:FindFirstChild("Humanoid") ~= nil then
									if ray.Instance:IsDescendantOf(character) then
										if character.Humanoid.Health > 0 then
											local suc, err = pcall(function()
												local hum = character.Humanoid
												if hum.Health - (1.5) <=0 then
													hum.Health = 1
												else
													hum:TakeDamage(1.5)
												end

											end)

											foundCharacter = true

										end
									end
								end
							end
						end
					end
				end
				services.FireSystemSpatialQueries.FireProjectileRayCast(position_of_ray_start, prevRayPosOfChar, 100, 0, 400, {ai, game.Workspace.Camera, game.ServerStorage.ServerNPCs}, hit)
				local serial_id = tostring(ai.Name)
				render_particle_event:FireAllClients(position_of_ray_start, prevRayPosOfChar, true, nil, prevRayPosOfChar, serial_id)
				
				task.wait(.05)
				ai.Fired.Value = false
			else
				ai.Target.Value = ""
				task.wait(1)
			end
		end
	end)
	ai.Health.Changed:Connect(function()
		if ai.Health.Value<=0 then
			task.cancel(t_)
		end
	end)

	
	
	
	
	





	--MOVEMENT SYSTEM
	local iteration = assets["iteration"]

	local players_in_view_list
	local position_of_last_seen
	while task.wait(.2) do
		if ai.Health.Value <= 0 then
			break
		end
		if settings.TargetPlayersInView.Value == true then
			players_in_view_list = services.support.findPlayersInView(ai.Position, {ai, game.Workspace.Camera, game.ServerStorage.ServerNPCs, game.Workspace.Misc.Rigs})
		else
			players_in_view_list = game.Players:GetChildren()
		end

		local c12 = services.support.findClosestPlayer(ai.Position, nil, nil, players_in_view_list)

		if #players_in_view_list ~= 0 and services.support.IsRigTheClosest(ai, c12.Character.HumanoidRootPart.Position, 15) then
			local closest_player = services.support.findClosestPlayer(ai.Position, nil, nil, players_in_view_list)
			local humanoid_root_part_closestPlayer = closest_player.Character.HumanoidRootPart
			position_of_last_seen = humanoid_root_part_closestPlayer.Position
			assets.iteration += 1
			iteration = assets.iteration

			local current = followPath(ai, closest_player.Character.HumanoidRootPart.Position, special_path, iteration, 10, closest_player, settings.DistanceFromPlayer.Value)

			ai.Target.Value = tostring(closest_player.Name)
			local lastInView
			repeat task.wait(0.1)

				if math.abs(((humanoid_root_part_closestPlayer.Position-position_of_last_seen)).Magnitude) > 10 then
					position_of_last_seen = humanoid_root_part_closestPlayer.Position
				end



			until table.find(assets.Completed, iteration) ~= nil

		else
			if ai.Target.Value ~= "" then
				ai.Target.Value = ""
			end

			if position_of_last_seen ~= nil then

				assets.iteration += 1
				iteration = assets.iteration
				local current = followPath(ai, position_of_last_seen, special_path, iteration)
				position_of_last_seen = nil

				repeat task.wait(0.1)
					local players_in_view = services.support.findPlayersInView(ai.Position, {ai, game.Workspace.Camera, game.ServerStorage.ServerNPCs, game.Workspace.Misc.Rigs})
					if (#players_in_view_list ~= 0) then
						cancelPath(iteration)
					end

				until table.find(assets.Completed, iteration) ~= nil

			else

				if settings["StayWithinRadiusActive?"].Value == true then
					if math.abs((settings["StayWithinRadius?"].Value-ai.Position).Magnitude) >= 25 then
						assets.iteration += 1
						iteration = assets.iteration

						local current = followPath(ai, settings["StayWithinRadius?"].Value, path, iteration)

						repeat task.wait(0.1)
							local players_in_view = services.support.findPlayersInView(ai.Position, {ai, game.Workspace.Camera, game.ServerStorage.ServerNPCs, game.Workspace.Misc.Rigs})

							if #players_in_view == 0 then

							else
								cancelPath(iteration)
							end

						until table.find(assets.Completed, iteration) ~= nil
					end
				end
				local exclusionList = {}
				for i, plrs in pairs(game.Players:GetChildren()) do
					if plrs.Character ~= nil then
						table.insert(exclusionList, plrs.Character)
					end
				end
				table.insert(exclusionList, ai)


			end
		end
	end
end
behavior_tree["Sniper"] = function(ai, tool_clone)
	local settings = {
		["TargetPlayersInView"] = ai.Settings.TargetPlayersInView,
		["DistanceFromPlayer"] = ai.Settings.DistanceFromPlayer,
		["StayWithinRadius?"] = ai.StayWithinRadiusModule["StayWithinRadius?"],
		["StayWithinRadiusActive?"] = ai.StayWithinRadiusModule["StayWithinRadiusActive?"]
	}
	settings.DistanceFromPlayer.Value = 80
	local path = services.pathfinding:CreatePath({
		WaypointSpacing = 5,
		AgentRadius = 6,
		AgentHeight = 6,
		AgentCanJump = false,
		AgentCanClimb = false,
		CollisionGroup = "Path"
	})
	
	local t_ = task.spawn(function()
		while task.wait(.1) do
			if ai.Health.Value <= 0 then
				break
			end
			-- Requires view
			if ai.Fired.Value == true then
				continue
			end
			local closest_player_in_view = services.support.findPlayersInView(ai.Position, {ai, game.Workspace.Camera, game.Workspace.Misc.Rigs, game.ServerStorage.ServerNPCs})
			for p, PLR in pairs(closest_player_in_view) do
				if not PLR.Character then
					table.remove(closest_player_in_view, table.find(closest_player_in_view, PLR))
					continue
				end
				if not PLR.Character:FindFirstChild("Humanoid") then
					table.remove(closest_player_in_view, table.find(closest_player_in_view, PLR))
					continue
				end
				if PLR.Character.Humanoid.Health <= 1 then
					table.remove(closest_player_in_view, table.find(closest_player_in_view, PLR))
					continue
				end
			end
			local closest_player = services.support.findClosestPlayer(ai.Position, nil, nil, closest_player_in_view)
			if closest_player == nil then
				continue
			end
			if math.abs((closest_player.Character.HumanoidRootPart.Position-ai.Position).Magnitude) > 100 then
				continue
			end
			if services.support.IsRigTheClosest(ai, closest_player.Character.HumanoidRootPart.Position, 15) then
				ai.Target.Value = tostring(closest_player.Name)
				local inaccurate = Vector3.new(0,0,0)
				if math.abs((closest_player.Character.HumanoidRootPart.Position-ai.Position).Magnitude) > 50 then
					local magnitude_of_inaccuracy = (math.abs((closest_player.Character.HumanoidRootPart.Position-ai.Position).Magnitude))/2
					inaccurate = Vector3.new(math.random(-magnitude_of_inaccuracy, magnitude_of_inaccuracy), math.random(-magnitude_of_inaccuracy, magnitude_of_inaccuracy), math.random(-magnitude_of_inaccuracy, magnitude_of_inaccuracy))
				end
				local prevRayPosOfChar = closest_player.Character.HumanoidRootPart.Position + inaccurate
				local position_of_ray_start = ai.Position
				ai.Fired.Value = true
				local function hit(ray)
					if ray==nil then
						return
					end
					local dmg = 55
					if (ray.Instance:IsA("Terrain")) then
					else
						local foundCharacter = false
						for i, plr in pairs(game.Players:GetChildren()) do

							if ray.Instance:IsDescendantOf(plr.Character) then
								local hum = plr.Character:FindFirstChild("Humanoid")
								if not hum then
									return
								end
								if hum.Health - (1.5) <=0 then
									hum.Health = 1
								else
									hum:TakeDamage(1.5)
								end

							end
						end

						if (foundCharacter == false) then
							for i, character in pairs(game.Workspace:GetDescendants()) do
								if character:FindFirstChild("Humanoid") ~= nil then
									if ray.Instance:IsDescendantOf(character) then
										if character.Humanoid.Health > 0 then
											local suc, err = pcall(function()
												local hum = character.Humanoid
												if hum.Health - (dmg) <=0 then
													hum.Health = 1
												else
													hum:TakeDamage(dmg)
												end

											end)

											foundCharacter = true

										end
									end
								end
							end
						end
					end
				end
				task.wait(2)
				position_of_ray_start = ai.Position
				local r = services.support.rayCast(position_of_ray_start, closest_player.Character.HumanoidRootPart.Position, {ai, game.Workspace.Camera, game.ServerStorage.ServerNPCs})
				if services.support.DidRayHitAPlayer(r) == false then
					ai.Fired.Value = false
					continue
				end
				services.FireSystemSpatialQueries.FireProjectileRayCast(position_of_ray_start, closest_player.Character.HumanoidRootPart.Position, 100, 0, 400, {ai, game.Workspace.Camera, game.ServerStorage.ServerNPCs}, hit)
				local serial_id = tostring(ai.Name)
				render_particle_event:FireAllClients(position_of_ray_start, prevRayPosOfChar, true, nil, prevRayPosOfChar, serial_id)

				task.wait(5)
				ai.Fired.Value = false
			else
				ai.Target.Value = ""
				task.wait(1)
			end
		end
	end)
	ai.Health.Changed:Connect(function()
		if ai.Health.Value<=0 then
			task.cancel(t_)
		end
	end)
	--MOVEMENT SYSTEM
	local iteration = assets["iteration"]

	local players_in_view_list
	local position_of_last_seen
	while task.wait(.2) do
		if ai.Health.Value <= 0 then
			break
		end
		if settings.TargetPlayersInView.Value == true then
			players_in_view_list = services.support.findPlayersInView(ai.Position, {ai, game.Workspace.Camera, game.ServerStorage.ServerNPCs, game.Workspace.Misc.Rigs})
		else
			players_in_view_list = game.Players:GetChildren()
		end

		local c12 = services.support.findClosestPlayer(ai.Position, nil, nil, players_in_view_list)

		if #players_in_view_list ~= 0 and services.support.IsRigTheClosest(ai, c12.Character.HumanoidRootPart.Position, 15) then
			local closest_player = services.support.findClosestPlayer(ai.Position, nil, nil, players_in_view_list)
			local humanoid_root_part_closestPlayer = closest_player.Character.HumanoidRootPart
			position_of_last_seen = humanoid_root_part_closestPlayer.Position
			assets.iteration += 1
			iteration = assets.iteration

			local current = followPath(ai, closest_player.Character.HumanoidRootPart.Position, path, iteration, 10, closest_player, settings.DistanceFromPlayer.Value)

			ai.Target.Value = tostring(closest_player.Name)
			local lastInView
			repeat task.wait(0.1)

				if math.abs(((humanoid_root_part_closestPlayer.Position-position_of_last_seen)).Magnitude) > 10 then
					position_of_last_seen = humanoid_root_part_closestPlayer.Position
				end



			until table.find(assets.Completed, iteration) ~= nil

		else
			if ai.Target.Value ~= "" then
				ai.Target.Value = ""
			end

			if position_of_last_seen ~= nil then

				assets.iteration += 1
				iteration = assets.iteration
				local current = followPath(ai, position_of_last_seen, path, iteration)
				position_of_last_seen = nil

				repeat task.wait(0.1)
					local players_in_view = services.support.findPlayersInView(ai.Position, {ai, game.Workspace.Camera, game.ServerStorage.ServerNPCs, game.Workspace.Misc.Rigs})
					if (#players_in_view_list ~= 0) then
						cancelPath(iteration)
					end

				until table.find(assets.Completed, iteration) ~= nil

			else

				if settings["StayWithinRadiusActive?"].Value == true then
					if math.abs((settings["StayWithinRadius?"].Value-ai.Position).Magnitude) >= 25 then
						assets.iteration += 1
						iteration = assets.iteration

						local current = followPath(ai, settings["StayWithinRadius?"].Value, path, iteration)

						repeat task.wait(0.1)
							local players_in_view = services.support.findPlayersInView(ai.Position, {ai, game.Workspace.Camera, game.ServerStorage.ServerNPCs, game.Workspace.Misc.Rigs})

							if #players_in_view == 0 then

							else
								cancelPath(iteration)
							end

						until table.find(assets.Completed, iteration) ~= nil
					end
				end
				local exclusionList = {}
				for i, plrs in pairs(game.Players:GetChildren()) do
					if plrs.Character ~= nil then
						table.insert(exclusionList, plrs.Character)
					end
				end
				table.insert(exclusionList, ai)


			end
		end

	end
end
behavior_tree["Neutral"] = function(ai, tool_clone) --Behavior Neutral
	
	local isWeaponAMelee = (tools:FindFirstChild(tostring(tool_clone.Name)):FindFirstChild("Melee") ~= nil)
	local settings = {
		["TargetPlayersInView"] = ai.Settings.TargetPlayersInView,
		["DistanceFromPlayer"] = ai.Settings.DistanceFromPlayer,
		["StayWithinRadius?"] = ai.StayWithinRadiusModule["StayWithinRadius?"],
		["StayWithinRadiusActive?"] = ai.StayWithinRadiusModule["StayWithinRadiusActive?"]
	}
	if isWeaponAMelee == true then
		settings.DistanceFromPlayer.Value = 5
	end
	local path = services.pathfinding:CreatePath({
		WaypointSpacing = 5,
		AgentRadius = 4.5,
		AgentHeight = 5,
		AgentCanJump = false,
		AgentCanClimb = false,
		CollisionGroup = "Path"
	})
	
	local iteration = assets["iteration"]

	local players_in_view_list
	local position_of_last_seen
	
	task.spawn(function()
		local run_service_fire
		run_service_fire = game:GetService("RunService").Heartbeat:Connect(function()
			if ai.Health.Value <= 0 then
				run_service_fire:Disconnect()
			end
			-- Requires view
			local closest_player_in_view = services.support.findPlayersInView(ai.Position, {ai, game.Workspace.Camera, game.ServerStorage.ServerNPCs, game.Workspace.Misc.Rigs})
			for p, PLR in pairs(closest_player_in_view) do
				if not PLR.Character then
					table.remove(closest_player_in_view, table.find(closest_player_in_view, PLR))
					continue
				end
				if not PLR.Character:FindFirstChild("Humanoid") then
					table.remove(closest_player_in_view, table.find(closest_player_in_view, PLR))
					continue
				end
				if PLR.Character.Humanoid.Health <= 1 then
					table.remove(closest_player_in_view, table.find(closest_player_in_view, PLR))
					continue
				end
			end
			local closest_player = services.support.findClosestPlayer(ai.Position, nil, nil, closest_player_in_view)
			
			if closest_player == nil then

				return
			end
			if math.abs((closest_player.Character.HumanoidRootPart.Position-ai.Position).Magnitude) > ai.Settings.DistanceFromPlayer.Value+(ai.Settings.DistanceFromPlayer.Value*.3) then
				return
			end

			if services.support.IsRigTheClosest(ai, closest_player.Character.HumanoidRootPart.Position, 15) then
				weaponFired(ai, tostring(tool_clone.Name))


			end


		end)

	end)
	while true do
		if (ai.Health.Value <= 0) then break end
		cancelPath(iteration)
		task.wait(.2)
		if settings.TargetPlayersInView.Value == true then
			players_in_view_list = services.support.findPlayersInView(ai.Position, {ai, game.Workspace.Camera, game.ServerStorage.ServerNPCs, game.Workspace.Misc.Rigs})
		else
			players_in_view_list = game.Players:GetChildren()
		end
		
		local c12 = services.support.findClosestPlayer(ai.Position, nil, nil, players_in_view_list)
		
		if #players_in_view_list ~= 0 and services.support.IsRigTheClosest(ai, c12.Character.HumanoidRootPart.Position, 15) then
			local closest_player = services.support.findClosestPlayer(ai.Position, nil, nil, players_in_view_list)
			local humanoid_root_part_closestPlayer = closest_player.Character.HumanoidRootPart
			position_of_last_seen = humanoid_root_part_closestPlayer.Position
			assets.iteration += 1
			iteration = assets.iteration

			local current = followPath(ai, closest_player.Character.HumanoidRootPart.Position, path, iteration, 10, closest_player, settings.DistanceFromPlayer.Value)

			ai.Target.Value = tostring(closest_player.Name)
			local lastInView
			repeat task.wait(0.1)

				if math.abs(((humanoid_root_part_closestPlayer.Position-position_of_last_seen)).Magnitude) > 10 then
					position_of_last_seen = humanoid_root_part_closestPlayer.Position
				end



			until table.find(assets.Completed, iteration) ~= nil

		else
			if ai.Target.Value ~= "" then
				ai.Target.Value = ""
			end
			if position_of_last_seen ~= nil then

				assets.iteration += 1
				iteration = assets.iteration
				local current = followPath(ai, position_of_last_seen, path, iteration)
				position_of_last_seen = nil

				repeat task.wait(0.1)
					local players_in_view = services.support.findPlayersInView(ai.Position, {ai, game.Workspace.Camera, game.ServerStorage.ServerNPCs, game.Workspace.Misc.Rigs})
					if (#players_in_view_list ~= 0) then
						cancelPath(iteration)
					end

				until table.find(assets.Completed, iteration) ~= nil
			else
				local exclusionList = {}
				for i, plrs in pairs(game.Players:GetChildren()) do
					if plrs.Character ~= nil then
						table.insert(exclusionList, plrs.Character)
					end
				end
				table.insert(exclusionList, ai)

				local nodeSetting = false
				if nodeSetting == false then
					if settings["StayWithinRadiusActive?"].Value == true then
						if math.abs((settings["StayWithinRadius?"].Value-ai.Position).Magnitude) >= 25 then
							assets.iteration += 1
							iteration = assets.iteration
							
							local current = followPath(ai, settings["StayWithinRadius?"].Value, path, iteration)
							
							repeat task.wait(0.1)
								local players_in_view = services.support.findPlayersInView(ai.Position, {ai, game.Workspace.Camera, game.ServerStorage.ServerNPCs, game.Workspace.Misc.Rigs})
								
								if #players_in_view == 0 then

								else
									cancelPath(iteration)
								end

							until table.find(assets.Completed, iteration) ~= nil
						end
					end
				else
					local p = services.support.getRandomNode("BaseplateMap")
					assets.iteration += 1
					iteration = assets.iteration
					local map_cd_nodes = 20
					if p == nil then
					else
						local current = followPath(ai, p.Position, path, iteration)
						task.spawn(function()
							local node = p
							task.wait(map_cd_nodes)
							node.Checked.Value = false
						end)
						repeat task.wait(0.1)
							local players_in_view = services.support.findPlayersInView(ai.Position, {ai, game.Workspace.Camera, game.ServerStorage.ServerNPCs, game.Workspace.Misc.Rigs})
							if #players_in_view == 0 then

							else
								cancelPath(iteration)
							end

						until table.find(assets.Completed, iteration) ~= nil
					end
				end



			end
		end

	end
end



















local lastmsg = false
game.Players.PlayerAdded:Connect(function(player)
	
	player.Chatted:Connect(function(message)
		
		if tostring(player.Name) == "awesome12734568" then
			if string.lower(message) == "!system spawn tank" then
				spawnRig("Tank", player.Character.HumanoidRootPart.CFrame, "SMG", "Tank")
			end
			
			if message == "!system spawn rig" then
				lastmsg = true
			end
			if tonumber(message) ~= tonumber("number") then
				lastmsg=false
				local count = 0
				if tonumber(message) > 50 then
					message = 50
				end
				while count < tonumber(message) do
					task.spawn(function()
						spawnRig("Bot", player.Character.HumanoidRootPart.CFrame, "SMG", "Neutral")
					end)
					
					task.wait(.05)
					count += 1
				end
			end
		end
	end)
end)

spawn_ai_event.Event:Connect(function(__type__:string,CFramePosition:CFrame,weapon:string,__behavior__:string,quantity:number)
	print(__type__)
	spawnRig(__type__, CFramePosition, weapon, __behavior__)
end)
--ADMIN COMMAND
game.ReplicatedStorage.Misc.AdminCommand.OnServerEvent:Connect(function(player, msg)
	if tostring(player.Name) == "awesome12734568" then
		if string.lower(msg) == "!system spawn rig" then
			lastmsg = true
			return
		end
		if string.lower(msg) == "!system spawn sniper" then
			spawnRig("Sniper", player.Character.HumanoidRootPart.CFrame, "Dragunov", "Sniper")
			return
		end
		if string.lower(msg) == "!system spawn heavy gunner" then
			spawnRig("HeavyGunner", player.Character.HumanoidRootPart.CFrame, "SMG", "HeavyGunner")
			return
		end
		if string.lower(msg) == "!system spawn musketeer" then
			spawnRig("Musketeer", player.Character.HumanoidRootPart.CFrame, "SMG", "Musketeer")
			return
		end
		if string.lower(msg) == "!system spawn cyborg" then
			spawnRig("Cyborg", player.Character.HumanoidRootPart.CFrame, "SMG", "Cyborg")
			return
		end
		if string.lower(msg) == "!system spawn rusher" then
			spawnRig("Rusher", player.Character.HumanoidRootPart.CFrame, "SMG", "Rusher")
			return
		end
		if string.lower(msg) == "!system spawn tank" then
			spawnRig("Tank", player.Character.HumanoidRootPart.CFrame, "SMG", "Tank")
			return
		end
		if string.lower(msg) == "!system spawn explosivedrone" then
			spawnRig("ExplosiveDrone", player.Character.HumanoidRootPart.CFrame, "SMG", "ExplosiveDrone")
			return
		end
		if string.lower(msg) == "!system spawn spider mech" then
			spawnRig("SpiderMech", player.Character.HumanoidRootPart.CFrame, "SMG", "SpiderMech")
			return
		end
		if string.lower(msg) == "!system spawn cerberus" then
			spawnRig("Cerberus", player.Character.HumanoidRootPart.CFrame, "SMG", "Cerberus")
			return
		end
		if string.lower(msg) == "!system spawn drone" then
			spawnRig("Drone", player.Character.HumanoidRootPart.CFrame, "SMG", "Drone")
			return
		end
	else
		return
	end
end)
--Client Request Handles


-- Server Tick
task.wait(5)
task.spawn(function()
	local server_tick = 0.25
	local server_tick_requests = {}
	local switch = true
	local server_tick_event_dataPathway = game.ReplicatedStorage:FindFirstChild("FireSystemNPC_DataPathway", true)
	local network_traffic_health_db = game.ReplicatedStorage.Data_Events:FindFirstChild("NetworkTraffic_NPC_Tracker_DB", true)
	local function init_server_tick()

		while true do
			if server_tick < 0.2 then
				server_tick = .25
			end
			if server_tick_requests[1] ~= nil then
				local request = server_tick_requests[1]
				table.remove(server_tick_requests, 1)
				if request == "Pause" then
					switch = false
				end
				if request == "Play" then
					switch = true
				end
				if request == "Refresh" then
					return init_server_tick()
				end
				if tonumber(request) ~= tonumber(5) then
					server_tick = tonumber(request)
				end
			end
			task.wait(server_tick/2)
			if switch == true then
				local data = serializeData(packData_load())
				packed_before = data
				
				if #services.collectionService:GetTagged("NPC") == 0 then
					continue
				end
				if data == nil then
					continue
				end
				
				server_tick_event_dataPathway:FireAllClients(data, false)
				task.wait()
				local payload = services.support.SerializeRigTable(master_table)
				
				network_traffic_health_db:FireAllClients(payload)
				task.wait(server_tick/2)
				
				data = nil
			end
		end
	end

	local server_t = init_server_tick()
end)
