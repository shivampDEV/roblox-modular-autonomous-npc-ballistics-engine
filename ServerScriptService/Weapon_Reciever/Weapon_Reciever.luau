--!native
local current_base_event = game.ReplicatedStorage:FindFirstChild("System_Gun", true)
local current_base_event_button = game.ReplicatedStorage:FindFirstChild("System_Gun_Button", true)

local bullet = game.ServerStorage:FindFirstChild("Bullet", true)
local info_event = game.ReplicatedStorage:FindFirstChild("System_Info_Gun", true)
local scope_event = game.ReplicatedStorage:FindFirstChild("Scope_Event", true)
local reload_event = game.ReplicatedStorage.Gun_Events:FindFirstChild("System_Gun_Reload", true)
local __pvp__ = script.Parent.Parent.PvP
local __multiplier__ = 1.5
local render_particle_event = game.ReplicatedStorage.Gun_Events:FindFirstChild("Render_Particles", true)
local FireSystem_Server_Event_Camera = game.ReplicatedStorage:FindFirstChild("FireSystem_Server_Event_Camera", true)
local FireSystemSpatialQueries = require(script.FiresystemRayCastService)
local switch_hands_event = game.ReplicatedStorage.Gun_Events:FindFirstChild("SwitchHands", true)



local hands = {}
switch_hands_event.OnServerEvent:Connect(function(player, hand)
	hands[tostring(player.Name)] = tostring(hand)
	local tool = player.Character:FindFirstChildWhichIsA("Tool")
	if tool then
		player.Character.Humanoid:UnequipTools()
		task.wait()
		player.Character.Humanoid:EquipTool(tool)
	end
end)
local function init(player:Player)
	hands[tostring(player.Name)] = "Righthanded"
	player.CharacterAdded:Connect(function()
		player.Character.Humanoid.WalkSpeed = 16
	end)
end
game.Players.PlayerAdded:Connect(function(player)
	init(player)
end)
task.wait(3)
for i, plr in pairs(game.Players:GetChildren()) do
	if not hands[tostring(plr.Name)] then
		init(plr)
	end
end
reload_event.OnServerEvent:Connect(function(player, gun_name) -- RELOAD BUTTON PRESSED
	local gun
	local hand = hands[tostring(player.Name)]
	if not hand then
		hand = "Righthanded"
	end
	
	if type(gun_name) ~= "string" then
		gun = gun_name
	else
		gun = player.Character:FindFirstChild(gun_name, true)
	end
	
	local systemValues = gun:FindFirstChild("SystemValues")
	systemValues.Reloading.Value = "True"
	--info_event:FireClient(player, tostring(systemValues.Parent.Name), "Reloading...", tostring(systemValues.MaxAmmo.Value), tostring(systemValues.Mags.Value))
	if tonumber(systemValues.Mags.Value) < 1 then
		--info_event:FireClient(player, tostring(systemValues.Parent.Name), tostring(systemValues.CurrentAmmo.Value), tostring(systemValues.MaxAmmo.Value), tostring(systemValues.Mags.Value))
	else
		
		systemValues.Reloading.Value = "Reloading"
		if tostring(gun.Name) ~= "Turret" then
			if hand == "Righthanded" then
				local anim = player.Character.Humanoid.Animator:LoadAnimation(game.ServerStorage.Animations["Gun Animation"]:FindFirstChild(tostring(gun_name), true).Reload_Animation)
				anim.Priority = Enum.AnimationPriority.Action3
				anim:Play()
			else
				local anim = player.Character.Humanoid.Animator:LoadAnimation(game.ServerStorage.Animations["Gun Animation Left Handed"]:FindFirstChild(tostring(gun_name), true).Reload_Animation)
				anim.Priority = Enum.AnimationPriority.Action3
				anim:Play()
			end
			
		end
		
		wait(gun.Settings.ReloadTime.Value)
		if (tostring(gun.Name) == "Turret") then
			if gun.Seat.Occupant == nil then
				systemValues.Reloading.Value = "False"
				return
			end
			if tostring((game.Players:GetPlayerFromCharacter(gun.Seat.Occupant.Parent)).Name) ~= tostring(player.Name) then
				systemValues.Reloading.Value = "False"
				--info_event:FireClient(game.Players:GetPlayerFromCharacter(gun.Seat.Occupant.Parent), tostring(systemValues.Parent.Name), tostring(systemValues.CurrentAmmo.Value), tostring(systemValues.MaxAmmo.Value), tostring(systemValues.Mags.Value))	
				return
			end
		end
		systemValues.Mags.Value = tostring(tonumber(systemValues.Mags.Value) - 1)
		systemValues.CurrentAmmo.Value = tostring(systemValues.MaxAmmo.Value)
		systemValues.Reloading.Value = "False"
		--info_event:FireClient(player, tostring(systemValues.Parent.Name), tostring(systemValues.CurrentAmmo.Value), tostring(systemValues.MaxAmmo.Value), tostring(systemValues.Mags.Value))	
	end
end)

