--!native
if not game.Loaded then
	game.Loaded:Wait()
end
for i, child in pairs(game.Workspace.Bullets:GetChildren()) do
	child:Destroy()
end
local Render_Particles = game.ReplicatedStorage.Gun_Events:FindFirstChild("Render_Particles", true)
local FiresystemSpatialQueries = require(game.ReplicatedStorage.FiresystemSpatialQueries)
local frame_fps = 0.172

local server_invoke_fired = game.ReplicatedStorage:FindFirstChild("System_Gun_Button", true)

--UPDATE HERE

local leftHandBooleanValue = game.Players.LocalPlayer.Character:FindFirstChild("LeftHand")
local renderFunctions = {}

local pool_system = require(script.Pool)
local pool = pool_system.new()
task.spawn(function()
	pool:RegisterType("Part", Instance.new("Part"), 50)
	local ball_template = Instance.new("Part")
	ball_template.Shape = "Ball"
	pool:RegisterType("Ball", ball_template, 20)
	local cylinder_template = Instance.new("Part")
	cylinder_template.Shape = "Cylinder"
	pool:RegisterType("Cylinder", cylinder_template, 20)
	pool:RegisterType("BloodVFX", script.Templates.Blood, 20)
	pool:RegisterType("Sparks", script.Templates.Sparks, 20)
	pool:RegisterType("Explosion", script.Templates.Explosion, 20)
	pool:RegisterType("BlueExplosion", script.Templates.BlueExplosion, 20)
	--pool:RegisterType("ExplosiveBullet", script.Templates.ExplosiveBullet, 20)
end)
-- Variables
local function emitBlueExplosion(position:Vector3)
	local explosion = pool:Get("BlueExplosion")
	explosion.Position = position
	explosion.Parent = game.Workspace.Bullets
	for i, child in pairs(explosion:GetDescendants()) do
		if child:IsA("ParticleEmitter") then
			child:Emit(100)
		end
	end
	task.delay(2, function()
		pool:Release(explosion)
	end)
end
local function emitExplosion(position:Vector3)
	local explosion = pool:Get("Explosion")
	explosion.Position = position
	explosion.Parent = game.Workspace.Bullets
	for i, child in pairs(explosion:GetDescendants()) do
		if child:IsA("ParticleEmitter") then
			child:Emit(100)
		end
	end
	task.delay(2, function()
		pool:Release(explosion)
	end)
end
local ts = game:GetService("TweenService")
local camera = game.Workspace.CurrentCamera


local muzzle_flash_particle_emitter = game.ReplicatedStorage.Misc.MuzzleFlash.ParticleEmitter
local fire_effect_gui = script.FireEffectGUI


local player = game.Players.LocalPlayer


repeat task.wait(.1) until player.Character:FindFirstChild("HumanoidRootPart") ~= nil
local humanoidRootPart = player.Character.HumanoidRootPart


local mouse = player:GetMouse()
local camera = game.Workspace.CurrentCamera

local user_input_service = game:GetService("UserInputService")

--Regular Functionalities
local function CreateAfterImage(model, lifetime)
	lifetime = lifetime or 0.5

	-- Clone the model
	local clone = model:Clone()
	clone.Parent = game.Workspace.Bullets

	-- Remove scripts from clone
	for _, obj in ipairs(clone:GetDescendants()) do
		if obj:IsA("Script") or obj:IsA("LocalScript") or obj:IsA("ModuleScript") then
			obj:Destroy()
		end
	end

	-- Anchor all parts and make them non-collidable
	for _, obj in ipairs(clone:GetDescendants()) do
		if obj:IsA("BasePart") then
			obj.Anchored = true
			obj.CanCollide = false
			obj.CanTouch = false
			obj.CanQuery = false

			local tween = ts:Create(
				obj,
				TweenInfo.new(lifetime),
				{Transparency = 1}
			)
			tween:Play()
		end
	end
	-- Fade decals/textures too
	for _, obj in ipairs(clone:GetDescendants()) do
		if obj:IsA("Decal") or obj:IsA("Texture") then
			ts:Create(
				obj,
				TweenInfo.new(lifetime),
				{Transparency = 1}
			):Play()
		end
	end
	game.Debris:AddItem(clone, lifetime)
end

local function FlashHighlight(model, duration, color)
	if not color then
		color = Color3.fromRGB(255, 0, 0)
	end
	local highlight = Instance.new("Highlight")
	highlight.Adornee = model
	highlight.FillColor = color
	highlight.OutlineColor = color
	highlight.FillTransparency = 0.5
	highlight.OutlineTransparency = 1
	highlight.Parent = model
	
	local tween = ts:Create(
		highlight,
		TweenInfo.new(duration),
		{
			FillTransparency = 1,
			OutlineTransparency = 1
		}
	)
	
	tween:Play()
	tween.Completed:Wait()
	
	highlight:Destroy()
end
local AnimationCache = {}

local function PlayAnimation(animator: Animator, animation: Animation): AnimationTrack
	local track = AnimationCache[animation]
	
	if not track then
		track = animator:LoadAnimation(animation)
		AnimationCache[animation] = track
	end
	
	if not track.IsPlaying then
		track.Priority = Enum.AnimationPriority.Action3
		track:Play()
	end
	
	return track
end
local function rayCast(point1, point2, ignore)
	local raycast_params = RaycastParams.new()
	raycast_params.FilterType = Enum.RaycastFilterType.Exclude
	raycast_params.FilterDescendantsInstances = ignore
	return(workspace:Raycast(point1, (point2-point1), raycast_params))
end

