repeat task.wait(0.1) until game.Players.LocalPlayer.Character ~= nil
for i, child in pairs(game.Workspace.Bullets:GetChildren()) do
	child:Destroy()
end
local events = {
	["Render_Particles"] = game.ReplicatedStorage.Gun_Events:FindFirstChild("Render_Particles", true),
}
--UPDATE HERE
local render_type_settings = {
	["SMG"] = {
		["RENDERTYPE?"] = "NORMAL"
	},
	["Pistol"] = {
		["RENDERTYPE?"] = "NORMAL"
	},
	["RPG"] = {
		["RENDERTYPE?"] = "RPG ROCKET"
	},
	["Admin Weapon"] = {
		["RENDERTYPE?"] = "NORMAL"
	},
	["Tank"] = {
		["RENDERTYPE?"] = "TANK"
	},
	["SpiderMech"] = {
		["RENDERTYPE?"] = "SPIDERMECH"
	}
}
local special_rigs = {
	"Tank",
	"SpiderMech"
}
local renderFunctions = {}




local ts = game:GetService("TweenService")
local camera = game.Workspace.CurrentCamera


local muzzle_flash_particle_emitter = game.ReplicatedStorage.MuzzleFlash.ParticleEmitter
local fire_effect_gui = script.FireEffectGUI


local player = game.Players.LocalPlayer


repeat task.wait(.1) until player.Character:FindFirstChild("HumanoidRootPart") ~= nil
local humanoidRootPart = player.Character.HumanoidRootPart


local mouse = player:GetMouse()
local camera = game.Workspace.CurrentCamera

local user_input_service = game:GetService("UserInputService")



local function createLighting(startPos:Vector3,endPos:Vector3,segments:number, displacement:number, color: Color3)
	if not segments then
		segments = 12
	end
	if not displacement then
		displacement = 2
	end
	local points = {}
	points[1] = startPos
	local totalVector = endPos-startPos
	local segmentLength = totalVector.Magnitude/segments
	for i = 2, segments do
		local alpha = (i-1)/segments
		local straightPoint = startPos:Lerp(endPos, alpha)
		local randomOffset = Vector3.new(
			math.random(-displacement*5,displacement*5),
			math.random(-displacement*5,displacement*5),
			math.random(-displacement*5,displacement*5)
		)
		points[i] = straightPoint+randomOffset
	end
	points[segments+1]=endPos
	for i=1,#points-1 do
		local p1 = points[i]
		local p2 = points[i+1]
		
		local currentSegmentVector  = p2-p1
		local distance = currentSegmentVector.Magnitude
		local part = Instance.new("Part")
		part.Size = Vector3.new(.2,.2,distance)
		part.Material = Enum.Material.Neon
		part.Color = color
		part.Anchored = true
		part.CanCollide = false
		part.CanQuery = false
		part.CastShadow=false
		part.CFrame = CFrame.lookAt(p1,p2)*CFrame.new(0,0,-distance/2)
		part.Parent = game.Workspace.Bullets
	 	game.Debris:AddItem(part, .25)
	end
end
local function createAttachmentParts(startPoint, endPoint)
	local attachment0 = Instance.new("Attachment")
	local attachment1 = Instance.new("Attachment")
	local partA0 = Instance.new("Part")
	local partA1 = Instance.new("Part")
	partA0.Anchored = true
	partA1.Anchored = true

	partA0.Transparency = 1
	partA1.Transparency = 1

	partA0.Position = startPoint
			--[[local c_FireEffect = fire_effect_gui:Clone()
			c_FireEffect.Enabled = true
			c_FireEffect.Parent = partA0]]
	partA1.Position = endPoint

	partA0.CanCollide = false
	partA1.CanCollide = false

	partA0.CanTouch = false
	partA1.CanTouch = false
	partA0.CanQuery = false
	partA1.CanQuery = false

	attachment0.Parent = partA0
	attachment1.Parent = partA1

	partA0.Parent = game.Workspace.Bullets
	partA1.Parent = game.Workspace.Bullets
	return partA0, partA1, attachment0, attachment1