local function rayCast(point1, point2, ignore)
	local raycast_params = RaycastParams.new()
	raycast_params.FilterType = Enum.RaycastFilterType.Exclude
	raycast_params.FilterDescendantsInstances = ignore
	return(workspace:Raycast(point1, (point2-point1), raycast_params))
end


local specialBehaviors = {}

specialBehaviors["Turret"] = function(player, name)
	local character = player.Character
	local humanoid = character.Humanoid
	
	local current_seat = humanoid.SeatPart
	if current_seat then
		local model = current_seat:FindFirstAncestorOfClass("Model")
		
		if model then
			local settings = {
				["CurrentAmmo"] = model.SystemValues.CurrentAmmo,
				["Mags"] = model.SystemValues.Mags,
				["Reloading"] = model.SystemValues.Reloading,
				["Debounce"] = model.Settings.Debounce,
				["ReloadTime"] = model.Settings.ReloadTime,
				["Fired"] = model.SystemValues.Fired
			}
			
			if settings.Fired.Value == "true" then
				return
			end
			settings.Fired.Value = "true"
			
			local function hit(ray)
				
				if ray==nil then
					return
				end
				if (ray.Instance:IsA("Terrain")) then
					return
				else
					--render_particle_event:FireAllClients(ray.Position, CFrame_Barrel, unit, tostring(player.Name), false, (gun))

					local foundCharacter = false
					for i, plr in pairs(game.Players:GetChildren()) do
						if ray.Instance:IsDescendantOf(plr.Character) then
							if plr.Character.Humanoid.Health > 0 then
								local hum = plr.Character.Humanoid
								if ray.Instance == plr.Character.Head then
									hum:TakeDamage(model.Settings.Damage.Value*__multiplier__)
								else
									hum:TakeDamage(model.Settings.Damage.Value)
								end

								foundCharacter = true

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
													hum:TakeDamage(model.Settings.Damage.Value*__multiplier__)
												else
													hum:TakeDamage(model.Settings.Damage.Value)
												end
											end
										end)

										foundCharacter = true

									end
								end
							end
						end
					end
					if foundCharacter == false then
						if ray.Instance:FindFirstChild("Health") ~= nil then
							if ray.Instance:FindFirstChild("Main_Hitbox") ~= nil then
								foundCharacter = true
							else
								ray.Instance.Health.Value -= model.Settings.Damage.Value
								foundCharacter = true
							end

						end
						if ray.Instance.Name == "Main_Hitbox" then
							ray.Instance.Parent.Health.Value -= model.Settings.Damage.Value
							foundCharacter = true
						end
					end
				end
			end
			local player_table = {player.Character, game.Workspace.Bullets, game.Workspace.Camera_Angles}
			
			for z, plrInstance in pairs(game.Players:GetChildren()) do
				if (plrInstance.Character ~= nil and tostring(plrInstance.Name) ~= tostring(player.Name)) then
					table.insert(player_table, plrInstance.Character)
				end
			end
			
			table.insert(player_table, game.Workspace.Maps.Node)
			table.insert(player_table, game.Workspace.Maps.BaseplateMap)
			local barrel = model:FindFirstChild("Barrel", true)
			local unit = (barrel.CFrame.LookVector)*100+barrel.Position
			--ray = rayCast(barrel.Position, unit, player_table)
			
			render_particle_event:FireAllClients(barrel.Position, unit, nil, nil, nil, nil, {player.Character, game.Workspace.Bullets, game.Workspace.Camera_Angles}, tostring(player.Name))
			FireSystemSpatialQueries.FireProjectileRayCastServer(barrel.Position, unit, 250, 0, 400, player_table, hit)
			task.wait(settings.Debounce.Value)
			settings.Fired.Value = "false"
		end
	end
	return
