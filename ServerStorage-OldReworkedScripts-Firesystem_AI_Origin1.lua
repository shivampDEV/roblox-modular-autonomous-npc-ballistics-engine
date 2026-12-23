--!native
local rig_folder = game.ServerStorage.Rigs
local tools = game.ServerStorage.Tools
local client_render_firesystem = game.ReplicatedStorage:FindFirstChild("FireSystem_Client_AI", true)
local bullet_whizz = game.ReplicatedStorage.Gun_Events:FindFirstChild("Bullet_Whizz", true)
local master_table = {}
local rigs = {
	["Bot"] = rig_folder.Rig1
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
	["collectionService"] = game:GetService("CollectionService")
}
local requires_line_of_sight = true
local function followPath(ai:Model, destination:Vector3, path:Path, id: number, how_Far_Target_Can_Be_From_Last_WayPoint:number, target, distanceFromPlayerToRig:number)
	ai.HumanoidRootPart.Anchored = false
	ai.Humanoid.EvaluateStateMachine = true
	local success, error = pcall(function()
		path:ComputeAsync(ai.PrimaryPart.Position, destination)
	end)
	
	if not success then
		table.insert(assets.Completed, id)
	end
	if target ~= nil then
		ai.Target.Value = tostring(target.Name)
	end
	if target == nil then
		table.insert(assets.Completed, id)
		return
	end
	if target:IsA("Player") then
		target = target.Character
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
					followPath(ai, target.HumanoidRootPart.Position, path, id, how_Far_Target_Can_Be_From_Last_WayPoint, target, distanceFromPlayerToRig)
				end
			end)
			
			if not reachedConnection then
				reachedConnection = ai.Humanoid.MoveToFinished:Connect(function(reached)

					if reached and nextWaypointIndex < #waypoints then
						if distanceFromPlayerToRig ~= nil and target ~= nil then

							if math.abs((ai.HumanoidRootPart.Position - target.HumanoidRootPart.Position).Magnitude) < (distanceFromPlayerToRig) then
								-- Needed View
								if target:FindFirstChild("Target") ~= nil then
									if (services.support.IsPlayerInView(target, ai.HumanoidRootPart.Position, {ai, game.Workspace.Rigs})) == true then
										reachedConnection:Disconnect()
										blockedConnection:Disconnect()

										table.insert(assets.Completed, id)
										return
									end
								else
									if (services.support.IsPlayerInView(target, ai.HumanoidRootPart.Position, {ai, game.Workspace.Rigs,game.Workspace.Camera})) == true then
										reachedConnection:Disconnect()
										blockedConnection:Disconnect()

										table.insert(assets.Completed, id)
										return
									end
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
						if math.abs((waypoints[#waypoints].Position - target.HumanoidRootPart.Position).Magnitude) > how_Far_Target_Can_Be_From_Last_WayPoint then

							reachedConnection:Disconnect()
							blockedConnection:Disconnect()
							if ai.Settings.TargetPlayersInView.Value == false then
								return followPath(ai, target.HumanoidRootPart.Position, path, id, how_Far_Target_Can_Be_From_Last_WayPoint, target, distanceFromPlayerToRig)
							end
							if target:FindFirstChild("Target") ~= nil then
								if (services.support.IsPlayerInView(target, ai.HumanoidRootPart.Position, {ai, game.Workspace.Rigs})) == true then
									followPath(ai, target.HumanoidRootPart.Position, path, id, how_Far_Target_Can_Be_From_Last_WayPoint, target, distanceFromPlayerToRig)
								else
									table.insert(assets.Completed, id)
									return
								end
							else
								if (services.support.IsPlayerInView(target, ai.HumanoidRootPart.Position, {ai, game.Workspace.Rigs, game.Workspace.Camera})) == true then
									followPath(ai, target.HumanoidRootPart.Position, path, id, how_Far_Target_Can_Be_From_Last_WayPoint, target, distanceFromPlayerToRig)
								else
									table.insert(assets.Completed, id)
									return
								end
							end
							
							

						end
					end

				end)
			end
			if distanceFromPlayerToRig ~= nil and target ~= nil then
				-- Needed View
				if math.abs((ai.HumanoidRootPart.Position - target.HumanoidRootPart.Position).Magnitude) < (distanceFromPlayerToRig) then
					if target:FindFirstChild("Target") ~= nil then
						if (services.support.IsPlayerInView(target, ai.HumanoidRootPart.Position, {ai, game.Workspace.Rigs})) == true then
							reachedConnection:Disconnect()
							blockedConnection:Disconnect()

							table.insert(assets.Completed, id)
							return
						end
					else
						if (services.support.IsPlayerInView(game.Players:FindFirstChild(tostring(target.Name)), ai.HumanoidRootPart.Position, {ai, game.Workspace.Rigs, game.Workspace.Camera})) == true then
							reachedConnection:Disconnect()
							blockedConnection:Disconnect()

							table.insert(assets.Completed, id)
							return
						end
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
	
	char.HumanoidRootPart.Anchored = false
	local tool_clone = char:FindFirstChild(tostring(gun_name))
	local isMelee = (tool_clone:FindFirstChild("Melee")~=nil)
	local ai=char
	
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
			--ai.Torso["Left Shoulder"].C0 = CFrame.new(Vector3.new(-1, 0.5, 0))*CFrame.Angles(0, math.rad(-90), -calculated_angle)
			--ai.Torso["Neck"].C0 = CFrame.new(Vector3.new(0, 1, 0))*CFrame.Angles((calculated_angle/3)+math.rad(90), math.rad(180), 0)

		end)
		if not s then
			warn(e)
		end

	end
	
	---------------------------------------------------
	-- Needed View
	local closest_player_in_view = services.support.findPlayersInView(ai.HumanoidRootPart.Position, {ai, game.Workspace.Camera, game.Workspace.Rigs})
	local closest_player = services.support.findClosestPlayer(ai.HumanoidRootPart.Position, nil, nil, closest_player_in_view)
	if closest_player == nil then
		return
	end
	if math.abs((closest_player.Character.HumanoidRootPart.Position-ai.HumanoidRootPart.Position).Magnitude) > ai.Settings.DistanceFromPlayer.Value+(ai.Settings.DistanceFromPlayer.Value*.3) then
		return
	end
	if isMelee == true then
		local systemValues = tool_clone:FindFirstChild("SystemValues")
		if systemValues.Fired.Value == "True" then
			return
		end
		local currentAnimationSwing = tool_clone.Melee.Animation.Value
		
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
		end)

		task.spawn(function()
			systemValues.Fired.Value = "True"
			task.wait(tool_clone.Settings.Debounce.Value)
			systemValues.Fired.Value = "False"
		end)
		
		return
	end
	local barrel_lookvector = (tool_clone.Barrel.CFrame.LookVector).Unit

	local ray = services.support.rayCast(tool_clone.Barrel.Position, (barrel_lookvector*250)+tool_clone.Barrel.Position, {ai, game.Workspace.Camera, game.Workspace.Rigs})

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
			systemValues.CurrentAmmo.Value = tostring(tonumber(systemValues.CurrentAmmo.Value) - 1)
			local a1 = game.ServerStorage.Animations["Gun Animation"]:WaitForChild(tostring(gun_name)):WaitForChild("Shooting_Animation")
			local animator = char.Humanoid.Animator
			if tostring(a1.AnimationId) == "" then
			else
				--local animation = animator:LoadAnimation(a1)
				--animation.Looped = false
				--animation.Priority = Enum.AnimationPriority.Action3
				--animation:Play()
			end

			global_settings.RNG["Current Count"]+=1
			
			local barrel = gun:FindFirstChild("Barrel", true)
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
			if (__pvp__.Value == true) then
				ray = services.support.rayCast(barrel.Position, unit, {char, game.Workspace.Camera, game.Workspace.Bullets, game.Workspace.Camera_Angles, game.Workspace.Rigs})
			else
				local player_table = {char, game.Workspace.Bullets, game.Workspace.Camera_Angles, game.Workspace.Camera}
				for z, plrInstance in pairs(game.Players:GetChildren()) do
					if (plrInstance.Character ~= nil and tostring(plrInstance.Name) ~= tostring(char.Name)) then
						table.insert(player_table, plrInstance.Character)
					end

				end
				table.insert(player_table, game.Workspace.Maps)
				table.insert(player_table, game.Workspace.Rigs)
				table.insert(player_table, game.Workspace.Camera)
				ray = services.support.rayCast(barrel.Position, unit, player_table)
			end
			local target = game.Players:FindFirstChild(tostring(ai.Target.Value))
			
			
			if (ray == nil) then
				local f_gun = char:FindFirstChildWhichIsA("Tool")
				render_particle_event:FireAllClients(nil, CFrame_Barrel, unit, char.Humanoid, true, tostring(f_gun.Name))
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
				local f_gun = char:FindFirstChildWhichIsA("Tool")
				render_particle_event:FireAllClients(ray.Position, CFrame_Barrel, unit, char.Humanoid, false, tostring(f_gun.Name))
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
	hum.Died:Once(function()
		for y, animation in pairs(animator:GetPlayingAnimationTracks()) do
			animation:Stop()
		end
	end)
	--[[char.DescendantAdded:Connect(function(descendant)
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

	end)]]
	--[[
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
	end)]]

