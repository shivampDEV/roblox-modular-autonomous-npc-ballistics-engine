local rig_folder = game.ServerStorage.Rigs
local tools = game.ServerStorage.Tools
local client_render_firesystem = game.ReplicatedStorage:FindFirstChild("FireSystem_Client_AI", true)
local bullet_whizz = game.ReplicatedStorage.Gun_Events:FindFirstChild("Bullet_Whizz", true)
local rigs = {
	["Bot"] = rig_folder.Rig
}
local assets = {
	["pathIDs"] = {},
	["Completed"] = {},
	["iteration"] = 0
}
local services = {
	["pathfinding"] = game:GetService("PathfindingService"),
	["support"] = require(script.Support),
	["runService"] = game:GetService("RunService")
}
local function followPath(ai:Model, destination:Vector3, path:Path, id: number, how_Far_Target_Can_Be_From_Last_WayPoint:number, target:Player, distanceFromPlayerToRig:number)
	
	local success, error = pcall(function()
		path:ComputeAsync(ai.PrimaryPart.Position, destination)
	end)
	
	if not success then
		table.insert(assets.Completed, id)
	end
	if target ~= nil then
		ai.Target.Value = tostring(target.Name)
	end

	local suc, err = pcall(function()
		if success and path.Status == Enum.PathStatus.Success then
			local waypoints = path:GetWaypoints()
			local nextWaypointIndex = -100
			local blockedConnection
			local reachedConnection
			blockedConnection = path.Blocked:Connect(function(blockedWaypointIndex)
				if (blockedWaypointIndex >= nextWaypointIndex) then
					blockedConnection:Disconnect()
					followPath(ai, target.Character.HumanoidRootPart.Position, path, id, how_Far_Target_Can_Be_From_Last_WayPoint, target, distanceFromPlayerToRig)
				end
			end)
			
			if not reachedConnection then
				reachedConnection = ai.Humanoid.MoveToFinished:Connect(function(reached)

					if reached and nextWaypointIndex < #waypoints then
						if distanceFromPlayerToRig ~= nil and target ~= nil then

							if math.abs((ai.HumanoidRootPart.Position - target.Character.HumanoidRootPart.Position).Magnitude) < (distanceFromPlayerToRig) then
								
								if (services.support.IsPlayerInView(target, ai.HumanoidRootPart.Position, {ai, game.Workspace.Rigs})) == true then
									reachedConnection:Disconnect()
									blockedConnection:Disconnect()

									table.insert(assets.Completed, id)
									return
								end
								
							end
						end
						if (table.find(assets.pathIDs, id) ~= nil) then
							reachedConnection:Disconnect()
							blockedConnection:Disconnect()
							table.insert(assets.Completed, id)
							return
							
						end
						nextWaypointIndex += 1
						if waypoints[nextWaypointIndex] == nil then
							reachedConnection:Disconnect()
							blockedConnection:Disconnect()
							table.insert(assets.Completed, id)
							return
						end
						if waypoints[nextWaypointIndex].Action == Enum.PathWaypointAction.Jump then
							ai.Humanoid.Jump = true
							ai.Humanoid:ChangeState(Enum.HumanoidStateType.Jumping)
						end
						ai.Humanoid:MoveTo(waypoints[nextWaypointIndex].Position)
					else
						reachedConnection:Disconnect()
						blockedConnection:Disconnect()
						table.insert(assets.Completed, id)
						return
						
					end
					if nextWaypointIndex >= #waypoints then
						reachedConnection:Disconnect()
						blockedConnection:Disconnect()
						table.insert(assets.Completed, id)
						return
						
					end
					if target ~= nil then
						if waypoints[#waypoints] == nil then
							reachedConnection:Disconnect()
							blockedConnection:Disconnect()
							table.insert(assets.Completed, id)
							return
						end
						if math.abs((waypoints[#waypoints].Position - target.Character.HumanoidRootPart.Position).Magnitude) > how_Far_Target_Can_Be_From_Last_WayPoint then

							reachedConnection:Disconnect()
							blockedConnection:Disconnect()
							if (services.support.IsPlayerInView(target, ai.HumanoidRootPart.Position, {ai, game.Workspace.Rigs})) == true then
								followPath(ai, target.Character.HumanoidRootPart.Position, path, id, how_Far_Target_Can_Be_From_Last_WayPoint, target, distanceFromPlayerToRig)
							else
								table.insert(assets.Completed, id)
								return
							end
							

						end
					end

				end)
			end
			if distanceFromPlayerToRig ~= nil and target ~= nil then

				if math.abs((ai.HumanoidRootPart.Position - target.Character.HumanoidRootPart.Position).Magnitude) < (distanceFromPlayerToRig) then
					if (services.support.IsPlayerInView(target, ai.HumanoidRootPart.Position, {ai, game.Workspace.Rigs})) == true then
						reachedConnection:Disconnect()
						blockedConnection:Disconnect()
						
						table.insert(assets.Completed, id)
						return
					end
					
					
					
				end
			end
			nextWaypointIndex = 2
			if(waypoints[nextWaypointIndex] == nil) then
				if waypoints[1] == nil then
					reachedConnection:Disconnect()
					blockedConnection:Disconnect()
					table.insert(assets.Completed, id)
					return
				end
				nextWaypointIndex = 1
			end
			ai.Humanoid:MoveTo(waypoints[nextWaypointIndex].Position)

		else
			table.insert(assets.Completed, id)
			
		end
	end)
	if not suc then
		table.insert(assets.Completed, id)
		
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

local function weaponFired(char, gun_name)
	local tool_clone = char:FindFirstChild(tostring(gun_name))
	local ai=char
	
	if ai.Target.Value == nil or ai.Target == "" then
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
		--local npcLook = ai.HumanoidRootPart.CFrame.LookVector
		--local direction_of_player = (target.Character.HumanoidRootPart.Position-ai.HumanoidRootPart.Position).Unit
		--local dot_product = npcLook:Dot(direction_of_player)

		--local hum_rootpart = target.Character["Right Arm"].Position - target.Character.HumanoidRootPart.CFrame.LookVector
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
		local s, e = pcall(function()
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
			ai.Torso["Left Shoulder"].C0 = CFrame.new(Vector3.new(-1, 0.5, 0))*CFrame.Angles(0, math.rad(-90), -calculated_angle)
			ai.Torso["Neck"].C0 = CFrame.new(Vector3.new(0, 1, 0))*CFrame.Angles((calculated_angle/3)+math.rad(90), math.rad(180), 0)

		end)
		if not s then
			warn(e)
		end

	end
	
	---------------------------------------------------
	
	local closest_player_in_view = services.support.findPlayersInView(ai.HumanoidRootPart.Position, {game.Workspace.Rigs})
	local closest_player = services.support.findClosestPlayer(ai.HumanoidRootPart.Position, nil, nil, closest_player_in_view)
	if closest_player == nil then
		return
	end
	if math.abs((closest_player.Character.HumanoidRootPart.Position-ai.HumanoidRootPart.Position).Magnitude) > ai.Settings.DistanceFromPlayer.Value+(ai.Settings.DistanceFromPlayer.Value*.3) then
		return
	end
	
	local barrel_lookvector = (tool_clone.Barrel.CFrame.LookVector).Unit

	local ray = services.support.rayCast(tool_clone.Barrel.Position, (barrel_lookvector*250)+tool_clone.Barrel.Position, {game.Workspace.Rigs})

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
		local CFrame_Barrel = gun.Barrel.CFrame
		local systemValues = gun:FindFirstChild("SystemValues")
		if (tostring(systemValues.Fired.Value) == "True") then
			return
		end
		if tonumber(systemValues.CurrentAmmo.Value) < 1 and not(systemValues.Reloading.Value == "Reloading") then
			systemValues.Reloading.Value = "True"
			
			if tonumber(systemValues.Mags.Value) < 1 then
				
			else
				systemValues.Reloading.Value = "Reloading"
				local anim = char.Humanoid.Animator:LoadAnimation(game.ServerStorage.Animations["Gun Animation"]:FindFirstChild(tostring(gun_name), true).Reload_Animation)
				anim.Priority = Enum.AnimationPriority.Action3
				anim:Play()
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
			systemValues.CurrentAmmo.Value = tostring(tonumber(systemValues.CurrentAmmo.Value) - 1)
			local a1 = game.ServerStorage.Animations["Gun Animation"]:WaitForChild(tostring(gun_name)):WaitForChild("Shooting_Animation")
			local animator = char.Humanoid.Animator
			if tostring(a1.AnimationId) == "" then
			else
				local animation = animator:LoadAnimation(a1)
				animation.Looped = false
				animation.Priority = Enum.AnimationPriority.Action3
				animation:Play()
			end

			
			local barrel = gun:FindFirstChild("Barrel", true)
			local chance = math.random(1, 90)
			if chance <= 30 then
				
			else
				if chance-60 < 0 then
					CFrame_Barrel = CFrame_Barrel*CFrame.Angles(math.rad(math.random(1,20)), math.rad(math.random(1,20)), math.rad(0))
				else
					CFrame_Barrel = CFrame_Barrel*CFrame.Angles(-math.rad(math.random(1,20)), -math.rad(math.random(1,20)), math.rad(0))
				end
			end
			
			local unit = (CFrame_Barrel.LookVector*400)+barrel.Position
			local ray
			if (__pvp__.Value == true) then
				ray = services.support.rayCast(barrel.Position, unit, {char, game.Workspace.Bullets, game.Workspace.Camera_Angles, game.Workspace.Rigs})
			else
				local player_table = {char, game.Workspace.Bullets, game.Workspace.Camera_Angles}
				for z, plrInstance in pairs(game.Players:GetChildren()) do
					if (plrInstance.Character ~= nil and tostring(plrInstance.Name) ~= tostring(char.Name)) then
						table.insert(player_table, plrInstance.Character)
					end

				end
				table.insert(player_table, game.Workspace.Maps)
				table.insert(player_table, game.Workspace.Rigs)
				ray = services.support.rayCast(barrel.Position, unit, player_table)
			end
			local target = game.Players:FindFirstChild(tostring(ai.Target.Value))
			
			
			if (ray == nil) then
				render_particle_event:FireAllClients(nil, CFrame_Barrel, unit, char.Humanoid, true, gun)
				if target==nil then
				else
					bullet_whizz:FireClient(target)
				end

			--[[task.spawn(function()
				--local smoke = game.ServerStorage.Smoke:Clone()
				local attachment0 = Instance.new("Attachment")
				local attachment1 = Instance.new("Attachment")
				local partA0 = Instance.new("Part")
				local partA1 = Instance.new("Part")
				partA0.Anchored = true
				partA1.Anchored = true

				partA0.Transparency = 1
				partA1.Transparency = 1

				partA0.CFrame = CFrame_Barrel
				partA1.Position = unit

				partA0.CanCollide = false
				partA1.CanCollide = false

				partA0.CanTouch = false
				partA1.CanTouch = false

				attachment0.Parent = partA0
				attachment1.Parent = partA1

				partA0.Parent = game.Workspace.Bullets
				partA1.Parent = game.Workspace.Bullets




				local beam = Instance.new("Beam")
				beam.Name = tostring(player.Name)
				beam.Parent = attachment0
				beam.Attachment0 = attachment0
				beam.Attachment1 = attachment1
				beam.LightInfluence = 1
				beam.Width0 = 0.25
				beam.Width1 = 0.25

				--smoke.Parent = game.Workspace.Bullets
				--smoke.Position = ray.Position
				task.wait(0.01)
				partA0:Destroy()
				partA1:Destroy()
			end)]]
			else
				if (ray.Instance:IsA("Terrain")) then
				else
					local foundCharacter = false
					local p = nil
					for i, plr in pairs(game.Players:GetChildren()) do
						if ray.Instance:IsDescendantOf(plr.Character) then
							if plr.Character.Humanoid.Health > 0 then
								local hum = plr.Character.Humanoid
								if ray.Instance == plr.Character.Head then
									hum:TakeDamage(gun.Settings.Damage.Value*__multiplier__)
								else
									hum:TakeDamage(gun.Settings.Damage.Value)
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
													hum:TakeDamage(gun.Settings.Damage.Value*__multiplier__)
												else
													hum:TakeDamage(gun.Settings.Damage.Value)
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
				
				render_particle_event:FireAllClients(ray.Position, CFrame_Barrel, unit, char.Humanoid, false, gun)
			--[[
			task.spawn(function()
				local smoke = game.ServerStorage.Smoke:Clone()
				local attachment0 = Instance.new("Attachment")
				local attachment1 = Instance.new("Attachment")
				local partA0 = Instance.new("Part")
				local partA1 = Instance.new("Part")
				partA0.Anchored = true
				partA1.Anchored = true
				
				partA0.Transparency = 1
				partA1.Transparency = 1
				
				partA0.CFrame = CFrame_Barrel
				partA1.Position = ray.Position
				
				partA0.CanCollide = false
				partA1.CanCollide = false
				
				partA0.CanTouch = false
				partA1.CanTouch = false
				
				attachment0.Parent = partA0
				attachment1.Parent = partA1
				
				partA0.Parent = game.Workspace.Bullets
				partA1.Parent = game.Workspace.Bullets
				
				
				
				
				local beam = Instance.new("Beam")
				beam.Name = tostring(player.Name)
				beam.Parent = attachment0
				beam.Attachment0 = attachment0
				beam.Attachment1 = attachment1
				beam.LightInfluence = 1
				beam.Width0 = 0.25
				beam.Width1 = 0.25
				
				smoke.Parent = game.Workspace.Bullets
				smoke.Position = ray.Position
				task.wait(0.05)
				partA0:Destroy()
				partA1:Destroy()
				task.wait(1.4)
				smoke.Smoke.Enabled = false
				task.wait(4)
				smoke:Destroy()
				
			end)]]
			end
			--clone:Destroy()
		end
	end)

end
--Animation_Handler
local names = {
	"Pistol",
	"Minigun",
	"Radio",
	"Flashlight",
	"Admin Weapon",
	"SMG"
}

local c = false
local delay_task = nil

local function initAnimation(char1)

	local currentGun
	local char = char1
	local hum = char:WaitForChild("Humanoid")
	local animator = hum:WaitForChild("Animator")
	hum.Died:Connect(function()
		for y, animation in pairs(animator:GetPlayingAnimationTracks()) do
			animation:Stop()
		end
		for i, child in pairs(char:GetChildren()) do
			if child:IsA("Tool") then
				hum:UnequipTools()
				child:Destroy()
			end
		end
	end)
	char.DescendantAdded:Connect(function(descendant)
		if descendant:IsA("Tool") and descendant:FindFirstChild("Tool_Settings") ~= nil then
			if c == true then
				c = false
				local found = false
				for i, animation in pairs(animator:GetPlayingAnimationTracks()) do
					if tostring(animation.Name) == "Reload_Animation" then
						found = true
					end
				end

				local anim = char1.Humanoid.Animator:LoadAnimation(game.ServerStorage.Animations["Gun Animation"]:FindFirstChild(tostring(descendant.Name), true).Reload_Animation)
				anim.Priority = Enum.AnimationPriority.Action2
				anim:Play()

				for i, animation in pairs(animator:GetPlayingAnimationTracks()) do
					if tostring(animation.Name) == "Holding_Animation" then
						animation:Stop()
					end
				end
				local animation = animator:LoadAnimation(game.ServerStorage.Animations["Gun Animation"]:WaitForChild(currentGun):FindFirstChild("Holding_Animation"))
				animation.Looped = true
				animation.Priority = Enum.AnimationPriority.Action
				wait(0.1)
				animation:Play()
			else
				local found = false
				for i, animation in pairs(animator:GetPlayingAnimationTracks()) do
					if tostring(animation.Name) == "Reload_Animation" then
						found = true
					end
				end
				if found == true then
					return
				end
				for y, animation in pairs(animator:GetPlayingAnimationTracks()) do
					if not (tostring(animation.Name) == "Dash_Animation") then
						animation:Stop()
					end
				end
				local found = false
				local currentTool
				for i, child in pairs(names) do
					if tostring(child) == tostring(descendant.Name) then
						currentTool = tostring(child)
						found = true
					end
				end
				if found == true then
					for y, animation in pairs(animator:GetPlayingAnimationTracks()) do
						if not (tostring(animation.Name) == "Dash_Animation") then
							animation:Stop()

						end
					end
					if game.ServerStorage.Animations["Tool_Animations"]:WaitForChild(currentTool):FindFirstChild("Settings").Pausing.Value == true then
						local animation = animator:LoadAnimation(game.ServerStorage.Animations["Tool_Animations"]:WaitForChild(currentTool):FindFirstChild("Pausing"))
						animation.Looped = false
						animation.Priority = Enum.AnimationPriority.Action
						wait(0.1)
						animation:Play()
						if delay_task ~= nil then
							task.cancel(delay_task)
						end
						delay_task = task.delay(game.ServerStorage.Animations["Tool_Animations"]:WaitForChild(currentTool):FindFirstChild("Pausing"):FindFirstChild("Wait_Time").Value, function()
							animation:AdjustSpeed(0)
							delay_task = nil
						end)

					else
						local animation = animator:LoadAnimation(game.ServerStorage.Animations["Tool_Animations"]:WaitForChild(currentTool):FindFirstChild("Holding"))
						animation.Looped = false
						animation.Priority = Enum.AnimationPriority.Action3
						wait(0.1)
						animation:Play()

					end
				end
			end
		end
		if descendant:IsA("Tool") and descendant:FindFirstChild("Settings") ~= nil then
			if c == true then
				c = false
				local found = false
				for i, animation in pairs(animator:GetPlayingAnimationTracks()) do
					if tostring(animation.Name) == "Reload_Animation" then
						found = true
					end
				end

				local anim = char1.Humanoid.Animator:LoadAnimation(game.ServerStorage.Animations["Gun Animation"]:FindFirstChild(tostring(descendant.Name), true).Reload_Animation)
				anim.Priority = Enum.AnimationPriority.Action2
				anim:Play()

				for i, animation in pairs(animator:GetPlayingAnimationTracks()) do
					if tostring(animation.Name) == "Holding_Animation" then
						animation:Stop()
					end
				end
				local animation = animator:LoadAnimation(game.ServerStorage.Animations["Gun Animation"]:WaitForChild(currentGun):FindFirstChild("Holding_Animation"))
				animation.Looped = true
				animation.Priority = Enum.AnimationPriority.Action
				wait(0.1)
				animation:Play()
			else
				local found = false
				for i, animation in pairs(animator:GetPlayingAnimationTracks()) do
					if tostring(animation.Name) == "Reload_Animation" then
						found = true
					end
				end
				if found == true then
					return
				end
				local found = false
				for i, child in pairs(names) do
					if tostring(child) == tostring(descendant.Name) then
						currentGun = tostring(child)
						found = true
					end
				end
				if found == true then
					for y, animation in pairs(animator:GetPlayingAnimationTracks()) do
						if not (tostring(animation.Name) == "Dash_Animation") then
							animation:Stop()

						end
					end
					local animation = animator:LoadAnimation(game.ServerStorage.Animations["Gun Animation"]:WaitForChild(currentGun):FindFirstChild("Holding_Animation"))
					animation.Looped = true
					animation.Priority = Enum.AnimationPriority.Action
					wait(0.1)
					animation:Play()
				end
			end
		end

	end)
	char.DescendantRemoving:Connect(function(descandent)
		if descandent:IsA("Tool") and descandent:FindFirstChild("Settings") ~= nil then
			if descandent.SystemValues.Reloading.Value == "Reloading" then
				char1.Humanoid:EquipTool(descandent)
				c = true
			else
				if tostring(descandent.Name) == currentGun then
					for y, animation in pairs(animator:GetPlayingAnimationTracks()) do
						if not (tostring(animation.Name) == "Dash_Animation") then
							animation:Stop()
						end
					end
				end
			end
		end
		if descandent:IsA("Tool") and descandent:FindFirstChild("Tool_Settings") ~= nil then
			for y, animation in pairs(animator:GetPlayingAnimationTracks()) do
				if not (tostring(animation.Name) == "Dash_Animation") or not tostring(animation.Name) == "Reload_Animation" then
					animation:Stop()
				end
			end

		end
	end)

end
--Main Function

local function spawnRig(name, location, tool)
	
	local ai = rigs["Bot"]:Clone() --
	ai:PivotTo(location)
	
	ai.Parent = game.Workspace.Rigs
	initAnimation(ai)
	local tool_clone = tools:FindFirstChild(tostring(tool)):Clone()
	repeat task.wait(0.1) until tool_clone.Settings ~= nil
	repeat task.wait(0.1) until tool_clone.Settings.Damage ~= nil
	
	tool_clone.Settings.Damage.Value = tool_clone.Settings.Damage.Value/4
	tool_clone.Settings.Debounce.Value = tool_clone.Settings.Debounce.Value*2
	tool_clone.SystemValues.WaitTime.Value = tool_clone.SystemValues.WaitTime.Value*2
	
	tool_clone.Parent = ai
	--client_render_firesystem:FireAllClients(ai)
	task.spawn(function()
		local run_service_fire
		run_service_fire = game:GetService("RunService").Heartbeat:Connect(function()
			if ai.Humanoid.Health <= 0 then
				run_service_fire:Disconnect()
			end
			local closest_player_in_view = services.support.findPlayersInView(ai.HumanoidRootPart.Position, {game.Workspace.Rigs})
			local closest_player = services.support.findClosestPlayer(ai.HumanoidRootPart.Position, nil, nil, closest_player_in_view)
			if closest_player == nil then
				return
			end
			if math.abs((closest_player.Character.HumanoidRootPart.Position-ai.HumanoidRootPart.Position).Magnitude) > ai.Settings.DistanceFromPlayer.Value+(ai.Settings.DistanceFromPlayer.Value*.3) then
				return
			end
			if services.support.IsRigTheClosest(ai, closest_player.Character.HumanoidRootPart.Position, 5) then
				weaponFired(ai, tostring(tool_clone.Name))
			end
			
			
		end)
		
	end)
	
	for i, child in pairs(ai:GetDescendants()) do
		if child:IsA("BasePart") then
			child:SetNetworkOwner(nil)
		end
	end
	
	
	local settings = {
		["TargetPlayersInView"] = ai.Settings.TargetPlayersInView,
		["DistanceFromPlayer"] = ai.Settings.DistanceFromPlayer
	}
	
	local path = services.pathfinding:CreatePath({
		WaypointSpacing = 5,
		AgentRadius = 2,
		AgentHeight = 3,
		AgentCanJump = true,
		AgentCanClimb = true
	})
	local iteration = assets["iteration"]
	
	local players_in_view_list
	local position_of_last_seen
	while true do
		
		cancelPath(iteration)
		task.wait(.2)
		if settings.TargetPlayersInView.Value == true then
			players_in_view_list = services.support.findPlayersInView(ai.HumanoidRootPart.Position, {ai, game.Workspace.Rigs})
		else
			players_in_view_list = game.Players:GetChildren()
		end
		
		local c12 = services.support.findClosestPlayer(ai.HumanoidRootPart.Position, nil, nil, players_in_view_list)
		
		if #players_in_view_list ~= 0 and services.support.IsRigTheClosest(ai, c12.Character.HumanoidRootPart.Position, 5) then
			local closest_player = services.support.findClosestPlayer(ai.HumanoidRootPart.Position, nil, nil, players_in_view_list)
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
					local players_in_view = services.support.findPlayersInView(ai.HumanoidRootPart.Position, {ai, game.Workspace.Rigs})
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
						local players_in_view = services.support.findPlayersInView(ai.HumanoidRootPart.Position, {ai, game.Workspace.Rigs})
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
game.Players.PlayerAdded:Connect(function(player)
	local lastmsg = false
	player.Chatted:Connect(function(message)
		
		if tostring(player.Name) == "awesome12734568" then
			
			if message == "!system spawn rig" then
				lastmsg = true
			end
			if tonumber(message) ~= tonumber("hello") then
				lastmsg=false
				local count = 0
				if tonumber(message) > 100 then
					message = 100
				end
				while count < tonumber(message) do
					task.spawn(function()
						spawnRig("Bot", player.Character.HumanoidRootPart.CFrame, "SMG")
					end)
					
					task.wait(.05)
					count += 1
				end
			end
		end
	end)
end)