end



local function weaponFired(player, gun_name)
	
	local hand = hands[tostring(player.Name)]
	if not hand then
		hand = "Righthanded"
	end

	
	FireSystem_Server_Event_Camera:Fire(tostring(player.Name))
	task.wait()
	if player.Character:FindFirstChild(tostring(gun_name)) == nil then
		local s,e=pcall(function()
			if not specialBehaviors[gun_name] then
				return
			end
			specialBehaviors[gun_name](player, gun_name)
		end)
		return
	end
	local suc, err = pcall(function()
		
		local gun
		
		local not_a_character = false
		if type(gun_name) ~= "string" then
			gun = gun_name
			not_a_character = true
		else
			gun = player.Character:FindFirstChild(gun_name, true)
		end
	
		local CFrame_Barrel = gun.Barrel.CFrame
		local systemValues = gun:FindFirstChild("SystemValues")
		-------
		if (tostring(systemValues.Fired.Value) == "True") then
			return
		end
		
		if systemValues.Fired.Value == "True" then
			return
		end
		if (gun:FindFirstChild("Melee")~=nil) then
			
			
			local hrp_lookVector = player.Character.HumanoidRootPart.CFrame.LookVector
			local hrp = player.Character.HumanoidRootPart
			task.spawn(function()
				task.wait(.2)
				local bf = Instance.new("BodyForce")
				

				bf.Force = (hrp.CFrame.LookVector)*hrp:GetMass()*30*game.Workspace.Gravity

				bf.Parent = hrp
				game.Debris:AddItem(bf, .1)
			end)
			
			task.spawn(function()
				systemValues.Fired.Value = "True"
				task.wait(gun.Settings.Debounce.Value)
				systemValues.Fired.Value = "False"
			end)
			local function hit(ray)

				if ray==nil then
					return
				end
				if (ray.Instance:IsA("Terrain")) then
					return
				else
					--render_particle_event:FireAllClients(ray.Position, CFrame_Barrel, unit, tostring(player.Name), false, (gun))

					local foundCharacter = false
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
					if foundCharacter == false then
						if ray.Instance:FindFirstChild("Health") ~= nil then
							if ray.Instance:FindFirstChild("Main_Hitbox") ~= nil then
								foundCharacter = true
							else
								ray.Instance.Health.Value -= gun.Settings.Damage.Value
								foundCharacter = true
							end

						end
						if ray.Instance.Name == "Main_Hitbox" then
							ray.Instance.Parent.Health.Value -= gun.Settings.Damage.Value
							foundCharacter = true
						end
					end
				end
			end
			local player_table = {player.Character, game.Workspace.Bullets, game.Workspace.Camera_Angles}
			for z, plrInstance in pairs(game.Players:GetChildren()) do
				if (plrInstance.Character ~= nil and tostring(plrInstance.Name) ~= tostring(player.Name)) then
					table.insert(player_table, plrInstance.Character)
				end
			end
			table.insert(player_table, game.Workspace.Maps.Node)
			table.insert(player_table, game.Workspace.Maps.BaseplateMap)

			
			FireSystemSpatialQueries.FireProjectileRayCastServer(hrp.Position, hrp_lookVector+hrp.Position, 250, 0, 5, player_table, hit)
			return
		end
		-------
		if tonumber(systemValues.CurrentAmmo.Value) < 1 and not(systemValues.Reloading.Value == "Reloading") then
			systemValues.Reloading.Value = "True"
			--info_event:FireClient(player, tostring(systemValues.Parent.Name), "Reloading...", tostring(systemValues.MaxAmmo.Value), tostring(systemValues.Mags.Value))
			if tonumber(systemValues.Mags.Value) < 1 then
				--info_event:FireClient(player, tostring(systemValues.Parent.Name), tostring(systemValues.CurrentAmmo.Value), tostring(systemValues.MaxAmmo.Value), tostring(systemValues.Mags.Value))
			else
				systemValues.Reloading.Value = "Reloading"
				if not_a_character == false then
					local anim
					if hand == "Righthanded" then
						anim = player.Character.Humanoid.Animator:LoadAnimation(game.ServerStorage.Animations["Gun Animation"]:FindFirstChild(tostring(gun_name), true).Reload_Animation)

					
					else
						anim = player.Character.Humanoid.Animator:LoadAnimation(game.ServerStorage.Animations["Gun Animation Left Handed"]:FindFirstChild(tostring(gun_name), true).Reload_Animation)

					end
					anim.Priority = Enum.AnimationPriority.Action3
					anim:Play()
				end
				
				wait(gun.Settings.ReloadTime.Value)
				if (tostring(gun.Name) == "Turret") then
					if gun.Seat.Occupant == nil then
						systemValues.Reloading.Value = "False"
						return
					end
					if tostring((game.Players:GetPlayerFromCharacter(gun.Seat.Occupant.Parent)).Name) ~= tostring(player.Name) then
						systemValues.Reloading.Value = "False"
						--info_event:FireClient(game.Players:GetPlayerFromCharacter(gun.Seat.Occupant.Parent), tostring(systemValues.Parent.Name), tostring(systemValues.CurrentAmmo.Value), tostring(systemValues.MaxAmmo.Value), tostring(systemValues.Mags.Value))	
						return
					end
				end
				systemValues.Mags.Value = tostring(tonumber(systemValues.Mags.Value) - 1)
				systemValues.CurrentAmmo.Value = tostring(systemValues.MaxAmmo.Value)
				systemValues.Reloading.Value = "False"
				--info_event:FireClient(player, tostring(systemValues.Parent.Name), tostring(systemValues.CurrentAmmo.Value), tostring(systemValues.MaxAmmo.Value), tostring(systemValues.Mags.Value))	
			end
		elseif (tonumber(systemValues.CurrentAmmo.Value) > 0) and not(systemValues.Reloading.Value == "Reloading") then
			task.spawn(function()
				systemValues.Fired.Value = "True"
				task.wait(gun.Settings.Debounce.Value)
				systemValues.Fired.Value = "False"
			end)
		
			systemValues.CurrentAmmo.Value = tostring(tonumber(systemValues.CurrentAmmo.Value) - 1)
			
			

			--info_event:FireClient(player, tostring(systemValues.Parent.Name), tostring(systemValues.CurrentAmmo.Value), tostring(systemValues.MaxAmmo.Value), tostring(systemValues.Mags.Value))

			local barrel = gun:FindFirstChild("Barrel", true)
			local unit = (barrel.CFrame.LookVector*400)+barrel.Position
			local ray
			
			
			local function hit(ray)
				
				if ray==nil then
					return
				end
				if (ray.Instance:IsA("Terrain")) then
					return
				else
					--render_particle_event:FireAllClients(ray.Position, CFrame_Barrel, unit, tostring(player.Name), false, (gun))

					if ray.Instance:FindFirstChild("Health") ~= nil then
						if ray.Instance:FindFirstChild("Main_Hitbox") ~= nil then
							
						else
							ray.Instance.Health.Value -= gun.Settings.Damage.Value
							return
						end

					end
					if ray.Instance.Name == "Main_Hitbox" then
						if ray.Instance.Parent == nil then
							return
						end
						if ray.Instance.Parent:FindFirstChild("Health") ~= nil then
							ray.Instance.Parent.Health.Value -= gun.Settings.Damage.Value
							return
						end

					end
				end
			end
			
			local player_table = {player.Character, game.Workspace.Bullets, game.Workspace.Camera_Angles}
			for z, plrInstance in pairs(game.Players:GetChildren()) do
				if (plrInstance.Character ~= nil and tostring(plrInstance.Name) ~= tostring(player.Name)) then
					table.insert(player_table, plrInstance.Character)
				end
			end
			table.insert(player_table, game.Workspace.Maps.Node)
			table.insert(player_table, game.Workspace.Maps.BaseplateMap)

			--ray = rayCast(barrel.Position, unit, player_table)
			render_particle_event:FireAllClients(barrel.Position, unit, nil, nil, nil, nil, {player.Character, game.Workspace.Bullets, game.Workspace.Camera_Angles}, tostring(player.Name))
			FireSystemSpatialQueries.FireProjectileRayCastServer(barrel.Position, unit, 250, 0, 400, player_table, hit)
		end
	end)
	