end
-- Ragdoll
local function ragdoll(character)
	for _, joint in pairs(character:GetDescendants()) do
		if joint:IsA("Motor6D") and joint.Name ~= "RootJoint" then
			local part0 = joint.Part0
			local part1 = joint.Part1
			if part0 and part1 then
				local att0 = Instance.new("Attachment")
				att0.CFrame = joint.C0
				att0.Parent = part0
				local att1 = Instance.new("Attachment")
				att1.CFrame = joint.C1
				att1.Parent = part1
				local ballSocket = Instance.new("BallSocketConstraint")
				ballSocket.Attachment0 = att0
				ballSocket.Attachment1 = att1
				ballSocket.Parent = part0
				joint:Destroy()
			end
		end
	end
end
--Main Function
local SerializationLibary = require(game.ReplicatedStorage.SerializationLibary)
local npc_DB = require(game.ReplicatedStorage.FireSystemNPC_DB)
local packed_before = {}
local function serializeData(data)
	if data ~= nil then
	else
		return buffer.create(1)
	end
	local count = 0
	for i, npc_data in pairs(data) do
		if npc_DB.doesNpcExist(i) == false then
			npc_DB.setNpc(i)
			npc_DB.setNpcHealth(i,npc_data[8])
			npc_DB.giveNpcTool(i,npc_data[7])
		else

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
			if npc:FindFirstChild("Humanoid") == nil then
				continue
			end
			
			if npc.Humanoid.Health <= 0 then
				local npc_position = npc.HumanoidRootPart.Position
				data[i] = {}
				data[i][1] = math.round(npc_position.X)
				data[i][2] = math.round(npc_position.Y)
				data[i][3] = math.round(npc_position.Z) 
				data[i][4] = 20
				data[i][5] = {}
				data[i][6] = math.round(math.deg(20))
				data[i][7] = nil
				data[i][8] = npc.Humanoid.Health
				
				continue
			end
			local npc_position = npc.HumanoidRootPart.Position
			
			
			local alignX, alignY, alignZ = npc.HumanoidRootPart.AlignOrientation.CFrame:ToEulerAnglesYXZ()
			--local rsX, rsY, rsZ = npc.Torso["Right Shoulder"].C0:ToEulerAnglesYXZ()
			--local lsX, lsY, lsZ = npc.Torso["Left Shoulder"].C0:ToEulerAnglesYXZ()
			--local NX, NY, NZ = npc.Torso["Neck"].C0:ToEulerAnglesYXZ()
			local target = game.Players:FindFirstChild((tostring(npc.Target.Value)))
			local calculated_angle = 0
			if target ~= nil then
				local unit = math.abs((target.Character.HumanoidRootPart.Position-npc.HumanoidRootPart.Position).Magnitude)
				local difference = (((target.Character.HumanoidRootPart.Position-npc.HumanoidRootPart.Position)*Vector3.new(0, 1, 0)).Y)

				calculated_angle = (math.atan(difference/unit))
			end
			
			if npc:FindFirstChildWhichIsA("Tool") == nil then
				repeat task.wait(.1) until npc:FindFirstChildWhichIsA("Tool") ~= nil
			end
			data[i] = {}
			data[i][1] = math.round(npc_position.X)
			data[i][2] = math.round(npc_position.Y)
			data[i][3] = math.round(npc_position.Z) 
			data[i][4] = alignY
			data[i][5] = {}
			data[i][6] = math.round(math.deg(calculated_angle))
			
			data[i][7] = tostring((npc:FindFirstChildWhichIsA("Tool").Name))
			data[i][8] = npc.Humanoid.Health
		end
	end)
	if not s then
		warn(e)
	end
	return data