local function getCylinder(position:Vector3, color:Color3, transparency:number, height:number, radius:number, canCollide:boolean)
	local part = pool:Get("Cylinder")
	part.Anchored = true
	part.CanCollide = canCollide
	part.CanQuery = false
	part.Color = color
	part.Transparency = transparency
	part.Size = Vector3.new(height, radius*2, radius*2)
	part.CFrame = CFrame.new(position)*CFrame.Angles(0,0,math.rad(90))
	part.Parent = game.Workspace.Bullets
	return part
end
local function createLighting(startPos:Vector3,endPos:Vector3,segments:number, displacement:number, color: Color3)
	if not segments then
		segments = 12
	end
	if not displacement then
		displacement = 2
	end
	local points = {}
	local s,e=pcall(function()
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
			
			local part = pool:Get("Part")
			
			part.Size = Vector3.new(.2,.2,distance)
			part.Material = Enum.Material.Neon
			part.Color = color
			part.Anchored = true
			part.CanCollide = false
			part.CanQuery = false
			part.CastShadow=false
			part.CFrame = CFrame.lookAt(p1,p2)*CFrame.new(0,0,-distance/2)
			part.Parent = game.Workspace.Bullets
			game.Debris:AddItem(part, .1)
		end
	end)
end

local function createAttachmentParts(startPoint:Vector3, endPoint:Vector3)
	local attachment0 = Instance.new("Attachment")
	local attachment1 = Instance.new("Attachment")
	local partA0 = pool:Get("Part")
	local partA1 = pool:Get("Part")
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
local function createTrail(position:Vector3)
	local part = pool:Get("Part")
	part.Transparency = 1
	part.CanCollide=false
	part.CanQuery=false
	part.Anchored=true
	part.Massless=true
	part.Position=position
	local attachmentTop = Instance.new("Attachment")
	attachmentTop.Position=Vector3.new(0,.1,0)
	attachmentTop.Parent = part
	local attachmentBottom = Instance.new("Attachment")
	attachmentBottom.Position = Vector3.new(0,-.1,0)
	attachmentBottom.Parent=part

	local trail=Instance.new("Trail")
	trail.Attachment0=attachmentTop
	trail.Attachment1=attachmentBottom
	trail.Lifetime=.1
	trail.LightEmission=1
	trail.FaceCamera=true
	
	trail.Color=ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 230, 100)),
		ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 50, 0))
	})
	trail.Transparency=NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0),
		NumberSequenceKeypoint.new(1,1)
	})
	trail.WidthScale = NumberSequence.new({
		NumberSequenceKeypoint.new(0, .01),
		NumberSequenceKeypoint.new(.5, 1),
		NumberSequenceKeypoint.new(1, .01)
	})
	trail.Parent=part
	return part
end
-- BLOCK, BALL
local function createPart(position:Vector3, size:Vector3, color:Color3, shape)
	local part
	if shape == Enum.PartType.Ball then
		part = pool:Get("Ball")
	else
		part = pool:Get("Part")
	end
	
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
renderFunctions["CYBORG"] = function(CFrame_Barrel, i, rayInstance, rayPos, serialNumber, variant)
	local npc_model = game.Workspace.Client_AI:FindFirstChild("NPC_"..serialNumber)
	local animator = npc_model.AnimationController.Animator
	local animations = {
		["LeftArmPunch"] = npc_model.Animations.LeftArmPunch,
		["RightArmPunch"] = npc_model.Animations.RightArmPunch,
		["AOE Animation"] = npc_model.Animations.AoeAnimation
	}
	local startPOS = npc_model.Torso.Position
	local endPOS = rayPos
	local bullet_part = createPart(startPOS, Vector3.new(1,1,1), Color3.new(0.65098, 0.294118, 0.054902), Enum.PartType.Ball)
	bullet_part.Transparency = 0.25
	bullet_part.Parent = game.Workspace.Bullets
	local function update(pos)
		task.wait()
		task.wait()
		bullet_part.Position=pos
	end
	local function hit(ray)
		task.wait()
		task.wait()
		pool:Release(bullet_part)
		if ray == nil then
			return
		end
		--[[local explosion = createPart(ray.Position, Vector3.new(25,25,25), Color3.new(1, 0.419608, 0.152941), Enum.PartType.Ball)
		explosion.Transparency = 0.8
		local explosion2 = createPart(ray.Position, Vector3.new(25/2,25/2,25/2), Color3.new(1, 0.419608, 0.152941), Enum.PartType.Ball)
		explosion2.Transparency = 0.8
		local explosion3 = createPart(ray.Position, Vector3.new(25/4,25/4,25/4), Color3.new(1, 0.419608, 0.152941), Enum.PartType.Ball)
		explosion3.Transparency = 0.8]]
		emitExplosion(ray.Position)
		local audio = script["Explosion Blast Impact Boom"]:Clone()
		audio.Parent = npc_model
		game.Debris:AddItem(audio, .1)
		task.wait(1)
		--[[pool:Release(explosion)
		pool:Release(explosion2)
		pool:Release(explosion3)]]
	end
	if variant == "RFireball" then
		local track = PlayAnimation(animator, animations.RightArmPunch)
		track.Priority = Enum.AnimationPriority.Action4
		startPOS = npc_model.RightLowerArm.Position
		local ignore ={game.Workspace.Bullets, game.Workspace.Camera_Angles, game.Workspace.Maps.Node, game.Workspace.Maps.BaseplateMap, game.Workspace.Client_AI}

		local velocity, end_calculated_position = FiresystemSpatialQueries.CalculateVelocityWithEndDirection(startPOS, endPOS, 9.8, .7)


		FiresystemSpatialQueries.FireProjectileRayCast(startPOS, end_calculated_position, velocity, 9.8, 400, ignore, hit, update)
		return
	end

	if variant == "LFireball" then
		local track = PlayAnimation(animator, animations.LeftArmPunch)
		track.Priority = Enum.AnimationPriority.Action4
		startPOS = npc_model.LeftLowerArm.Position
		local ignore ={game.Workspace.Bullets, game.Workspace.Camera_Angles, game.Workspace.Maps.Node, game.Workspace.Maps.BaseplateMap, game.Workspace.Client_AI}

		local velocity, end_calculated_position = FiresystemSpatialQueries.CalculateVelocityWithEndDirection(startPOS, endPOS, 9.8, .7)


		FiresystemSpatialQueries.FireProjectileRayCast(startPOS, end_calculated_position, velocity, 9.8, 400, ignore, hit, update)
		return
	end

	if variant == "AOE" then
		local track = PlayAnimation(animator, animations["AOE Animation"])
		track.Priority = Enum.AnimationPriority.Action4
		local audio = script["Energized"]:Clone()
		audio.Parent = npc_model
		game.Debris:AddItem(audio, .05)
		local __condition__ = true
		task.spawn(function()
			while task.wait(.55) do
				FlashHighlight(npc_model, .5)
				if __condition__ == false then
					break
				end
			end
		end)
		bullet_part.Size = Vector3.new(8,8,8)
		local factor = 190
		local explosion = createPart(bullet_part.Position, Vector3.new(factor,factor,factor), Color3.new(1, 0.419608, 0.152941), Enum.PartType.Ball)
		explosion.Transparency = 0.8
		local explosion2 = createPart(bullet_part.Position, Vector3.new(factor/2,factor/2,factor/2), Color3.new(1, 0.419608, 0.152941), Enum.PartType.Ball)
		explosion2.Transparency = 0.8
		local explosion3 = createPart(bullet_part.Position, Vector3.new(factor/4,factor/4,factor/4), Color3.new(1, 0.419608, 0.152941), Enum.PartType.Ball)
		explosion3.Transparency = 0.8
		local audio = script["Explosion Blast Impact Boom"]:Clone()
		audio.Parent = npc_model
		game.Debris:AddItem(audio, .1)
		task.wait(5.5)
		__condition__ = false
		track:Stop()
		pool:Release(bullet_part)
		pool:Release(explosion)
		pool:Release(explosion2)
		pool:Release(explosion3)
		return
	end