end
local data_base_local = {}
current_base_event_button.OnServerEvent:Connect(function(player, gun_name)--WEAPON IS FIRED
	weaponFired(player, gun_name)
end)


scope_event.OnServerEvent:Connect(function(player, condition, gun_name) --SCOPE
	local hand = hands[tostring(player.Name)]
	if not hand then
		hand="Righthanded"
	end
	
	if player.Character:FindFirstChild(gun_name, true) ~= nil then
		local animations_of_tool
		if hand=="Righthanded" then
			animations_of_tool = game.ServerStorage.Animations["Gun Animation"]:FindFirstChild(tostring(gun_name))
		else
			animations_of_tool = game.ServerStorage.Animations["Gun Animation Left Handed"]:FindFirstChild(tostring(gun_name))
		end
		if animations_of_tool:FindFirstChild("Scope_Animation") ~= nil then
			local animation = animations_of_tool:FindFirstChild("Scope_Animation")
			
			local animator = player.Character.Humanoid.Animator
			if condition == true then
				local scope_animation = animator:LoadAnimation(animation)
				scope_animation.Priority = Enum.AnimationPriority.Action2
				scope_animation:AdjustWeight(1)
				scope_animation:Play()
				player.Character.Humanoid.WalkSpeed = 16
			else
				for i, animations in pairs(animator:GetPlayingAnimationTracks()) do
					if tostring(animations.Name) == "Scope_Animation" then
						animations:Stop()
					end
				end
				player.Character.Humanoid.WalkSpeed = 12
			end
			
		else
			return
		end
	else
		return
	end
end)



--[[game.Players.PlayerAdded:Connect(function(player)
	player.CharacterAdded:Connect(function(character)
		local descA = player.Character.DescendantAdded:Connect(function(descendant)
			if descendant:FindFirstChild("SystemValues") ~= nil then
				local systemValues = descendant:FindFirstChild("SystemValues")
				info_event:FireClient(player, tostring(systemValues.Parent.Name), tostring(systemValues.CurrentAmmo.Value), tostring(systemValues.MaxAmmo.Value), tostring(systemValues.Mags.Value))
			end
		end)
		local descR = player.Character.DescendantRemoving:Connect(function(descendant)
			if descendant:FindFirstChild("SystemValues") ~= nil then
				local systemValues = descendant:FindFirstChild("SystemValues")
				info_event:FireClient(player, tostring(systemValues.Parent.Name), tostring(systemValues.CurrentAmmo.Value), tostring(systemValues.MaxAmmo.Value), tostring(systemValues.Mags.Value), false)
			end
		end)
		character.Humanoid.Died:Connect(function()
			descA:Disconnect()
			descR:Disconnect()
		end)
	end)
	
end)]]