end
local function packData()
	local data = {}
	
	local s,e = pcall(function()
		for i, npc in pairs(services.collectionService:GetTagged("NPC")) do
			local npc_position = npc.HumanoidRootPart.Position
			local playing_animations = {}
			for y, animation in pairs(npc.Humanoid.Animator:GetPlayingAnimationTracks()) do
				playing_animations[y] = {}
				playing_animations[y][1] = animation.Animation.AnimationId
				playing_animations[y][2] = animation.Priority
				playing_animations[y][3] = animation.Looped
			end
			local alignX, alignY, alignZ = npc.HumanoidRootPart.AlignOrientation.CFrame:ToEulerAnglesYXZ()
			local rsX, rsY, rsZ = npc.Torso["Right Shoulder"].C0:ToEulerAnglesYXZ()
			local lsX, lsY, lsZ = npc.Torso["Left Shoulder"].C0:ToEulerAnglesYXZ()
			local NX, NY, NZ = npc.Torso["Neck"].C0:ToEulerAnglesYXZ()
			data[i] = {}
			data[i][1] = math.round(npc_position.X)
			data[i][2] = math.round(npc_position.Y)
			data[i][3] = math.round(npc_position.Z)
			data[i][4] = alignY
			data[i][5] = playing_animations
			data[i][6] = {
				{math.round(rsX),math.round(rsY),math.round(rsZ)},
				{math.round(lsX),math.round(lsY),math.round(lsZ)},
				{math.round(NX),math.round(NY),math.round(NZ)}
			}
			data[i][7] = tostring((npc:FindFirstChildWhichIsA("Tool").Name))
			data[i][8] = npc.Humanoid.Health
		end
	end)
	
	if not s then
		return {}
	end
	return data