end
renderFunctions["DRONE"] = function(CFrame_Barrel, i, rayInstance, rayPos, serialNumber)
	local npc_model = game.Workspace.Client_AI:FindFirstChild("NPC_"..serialNumber)
	local barrel = npc_model.Barrel
	local bullet_part = createTrail(barrel.Position)
	local trail = bullet_part:WaitForChild("Trail")
	trail.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 255, 255)),
		ColorSequenceKeypoint.new(1, Color3.fromRGB(0, 0, 0))
	})
	npc_model.HumanoidRootPart.Fired.Playing = true
	task.wait()
	
	bullet_part.Parent = game.Workspace.Bullets
	local prevPos=barrel.Position

	local function update(pos)
		task.wait()
		task.wait()
		bullet_part.Position=pos
	end

	local function hit()
		for i, child in pairs(bullet_part:GetChildren()) do
			game.Debris:AddItem(child, 0.05)
		end
		pool:Release(bullet_part)

	end
	local ignore ={game.Workspace.Bullets, game.Workspace.Camera_Angles, game.Workspace.Maps.Node, game.Workspace.Maps.BaseplateMap, game.Workspace.Client_AI}
	

	FiresystemSpatialQueries.FireProjectileRayCast(barrel.Position, rayPos, 100, 0, 400, ignore, hit, update)
	
end
renderFunctions["SPIDERMECH"] = function(CFrame_Barrel, i, rayInstance, rayPos, serialNumber)
	local beam_settings = {
		["Width0"] = .5,
		["Width1"] = .5,
		["LightInfluence"] = 1,
		["Color"] = ColorSequence.new(Color3.new(1, 0.0666667, 0.0823529)),
		["Transparency"] = NumberSequence.new(0, .25, .5, .75)
	}
	local npc_model = game.Workspace.Client_AI:FindFirstChild("NPC_"..serialNumber)
	local firing_animation:Animation = npc_model.Firing
	local animator:Animator = npc_model.AnimationController:FindFirstChild("Animator")
	local track = PlayAnimation(animator, firing_animation)
	track.Looped=false
	track:AdjustSpeed(.7)
	track.Priority = Enum.AnimationPriority.Action3
	local requiredInstancesFromModel = {
		["LaserRifleBeamUnion"] = npc_model.LaserRifle.Laser_Barrel,
		["PreviousColor"] = npc_model.LaserRifle.Laser_Barrel.Color
	}
	local displacement = .5
	if i == true then
		
		npc_model.HumanoidRootPart.Fired.Playing = true
		
		createLighting(requiredInstancesFromModel.LaserRifleBeamUnion.Position-(((requiredInstancesFromModel.LaserRifleBeamUnion.CFrame.RightVector).Unit)*5), rayPos, 15, displacement, Color3.new(1, 0.164706, 0.180392))
		

		requiredInstancesFromModel.LaserRifleBeamUnion.Color = Color3.new(1, 0.164706, 0.180392)
		local explosion = createPart(rayPos, Vector3.new(.1,.1,.1), Color3.new(1, 0.223529, 0.235294), Enum.PartType.Ball)
		explosion.Transparency = 0.5
		explosion.Parent = game.Workspace.Bullets
		
		task.wait(.05)
		pool:Release(explosion)
		
		requiredInstancesFromModel.LaserRifleBeamUnion.Color = requiredInstancesFromModel.PreviousColor
	else
		
		createLighting(requiredInstancesFromModel.LaserRifleBeamUnion.Position-(((requiredInstancesFromModel.LaserRifleBeamUnion.CFrame.RightVector).Unit)*5), rayPos, 15, displacement, Color3.new(1, 0.164706, 0.180392))
		
		requiredInstancesFromModel.LaserRifleBeamUnion.Color = Color3.new(1, 0.164706, 0.180392)
		local explosion = createPart(rayPos, Vector3.new(.1,.1,.1), Color3.new(1, 0.227451, 0.239216), Enum.PartType.Ball)
		explosion.Transparency = 0.5
		explosion.Parent = game.Workspace.Bullets
		
		npc_model.HumanoidRootPart.Fired.Playing = true
		task.wait(.05)
		
		pool:Release(explosion)
		requiredInstancesFromModel.LaserRifleBeamUnion.Color = requiredInstancesFromModel.PreviousColor
	end