end
local function createBeam(attachment0, attachment1, beam_settings)
	local beam = Instance.new("Beam")
	beam.Enabled = false
	beam.Attachment0 = attachment0
	beam.Attachment1 = attachment1
	for __type__, value in pairs(beam_settings) do
		beam[__type__] = value
	end
	
	return beam
end
-- BLOCK, BALL
local function createPart(position:Vector3, size:Vector3, color:Color3, shape)
	local part = Instance.new("Part")
	part.Shape = shape
	part.Anchored = true
	part.Position = position
	part.Size = size
	part.Color = color
	part.CanCollide = false
	part.CanQuery = false
	part.CanTouch = false
	part.Parent = game.Workspace.Bullets
	
	return part
end
--Weapon Behaviors

--UPDATE HERE
renderFunctions["SPIDERMECH"] = function(CFrame_Barrel, unit, i, rayInstance, rayPos, serialNumber)
	local beam_settings = {
		["Width0"] = .5,
		["Width1"] = .5,
		["LightInfluence"] = 1,
		["Color"] = ColorSequence.new(Color3.new(1, 0.0666667, 0.0823529)),
		["Transparency"] = NumberSequence.new(0, .25, .5, .75)
	}
	local npc_model = game.Workspace.Client_AI:FindFirstChild("NPC_"..serialNumber)
	local requiredInstancesFromModel = {
		["LaserRifleBeamUnion"] = npc_model.LaserRifle.Laser_Barrel,
		["PreviousColor"] = npc_model.LaserRifle.Laser_Barrel.Color
	}
	local displacement = .5
	if i == true then
		--local part0, part1, attachment0, attachment1 = createAttachmentParts(requiredInstancesFromModel.LaserRifleBeamUnion.Position+requiredInstancesFromModel.LaserRifleBeamUnion.CFrame.LookVector, rayPos)
		--local beam = createBeam(attachment0, attachment1, beam_settings)
		--requiredInstancesFromModel.LoadingAudio.Playing = true
		npc_model.HumanoidRootPart.Fired.Playing = true
		--GETS ALL NEEDED VARIABLES
		createLighting(requiredInstancesFromModel.LaserRifleBeamUnion.Position, rayPos, 15, displacement, Color3.new(1, 0.164706, 0.180392))
		--beam.Parent = part0

		requiredInstancesFromModel.LaserRifleBeamUnion.Color = Color3.new(1, 0.164706, 0.180392)
		local explosion = createPart(rayPos, Vector3.new(.1,.1,.1), Color3.new(1, 0.223529, 0.235294), Enum.PartType.Ball)
		explosion.Parent = game.Workspace.Bullets
		--beam.Enabled = true
		task.wait(.05)
		--part0:Destroy()
		--part1:Destroy()
		explosion:Destroy()
		requiredInstancesFromModel.LaserRifleBeamUnion.Color = requiredInstancesFromModel.PreviousColor
	else
		--local part0, part1, attachment0, attachment1 = createAttachmentParts(requiredInstancesFromModel.LaserRifleBeamUnion.Position+requiredInstancesFromModel.LaserRifleBeamUnion.CFrame.LookVector, rayPos)
		--local beam = createBeam(attachment0, attachment1, beam_settings)
		--GETS ALL NEEDED VARIABLES
		createLighting(requiredInstancesFromModel.LaserRifleBeamUnion.Position, rayPos, 15, displacement, Color3.new(1, 0.164706, 0.180392))
		--beam.Parent = part0
		requiredInstancesFromModel.LaserRifleBeamUnion.Color = Color3.new(1, 0.164706, 0.180392)
		local explosion = createPart(rayPos, Vector3.new(.1,.1,.1), Color3.new(1, 0.227451, 0.239216), Enum.PartType.Ball)
		explosion.Parent = game.Workspace.Bullets
		--beam.Enabled = true
		npc_model.HumanoidRootPart.Fired.Playing = true
		task.wait(.05)
		--part0:Destroy()
		--part1:Destroy()
		explosion:Destroy()
		requiredInstancesFromModel.LaserRifleBeamUnion.Color = requiredInstancesFromModel.PreviousColor
	end
