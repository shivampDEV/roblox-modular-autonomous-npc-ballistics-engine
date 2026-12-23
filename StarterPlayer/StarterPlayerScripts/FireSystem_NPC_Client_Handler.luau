--!native
if not game.Loaded then
	game.Loaded:Wait()
end

local ReplicatedStorage = game:GetService("ReplicatedStorage")

repeat task.wait(.1) until game.Players.LocalPlayer.Character ~= nil
repeat task.wait(.1) until game.Players.LocalPlayer.Character.Humanoid ~= nil

local data_pathway = ReplicatedStorage.NPC_Networking_Events:WaitForChild("FireSystemNPC_DataPathway")

local fireSystemNPC = ReplicatedStorage.ClientVisualNPCs:WaitForChild("Rig1")

local SerializationLibary = require(game.ReplicatedStorage.SerializationLibrary) -- Module
local npc_DB = game.ReplicatedStorage.FireSystemNPC_DB
local register = {}
local animationCache = {}



local animations = {
	["Admin Weapon"] = {
		["Holding"] = "rbxassetid://16847797888",
		["Reloading"] = "rbxassetid://16862199719"
	},
	["Axe"] = {
		["Holding"] = "rbxassetid://137680963909073"
	},
	["Pistol"] = {
		["Holding"] = "rbxassetid://16847797888",
		["Reloading"] = "rbxassetid://16862199719",
		["Firing"] = "rbxassetid://109314909111628"
	},
	["SMG"] = {
		["Holding"] = "rbxassetid://93976968288850",
		["Reloading"] = "rbxassetid://133121105725672",
		["Firing"] = "rbxassetid://119927177725954"
	},
	["Dragunov"] = {
		["Holding"] = "rbxassetid://93976968288850",
		["Reloading"] = "rbxassetid://133121105725672",
		["Firing"] = "rbxassetid://119927177725954"
	}
}
local rigAnimations = {
	["SpiderMech"] = {
		["Running"] = "rbxassetid://109877112603197",
		["Firing"] = 0,
		["Holding"] = "rbxassetid://89925224835827"
	},
	["Cerberus"] = {
		["Running"] = "rbxassetid://103070811096961",
		["Holding"] = 0
	},
	["Rusher"] = {
		["Running"] = "rbxassetid://82664853878232",
		["Holding"] = "rbxassetid://71639007170002"
	},
	["Cyborg"] = {
		["Holding"] = "rbxassetid://136458893770975",
		["Running"] = "rbxassetid://80253367930368"
	},
	["Musketeer"] = {
		["Holding"] = "rbxassetid://105313072877504",
		["Running"] = "rbxassetid://116060768657244"
	},
	["HeavyGunner"] = {
		["Holding"] = "rbxassetid://93642184259905",
		["Running"] = "rbxassetid://108332059075210"
	}
}
local tween_service = game:GetService("TweenService")
--EXTRA VISUAL FUNCTIONS:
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

			local tween = tween_service:Create(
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
			tween_service:Create(
				obj,
				TweenInfo.new(lifetime),
				{Transparency = 1}
			):Play()
		end
		if obj:IsA("Sound") then
			obj.PlayOnRemove=false
		end
	end
	game.Debris:AddItem(clone, lifetime)
end
local binaryString
local binaryUpdated = false
local function bufferToBinaryString(myBuffer)
	local result ={}
	local bufferSize = buffer.len(myBuffer)
	for byteOffset=0,bufferSize-1 do
		local byteValue=buffer.readu8(myBuffer,byteOffset)
		for bitIndex=0,7 do
			local bitMask = bit32.lshift(1,7-bitIndex)
			local isBitSet=bit32.band(byteValue,bitMask) ~= 0
			table.insert(result, isBitSet and "1" or "0")
		end
	end
	return table.concat(result)
end
local function RagdollCharacter(character)
	local humanoid = character:FindFirstChildOfClass("Humanoid")
	if not humanoid then
		return
	end
	
	humanoid.BreakJointsOnDeath = false
	humanoid:ChangeState(Enum.HumanoidStateType.Physics)
	
	for _, motor in ipairs(character:GetDescendants()) do
		if motor:IsA("Motor6D") then
			local attachment0 = Instance.new("Attachment")
			local attachment1 = Instance.new("Attachment")
			
			attachment0.CFrame = motor.C0
			attachment1.CFrame = motor.C1
			
			attachment0.Parent = motor.Part0
			attachment1.Parent = motor.Part1
			
			local socket = Instance.new("BallSocketConstraint")
			socket.Attachment0 = attachment0
			socket.Attachment1 = attachment1
			socket.LimitsEnabled = true
			socket.UpperAngle = 45
			socket.TwistLimitsEnabled = true
			socket.TwistLowerAngle = -20
			socket.TwistUpperAngle = 20
			socket.Parent = motor.Parent
			
			motor:Destroy()
		end
	end
end
game.ReplicatedStorage.Data_Events.NetworkTraffic_NPC_Tracker_DB.OnClientEvent:Connect(function(bfr)
	task.wait()
	binaryString = (bufferToBinaryString(bfr))
	binaryUpdated = true
end)
local function move(ai:BasePart, destination:Vector3)
	local MOVE_SPEED = 30
	if ai.Speed ~= nil then
		MOVE_SPEED = ai.Speed.Value
	end
	
	local TICK_RATE = 0.05
	
	local cframe_dest = CFrame.new(destination) * ai.CFrame.Rotation
	if math.abs((ai.Position-destination).Magnitude) > 0.5 then
		cframe_dest = CFrame.new(destination) * CFrame.lookAt(Vector3.new(1,0,1)*ai.Position, destination*Vector3.new(1,0,1)).Rotation
	end
	local t = tween_service:Create(ai, TweenInfo.new((math.abs((ai.Position-destination).Magnitude))/MOVE_SPEED), {CFrame = cframe_dest})
	t:Play()
	t.Completed:Wait()
	
	
	return true
end
local function moveByVector(ai:BasePart, destination:Vector3)
	local MOVE_SPEED = 35
	if ai.Speed ~= nil then
		MOVE_SPEED = ai.Speed.Value
	end
	
	local TICK_RATE = 0.02
	

	
	local t = tween_service:Create(ai, TweenInfo.new((math.abs((ai.Position-destination).Magnitude))/MOVE_SPEED), {CFrame = CFrame.new(destination)})
	t:Play()
	t.Completed:Wait()

	return true
end
local function extract_npc_data(data, npc_serial_id) return data[npc_serial_id] end
local function does_NPC_exist_on_client(npc_serial_id)
	if register[npc_serial_id] == nil then
		return false
	else
		return true
	end
end -- Checks if the npc's model already exists on the client


local function register_npc(npc_serial_id, position:Vector3, __type__) -- Registers a new npc on the client
	if __type__ == nil then
		register[npc_serial_id] = fireSystemNPC:Clone()
		register[npc_serial_id].Parent = game.Workspace.Client_AI
		register[npc_serial_id].Name = "NPC_"..tostring(npc_serial_id)
		register[npc_serial_id]:PivotTo(CFrame.new(position))
		animationCache[npc_serial_id] = {}
		return true
	else
		register[npc_serial_id] = game.ReplicatedStorage.ClientVisualNPCs:FindFirstChild(__type__):Clone()
		register[npc_serial_id].Parent = game.Workspace.Client_AI
		register[npc_serial_id].Name = "NPC_"..tostring(npc_serial_id)
		register[npc_serial_id]:PivotTo(CFrame.new(position))
		animationCache[npc_serial_id] = {}
		return true
	end
	
end

local function update_npc_position(npc_serial_id, position:Vector3) -- Updates the position of a rig
	
	register[npc_serial_id].Humanoid:MoveTo(position)
end

local function getNPC_Rig_from_register(serialNumber) -- Gets the client's rig of a npc
	return register[serialNumber]
end
local function clearAnimationOfNPC(serialNumber) -- Clears all animations of a npc
	local rig = getNPC_Rig_from_register(serialNumber)
	local humanoid = rig.Humanoid
	local animator = humanoid:WaitForChild("Animator")
	for y, animation in pairs(animator:GetPlayingAnimationTracks()) do
		animation:Stop()
	end
	return true
end
local function clearSpecificAnimationOfNPC(serialNumber, animation_name:string) -- Clears a specific animation of a npc
	local rig = getNPC_Rig_from_register(serialNumber)
	local humanoid = rig.Humanoid
	local animator = humanoid:WaitForChild("Animator")
	for y, animation in pairs(animator:GetPlayingAnimationTracks()) do
		if tostring(animation.Name) == animation_name then
			animation:Stop()
		end
	end
	return true
end


local function animateNPC(serialNumber, animation:Animation) -- Animates the npc
	local rig = getNPC_Rig_from_register(serialNumber)
	local humanoid = rig.Humanoid
	local animator = humanoid:WaitForChild("Animator")
	
	local await_func = clearSpecificAnimationOfNPC(serialNumber, tostring(animation.Name))
	repeat task.wait(.05) until await_func == true
	
	local __loaded__anim__ = animator:LoadAnimation(animation)
	__loaded__anim__:Play()
	return __loaded__anim__
end



--Data Stream
--******************************************************************************************
-- Data structure
local function loadAnimationToNPC(npc, id: number, looped: boolean, priority: Enum.AnimationPriority)
	local animator = npc.Humanoid:WaitForChild("Animator")
	local animation = Instance.new("Animation")
	animation.AnimationId = id
	local loaded_animation: Animation = animator:LoadAnimation(animation)
	loaded_animation.Priority = priority
	loaded_animation.Looped = looped
	return loaded_animation
end
local function getAnimationFromNPCLoaded(npc, id)
	
	local animator = npc.Humanoid:WaitForChild("Animator")
	local animation = nil
	for i, track in pairs(animator:GetPlayingAnimationTracks()) do
		if track.Animation.AnimationId == id then
			animation = track
			break
		end
	end
	return animation
end

local function attachToolToNPC(npc_serial_id, tool:Tool)
	local npc = getNPC_Rig_from_register(npc_serial_id)
	local right_arm = npc:FindFirstChild("Right Arm")
	local handle = tool.Handle
	tool.Parent = npc
	local grip = Instance.new("Weld")
	grip.Name = "RightGrip"
	grip.Part0 = right_arm
	grip.Part1 = handle
	grip.C0 = CFrame.new(0,-1,0)*CFrame.Angles(math.rad(-90),0,0)
	grip.Parent = right_arm
end









local distance_limit = 50
local bufferSize = 5

local client_rig_folder = game.Workspace.Client_AI

--HANDLE ANIMATIONS HERE
client_rig_folder.ChildAdded:Connect(function(child)
	
	local events = {}
	if child:FindFirstChild("Unique") ~= nil then
		if rigAnimations[tostring(child:FindFirstChild("Unique").Value)] ~= nil then
		else
			return
		end
		local animation_controller = child:FindFirstChildWhichIsA("AnimationController",true)
		if not animation_controller then
			animation_controller = child:FindFirstChildWhichIsA('Humanoid'):WaitForChild("Animator")
		end
		local animation_holder = Instance.new("Animation")
		local animation_holder_holding = Instance.new("Animation")
		
		animation_holder_holding.AnimationId = rigAnimations[tostring(child:FindFirstChild("Unique").Value)]["Holding"]
		
		local s,e=pcall(function()
			local holding_anim = animation_controller:LoadAnimation(animation_holder_holding)
			holding_anim.Looped = true
			holding_anim.Priority = Enum.AnimationPriority.Action
			holding_anim:Play()
		end)
		animation_holder.AnimationId = rigAnimations[tostring(child:FindFirstChild("Unique").Value)]["Running"]
		local running_anim = animation_controller:LoadAnimation(animation_holder)
		running_anim.Priority = Enum.AnimationPriority.Action3
		running_anim.Looped=true
		events[1] = child.HumanoidRootPart:GetPropertyChangedSignal("Position"):Connect(function()
			local current_pos = child.HumanoidRootPart.Position
			local sound:Sound = child.HumanoidRootPart:FindFirstChild("Walking")
			if child.Unique.Value == "Rusher" then
				CreateAfterImage(child, .5)
			end
			if sound ~= nil then
				sound.Playing = true
			end
			if running_anim.IsPlaying == false then
				running_anim:Play()
				
				running_anim:AdjustSpeed(0.5)
				if child.Unique.Value == "Rusher" then
					running_anim:AdjustSpeed(1.5)

				end
			end
			task.wait(0.75)
			if math.abs((current_pos-child.HumanoidRootPart.Position).Magnitude) <= 1 then
				running_anim:Stop()
				if sound ~= nil then
					sound.Playing = false
				end
			end
		end)
		
	end
	if child:FindFirstChild("Humanoid") ~= nil and child:FindFirstChild("Animate") ~= nil then
	else
		return
	end
	
	local running_animation_of_npc_id = child.Animate.run.RunAnim.AnimationId
	
	events[1] = child.Humanoid.Running:Connect(function(speed)
		
		local anim = getAnimationFromNPCLoaded(child, running_animation_of_npc_id)
		if speed > 0.1 then
		else
			if anim ~= nil then
				anim:Stop()
			end
			return
		end
		
		if anim == nil then
			loadAnimationToNPC(child, running_animation_of_npc_id, true, Enum.AnimationPriority.Action2):Play()
			return
		else
			if anim.IsPlaying == true then
				return
			else
				anim:Play()
				return
			end
		end
		
	end)
	child.Humanoid.Died:Connect(function()
		for i, event in pairs(events) do
			event:Disconnect()
		end
		return
	end)
	
end)


local function shatterSpecialRig(npc)
	for i, part in pairs(npc:GetDescendants()) do
		if part:IsA("BasePart") or part:IsA("UnionOperation") then
			part.CanCollide=true
			part.Massless=true
		end
	end
	for i, part in pairs(npc:GetDescendants()) do
		if part:IsA("Motor6D") or part:IsA("Weld") or part:IsA("WeldConstraint") then
			part:Destroy()
		end
	end
	for i, part in pairs(npc:GetDescendants()) do
		if part:IsA("BasePart") or part:IsA("UnionOperation") then
			local randomX = math.random(-100, 100)
			local randomY = math.random(10, 100)
			local randomZ = math.random(-100, 100)
			local direction = Vector3.new(randomX,randomY,randomZ).Unit
			part.AssemblyLinearVelocity=direction*10
			part.AssemblyAngularVelocity=Vector3.new(math.random(-20,20),math.random(-20,20),math.random(-20,20))
		end
	end
end
local function calculateAngleTo(npc, subject)
	local startPos = Vector2.new(npc.HumanoidRootPart.Position.X, npc.HumanoidRootPart.Position.Z)
	local targetPos = Vector2.new(subject.X, subject.Z)
	local toTarget = (targetPos-startPos).Unit
	local tankLook = Vector2.new(npc.HumanoidRootPart.CFrame.LookVector.X, npc.HumanoidRootPart.CFrame.LookVector.Z).Unit

	local angleRad = math.atan2(toTarget.Y, toTarget.X)-math.atan2(tankLook.Y, tankLook.X)
	local angleDeg = math.deg(angleRad)
	angleDeg = (angleDeg+180)%360 - 180
	
	return angleDeg
end


local task_manager = {}
local death_register = {}
local function isNpcActive(str, index)
	local status = string.sub(str, index, index)
	return status == "1"
end
local refresh_rate = 600
local refreshing = false
local prev = os.clock()
local skipIndexes = {}
local fire_system_npc_database = game.ReplicatedStorage.FireSystemNPC_DB
data_pathway.OnClientEvent:Connect(function(data, delta)
	 -- gets the updated health and stuff of npcs
	local data_size = buffer.len(data)/bufferSize
	npc_DB = fire_system_npc_database
	
	-- data is updated and tis size decreases when an npc dies, but this is not reflected onto the client
	local npc_serial_id = 0
	local index = 0
	local limit = data_size
	for i, tasks in pairs(task_manager) do
		local status = coroutine.status(tasks)
		if status == "dead" then
			continue
		end
		task.cancel(tasks)
	end
	table.clear(task_manager)
	
	
	repeat task.wait() until binaryUpdated ~= false
	local current_binary:string = binaryString
	binaryUpdated = false
	for i, bit in string.split(current_binary, "") do
		if table.find(skipIndexes, i) ~= nil then
			continue
		end
		if isNpcActive(current_binary, i) then
			continue
		end
		if register[i] then
			if register[i]:FindFirstChild("Humanoid") ~= nil then
				register[i].Humanoid.Health=1
			end
			if register[i]:FindFirstChild("Unique") ~= nil then
				if table.find(death_register, i) == nil then

					table.insert(death_register, i)
					local npc_m = game.Workspace.Client_AI:FindFirstChild("NPC_"..tostring(i))

					for z, part in pairs(npc_m:GetDescendants()) do
						if part:IsA("BasePart") then
							part.Transparency = .5
							part.Material = Enum.Material.CorrodedMetal

						end
						if part:IsA("UnionOperation") then
							part.UsePartColor=true
							part.Transparency = .5
							part.Material = Enum.Material.CorrodedMetal
						end
					end
					shatterSpecialRig(npc_m)
				end

				
				table.insert(skipIndexes, i)
				continue
			else
				local npc_m = game.Workspace.Client_AI:FindFirstChild("NPC_"..tostring(i))
				RagdollCharacter(npc_m)
				table.insert(skipIndexes,i)
				continue
			end
		end
	end
	local total_in_npc_database = #npc_DB:GetChildren()
	while index < limit do
		index += 1
		
		if does_NPC_exist_on_client(index) == false then
		else
			
			if isNpcActive(current_binary, index) then
				
			else
				
				if total_in_npc_database==index then
					return
				end
				limit+=1
				continue
			end
			
		end
		
		npc_serial_id += 1
		local base = (npc_serial_id-1)*bufferSize
		local rightShoulderC0_DegreeVariant = (buffer.readu8(data, base))
		
		
		local x,y,z = SerializationLibary.unpackPositionXYZ(buffer.readu32(data, base+1))
		
		local position = Vector3.new(x,y,z)
		local npc_settings = npc_DB[tostring(index)]
		local reg_check = false
		if not npc_settings then
			continue
		end
		task.spawn(function()
			if does_NPC_exist_on_client(index) == false then

				if npc_settings:FindFirstChild("SpecialRig") ~= nil then

					--SPECIAL NPC LIKE TANKS

					
					reg_check = register_npc(index, position, npc_settings["SpecialRig"].Value)
					if npc_settings["SpecialRig"].Value == "Cerberus" then
						repeat task.wait(.1) until reg_check == true
						task.wait()
						local npc = getNPC_Rig_from_register(index)
						local animator :Animator= npc.AnimationController.Animator
						local anim_idle = npc.Animations.Idle
						local loaded_animation = animator:LoadAnimation(anim_idle)
						loaded_animation.Priority = Enum.AnimationPriority.Idle
						loaded_animation.Looped = true
						loaded_animation:Play()
						loaded_animation:AdjustSpeed(.5)
					end
				else
					reg_check = register_npc(index, position)
					repeat task.wait(.1) until reg_check == true

					local tool = game.ReplicatedStorage.Tools:FindFirstChild(npc_settings.Tool_.Value):Clone()
					repeat task.wait(.1) until register[index] ~= nil
					attachToolToNPC(index, tool)
					loadAnimationToNPC(register[index], animations[tostring(npc_settings.Tool_.Value)].Holding, true, Enum.AnimationPriority.Action3):Play()
				end

			else
				local s,response=pcall(function()
					local npc = getNPC_Rig_from_register(index)

					if math.abs((position-getNPC_Rig_from_register(index).HumanoidRootPart.Position).Magnitude) > distance_limit then
						if npc_settings:FindFirstChild("SpecialRig") ~= nil then
							if npc_settings["SpecialRig"].Value == "SpiderMech" then
								npc:PivotTo(CFrame.new(position+Vector3.new(0,3,0)))
								return true
							end
						end
						
						npc:PivotTo(CFrame.new(position))
						return true
					end
					if npc_settings:FindFirstChild("SpecialRig") ~= nil then
						if npc_settings.Health.Value <= 0 then
							npc.Health.Value = 1
						else
							npc.Health.Value = npc_settings.Health.Value
						end


						--SPECIAL NPC LIKE TANKS
						local subject
						local subject_model
						for i, plr in pairs(game.Players:GetChildren()) do
							if plr.Character ~= nil then
								if subject == nil then
									subject = plr.Character.HumanoidRootPart.Position
									subject_model = plr.Character
								else
									if math.abs((subject-position).Magnitude) > math.abs((plr.Character.HumanoidRootPart.Position-position).Magnitude) then
										subject = plr.Character.HumanoidRootPart.Position
										subject_model = plr.Character
									end
								end
							end
						end
						--UPDATE HERE
						if npc_settings["SpecialRig"].Value == "Rusher" then
							table.insert(task_manager, task.spawn(function() move(npc.HumanoidRootPart, position+Vector3.new(0,3.5,0)) end))
						end
						if npc_settings["SpecialRig"].Value == "Cyborg" then
							table.insert(task_manager, task.spawn(function() move(npc.HumanoidRootPart, position+Vector3.new(0,0.1,0)) end))
						end
						if npc_settings["SpecialRig"].Value == "Drone" or npc_settings["SpecialRig"].Value == "ExplosiveDrone" then
							table.insert(task_manager, task.spawn(function() move(npc.HumanoidRootPart, position+Vector3.new(0,5,0)) end))
						end
						if npc_settings["SpecialRig"].Value == "Cerberus" then
							local tankPos = Vector2.new(npc.HumanoidRootPart.Position.X, npc.HumanoidRootPart.Position.Z)
							local targetPos = Vector2.new(subject.X, subject.Z)
							local toTarget = (targetPos-tankPos).Unit
							local tankLook = Vector2.new(npc.HumanoidRootPart.CFrame.LookVector.X, npc.HumanoidRootPart.CFrame.LookVector.Z).Unit

							local angleRad = math.atan2(toTarget.Y, toTarget.X)-math.atan2(tankLook.Y, tankLook.X)
							local angleDeg = math.deg(angleRad)
							
							angleDeg = (angleDeg+180)%360 - 180
							npc.HumanoidRootPart.HingeConstraint.TargetAngle = -angleDeg
							table.insert(task_manager, task.spawn(function() moveByVector(npc.HumanoidRootPart, position+Vector3.new(0,.5,0)) end))
						end
						if npc_settings["SpecialRig"].Value == "SpiderMech" then
							local tankPos = Vector2.new(npc.HumanoidRootPart.Position.X, npc.HumanoidRootPart.Position.Z)
							local targetPos = Vector2.new(subject.X, subject.Z)
							local toTarget = (targetPos-tankPos).Unit
							local tankLook = Vector2.new(npc.HumanoidRootPart.CFrame.LookVector.X, npc.HumanoidRootPart.CFrame.LookVector.Z).Unit

							local angleRad = math.atan2(toTarget.Y, toTarget.X)-math.atan2(tankLook.Y, tankLook.X)
							local angleDeg = math.deg(angleRad)
							angleDeg = (angleDeg+180)%360 - 180
							npc.RotatorFolder.Rotator.HingeConstraint.TargetAngle = -angleDeg
							table.insert(task_manager, task.spawn(function() moveByVector(npc.HumanoidRootPart, position+Vector3.new(0,-1.75,0)) end))
						end
						if npc_settings["SpecialRig"].Value == "Sniper" or npc_settings["SpecialRig"].Value == "Musketeer" or npc_settings["SpecialRig"].Value == "HeavyGunner" then
							
							update_npc_position(index, position)


							npc.Humanoid.Health = npc_settings.Health.Value


							-- Updates Orientation


							npc.Torso["Right Shoulder"].C0 = CFrame.new(Vector3.new(1, 0.5, 0))*CFrame.Angles(0, math.rad(90), math.rad(rightShoulderC0_DegreeVariant)-math.rad(90))
							npc.Torso["Left Shoulder"].C0 = CFrame.new(Vector3.new(-1, 0.5, 0))*CFrame.Angles(0, math.rad(-90), -math.rad(rightShoulderC0_DegreeVariant)+math.rad(90))
							npc.Torso["Neck"].C0 = CFrame.new(Vector3.new(0, 1, 0))*CFrame.Angles((math.rad(rightShoulderC0_DegreeVariant)/3)+math.rad(90)-math.rad(30), math.rad(180), 0)
							local subject
							for i, plr in pairs(game.Players:GetChildren()) do
								if plr.Character ~= nil then
									if subject == nil then
										subject = plr.Character.HumanoidRootPart.Position
									else
										if math.abs((subject-position).Magnitude) > math.abs((plr.Character.HumanoidRootPart.Position-position).Magnitude) then
											subject = plr.Character.HumanoidRootPart.Position
										end
									end
								end
							end
							local diff = (subject)-npc["Right Arm"].Position
							local angle = math.atan2(diff.X, diff.Z)
							local align_orientation = npc.HumanoidRootPart:FindFirstChild("AlignOrientation")
							align_orientation.CFrame = CFrame.Angles(0, angle+math.rad(180), 0)
						end
						if npc_settings["SpecialRig"].Value == "Tank" then
							local tankPos = Vector2.new(npc.HumanoidRootPart.Position.X, npc.HumanoidRootPart.Position.Z)
							local targetPos = Vector2.new(subject.X, subject.Z)
							local toTarget = (targetPos-tankPos).Unit
							local tankLook = Vector2.new(npc.HumanoidRootPart.CFrame.LookVector.X, npc.HumanoidRootPart.CFrame.LookVector.Z).Unit

							local angleRad = math.atan2(toTarget.Y, toTarget.X)-math.atan2(tankLook.Y, tankLook.X)
							local angleDeg = math.deg(angleRad)
							angleDeg = (angleDeg+180)%360 - 180
							npc.Base.HingeConstraint.TargetAngle = -angleDeg

							task.spawn(function()
								local rparams = RaycastParams.new()
								rparams.FilterType=Enum.RaycastFilterType.Exclude

								rparams.FilterDescendantsInstances = {game.Workspace.Client_AI, game.Workspace.Bullets}
								local ray = workspace:Raycast(position, (subject-position), rparams)
								if ray == nil then
								else
									if ray.Instance:IsDescendantOf(subject_model) then
										if subject_model ~= nil then
											local hrp = subject_model:FindFirstChild("HumanoidRootPart")
											if hrp ~= nil then
												local attachment = hrp:FindFirstChild("Attachment")
												if attachment ~= nil then
													npc.RotatorJoint.Beam.Attachment1 = attachment
												else
													npc.RotatorJoint.Beam.Attachment1 = nil
												end
											else
												npc.RotatorJoint.Beam.Attachment1 = nil
											end
										else
											npc.RotatorJoint.Beam.Attachment1 = nil
										end
									end
									task.wait(.25)
									npc.RotatorJoint.Beam.Attachment1 = nil
								end
							end)

							npc.Health.Value = npc_settings.Health.Value
							table.insert(task_manager, task.spawn(function() move(npc.HumanoidRootPart, position) end))
						end




					else
						update_npc_position(index, position)


						npc.Humanoid.Health = npc_settings.Health.Value


						-- Updates Orientation


						npc.Torso["Right Shoulder"].C0 = CFrame.new(Vector3.new(1, 0.5, 0))*CFrame.Angles(0, math.rad(90), math.rad(rightShoulderC0_DegreeVariant)-math.rad(90))
						npc.Torso["Left Shoulder"].C0 = CFrame.new(Vector3.new(-1, 0.5, 0))*CFrame.Angles(0, math.rad(-90), -math.rad(rightShoulderC0_DegreeVariant)+math.rad(90))
						npc.Torso["Neck"].C0 = CFrame.new(Vector3.new(0, 1, 0))*CFrame.Angles((math.rad(rightShoulderC0_DegreeVariant)/3)+math.rad(90)-math.rad(30), math.rad(180), 0)
						local subject
						for i, plr in pairs(game.Players:GetChildren()) do
							if plr.Character ~= nil then
								if subject == nil then
									subject = plr.Character.HumanoidRootPart.Position
								else
									if math.abs((subject-position).Magnitude) > math.abs((plr.Character.HumanoidRootPart.Position-position).Magnitude) then
										subject = plr.Character.HumanoidRootPart.Position
									end
								end
							end
						end
						local diff = (subject)-npc["Right Arm"].Position
						local angle = math.atan2(diff.X, diff.Z)
						local align_orientation = npc.HumanoidRootPart:FindFirstChild("AlignOrientation")
						align_orientation.CFrame = CFrame.Angles(0, angle+math.rad(180), 0)
					end

				end)
				if not s then
					warn(response)
				end
				if response == true then
					return
				end
			end
		end)
		
		--getNPC_Rig_from_register(npc_serial_id).Humanoid.Health = npc_data[8]
		
		--[[if getNPC_Rig_from_register(index).Humanoid.Health <= 0 then
			
			
			continue
		end]]
	end
	data = nil
end)
game.ReplicatedStorage.TerminationEvents.FireSystemInvokeResetClient.OnClientEvent:Connect(function()
	table.clear(register)
	table.clear(animationCache)
	table.clear(death_register)
	table.clear(skipIndexes)
	for i, child in pairs(client_rig_folder:GetChildren()) do
		child:Destroy()
	end
	print("Reset System Successfully!")
end)