end
renderFunctions["TANK"] = function(CFrame_Barrel, i, rayInstance, rayPos, serialNumber)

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
		emitBlueExplosion(rayPos)
		
		beam.Enabled = true
		requiredInstancesFromModel.RotatorJoint_HingeConstraint.AngularVelocity = 20
		requiredInstancesFromModel.FiredAudio.Playing = true
		
		task.wait(1)
		
		for i, child in pairs(part1:GetChildren()) do
			game.Debris:AddItem(child, 0.05)
		end
		for i, child in pairs(part0:GetChildren()) do
			game.Debris:AddItem(child, 0.05)
		end
		task.wait(1)
		pool:Release(part1)
		pool:Release(part0)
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
		emitBlueExplosion(rayPos)
		
		beam.Enabled = true
	
		requiredInstancesFromModel.RotatorJoint_HingeConstraint.AngularVelocity = 20
		requiredInstancesFromModel.FiredAudio.Playing = true
		task.wait(1)
		for i, child in pairs(part1:GetChildren()) do
			game.Debris:AddItem(child, 0.05)
		end
		for i, child in pairs(part0:GetChildren()) do
			game.Debris:AddItem(child, 0.05)
		end
		task.wait(1)
		
		pool:Release(part1)
		pool:Release(part0)
		task.wait(3)
		requiredInstancesFromModel.RotatorJoint_HingeConstraint.AngularVelocity = 0
	end
end
renderFunctions["RUSHER"] = function(CFrame_Barrel, i, rayInstance, rayPos, serialNumber, variant)
	local npc_model = game.Workspace.Client_AI:FindFirstChild("NPC_"..serialNumber)
	local audio = script["CLAW SLASH"]:Clone()
	audio.Parent = npc_model
	game.Debris:AddItem(audio, .9)
	FlashHighlight(npc_model, .25,Color3.new(1, 1, 0.0392157))
	FlashHighlight(npc_model, .25,Color3.new(1, 0.592157, 0.258824))
	FlashHighlight(npc_model, .25,Color3.new(1, 0, 0.0156863))
	local animation = npc_model.Animations.Attack1
	local track = PlayAnimation(npc_model:FindFirstChild("AnimationController"):FindFirstChild("Animator"), animation)
	track.Priority=Enum.AnimationPriority.Action4
	
	
end
renderFunctions["EXPLOSIVEDRONE"] = function(CFrame_Barrel, i, rayInstance, rayPos, serialNumber)
	local npc_model = game.Workspace.Client_AI:FindFirstChild("NPC_"..serialNumber)
	local audio = script["Energized"]:Clone()
	audio.Parent = npc_model
	game.Debris:AddItem(audio, .05)
	FlashHighlight(npc_model, .5)
	FlashHighlight(npc_model, .5)
	FlashHighlight(npc_model, .5)
	task.wait()
	local rayPos = npc_model.HumanoidRootPart.Position
	emitExplosion(rayPos)
	
	local audio = script["Explosion Blast Impact Boom"]:Clone()
	audio.Parent = player.Character.HumanoidRootPart
	game.Debris:AddItem(audio, .1)
	task.wait(1)
	
	return