end
renderFunctions["TANK"] = function(CFrame_Barrel, unit, i, rayInstance, rayPos, serialNumber)
	
	local beam_settings = {
		["Width0"] = 1,
		["Width1"] = 1,
		["LightInfluence"] = 1,
		["Color"] = ColorSequence.new(Color3.new(0.298039, 0.811765, 1))
	}
	
	local npc_model = game.Workspace.Client_AI:FindFirstChild("NPC_"..serialNumber)
	local requiredInstancesFromModel = {
		["RotatorJoint_HingeConstraint"] = npc_model.RotatorJoint.HingeConstraint,
		["AngularVelocityValue"] = 20,
		["LoadingAudio"] = npc_model.HumanoidRootPart.Loading,
		["FiredAudio"] = npc_model.HumanoidRootPart.Fired
	}
	
	if i == true then
		local part0, part1, attachment0, attachment1 = createAttachmentParts(npc_model.C1.Position, rayPos)
		local beam = createBeam(attachment0, attachment1, beam_settings)
		requiredInstancesFromModel.LoadingAudio.Playing = true
		
		--GETS ALL NEEDED VARIABLES
		requiredInstancesFromModel.RotatorJoint_HingeConstraint.AngularVelocity = requiredInstancesFromModel.AngularVelocityValue
		beam.Parent = part0
		
		task.wait(0.01)
		local explosion = createPart(rayPos, Vector3.new(4,4,4), Color3.new(0.223529, 1, 0.882353), Enum.PartType.Ball)
		beam.Enabled = true
		requiredInstancesFromModel.RotatorJoint_HingeConstraint.AngularVelocity = 20
		requiredInstancesFromModel.FiredAudio.Playing = true
		task.wait(1)
		explosion:Destroy()
		part1:Destroy()
		part0:Destroy()
		task.wait(3)
		requiredInstancesFromModel.RotatorJoint_HingeConstraint.AngularVelocity = 0
	else
		local part0, part1, attachment0, attachment1 = createAttachmentParts(npc_model.C1.Position, rayPos)
		local beam = createBeam(attachment0, attachment1, beam_settings)
		--GETS ALL NEEDED VARIABLES
		requiredInstancesFromModel.LoadingAudio.Playing = true
		beam.Parent = part0
		requiredInstancesFromModel.RotatorJoint_HingeConstraint.AngularVelocity = requiredInstancesFromModel.AngularVelocityValue
		task.wait(0.01)
		local explosion = createPart(rayPos, Vector3.new(4,4,4), Color3.new(0.223529, 1, 0.882353), Enum.PartType.Ball)
		beam.Enabled = true
		requiredInstancesFromModel.RotatorJoint_HingeConstraint.AngularVelocity = 20
		requiredInstancesFromModel.FiredAudio.Playing = true
		task.wait(1)
		explosion:Destroy()
		part1:Destroy()
		part0:Destroy()
		task.wait(3)
		requiredInstancesFromModel.RotatorJoint_HingeConstraint.AngularVelocity = 0
	end
end