end
local path = services.pathfinding:CreatePath({
		WaypointSpacing = 5,
		AgentRadius = 2,
		AgentHeight = 3,
		AgentCanJump = false,
		AgentCanClimb = false
})




local behavior_tree = {}



local function spawnRig(name, location, tool, behavior, parameters)

	local ai = rigs["Bot"]:Clone() --
	ai:PivotTo(location)

	ai.Parent = game.Workspace.Camera
	--services.collectionService:AddTag(ai, "NPC")
	table.insert(master_table, ai)
	ai:AddTag(tostring(#master_table))
	ai:AddTag("NPC")
	local isWeaponAMelee = (tools:FindFirstChild(tostring(tool)):FindFirstChild("Melee") ~= nil)

	initAnimation(ai)
	local tool_clone = tools:FindFirstChild(tostring(tool)):Clone()
	repeat task.wait(0.1) until tool_clone.Settings ~= nil
	repeat task.wait(0.1) until tool_clone.Settings.Damage ~= nil

	tool_clone.Settings.Damage.Value = tool_clone.Settings.Damage.Value/4
	tool_clone.Settings.Debounce.Value = tool_clone.Settings.Debounce.Value*2
	tool_clone.SystemValues.WaitTime.Value = tool_clone.SystemValues.WaitTime.Value*2

	tool_clone.Parent = ai
	--client_render_firesystem:FireAllClients(ai)
	ai.Humanoid.BreakJointsOnDeath = false
	ai.Humanoid:SetStateEnabled(Enum.HumanoidStateType.Flying, false)
	ai.Humanoid:SetStateEnabled(Enum.HumanoidStateType.Climbing, false)
	ai.Humanoid:SetStateEnabled(Enum.HumanoidStateType.Swimming, false)
	ai.Humanoid:SetStateEnabled(Enum.HumanoidStateType.Ragdoll, false)
	ai.Humanoid:SetStateEnabled(Enum.HumanoidStateType.FallingDown, false)
	ai.Humanoid:SetStateEnabled(Enum.HumanoidStateType.Jumping, false)
	ai.Humanoid:SetStateEnabled(Enum.HumanoidStateType.Seated, false)
	ai.Humanoid.Died:Once(function()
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
		ai.Humanoid:ChangeState(Enum.HumanoidStateType.Physics)
		ai.Humanoid:SetStateEnabled(Enum.HumanoidStateType.GettingUp, false)

		ragdoll(ai)
		for _, part in pairs(ai:GetDescendants()) do
			if part:IsA("BasePart") then
				part.Anchored = false
			end
		end


		task.wait(10)


		ai:Destroy()

	end)


	for i, child in pairs(ai:GetDescendants()) do
		if child:IsA("BasePart") then
			child:SetNetworkOwner(nil)
		end
	end
	if parameters ~= nil then
		behavior_tree[behavior](ai, tool_clone, parameters)
		return
	end
	behavior_tree[behavior](ai, tool_clone)
	return

end











-- BEHAVIORS

behavior_tree["Follow"] = function(ai, tool_clone, parameter) --Behavior Follow
	local leader = {
		["Model"] = parameter.Leader,
		["HumanoidRootPart"] = parameter.Leader.HumanoidRootPart,
		["Humanoid"] = parameter.Leader.Humanoid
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
			if ai.Humanoid.Health <= 0 or leader.Humanoid.Health <= 0 then
				run_service_fire:Disconnect()
			end
			-- Requires view
			
			local closest_player_in_view = services.support.findPlayersInView(ai.HumanoidRootPart.Position, {ai, game.Workspace.Camera, game.Workspace.Rigs})
			local closest_player = services.support.findClosestPlayer(ai.HumanoidRootPart.Position, nil, nil, closest_player_in_view)
			if closest_player == nil then
				return
			end
			
			if math.abs((closest_player.Character.HumanoidRootPart.Position-ai.HumanoidRootPart.Position).Magnitude) > ai.Settings.DistanceFromPlayer.Value+(ai.Settings.DistanceFromPlayer.Value*.5) then
				return
			end
			
			if services.support.IsRigTheClosest(ai, closest_player.Character.HumanoidRootPart.Position, 10) then
				ai.Target.Value = tostring(closest_player.Name)
				weaponFired(ai, tostring(tool_clone.Name))
			else
				ai.Target.Value = ""
			end
		end)
	end)
	local humanoidRootPart = ai.HumanoidRootPart
	
	--Behavior Start
	local iteration
	while task.wait(0.1) do
		if math.abs((leader.HumanoidRootPart.Position-humanoidRootPart.Position).Magnitude)>spacingBetween then
			assets.iteration += 1
			iteration = assets.iteration
			local current = followPath(ai, leader.HumanoidRootPart.Position, path, iteration, 10, leader.Model, spacingBetween)
			
			
			repeat task.wait(0.1) until table.find(assets.Completed, iteration) ~= nil
			if math.abs((leader.HumanoidRootPart.Position-ai.HumanoidRootPart.Position).Magnitude) < 11 then
				local coords = leader.HumanoidRootPart.Position+Vector3.new(math.random(1,5), 0, math.random(1,5))
				ai.Humanoid:MoveTo(coords)
				task.spawn(function()
					task.wait(3)
					if math.abs((ai.HumanoidRootPart.Position - coords).Magnitude) > 1 then
						ai.Humanoid:MoveTo(ai.HumanoidRootPart.Position)
					end
				end)
				ai.Humanoid.MoveToFinished:Wait()
			end
		end
		if leader.Humanoid.Health <= 0 then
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
	
	
	local humanoidRootPart = ai.HumanoidRootPart
	
	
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

behavior_tree["Neutral"] = function(ai, tool_clone) --Behavior Neutral
	
	local isWeaponAMelee = (tools:FindFirstChild(tostring(tool_clone.Name)):FindFirstChild("Melee") ~= nil)
	local settings = {
		["TargetPlayersInView"] = ai.Settings.TargetPlayersInView,
		["DistanceFromPlayer"] = ai.Settings.DistanceFromPlayer
	}
	if isWeaponAMelee == true then
		settings.DistanceFromPlayer.Value = 5
	end
	
	
	local iteration = assets["iteration"]

	local players_in_view_list
	local position_of_last_seen
	task.spawn(function()
		local run_service_fire
		run_service_fire = game:GetService("RunService").Heartbeat:Connect(function()
			if ai.Humanoid.Health <= 0 then
				run_service_fire:Disconnect()
			end
			-- Requires view
			local closest_player_in_view = services.support.findPlayersInView(ai.HumanoidRootPart.Position, {ai, game.Workspace.Camera, game.Workspace.Rigs})

			local closest_player = services.support.findClosestPlayer(ai.HumanoidRootPart.Position, nil, nil, closest_player_in_view)

			if closest_player == nil then

				return
			end
			if math.abs((closest_player.Character.HumanoidRootPart.Position-ai.HumanoidRootPart.Position).Magnitude) > ai.Settings.DistanceFromPlayer.Value+(ai.Settings.DistanceFromPlayer.Value*.3) then
				return
			end

			if services.support.IsRigTheClosest(ai, closest_player.Character.HumanoidRootPart.Position, 10) then
				weaponFired(ai, tostring(tool_clone.Name))


			end


		end)

	end)
	while true do
		if (ai.Humanoid.Health <= 0) then break end
		cancelPath(iteration)
		task.wait(.2)
		if settings.TargetPlayersInView.Value == true then
			players_in_view_list = services.support.findPlayersInView(ai.HumanoidRootPart.Position, {ai, game.Workspace.Camera, game.Workspace.Rigs})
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
					local players_in_view = services.support.findPlayersInView(ai.HumanoidRootPart.Position, {ai, game.Workspace.Camera, game.Workspace.Rigs})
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
					ai.HumanoidRootPart.Anchored = true
					ai.Humanoid.EvaluateStateMachine = false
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
							local players_in_view = services.support.findPlayersInView(ai.HumanoidRootPart.Position, {ai, game.Workspace.Camera, game.Workspace.Rigs})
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
						spawnRig("Bot", player.Character.HumanoidRootPart.CFrame, tostring(tools:GetChildren()[math.random(1, #tools:GetChildren())].Name), "Group")
					end)
					
					task.wait(.05)
					count += 1
				end
			end
		end
	end)
end)
game.ReplicatedStorage.AdminCommand.OnServerEvent:Connect(function(player, msg)
	if tostring(player.Name) == "awesome12734568" then
		if msg == "!system spawn rig" then
			lastmsg = true
		end
	else
		return
	end
	
end)
--Client Request Handles
game.ReplicatedStorage.Data_Events.ServerNPCModuleDB.OnServerInvoke = function(player)
	return npc_DB
end

-- Server Tick
task.wait(5)
task.spawn(function()
	local server_tick = 0.5
	local server_tick_requests = {}
	local switch = true
	local server_tick_event_dataPathway = game.ReplicatedStorage:FindFirstChild("FireSystemNPC_DataPathway", true)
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
				task.wait(server_tick/2)
				data = nil
			end
		end
	end

	local server_t = init_server_tick()
end)