end
renderFunctions["CERBERUS"] = function(CFrame_Barrel, i, rayInstance, rayPos, serialNumber, variant)
	local npc_model = game.Workspace.Client_AI:FindFirstChild("NPC_"..serialNumber)
	if variant == "Pillars" then
		local audio = script["Energized"]:Clone()
		audio.Parent = npc_model
		game.Debris:AddItem(audio, .05)
		task.spawn(function()
			FlashHighlight(npc_model, .05)
			
		end)
		local cylinder = getCylinder(rayPos, Color3.new(1, 0.627451, 0.109804), 0.5, 10, 2, false)
		local function update(pos)
			task.wait()
			task.wait()
			cylinder.Position=pos
		end
		local function hit(ray)
			task.wait()
			task.wait()
			pool:Release(cylinder)
			if ray == nil then
				return
			end
			emitExplosion(ray.Position)
			
			local audio = script["Explosion Blast Impact Boom"]:Clone()
			audio.Parent = player.Character.HumanoidRootPart
			game.Debris:AddItem(audio, .1)
			task.wait(1)
			
		end
		local ignore ={game.Workspace.Bullets, game.Workspace.Camera_Angles, game.Workspace.Maps.Node, game.Workspace.Maps.BaseplateMap, game.Workspace.Client_AI}

		local velocity, end_calculated_position = FiresystemSpatialQueries.CalculateVelocityWithEndDirection(rayPos, rayPos*Vector3.new(1,0,1), 9.8, 0.7)


		FiresystemSpatialQueries.FireProjectileRayCast(rayPos, end_calculated_position, velocity, 9.8, 400, ignore, hit, update)
		return
	end
	if variant == "Stomp" then
		local audio = script["Energized"]:Clone()
		audio.Parent = npc_model
		game.Debris:AddItem(audio, .05)
		task.spawn(function()
			FlashHighlight(npc_model, .5)
			FlashHighlight(npc_model, .5)
			FlashHighlight(npc_model, .5)
			FlashHighlight(npc_model, .5)
		end)
		local animation = npc_model.Lunge
		local track = PlayAnimation(npc_model:FindFirstChild("AnimationController"):FindFirstChild("Animator"), animation)
		track.Priority=Enum.AnimationPriority.Action4
		track:AdjustSpeed(.75)
		task.wait(.6)
		emitBlueExplosion(rayPos)
		explosion3.Transparency = 0.8
		local audio = script["Explosion Blast Impact Boom"]:Clone()
		audio.Parent = player.Character.HumanoidRootPart
		game.Debris:AddItem(audio, .1)
		task.wait(1)
		
		return
	end
	local head = npc_model["Head".. tostring(math.random(1,3))]
	local startPOS = head.Bottom.Position
	local endPOS = rayPos
	local bullet_part = createPart(startPOS, Vector3.new(1,1,1), Color3.new(0.65098, 0.294118, 0.054902), Enum.PartType.Ball)
	bullet_part.Transparency = 0.25
	bullet_part.Parent = game.Workspace.Bullets
	local function update(pos)
		task.wait()
		task.wait()
		bullet_part.Position=pos
	end
	local track = PlayAnimation(npc_model:FindFirstChild("AnimationController"):FindFirstChild("Animator"), head.Animation)
	track.Priority=Enum.AnimationPriority.Action3
	track:AdjustSpeed(1.25)
	
	local audio = script["Energized"]:Clone()
	audio.Parent = npc_model
	game.Debris:AddItem(audio, .1)
	local function hit(ray)
		task.wait()
		task.wait()
		pool:Release(bullet_part)
		if ray == nil then
			return
		end
		emitExplosion(ray.Position)
		
		local audio = script["Explosion Blast Impact Boom"]:Clone()
		audio.Parent = player.Character.HumanoidRootPart
		game.Debris:AddItem(audio, .1)
		task.wait(1)
	
	end
	local ignore ={game.Workspace.Bullets, game.Workspace.Camera_Angles, game.Workspace.Maps.Node, game.Workspace.Maps.BaseplateMap, game.Workspace.Client_AI}
	
	local velocity, end_calculated_position = FiresystemSpatialQueries.CalculateVelocityWithEndDirection(startPOS, endPOS, 9.8, 0.7)
	
	
	FiresystemSpatialQueries.FireProjectileRayCast(startPOS, end_calculated_position, velocity, 9.8, 400, ignore, hit, update)
end
renderFunctions["SNIPER"] = function(CFrame_Barrel, i, rayInstance, rayPos, serialNumber)
	local npc_model = game.Workspace.Client_AI:FindFirstChild("NPC_"..serialNumber)
	local barrel = npc_model.Barrel
	local bullet_part = createTrail(barrel.Position)
	local trail = bullet_part:WaitForChild("Trail")
	trail.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 255, 255)),
		ColorSequenceKeypoint.new(1, Color3.fromRGB(0, 0, 0))
	})
	npc_model.HumanoidRootPart.Fired.Playing = true
	task.wait()

	bullet_part.Parent = game.Workspace.Bullets
	local prevPos=barrel.Position

	local function update(pos)
		task.wait()
		task.wait()
		bullet_part.Position=pos
	end

	local function hit()
		for i, child in pairs(bullet_part:GetChildren()) do
			game.Debris:AddItem(child, 0.05)
		end
		pool:Release(bullet_part)

	end
	local ignore ={game.Workspace.Bullets, game.Workspace.Camera_Angles, game.Workspace.Maps.Node, game.Workspace.Maps.BaseplateMap, game.Workspace.Client_AI}


	FiresystemSpatialQueries.FireProjectileRayCast(barrel.Position, rayPos, 100, 0, 400, ignore, hit, update)

end
renderFunctions["MUSKETEER"] = function(CFrame_Barrel, i, rayInstance, rayPos, serialNumber)
	local npc_model = game.Workspace.Client_AI:FindFirstChild("NPC_"..serialNumber)
	npc_model.Humanoid.WalkSpeed=100
	local t = task.spawn(function()
		while task.wait(.1) do
			CreateAfterImage(npc_model, .2)
		end
	end)
	npc_model.HumanoidRootPart.LungeAudio.Playing=true
	local lungeAnimation = npc_model.Animations.Lunge
	local anim = PlayAnimation(npc_model.Humanoid.Animator, lungeAnimation)
	anim.Priority = Enum.AnimationPriority.Action4
	anim.Looped = true
	task.wait(1.75)
	anim:Stop()
	task.cancel(t)
	npc_model.Humanoid.WalkSpeed=20