renderFunctions["NORMAL"] = function(CFrame_Barrel, unit, i, rayInstance, rayPos, serialNumber)
	local beam_settings = {["Width0"]=0.05,["Width1"]=.3, ["Time"]=0.02, ["TransparencySetting"] = 0.05}
	if i == true then
		
		local attachment0 = Instance.new("Attachment")
		local attachment1 = Instance.new("Attachment")
		local partA0 = Instance.new("Part")
		local partA1 = Instance.new("Part")
		partA0.Anchored = true
		partA1.Anchored = true

		partA0.Transparency = 1
		partA1.Transparency = 1

		partA0.CFrame = CFrame_Barrel
			--[[local c_FireEffect = fire_effect_gui:Clone()
			c_FireEffect.Enabled = true
			c_FireEffect.Parent = partA0]]
		partA1.Position = unit

		partA0.CanCollide = false
		partA1.CanCollide = false

		partA0.CanTouch = false
		partA1.CanTouch = false

		attachment0.Parent = partA0
		attachment1.Parent = partA1

		partA0.Parent = game.Workspace.Bullets
		partA1.Parent = game.Workspace.Bullets


		local particle_emit = muzzle_flash_particle_emitter:Clone()
		particle_emit.Parent = partA0
		particle_emit:Emit(2)
		task.wait()
		local beam = Instance.new("Beam")
		beam.Name = tostring(player)
		beam.Parent = attachment0
		beam.Attachment0 = attachment0
		beam.Attachment1 = attachment1
		beam.LightInfluence = 1
		beam.Width0 = beam_settings.Width0
		beam.Width1 = beam_settings.Width1
		beam.Transparency = NumberSequence.new(beam_settings.TransparencySetting)
		task.spawn(function()
			local distance = (partA0.Position-partA1.Position).Magnitude
			task.wait()
			local tween = ts:Create(partA0, TweenInfo.new(beam_settings.Time * (distance/20), Enum.EasingStyle.Exponential, Enum.EasingDirection.In, 0, false), {Position = partA1.Position})
			tween:Play()
			tween.Completed:Wait()
			partA0:Destroy()
			partA1:Destroy()
		end)
	else
		local smoke = game.ReplicatedStorage:FindFirstChild("Smoke", true):Clone()
		local attachment0 = Instance.new("Attachment")
		local attachment1 = Instance.new("Attachment")
		local partA0 = Instance.new("Part")
		local partA1 = Instance.new("Part")
		partA0.Anchored = true
		partA1.Anchored = true
			--[[local c_FireEffect = fire_effect_gui:Clone()
			c_FireEffect.Enabled = true
			c_FireEffect.Parent = partA0]]
		partA0.Transparency = 1
		partA1.Transparency = 1

		partA0.CFrame = CFrame_Barrel
		partA1.Position = rayPos

		partA0.CanCollide = false
		partA1.CanCollide = false

		partA0.CanTouch = false
		partA1.CanTouch = false

		attachment0.Parent = partA0
		attachment1.Parent = partA1

		partA0.Parent = game.Workspace.Bullets
		partA1.Parent = game.Workspace.Bullets




		local beam = Instance.new("Beam")
		beam.Name = tostring(player)
		beam.Parent = attachment0
		beam.Attachment0 = attachment0
		beam.Attachment1 = attachment1
		beam.LightInfluence = 1
		beam.Width0 = beam_settings.Width0
		beam.Width1 = beam_settings.Width1
		beam.Transparency = NumberSequence.new(beam_settings.TransparencySetting)
		smoke.Parent = game.Workspace.Bullets
		smoke.Position = rayPos
		if rayInstance ~= nil then
			smoke.Smoke.Color = ColorSequence.new(rayInstance.Color)				
		end


		local particle_emit = muzzle_flash_particle_emitter:Clone()
		particle_emit.Parent = partA0
		particle_emit:Emit(2)
		task.wait()
		task.spawn(function()
			local distance = (partA0.Position-partA1.Position).Magnitude
			task.wait()
			local tween = ts:Create(partA0, TweenInfo.new(beam_settings.Time * (distance/20), Enum.EasingStyle.Exponential, Enum.EasingDirection.In, 0, false), {Position = partA1.Position})
			tween:Play()
			tween.Completed:Wait()
			partA0:Destroy()
			partA1:Destroy()
		end)

		smoke.Smoke:Emit(10)
		task.wait(0.1)

		task.wait(3.4)
		smoke:Destroy()
	end
end





















local function rayCast(point1, point2, ignore)
	local raycast_params = RaycastParams.new()
	raycast_params.FilterType = Enum.RaycastFilterType.Exclude
	raycast_params.FilterDescendantsInstances = ignore
	return(workspace:Raycast(point1, (point2-point1), raycast_params))