end
renderFunctions["HEAVYGUNNER"] = function(CFrame_Barrel, i, rayInstance, rayPos, serialNumber, variant)
	
	local npc_model = game.Workspace.Client_AI:FindFirstChild("NPC_"..serialNumber)
	local barrel = npc_model.Minigun
	if variant == "poweringUp" then
		npc_model.HumanoidRootPart.PoweringUp.Playing = true
		return
	end
	if variant == "poweringDown" then
		npc_model.HumanoidRootPart.Firing.Playing = false
		return
	end
	local firing_animation = npc_model.Animations.Firing
	local anim:AnimationTrack = PlayAnimation(npc_model.Humanoid.Animator, firing_animation)
	anim:AdjustSpeed(1.5)
	anim.Priority = Enum.AnimationPriority.Action4
	anim.Looped = false
	
	local bullet_part = createTrail(barrel.Position+Vector3.new(0,1,0))
	local trail = bullet_part:WaitForChild("Trail")
	trail.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 255, 255)),
		ColorSequenceKeypoint.new(1, Color3.fromRGB(0, 0, 0))
	})

	npc_model.HumanoidRootPart.Firing.Playing = true
	

	bullet_part.Parent = game.Workspace.Bullets
	local prevPos=barrel.Position

	local function update(pos)
		task.wait()
		task.wait()
		bullet_part.Position=pos
	end

	local function hit()
		for i, child in pairs(bullet_part:GetChildren()) do
			game.Debris:AddItem(child, 0.05)
		end
		pool:Release(bullet_part)

	end
	local ignore ={game.Workspace.Bullets, game.Workspace.Camera_Angles, game.Workspace.Maps.Node, game.Workspace.Maps.BaseplateMap, game.Workspace.Client_AI}


	FiresystemSpatialQueries.FireProjectileRayCast(barrel.Position+Vector3.new(0,1,0), rayPos, 250, 0, 400, ignore, hit, update)
end
renderFunctions["MELEE"] = function(melee, animationSwing, leftHandBooleanValue)
	local FiringAnimation = script.Animations["Gun Animation"][tostring(melee.Name)][tostring(animationSwing)]
	if leftHandBooleanValue.Value == true then
		FiringAnimation = script.Animations["Gun Animation Left Handed"][tostring(melee.Name)][tostring(animationSwing)]
	end
	local anim = PlayAnimation(game.Players.LocalPlayer.Character.Humanoid.Animator, FiringAnimation)
	anim.Priority = Enum.AnimationPriority.Action4
end