end

game.ReplicatedStorage.Gun_Events:FindFirstChild("Bullet_Whizz", true).OnClientEvent:Connect(function()
	local a = script.Bullet_Whizz:Clone()
	a.Parent = game.Players.LocalPlayer.Character
	a:Destroy()
end)
local function init(rayPos, CFrame_Barrel, unit, player, i, gun, rayInstance, serialNumber)
	if table.find(special_rigs, gun) ~= nil then
		
		renderFunctions[render_type_settings[tostring(gun)]["RENDERTYPE?"]](CFrame_Barrel, unit, i, rayInstance, rayPos, serialNumber)
		return
	end
	if gun.Parent ~= game.ReplicatedStorage.Tools then
		if type(player) ~= "string" then
			if player:IsA("Humanoid") then
				local found
				for i, rig_ in pairs(game.Workspace.Rigs:GetChildren()) do
					if player:IsDescendantOf(rig_) then
						player = rig_
						found = true
					end
				end
				if found == nil then
					return
				end
			end
		end
	end
	
	if tostring(player) == tostring(game.Players.LocalPlayer.Name) then
		local FiringAnimation = script.Animations["Gun Animation"][tostring(gun.Name)]["Shooting_Animation"]
		local animation = nil
		local animator = game.Players.LocalPlayer.Character.Humanoid.Animator
		for i, animation_track in pairs(animator:GetPlayingAnimationTracks()) do
			if animation_track.Animation.AnimationId == FiringAnimation.AnimationId then
				
				animation = animation_track
				break
			end
		end
		
		if animation == nil then
			animation = animator:LoadAnimation(FiringAnimation)
			animation.Priority = Enum.AnimationPriority.Action3
			animation.Looped = false
		end
		if animation.IsPlaying == false then
			animation:Play()
		end
		
		
	
	end
	if serialNumber ~= nil then
		local rig = game.Workspace.Client_AI:FindFirstChild("NPC_"..serialNumber)
		if rig == nil then
		else
			CFrame_Barrel = rig:FindFirstChildWhichIsA("Tool").Barrel.CFrame
		end
	end
	task.spawn(function()
		local gun_ = gun
		if type(gun_) == "string" then
			
		else
			gun_ = gun_.Name
		end
		
		renderFunctions[render_type_settings[tostring(gun_)]["RENDERTYPE?"]](CFrame_Barrel, unit, i, rayInstance, rayPos, serialNumber)
	end)
	task.spawn(function()
		local sound = gun.Barrel.SoundTrack:FindFirstChildWhichIsA("Sound"):Clone()
		sound.Parent = gun
		sound.PlayOnRemove = true
		sound:Destroy()
		gun.Barrel.Flash.Enabled = true
		if gun.Barrel:FindFirstChild("Extra_Effect") ~= nil then
			gun.Barrel.Extra_Effect.ImageLabel.Visible = true
		end
		task.wait(0.08)
		gun.Barrel.Flash.Enabled = false
		if gun.Barrel:FindFirstChild("Extra_Effect") ~= nil then
			gun.Barrel.Extra_Effect.ImageLabel.Visible = false
			gun.Barrel.Extra_Effect.ImageLabel.Rotation = math.random(0,360)
		end
	end)
end
local tool_directory = nil
local tool = nil
local tool_deactivated = nil
local active = false
local fired = false
local gui_button_on = nil
local gui_button_off = nil
local gui_button_toggle = nil
local last_seat_condition = false
local reloadCondition = nil
local reloadAudioFolder = script.Parent.ReloadAudios
local task_client = task.spawn(function()
	
	game.Players.LocalPlayer.Character.DescendantAdded:Connect(function(descendant)
		
		if descendant:IsA("Tool") then
			
			local suc, err = pcall(function()
				tool:Disconnect()
			end)
			local suc, err = pcall(function()
				reloadCondition:Disconnect()
			end)
			local suc, err = pcall(function()
				tool_deactivated:Disconnect()
			end)
			local suc, err = pcall(function()
				gui_button_on:Disconnect()
			end)
			local suc, err = pcall(function()
				gui_button_off:Disconnect()
			end)
			tool_deactivated = nil
			tool_directory = nil
			tool = nil
			gui_button_toggle = nil
			
			if descendant:FindFirstChild("Barrel") ~= nil then
				tool_directory = descendant
				local s,e=pcall(function()
					tool_deactivated = tool_directory.Deactivated:Connect(function()
						active = false
					end)
					if descendant:FindFirstChild("Melee")~=nil then
						script.Parent.Main_Frame.FireButton.Visible=false
						script.Parent.Main_Frame.Reload_Button.Visible=false
					else
						script.Parent.Main_Frame.FireButton.Visible=true
						script.Parent.Main_Frame.Reload_Button.Visible=true
					end
					reloadCondition = descendant.SystemValues.Reloading.Changed:Connect(function()
						if tostring(tool_directory.SystemValues.Reloading.Value) == "False" then
							return
						else
							reloadAudioFolder[tostring(descendant.Name)].Playing = true
						end
					end)
					tool = tool_directory.Activated:Connect(function()
						
						if player.Character.Humanoid.Sit == true then
						elseif (player.Character.Head.CFrame.Position - camera.CFrame.Position).Magnitude < 1 then
						elseif user_input_service.TouchEnabled and not user_input_service.KeyboardEnabled and not user_input_service.MouseEnabled then
							humanoidRootPart.CFrame = CFrame.lookAt(humanoidRootPart.Position, humanoidRootPart.Position+camera.CFrame.LookVector*Vector3.new(1,0,1))
							humanoidRootPart.Parent.Humanoid.CameraOffset = Vector3.new(3, 0, 0)
						elseif not user_input_service.TouchEnabled and user_input_service.KeyboardEnabled and user_input_service.MouseEnabled then
							humanoidRootPart.CFrame = CFrame.lookAt(humanoidRootPart.Position, (mouse.Hit.Position*Vector3.new(1,0,1))+Vector3.new(0,humanoidRootPart.Position.Y, 0))
						end
						


						active = true
						local vector = Vector3.new(0,0,0)
						local x=0
						while (active == true) do
							vector=game.Players.LocalPlayer.Character.Humanoid.CameraOffset:Lerp(Vector3.new(0, 0, -x/15), .25)
							
							game.Players.LocalPlayer.Character.Humanoid.CameraOffset=vector
							if tostring(tool_directory.SystemValues.Reloading.Value) == "Reloading" or tostring(tool_directory.SystemValues.Reloading.Value) == "True" or tonumber(tool_directory.SystemValues.CurrentAmmo.Value) < 1 then
								task.wait(0.25)
								x=0
							else
								
								if fired == true then
									task.wait(0.1)
								else
									local barrel = tool_directory:FindFirstChild("Barrel", true)
									local unit = (barrel.CFrame.LookVector*400)+barrel.Position

									local ray = rayCast(barrel.Position, unit, {game.Players.LocalPlayer.Character, game.Workspace.Bullets, game.Workspace.Camera_Angles, game.Workspace.Maps.Node, game.Workspace.Maps.BaseplateMap})
									if ray == nil then
										init(nil, barrel.CFrame, unit, tostring(game.Players.LocalPlayer.Name), true, tool_directory)
									else
										init(ray.Position, barrel.CFrame, unit, tostring(game.Players.LocalPlayer.Name), false, tool_directory, ray.Instance)
									end
									ts:Create(game.Players.LocalPlayer.PlayerGui.Player_Screen.FiringEffect, TweenInfo.new(tool_directory.Settings.Debounce.Value/2, Enum.EasingStyle.Linear, Enum.EasingDirection.InOut, 0, true), {BackgroundTransparency=0.5}):Play()
									
									fired = true
									if x<25 then
										x+=1
									end
									
									task.wait(tool_directory.Settings.Debounce.Value)
									fired = false
								end
							end


						end
					end)

					gui_button_on = script.Parent.Main_Frame.FireButton.MouseEnter:Connect(function()

						gui_button_toggle = true
						while (gui_button_toggle == true) do
							if tostring(tool_directory.SystemValues.Reloading.Value) == "Reloading" or tostring(tool_directory.SystemValues.Reloading.Value) == "True" or tonumber(tool_directory.SystemValues.CurrentAmmo.Value) < 1 then
								task.wait(0.25)
							else
								if fired == true then
									task.wait(0.1)
								else
									fired = true
									task.wait(tool_directory.Settings.Debounce.Value)
									fired = false
								end
							end


						end
					end)
					gui_button_off = script.Parent.Main_Frame.FireButton.MouseLeave:Connect(function()
						gui_button_toggle = false
					end)


				
				end)
			end	
		end
	end)
	game.Players.LocalPlayer.Character.DescendantRemoving:Connect(function(descendant)

		if descendant:IsA("Tool") then
			local suc, err = pcall(function()
				tool:Disconnect()
			end)
			local suc, err = pcall(function()
				reloadCondition:Disconnect()
			end)
			local suc, err = pcall(function()
				tool_deactivated:Disconnect()
			end)
			local suc, err = pcall(function()
				gui_button_on:Disconnect()
			end)
			local suc, err = pcall(function()
				gui_button_off:Disconnect()
			end)
			tool_deactivated = nil
			tool_directory = nil
			tool = nil
			gui_button_toggle = nil
		end
	end)
	local spam_filter = {}
	events.Render_Particles.OnClientEvent:Connect(function(rayPos, CFrame_Barrel, unit, player, i, gun, serialNumber)
		
		if type(gun) == "string" then
			if table.find(special_rigs, gun) == nil then
				gun = game.ReplicatedStorage.Tools:FindFirstChild(gun)
			end
			if player == nil then
				init(rayPos, CFrame_Barrel, unit, player, i, gun, nil, serialNumber)
			end
			return
		else
			if player == tostring(game.Players.LocalPlayer.Name) and gun.Name ~= "Turret" then
				return
			end

		end
		
		
		local rig
		
		if type(player) ~= "string" and gun.Name ~= "Turret" then
			
			if player:IsA("Humanoid") then


				for i, rig_ in pairs(game.Workspace.Rigs:GetChildren()) do
					if player:IsDescendantOf(rig_) then
						rig = rig_
					end
				end
				for i, rig_ in pairs(game.Workspace.Client_AI:GetChildren()) do
					if player:IsDescendantOf(rig_) then
						rig = rig_
					end
				end
				if rig == nil then
					return
				end
			else
				if (game.Players:FindFirstChild(player)).Character:FindFirstChild(tostring(gun.Name)) == nil then
					return
				end
			end
		else
			if (game.Players:FindFirstChild(player)).Character:FindFirstChild(tostring(gun.Name)) == nil and gun.Name ~= "Turret" then
				return
			end
		end
		
		if rig == nil and gun.Name ~= "Turret" then
			if spam_filter[player] == nil then
				spam_filter[player] = 0
			end
			spam_filter[player] += 1
			if (spam_filter[player] >= 3) then
				return
			end
		end
		
		init(rayPos, CFrame_Barrel, unit, player, i, gun)
		
		if rig == nil then
			task.spawn(function()
				task.wait(gun.Settings.Debounce.Value)
				if gun.Name ~= "Turret" then
					spam_filter[player] -= 1
				end
			end)
		end
		
	end)
end)
repeat task.wait(0.1) until game.Players.LocalPlayer.Character.Humanoid ~= nil
game.Players.LocalPlayer.Character.Humanoid.Died:Connect(function()
	script.Parent.Main_Frame.FireButton.Visible = false
	script.Parent.Main_Frame.Reload_Button.Visible = false
	script.Parent.Main_Frame.Aim_Button.Visible = false
	task.cancel(task_client)
end)