renderFunctions["NORMAL"] = function(startpos, endpos, ignore, player)
	
	if FiresystemSpatialQueries.IsThisPointNearLineOfFire(startpos, endpos, 50, game.Players.LocalPlayer.Character.HumanoidRootPart.Position) == false then
		return
	end
	if not player then
		task.wait()
		task.wait()
	end
	local u = (endpos-startpos).Unit
	local bullet_part = createTrail(startpos+u*1.5)
	
	bullet_part.Parent = game.Workspace.Bullets
	local isPlayer = function()
		if not player then
			return false
		end
		if tostring(player) == tostring(game.Players.LocalPlayer.Name) then
			local particle_emitter_overheat:ParticleEmitter = game.Players.LocalPlayer.Character:FindFirstChildWhichIsA("Tool").Barrel.OverHeat
			local particleEmitterFolderFlash = game.Players.LocalPlayer.Character:FindFirstChildWhichIsA("Tool").Barrel.MuzzleFlash
			if particle_emitter_overheat then
				particle_emitter_overheat:Emit(3)
			end
			if particleEmitterFolderFlash then
				particleEmitterFolderFlash.ParticleEmitter:Emit(1)
				particleEmitterFolderFlash.ParticleEmitter2:Emit(1)
				particleEmitterFolderFlash.ParticleEmitter3:Emit(1)
				particleEmitterFolderFlash.ParticleEmitter4:Emit(1)
				particleEmitterFolderFlash.ParticleEmitter5:Emit(1)	
			end
			return true
		else
			return false
		end
	end
	if isPlayer()==true then

		player.PlayerGui.CoreGameGUI.CrossHair.BackgroundColor3=Color3.new(1, 0, 0.0156863)
		task.wait(0.05)
		player.PlayerGui.CoreGameGUI.CrossHair.BackgroundColor3=Color3.new(1, 1, 1)
	end
	task.spawn(function()
		if not player then
			return
		end
		if tostring(player) == tostring(game.Players.LocalPlayer.Name) then
		else
			return
		end
		local s,e=pcall(function()
			local gun = game.Players:FindFirstChild(tostring(player)).Character:FindFirstChildWhichIsA("Tool")
			
			
			--Handle Animations

			local FiringAnimation = script.Animations["Gun Animation"][tostring(gun.Name)]["Shooting_Animation"]
			if leftHandBooleanValue.Value == true then
				FiringAnimation = script.Animations["Gun Animation Left Handed"][tostring(gun.Name)]["Shooting_Animation"]
			end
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
			
			
			--Handles visual effects, etc.
			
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
	end)
	local prevPos=startpos
	
	local function update(pos)
		if player==nil then
			task.wait()
			task.wait()
		end
		bullet_part.Position=pos
	end
	
	local function hit(ray)
		--local direction = (bullet_part.Position-startpos).Unit*2
		--bullet_part.Position=bullet_part.Position+direction
		
		if ray then
			local sparks
			if ray.Instance:FindFirstChild("Humanoid") ~= nil then
				sparks = pool:Get("BloodVFX")
			elseif ray.Instance.Parent:FindFirstChild("Humanoid") ~= nil then
				sparks = pool:Get("BloodVFX")
			else
				sparks = pool:Get("Sparks")
			end
			
			sparks.Position=ray.Position
			sparks.Parent = game.Workspace.Bullets
			sparks:FindFirstChildWhichIsA("Attachment"):FindFirstChildWhichIsA("ParticleEmitter"):Emit(5)
			task.spawn(function()
				task.wait(1)
				pool:Release(sparks)
			end)
		end
		for i, child in pairs(bullet_part:GetChildren()) do
			game.Debris:AddItem(child, 0.05)
		end
		pool:Release(bullet_part)
		
	end
	local ignore ={game.Players.LocalPlayer.Character, game.Workspace.Bullets, game.Workspace.Camera_Angles, game.Workspace.Maps.Node, game.Workspace.Maps.BaseplateMap}

	if isPlayer()==false then
		ignore ={game.Workspace.Bullets, game.Workspace.Camera_Angles, game.Workspace.Maps.Node, game.Workspace.Maps.BaseplateMap, game.Workspace.Client_AI}
	end
	
	FiresystemSpatialQueries.FireProjectileRayCast(startpos+u*1.5, endpos, 350, 0, 400, ignore, hit, update)
	
	
	
end


Render_Particles.OnClientEvent:Connect(function(startpos, endpos, i, rayInstance, rayPos, serialNumber, ignore, player, uniqueVisual)
	
	if tostring(player) == tostring(game.Players.LocalPlayer) then
		return
	end
	
	if not serialNumber then
		
		renderFunctions["NORMAL"](startpos,endpos,ignore,player)
		return
	end
	--local CFrame_Barrel
	
	if serialNumber ~= nil then
		local rig = game.Workspace.Client_AI:FindFirstChild("NPC_"..serialNumber)
		if rig == nil then
			return
		end
		if rig:FindFirstChild("Unique") == nil then
			if rig:FindFirstChildWhichIsA("Tool") ~= nil then
				local barrel = rig:FindFirstChildWhichIsA("Tool"):FindFirstChild("Barrel", true)
				if barrel then
					startpos = barrel.Position
				end
			end
			renderFunctions["NORMAL"](startpos,endpos,ignore,player)
			return
		end
		renderFunctions[string.upper(tostring(rig:FindFirstChild("Unique").Value))](nil, i, rayInstance, rayPos, serialNumber, uniqueVisual)
		return
	end
end)












local function recoilAsync(intensity, increment, time)
	for i=0, time, increment do
		local goal = camera.CFrame*CFrame.Angles(math.rad(intensity), 0, 0)
		local newCframeValue = camera.CFrame:Lerp(goal, i)
		camera.CFrame = newCframeValue
		game["Run Service"].RenderStepped:Wait()
	end
end





--IGNORE HANDLES OTHER STUFF
game.ReplicatedStorage.Gun_Events:FindFirstChild("Bullet_Whizz", true).OnClientEvent:Connect(function()
	local a = script.Bullet_Whizz:Clone()
	a.Parent = player.Character
	a:Destroy()
end)
task.spawn(function()
	local tool_directory = nil
	local tool = nil
	local tool_deactivated = nil
	local fired = false
	local gui_button_on = nil
	local gui_button_off = nil
	
	
	local reloadCondition = nil
	local reloadAudioFolder = script.Parent.ReloadAudios
	local player = game.Players.LocalPlayer
	print("Active")
	game.Players.LocalPlayer.Character.DescendantAdded:Connect(function(descendant)
		local active = false
		local gui_button_toggle = nil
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
				local barrel = tool_directory.Barrel
				local s,e=pcall(function()
					tool_deactivated = tool_directory.Deactivated:Connect(function()
						active = false
					end)
					if descendant:FindFirstChild("Melee")~=nil then
						game.Players.LocalPlayer.PlayerGui.WeaponGUI.Main_Frame.FireButton.Visible=true
						game.Players.LocalPlayer.PlayerGui.WeaponGUI.Main_Frame.Reload_Button.Visible=false
					else
						game.Players.LocalPlayer.PlayerGui.WeaponGUI.Main_Frame.FireButton.Visible=true
						game.Players.LocalPlayer.PlayerGui.WeaponGUI.Main_Frame.Reload_Button.Visible=true
					end
					reloadCondition = descendant.SystemValues.Reloading.Changed:Connect(function()
						if tostring(tool_directory.SystemValues.Reloading.Value) == "False" then
							return
						else
							reloadAudioFolder[tostring(descendant.Name)].Playing = true
						end
					end)
					
					local __isMelee__ = (descendant:FindFirstChild("Melee")~=nil)
					--FIRED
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
							if tostring(tool_directory.SystemValues.Reloading.Value) == "Reloading" or tostring(tool_directory.SystemValues.Reloading.Value) == "True" then
								task.wait(0.25)
								x=0
							else
								task.wait()
								if fired == true then
									task.wait(0.1)
								else

									fired = true
									if x<25 then
										x+=1
									end
									server_invoke_fired:FireServer(tostring(tool_directory.Name))
									if __isMelee__==false then
										renderFunctions["NORMAL"](barrel.Position, barrel.Position+((barrel.CFrame.LookVector).Unit*200),{player.Character, game.Workspace.Bullets, game.Workspace.Camera_Angles},player)
									else
										tool_directory.Melee.Animation.Value=tostring(tonumber(tool_directory.Melee.Animation.Value)+1)
										if tonumber(tool_directory.Melee.Animation.Value)>tool_directory.Melee.NumberOfAnimations.Value then
											tool_directory.Melee.Animation.Value="1"
										end
										renderFunctions["MELEE"](tool_directory, tool_directory.Melee.Animation.Value, leftHandBooleanValue)	
									end
									task.wait(tool_directory.Settings.Debounce.Value)
									fired = false
								end
							end
							local intensity = tool_directory.Settings.Intensity.Value
							task.spawn(function()
								if script.Parent.Parent.Parent.Camera_Settings.Aiming.Value == true then
									recoilAsync(intensity/2, 0.1, 0.5)
								else
									recoilAsync(intensity, 0.1, 0.5)
								end
							end)
						end
					end)

					--FIRED
					gui_button_on = game.Players.LocalPlayer.PlayerGui.WeaponGUI.Main_Frame.FireButton.MouseEnter:Connect(function()

						gui_button_toggle = true
						while (gui_button_toggle == true) do
							if tostring(tool_directory.SystemValues.Reloading.Value) == "Reloading" or tostring(tool_directory.SystemValues.Reloading.Value) == "True" or tonumber(tool_directory.SystemValues.CurrentAmmo.Value) < 1 then
								task.wait(0.25)
							else
								if fired == true then
									task.wait(0.1)
								else
									
									fired = true
									task.wait()
									server_invoke_fired:FireServer(tostring(tool_directory.Name))
									if __isMelee__==false then
										renderFunctions["NORMAL"](barrel.Position, barrel.Position+((barrel.CFrame.LookVector).Unit*200),{player.Character, game.Workspace.Bullets, game.Workspace.Camera_Angles},player)
									else
										tool_directory.Melee.Animation.Value=tostring(tonumber(tool_directory.Melee.Animation.Value)+1)
										renderFunctions["MELEE"](tool_directory, tool_directory.Melee.Animation.Value, leftHandBooleanValue)
									end
									local intensity = tool_directory.Settings.Intensity.Value
									task.spawn(function()
										if script.Parent.Parent.Parent.Camera_Settings.Aiming.Value == true then
											recoilAsync(intensity/2, 0.1, 0.5)
										else
											recoilAsync(intensity, 0.1, 0.5)
										end
									end)
									task.wait(tool_directory.Settings.Debounce.Value)
									fired = false
								end
							end


						end
					end)
					gui_button_off = game.Players.LocalPlayer.PlayerGui.WeaponGUI.Main_Frame.FireButton.MouseLeave:Connect(function()
						gui_button_toggle = false
					end)



				end)
				if not s then
					warn(e)
				end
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
end)


local firesystem_send_client_info = game.ReplicatedStorage:FindFirstChild("System_Info_Gun", true)
local main_frame = game.Players.LocalPlayer.PlayerGui.WeaponGUI.Main_Frame
local special_handles = {}

special_handles["Turret"] = function(model:Model)
	main_frame.Visible = true
	local connections = {}
	connections[1] = firesystem_send_client_info.OnClientEvent:Connect(function(__type__:string, model:Model)
		if tostring(model.Name) == tostring(model.Name) then
			game.Players.LocalPlayer.PlayerGui.WeaponGUI.Main_Frame.FireButton.Visible=false
			game.Players.LocalPlayer.PlayerGui.WeaponGUI.Main_Frame.Reload_Button.Visible=false
			main_frame.Visible = false
			if __type__ == nil then
				for i, connection in pairs(connections) do
					connection:Disconnect()
				end
			end
		end
	end)
	local settings = {
		["CurrentAmmo"] = model.SystemValues.CurrentAmmo,
		["Mags"] = model.SystemValues.Mags,
		["Reloading"] = model.SystemValues.Reloading,
		["Debounce"] = model.Settings.Debounce,
		["ReloadTime"] = model.Settings.ReloadTime
	}
	game.Players.LocalPlayer.PlayerGui.WeaponGUI.Main_Frame.FireButton.Visible=true
	game.Players.LocalPlayer.PlayerGui.WeaponGUI.Main_Frame.Reload_Button.Visible=true
	local function self_renderVisuals(model:Model)
		local barrel = model:FindFirstChild("Barrel", true)
		local sound = barrel:FindFirstChildWhichIsA("Sound", true):Clone()
	
		sound.Parent = player.Character
		sound:Destroy()
		local unit = (barrel.CFrame.LookVector)*100+barrel.Position
		local ignore = {player.Character, game.Workspace.Bullets, game.Workspace.Camera_Angles}
		renderFunctions.NORMAL(barrel.Position, unit, ignore, player)
		
	end
	connections[2] = model:FindFirstChild("SystemValues").CurrentAmmo.Changed:Connect(function()
		main_frame.CurrentAmmo.Text = tostring(settings.CurrentAmmo.Value)
	end)
	connections[3] = settings.Mags.Changed:Connect(function()
		main_frame.Mags.Text = tostring(settings.Mags.Value)
	end)
	local active = false
	connections[4] = main_frame.FireButton.MouseEnter:Connect(function()
		active = true
		while active == true do
			if tonumber(settings.CurrentAmmo.Value) <= 0 then
				task.wait(settings.Debounce.Value)
				continue
			end
			server_invoke_fired:FireServer("Turret")
			self_renderVisuals(model)
			task.wait(settings.Debounce.Value)
		end
	end)
	connections[5] = main_frame.FireButton.MouseLeave:Connect(function()
		active = false
	end)
	connections[6] = mouse.Button1Down:Connect(function()
		active = true
		while active == true do
			if tonumber(settings.CurrentAmmo.Value) <= 0 then
				task.wait(settings.Debounce.Value)
				continue
			end
			server_invoke_fired:FireServer("Turret")
			self_renderVisuals(model)
			task.wait(settings.Debounce.Value)
		end
	end)
	connections[7] = mouse.Button1Up:Connect(function()
		active = false
	end)
end

firesystem_send_client_info.OnClientEvent:Connect(function(__type__:string, model:Model)
	if __type__ == nil then
		return
	end
	special_handles[tostring(__type__)](model)
end)
local lastHealth = 100
local __player__humanoid__ = game.Players.LocalPlayer.Character:WaitForChild("Humanoid")
__player__humanoid__:GetPropertyChangedSignal("Health"):Connect(function()
	if __player__humanoid__.Health < lastHealth then
		local bloodVFX = pool:Get("BloodVFX")
		bloodVFX.CFrame = CFrame.new(game.Players.LocalPlayer.Character.HumanoidRootPart.Position)
		bloodVFX.Parent = game.Workspace.Bullets
		bloodVFX.Attachment.Blood:Emit(150)
		task.wait(3)
		pool:Release(bloodVFX)
	end
end)
