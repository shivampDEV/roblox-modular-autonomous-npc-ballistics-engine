print("Initializing Game Handler...")
task.wait()
print("Connected...")



local test_server_active = true -- Turn off to turn on BETA round tests (still in development)


local maps = game.Workspace.Maps
local map_libary = game.ServerStorage.Map_Libary
local spawn_area = {
	["SpawnAreaFolder"] = game.Workspace.Misc.SpawnArea,
	["PositionPart"] = game.Workspace.Misc.SpawnArea.POS
}
local server_termination_event = game.ReplicatedStorage.TerminationEvents.FireSystemInvokeReset
local music = game.ReplicatedStorage.Music
local cutscene_event = game.ReplicatedStorage.CutsceneInvoke.CutsceneInvoke
local gameHandlingEventsFolder = game.ReplicatedStorage.GameHandlingEvents
local fogHandlerEvent = gameHandlingEventsFolder.FogHandler
local server_storage = game.ServerStorage
local map_libary = server_storage.Map_Libary
local maps = {}
const notification_event = game.ReplicatedStorage.GameHandlingEvents.Notification
const spawn_ai_event = game.ReplicatedStorage:FindFirstChild("SpawnAI")
local assets = {
	["Helicopter"] = {
		["Model"] = spawn_area.SpawnAreaFolder.Helicopter,
		["Doors"] = {
			["Closed"] = spawn_area.SpawnAreaFolder.Helicopter.Base.Door,
			["Opened"] = spawn_area.SpawnAreaFolder.Helicopter.Base.DoorOpen
		},
		["PositionPart"] = spawn_area.SpawnAreaFolder.Helicopter.HelicopterPos,
		["OriginalCframe"] = spawn_area.SpawnAreaFolder.Helicopter.HelicopterPos.CFrame,
		["Attributes"] = {
			["TookOff?"] = false
		}
	},
	["VoteAreas"] = {
		["Folder"] = spawn_area.SpawnAreaFolder.VoteAreas,
		["VoteArea1"] = {
			["ImageLabel"] = spawn_area.SpawnAreaFolder.VoteAreas.VoteArea1.Display.SurfaceGui.ImageDisplayLabel,
			["TouchPart"] = spawn_area.SpawnAreaFolder.VoteAreas.VoteArea1.TouchPart
		},
		["VoteArea2"] = {
			["ImageLabel"] = spawn_area.SpawnAreaFolder.VoteAreas.VoteArea2.Display.SurfaceGui.ImageDisplayLabel,
			["TouchPart"] = spawn_area.SpawnAreaFolder.VoteAreas.VoteArea2.TouchPart
		},
		["VoteArea3"] = {
			["ImageLabel"] = spawn_area.SpawnAreaFolder.VoteAreas.VoteArea3.Display.SurfaceGui.ImageDisplayLabel,
			["TouchPart"] = spawn_area.SpawnAreaFolder.VoteAreas.VoteArea3.TouchPart
		}
	}
}

local gameModeChances = {
	endless = {
		
		regularDistributedChances = {
			{npc = "Bot", weight = 200, weightMultiplier = 5, behavior="Neutral"}, 
			{npc = "SpiderMech", weight = 1, weightMultipler = 10, behavior="SpiderMech"},
			{npc = "Tank", weight = 1, weightMultipler = 7, behavior="Tank"}
		}
	},
	campaign = {
		regularDistributedChances = {
			{npc = "Bot", weight = 200, weightMultiplier = 5, behavior="Neutral"}, 
			{npc = "SpiderMech", weight = 1, weightMultipler = 10, behavior="SpiderMech"},
			{npc = "Tank", weight = 1, weightMultipler = 7, behavior="Tank"}
		}
	}
}

local difficulty = "easy"
local POST_POLL = require(script.POST)
local gameStarted = false
local TweenService = game:GetService("TweenService")

local rotor1 = assets.Helicopter.Model.Rotor1.HingeBase.HingeConstraint
local rotor2 = assets.Helicopter.Model.Rotor2.HingeBase.HingeConstraint
local sound = assets.Helicopter.Model.HelicopterPos:FindFirstChildWhichIsA("Sound")
local run_service = game:GetService("RunService")
local rain_event_client = game.ReplicatedStorage.GameHandlingEvents:WaitForChild("Rain")
local function enableRain(players: {Player})
	for i, child in pairs(players) do
		rain_event_client:FireClient(child, true)
	end
end
local function disableRain(players:{Player})
	for i, child in pairs(players) do
		rain_event_client:FireClient(child, false)
	end
end
local function setFog(PLAYERS:{Players}, FOG_START:number, FOG_END:number, COLOR:Color3)
	if not COLOR then
		COLOR = Color3.fromRGB(192,192,192)
	end
	for i, child in pairs(PLAYERS) do
		fogHandlerEvent:FireClient(child, {FogStart=FOG_START,FogEnd=FOG_END, Color=COLOR})
	end
	return
end
local function ParachuteCharacter(character)
	local humanoid = character:FindFirstChildOfClass("Humanoid")
	local rootPart = character:FindFirstChild("HumanoidRootPart")
	rootPart.Anchored = true
	if not humanoid or not rootPart then
		return
	end
	
	-- Create parachute
	local parachute = game.ServerStorage:WaitForChild("Parachute"):Clone()
	parachute.Parent = character
	
	local primaryPart = parachute.PrimaryPart or parachute:FindFirstChildWhichIsA("BasePart")
	
	if primaryPart then
		parachute:PivotTo(rootPart.CFrame * CFrame.new(0, 0, 0))
		
		local weld = Instance.new("WeldConstraint")
		weld.Part0 = primaryPart
		weld.Part1 = rootPart
		weld.Parent = primaryPart
	end
	
	-- Glide physics
	local attachment = Instance.new("Attachment")
	attachment.Parent = rootPart
	
	local velocity = Instance.new("LinearVelocity")
	velocity.Attachment0 = attachment
	velocity.RelativeTo = Enum.ActuatorRelativeTo.World
	velocity.MaxForce = math.huge
	velocity.Parent = rootPart
	rootPart.Anchored = false
	local landed = false
	
	local connection
	connection = run_service.Heartbeat:Connect(function()
		if not character.Parent then
			connection:Disconnect()
			return
		end
		
		local moveDir = humanoid.MoveDirection
		
		-- Forward glide + slow descent
		velocity.VectorVelocity = Vector3.new(
			moveDir.X * 20,
			-8,
			moveDir.Z * 20
		)
		
		local params = RaycastParams.new()
		params.FilterType = Enum.RaycastFilterType.Exclude
		params.FilterDescendantsInstances = {character}
		
		local result = workspace:Raycast(
			rootPart.Position,
			Vector3.new(0, -5, 0),
			params
		)
		
		if result and not landed then
			landed = true
			
			connection:Disconnect()
			
			velocity:Destroy()
			attachment:Destroy()
			
			if parachute then
				parachute:Destroy()
			end
		end
	end)
end
local function move(model:Model, destination:Vector3, speed:number)
	local MOVE_SPEED = speed
	local tick_rate = 0.05
	local rot = model.PrimaryPart.CFrame.Rotation
	
	local posA = model.PrimaryPart.CFrame.Position
	local posB = destination
	local targetPos = posB
	local lastPosition = posA
	local travelTime = (model.PrimaryPart.CFrame.Position-destination).Magnitude/MOVE_SPEED
	local progress = 0
	local e
	e=run_service.Stepped:Connect(function(_,deltatime)
		progress = progress+(deltatime/travelTime)
		local startPos = (targetPos == posB) and posA or posB
		local currentPosition = startPos:Lerp(targetPos, math.clamp(progress, 0, 1))
		model.PrimaryPart.CFrame = CFrame.new(currentPosition)*rot
		
		local deltaPosition = currentPosition-lastPosition
		model.PrimaryPart.AssemblyLinearVelocity = deltaPosition/deltatime
		lastPosition = currentPosition
	
	end)
	repeat task.wait(1) until progress >= 1
	e:Disconnect()
	return true
end
local function random(min,max) return math.random(min, max) end
local current_music = nil
local loadedPlayer = {}
local AI_TEMPLATES = {
	["Bot"]={weapon = "SMG", behavior="Neutral"},
	["SpiderMech"]={weapon = "SMG", behavior="SpiderMech"},
	["Tank"]={weapon = "SMG", behavior="Tank"},
	["Cyborg"]={weapon="SMG", behavior="Cyborg"},
	["Rusher"]={weapon="SMG",behavior="Rusher"},
	["Musketeer"]={weapon="SMG", behavior="Musketeer"},
	["HeavyGunner"]={weapon="SMG", behavior="HeavyGunner"},
	["Sniper"]={weapon="Dragunov", behavior="Sniper"},
	["Cerberus"]={weapon="SMG", behavior="Cerberus"},
	["Drone"]={weapon="SMG", behavior="Drone"},
	["ExplosiveDrone"]={weapon="SMG", behavior="ExplosiveDrone"}
}

local function spawnAi(__type__:string, __cframe_POS__:CFrame, quantity:number)
	
	spawn_ai_event:Fire(__type__,__cframe_POS__,AI_TEMPLATES[__type__].weapon,AI_TEMPLATES[__type__].behavior,quantity)
end



local function sendRadioToPlayers(msg:string,duration:number)
	for i, plr in pairs(loadedPlayer) do
		notification_event:FireClient(plr, msg, duration, "Radio", true)
	end
end

local lighting = game:GetService("Lighting")
local clouds:Clouds = game.Workspace.Terrain:WaitForChild("Clouds")
local colorcorrection = Color3.fromRGB(223, 253, 215)
local function resetLighting()
	lighting.ClockTime = 9
	lighting.Brightness = 3
	clouds.Cover=.7
	clouds.Density=.4
	clouds.Color=Color3.fromRGB(113, 113, 113)
	clouds.Enabled = true
	lighting.ColorCorrection.TintColor=colorcorrection
end

local mapBehaviors = {}
mapBehaviors["Campaign"] = {}
mapBehaviors["Endless"] = {}
local function getRandomChosenFromChanceTable(chances, rounds, multiplier)
	local calculated_weight_multiplier = rounds*multiplier
	local total_weight = 0
	for i, child in pairs(chances) do
		total_weight+=child.weight*calculated_weight_multiplier
	end
	local chosenWeight = random(0, total_weight)
	for i, child in pairs(chances) do
		local weight=child.weight*calculated_weight_multiplier
		if chosenWeight<=weight then
			return child.npc, child.behavior
		end
	end
end

local function getClosestNode(position, nodes)
	local closest
	for i, node in pairs(nodes) do
		if not closest then
			closest = node
		else
			if math.abs((closest.Position-position).Magnitude) > math.abs((node.Position-position).Magnitude) then
				closest = node
			end
		end
	end
	return closest
end
local function notify(text, seconds, title, players, radio)
	for i, plr in players do
		if not plr then
			continue
		end
		notification_event:FireClient(plr, text, seconds, title, radio)
	end
end

local function musicPlayers(name,players:{Player}, noTrigger:boolean)
	current_music = name
	for _, player in players do
		music:FireClient(player, name)

	end
	if not name then
		return
	end
	if noTrigger then
		return
	end
	notify("Playing: ".. name, 2, "Music", players)
end




-- MAP BEHAVIORS

mapBehaviors["Endless"]["Desert Oasis"] = function()
	gameStarted = true
	TweenService:Create(clouds, TweenInfo.new(5, Enum.EasingStyle.Linear), {Cover=.75,Density=.9,Color=Color3.fromRGB(38,38,38)}):Play()
	TweenService:Create(lighting.ColorCorrection, TweenInfo.new(5, Enum.EasingStyle.Linear), {TintColor = Color3.fromRGB(105, 130, 157)}):Play()
end
mapBehaviors["Campaign"]["Desert Oasis"] = function()
	gameStarted = true
	TweenService:Create(clouds, TweenInfo.new(5, Enum.EasingStyle.Linear), {Cover=.75,Density=.9,Color=Color3.fromRGB(38,38,38)}):Play()
	TweenService:Create(lighting.ColorCorrection, TweenInfo.new(5, Enum.EasingStyle.Linear), {TintColor = Color3.fromRGB(105, 130, 157)}):Play()
end

mapBehaviors["Endless"]["The Cliff"] = function()
	gameStarted = true
	TweenService:Create(clouds, TweenInfo.new(5, Enum.EasingStyle.Linear), {Cover=.75,Density=.9,Color=Color3.fromRGB(38,38,38)}):Play()
	TweenService:Create(lighting.ColorCorrection, TweenInfo.new(5, Enum.EasingStyle.Linear), {TintColor = Color3.fromRGB(105, 130, 157)}):Play()

	local map = game.Workspace.GameMap:FindFirstChildWhichIsA("Folder")
	local map_items = {
		["SpawnNodes"] = map.SpawnNodes,
		["Campaign_Nodes"] = map.Campaign_Nodes
	}
	for i, child in pairs(map_items.Campaign_Nodes:GetChildren()) do
		if child then
			child.Transparency = 1
		end
	end
	local npcs = 10
	local npc_increment = 2
	local multiplier = 1.2
	local rounds = 0
	local active = true
	local prev_players = table.clone(loadedPlayer)
	enableRain(prev_players)
	task.wait(7.5)
	for i, plr in pairs(prev_players) do
		cutscene_event:FireClient(plr, "The Cliff Start")
	end
	musicPlayers("Dramatic Classical Violin Piano: Markab", prev_players)
	task.wait(22)
	musicPlayers(nil, prev_players)
	notify("Game Starting...", 5, "GAME", prev_players)

	while active == true do

		for i, plr in pairs(loadedPlayer) do
			if table.find(prev_players, plr) == nil then
				local character = plr.Character
				if character then
					if character.HumanoidRootPart then
						character.HumanoidRootPart.CFrame = assets.Helicopter.Model.HelicopterPos.CFrame
						character.HumanoidRootPart.Anchored = true
						notification_event:FireClient(plr, "Teleported to transport helicopter for aerial dropoff.", 1.5, "DELTA Radio", true)
						task.spawn(function()
							task.wait(2)
							notification_event:FireClient(plr, "Player has been deployed!", 2, "DELTA Radio", true)
							character.HumanoidRootPart.Anchored = false
							character.HumanoidRootPart.CFrame = assets.Helicopter.Model.HelicopterPos.CFrame+(Vector3.new(8, 0, 0))
							ParachuteCharacter(character)
							enableRain(plr)
						end)
					end
				end
			end
		end
		prev_players = table.clone(loadedPlayer)
		rounds += 1



		task.wait(5.1)
		notify("Wave ".. tostring(rounds).. " starting in 20s.", 5, "Aerial Support", prev_players)
		task.wait(1)
		POST_POLL.newTimer(20, prev_players)
		task.wait(20)
		gameStarted = true
		musicPlayers("Ominous Cello", prev_players)
		task.spawn(function()
			task.wait(7)
			musicPlayers(nil, prev_players)
			task.wait(3)
			musicPlayers("Randomly Intense", prev_players)
		end)

		for i=0, npcs+(npc_increment*rounds) do

			task.wait(.5)
			local chosen, behavior = getRandomChosenFromChanceTable(gameModeChances.endless.regularDistributedChances, rounds, multiplier)
			local spawnNode = map_items["SpawnNodes"]:GetChildren()[math.random(1, #map_items["SpawnNodes"]:GetChildren())]
			spawnAi(tostring(chosen), spawnNode.CFrame, 1)
		end
		task.wait()
		for i, rig in pairs(game.ServerStorage.ServerNPCs.SimulatedServerWorld:GetChildren()) do
			if rig then
				if rig.Settings then
					if rig.Settings.TargetPlayersInView then
						rig.Settings.TargetPlayersInView.Value = false
					end
				end
			end
		end
		local totalPlrs = table.clone(prev_players)
		repeat
			task.wait(2)
			for i, rig in pairs(game.ServerStorage.ServerNPCs.SimulatedServerWorld:GetChildren()) do
				if rig then
					if rig.Settings then
						if rig.Settings.TargetPlayersInView then
							if rig.Settings.TargetPlayersInView.Value == false then
								continue
							end
							rig.Settings.TargetPlayersInView.Value = false
						end
					end
				end
			end
			for i, plr in pairs(totalPlrs) do
				if plr == nil then
					table.remove(totalPlrs, i)
				else

					if plr.Character then
						if plr.Character.Humanoid then
							if plr.Character.Humanoid.Health <= 1 then
								table.remove(totalPlrs, i)
							end
						else
							table.remove(totalPlrs, i)
						end
					else
						table.remove(totalPlrs, i)
					end
				end
			end

		until #game.ServerStorage.ServerNPCs.SimulatedServerWorld:GetChildren()<=0 or #totalPlrs<=0

		if #totalPlrs == 0 then
			active = false
			continue
		end
		task.spawn(function()
			musicPlayers("Kick a Lucky Block", totalPlrs)
			task.wait(10)
			musicPlayers(nil, totalPlrs)
		end)
		for i, plr in pairs(totalPlrs) do
			--cutscene_event:FireClient(plr, "Wave Cleared The Cliff")
		end


		task.wait(10)

		gameStarted=false
		notify("We'll keep a lookout for the next contact.", 2, "Aerial Support", totalPlrs)
		task.wait(2.1)

	end
	server_termination_event:Fire()
	task.wait(1)
	musicPlayers("I Miss You", prev_players)
	for i, plr in pairs(prev_players) do
		
		--cutscene_event:FireClient(plr, "Snowy Stronghold Lost Scene")
	end
	assets.Helicopter.PositionPart.CFrame = assets.Helicopter.OriginalCframe
	task.wait(30)
	task.wait(3.1)
	musicPlayers(nil, prev_players)
	local score = math.round(rounds*3*(npcs)*math.log10(rounds*1.2))
	notify("Endless Score: ".. tostring(score), 3, "Aerial Support", loadedPlayer)
	disableRain(game.Players:GetChildren())
end
mapBehaviors["Campaign"]["The Cliff"] = function()
	TweenService:Create(clouds, TweenInfo.new(5, Enum.EasingStyle.Linear), {Cover=.75,Density=.9}):Play()
	TweenService:Create(lighting.ColorCorrection, TweenInfo.new(5, Enum.EasingStyle.Linear), {TintColor = Color3.fromRGB(124, 152, 171)}):Play()

	gameStarted = true
	local map = game.Workspace.GameMap:FindFirstChildWhichIsA("Folder")
	local map_items = {
		["SpawnNodes"] = map.SpawnNodes,
		["Campaign_Nodes"] = map.Campaign_Nodes
	}
	for i, child in pairs(map_items.Campaign_Nodes:GetChildren()) do
		if child then
			child.Transparency = .5
		end
	end

	local npcs = 20
	local npc_increment = 5
	local multiplier = 1.2
	local rounds = 0
	local active = true
	local prev_players = table.clone(loadedPlayer)
	for i, __n__ in pairs(map_items.Campaign_Nodes:GetChildren()) do
		if __n__ then
			if __n__.Percent then
				__n__.Percent.Value = 100
			end
		end
	end
	task.wait(3)
	task.wait(7.5)
	for i, plr in pairs(prev_players) do
		cutscene_event:FireClient(plr, "The Cliff Start")
	end
	musicPlayers("Dramatic Violin Piano Composition: Sadalmelik", prev_players)
	task.wait(22)
	musicPlayers(nil, prev_players)
	notify("Game Starting...", 5, "GAME", prev_players)

	POST_POLL.newTimer(5, prev_players)
	task.wait(5)
	musicPlayers("Ominous Cello", prev_players)
	task.spawn(function()
		task.wait(7)
		musicPlayers("Randomly Intense", prev_players)
	end)

	while active == true do
		if rounds > 10 then
			break
		end

		for i, plr in pairs(loadedPlayer) do
			if table.find(prev_players, plr) == nil then
				local character = plr.Character
				if character then
					if character.HumanoidRootPart then
						character.HumanoidRootPart.CFrame = assets.Helicopter.Model.HelicopterPos.CFrame
						character.HumanoidRootPart.Anchored = true
						notification_event:FireClient(plr, "Teleported to transport helicopter for aerial dropoff.", 1.5, "DELTA Radio", true)
						task.spawn(function()
							task.wait(2)
							notification_event:FireClient(plr, "Player has been deployed!", 2, "DELTA Radio", true)
							character.HumanoidRootPart.Anchored = false
							character.HumanoidRootPart.CFrame = assets.Helicopter.Model.HelicopterPos.CFrame+(Vector3.new(8, 0, 0))
							ParachuteCharacter(character)
							musicPlayers("Randomly Intense", plr)
						end)
					end
				end
			end
		end
		prev_players = table.clone(loadedPlayer)
		rounds += 1

		for i=0, npcs+(npc_increment*rounds) do

			task.wait(.5)
			local chosen, behavior = getRandomChosenFromChanceTable(gameModeChances.campaign.regularDistributedChances, rounds, multiplier)
			local spawnNode = map_items["SpawnNodes"]:GetChildren()[math.random(1, #map_items["SpawnNodes"]:GetChildren())]
			spawnAi(tostring(chosen), spawnNode.CFrame, 1)
		end
		task.wait()
		for i, rig in pairs(game.ServerStorage.ServerNPCs.SimulatedServerWorld:GetChildren()) do
			if rig then
				if rig.Settings then
					if rig.Settings.TargetPlayersInView then
						rig.Settings.TargetPlayersInView.Value = true
					end
					if rig.StayWithinRadiusModule then
						local n = getClosestNode(rig.Position,map_items.Campaign_Nodes:GetChildren())
						if n then
							rig.StayWithinRadiusModule["StayWithinRadius?"].Value = n.Position
						end
						rig.StayWithinRadiusModule["StayWithinRadiusActive?"].Value = true
					end
				end
			end
		end
		local totalPlrs = table.clone(loadedPlayer)
		local active_nodes = {}
		for i, __n__ in pairs(map_items.Campaign_Nodes:GetChildren()) do
			if __n__ then
				if __n__.Percent then
					if __n__.Percent.Value >= 1 then
						table.insert(active_nodes, __n__)
					end
				end
			end
		end
		if #active_nodes == 0 then
			break
		end
		local a_nodes = {}
		repeat
			local a_nodes2 = {}
			for i, __n__ in pairs(map_items.Campaign_Nodes:GetChildren()) do
				if __n__ then
					if __n__.Percent then
						if __n__.Percent.Value >= 1 then
							table.insert(a_nodes2, __n__)
						end
					end
				end
			end
			a_nodes=a_nodes2
			task.wait(3)
			for i, rig in pairs(game.ServerStorage.ServerNPCs.SimulatedServerWorld:GetChildren()) do
				if rig then
					if rig.Settings then
						if rig.Settings.TargetPlayersInView then
							rig.Settings.TargetPlayersInView.Value = true
						end
						if rig.StayWithinRadiusModule then
							rig.StayWithinRadiusModule["StayWithinRadiusActive?"].Value = true
							local active_nodes = {}
							for i, __n__ in pairs(map_items.Campaign_Nodes:GetChildren()) do
								if __n__ then
									if __n__.Percent then
										if __n__.Percent.Value > 0 then
											table.insert(active_nodes, __n__)
										end
									end
								end
							end
							local n = getClosestNode(rig.Position, active_nodes)
							if n then
								rig.StayWithinRadiusModule["StayWithinRadius?"].Value = n.Position
								if math.abs((rig.Position-n.Position).Magnitude) <= 10 then
									if n.Percent then
										n.Percent.Value -= 3
									end
								end
							end

						end
					end
				end
			end
			for i, plr in pairs(totalPlrs) do
				if plr == nil then
					table.remove(totalPlrs, i)
				else
					if plr.Character then
						if plr.Character.Humanoid then
							if plr.Character.Humanoid.Health <= 0 then
								table.remove(totalPlrs, i)
							end
						else
							table.remove(totalPlrs, i)
						end
					else
						table.remove(totalPlrs, i)
					end
				end
			end
		until #game.ServerStorage.ServerNPCs.SimulatedServerWorld:GetChildren()<=0 or #totalPlrs<=0 or #a_nodes == 0
		if #totalPlrs == 0 then
			break
		end
		if #a_nodes==0 then
			break
		end

		notify("The enemy is pushing forward! Expect contact soon.", 3, "Aerial Support", loadedPlayer)
		task.wait(3.1)
		POST_POLL.newTimer(20, totalPlrs)
		task.wait(20)
		gameStarted = true
	end
	if rounds > 10 then
		musicPlayers("Shenandoah", loadedPlayer)
		cutscene_event:FireAllClients("Campaign Snowy Stronghold")
		task.wait(32)

		notify("Campaign Score: ".. tostring(math.round(rounds*20)), 3, "Aerial Support", loadedPlayer)
	else
		server_termination_event:Fire()
		task.wait(1)
		musicPlayers("I Miss You", prev_players)
		for i, plr in pairs(prev_players) do
			cutscene_event:FireClient(plr, "Snowy Stronghold Lost Scene")
		end

		assets.Helicopter.PositionPart.CFrame = assets.Helicopter.OriginalCframe
		task.wait(30)
		task.wait(3.1)
		musicPlayers(nil, prev_players)
		local score = tostring(math.round(rounds*10))
		notify("Campaign Score: ".. tostring(math.round(rounds*10)), 3, "Aerial Support", loadedPlayer)
	end
	
end
mapBehaviors["Campaign"]["Snowy Stronghold"] = function()
	TweenService:Create(clouds, TweenInfo.new(5, Enum.EasingStyle.Linear), {Cover=.75,Density=.9}):Play()
	TweenService:Create(lighting.ColorCorrection, TweenInfo.new(5, Enum.EasingStyle.Linear), {TintColor = Color3.fromRGB(124, 152, 171)}):Play()
	
	gameStarted = true
	local map = game.Workspace.GameMap:FindFirstChildWhichIsA("Folder")
	local map_items = {
		["SpawnNodes"] = map.SpawnNodes,
		["Campaign_Nodes"] = map.Campaign_Nodes
	}
	for i, child in pairs(map_items.Campaign_Nodes:GetChildren()) do
		if child then
			child.Transparency = .5
		end
	end
	
	local npcs = 20
	local npc_increment = 5
	local multiplier = 1.2
	local rounds = 0
	local active = true
	local prev_players = table.clone(loadedPlayer)
	for i, __n__ in pairs(map_items.Campaign_Nodes:GetChildren()) do
		if __n__ then
			if __n__.Percent then
				__n__.Percent.Value = 100
			end
		end
	end
	task.wait(3)
	task.wait(7.5)
	for i, plr in pairs(prev_players) do
		cutscene_event:FireClient(plr, "Snowy Stronghold Start2")
	end
	musicPlayers("Dramatic Violin Piano Composition: Sadalmelik", prev_players)
	task.wait(22)
	musicPlayers(nil, prev_players)
	notify("Game Starting...", 5, "GAME", prev_players)
	
	POST_POLL.newTimer(5, prev_players)
	task.wait(5)
	musicPlayers("Ominous Cello", prev_players)
	task.spawn(function()
		task.wait(7)
		musicPlayers("Randomly Intense", prev_players)
	end)
	
	while active == true do
		if rounds > 10 then
			break
		end
		
		for i, plr in pairs(loadedPlayer) do
			if table.find(prev_players, plr) == nil then
				local character = plr.Character
				if character then
					if character.HumanoidRootPart then
						character.HumanoidRootPart.CFrame = assets.Helicopter.Model.HelicopterPos.CFrame
						character.HumanoidRootPart.Anchored = true
						notification_event:FireClient(plr, "Teleported to transport helicopter for aerial dropoff.", 1.5, "DELTA Radio", true)
						task.spawn(function()
							task.wait(2)
							notification_event:FireClient(plr, "Player has been deployed!", 2, "DELTA Radio", true)
							character.HumanoidRootPart.Anchored = false
							character.HumanoidRootPart.CFrame = assets.Helicopter.Model.HelicopterPos.CFrame+(Vector3.new(8, 0, 0))
							ParachuteCharacter(character)
							musicPlayers("Randomly Intense", plr)
						end)
					end
				end
			end
		end
		prev_players = table.clone(loadedPlayer)
		rounds += 1

		for i=0, npcs+(npc_increment*rounds) do

			task.wait(.5)
			local chosen, behavior = getRandomChosenFromChanceTable(gameModeChances.campaign.regularDistributedChances, rounds, multiplier)
			local spawnNode = map_items["SpawnNodes"]:GetChildren()[math.random(1, #map_items["SpawnNodes"]:GetChildren())]
			spawnAi(tostring(chosen), spawnNode.CFrame, 1)
		end
		task.wait()
		for i, rig in pairs(game.ServerStorage.ServerNPCs.SimulatedServerWorld:GetChildren()) do
			if rig then
				if rig.Settings then
					if rig.Settings.TargetPlayersInView then
						rig.Settings.TargetPlayersInView.Value = true
					end
					if rig.StayWithinRadiusModule then
						local n = getClosestNode(rig.Position,map_items.Campaign_Nodes:GetChildren())
						if n then
							rig.StayWithinRadiusModule["StayWithinRadius?"].Value = n.Position
						end
						rig.StayWithinRadiusModule["StayWithinRadiusActive?"].Value = true
					end
				end
			end
		end
		local totalPlrs = table.clone(loadedPlayer)
		local active_nodes = {}
		for i, __n__ in pairs(map_items.Campaign_Nodes:GetChildren()) do
			if __n__ then
				if __n__.Percent then
					if __n__.Percent.Value >= 1 then
						table.insert(active_nodes, __n__)
					end
				end
			end
		end
		if #active_nodes == 0 then
			break
		end
		local a_nodes = {}
		repeat
			local a_nodes2 = {}
			for i, __n__ in pairs(map_items.Campaign_Nodes:GetChildren()) do
				if __n__ then
					if __n__.Percent then
						if __n__.Percent.Value >= 1 then
							table.insert(a_nodes2, __n__)
						end
					end
				end
			end
			a_nodes=a_nodes2
			task.wait(3)
			for i, rig in pairs(game.ServerStorage.ServerNPCs.SimulatedServerWorld:GetChildren()) do
				if rig then
					if rig.Settings then
						if rig.Settings.TargetPlayersInView then
							rig.Settings.TargetPlayersInView.Value = true
						end
						if rig.StayWithinRadiusModule then
							rig.StayWithinRadiusModule["StayWithinRadiusActive?"].Value = true
							local active_nodes = {}
							for i, __n__ in pairs(map_items.Campaign_Nodes:GetChildren()) do
								if __n__ then
									if __n__.Percent then
										if __n__.Percent.Value > 0 then
											table.insert(active_nodes, __n__)
										end
									end
								end
							end
							local n = getClosestNode(rig.Position, active_nodes)
							if n then
								rig.StayWithinRadiusModule["StayWithinRadius?"].Value = n.Position
								if math.abs((rig.Position-n.Position).Magnitude) <= 10 then
									if n.Percent then
										n.Percent.Value -= 3
									end
								end
							end
							
						end
					end
				end
			end
			for i, plr in pairs(totalPlrs) do
				if plr == nil then
					table.remove(totalPlrs, i)
				else
					if plr.Character then
						if plr.Character.Humanoid then
							if plr.Character.Humanoid.Health <= 0 then
								table.remove(totalPlrs, i)
							end
						else
							table.remove(totalPlrs, i)
						end
					else
						table.remove(totalPlrs, i)
					end
				end
			end
		until #game.ServerStorage.ServerNPCs.SimulatedServerWorld:GetChildren()<=0 or #totalPlrs<=0 or #a_nodes == 0
		if #totalPlrs == 0 then
			break
		end
		if #a_nodes==0 then
			break
		end
		
		notify("The enemy is pushing forward! Expect contact soon.", 3, "Aerial Support", loadedPlayer)
		task.wait(3.1)
		POST_POLL.newTimer(20, totalPlrs)
		task.wait(20)
		gameStarted = true
	end
	if rounds > 10 then
		musicPlayers("Shenandoah", loadedPlayer)
		cutscene_event:FireAllClients("Campaign Snowy Stronghold")
		task.wait(32)
		
		notify("Campaign Score: ".. tostring(math.round(rounds*20)), 3, "Aerial Support", loadedPlayer)
	else
		server_termination_event:Fire()
		task.wait(1)
		musicPlayers("I Miss You", prev_players)
		for i, plr in pairs(prev_players) do
			cutscene_event:FireClient(plr, "Snowy Stronghold Lost Scene")
		end

		assets.Helicopter.PositionPart.CFrame = assets.Helicopter.OriginalCframe
		task.wait(30)
		task.wait(3.1)
		musicPlayers(nil, prev_players)
		local score = tostring(math.round(rounds*10))
		notify("Campaign Score: ".. tostring(math.round(rounds*10)), 3, "Aerial Support", loadedPlayer)
	end
end
mapBehaviors["Endless"]["Snowy Stronghold"] = function()
	gameStarted = true
	TweenService:Create(clouds, TweenInfo.new(5, Enum.EasingStyle.Linear), {Cover=.75,Density=.9}):Play()
	TweenService:Create(lighting.ColorCorrection, TweenInfo.new(5, Enum.EasingStyle.Linear), {TintColor = Color3.fromRGB(124, 152, 171)}):Play()

	local map = game.Workspace.GameMap:FindFirstChildWhichIsA("Folder")
	local map_items = {
		["SpawnNodes"] = map.SpawnNodes,
		["Campaign_Nodes"] = map.Campaign_Nodes
	}
	for i, child in pairs(map_items.Campaign_Nodes:GetChildren()) do
		if child then
			child.Transparency = 1
		end
	end
	local npcs = 10
	local npc_increment = 2
	local multiplier = 1.2
	local rounds = 0
	local active = true
	local prev_players = table.clone(loadedPlayer)
	task.wait(7.5)
	for i, plr in pairs(prev_players) do
		cutscene_event:FireClient(plr, "Snowy Stronghold Start")
	end
	musicPlayers("Dramatic Violin Piano Composition: Sadalmelik", prev_players)
	task.wait(22)
	musicPlayers(nil, prev_players)
	notify("Game Starting...", 5, "GAME", prev_players)
	
	while active == true do
		
		for i, plr in pairs(loadedPlayer) do
			if table.find(prev_players, plr) == nil then
				local character = plr.Character
				if character then
					if character.HumanoidRootPart then
						character.HumanoidRootPart.CFrame = assets.Helicopter.Model.HelicopterPos.CFrame
						character.HumanoidRootPart.Anchored = true
						notification_event:FireClient(plr, "Teleported to transport helicopter for aerial dropoff.", 1.5, "DELTA Radio", true)
						task.spawn(function()
							task.wait(2)
							notification_event:FireClient(plr, "Player has been deployed!", 2, "DELTA Radio", true)
							character.HumanoidRootPart.Anchored = false
							character.HumanoidRootPart.CFrame = assets.Helicopter.Model.HelicopterPos.CFrame+(Vector3.new(8, 0, 0))
							ParachuteCharacter(character)
						end)
					end
				end
			end
		end
		prev_players = table.clone(loadedPlayer)
		rounds += 1
		
		
		
		task.wait(5.1)
		notify("Wave ".. tostring(rounds).. " starting in 20s.", 5, "Aerial Support", prev_players)
		task.wait(1)
		POST_POLL.newTimer(20, prev_players)
		task.wait(20)
		gameStarted = true
		musicPlayers("Ominous Cello", prev_players)
		task.spawn(function()
			task.wait(7)
			musicPlayers(nil, prev_players)
			task.wait(3)
			musicPlayers("Randomly Intense", prev_players)
		end)
		
		for i=0, npcs+(npc_increment*rounds) do
			
			task.wait(.5)
			local chosen, behavior = getRandomChosenFromChanceTable(gameModeChances.endless.regularDistributedChances, rounds, multiplier)
			local spawnNode = map_items["SpawnNodes"]:GetChildren()[math.random(1, #map_items["SpawnNodes"]:GetChildren())]
			spawnAi(tostring(chosen), spawnNode.CFrame, 1)
		end
		task.wait()
		for i, rig in pairs(game.ServerStorage.ServerNPCs.SimulatedServerWorld:GetChildren()) do
			if rig then
				if rig.Settings then
					if rig.Settings.TargetPlayersInView then
						rig.Settings.TargetPlayersInView.Value = false
					end
				end
			end
		end
		local totalPlrs = table.clone(prev_players)
		repeat
			task.wait(2)
			for i, rig in pairs(game.ServerStorage.ServerNPCs.SimulatedServerWorld:GetChildren()) do
				if rig then
					if rig.Settings then
						if rig.Settings.TargetPlayersInView then
							if rig.Settings.TargetPlayersInView.Value == false then
								continue
							end
							rig.Settings.TargetPlayersInView.Value = false
						end
					end
				end
			end
			for i, plr in pairs(totalPlrs) do
				if plr == nil then
					table.remove(totalPlrs, i)
				else
					
					if plr.Character then
						if plr.Character.Humanoid then
							if plr.Character.Humanoid.Health <= 1 then
								table.remove(totalPlrs, i)
							end
						else
							table.remove(totalPlrs, i)
						end
					else
						table.remove(totalPlrs, i)
					end
				end
			end
			
		until #game.ServerStorage.ServerNPCs.SimulatedServerWorld:GetChildren()<=0 or #totalPlrs<=0
		
		if #totalPlrs == 0 then
			active = false
			continue
		end
		task.spawn(function()
			musicPlayers("Kick a Lucky Block", totalPlrs)
			task.wait(10)
			musicPlayers(nil, totalPlrs)
		end)
		for i, plr in pairs(totalPlrs) do
			cutscene_event:FireClient(plr, "Wave Cleared Snowy Stronghold")
		end
		
		
		task.wait(10)
	
		gameStarted=false
		notify("We'll keep a lookout for the next contact.", 2, "Aerial Support", totalPlrs)
		task.wait(2.1)
		
	end
	server_termination_event:Fire()
	task.wait(1)
	musicPlayers("I Miss You", prev_players)
	for i, plr in pairs(prev_players) do
		
		cutscene_event:FireClient(plr, "Snowy Stronghold Lost Scene")
	end
	assets.Helicopter.PositionPart.CFrame = assets.Helicopter.OriginalCframe
	task.wait(30)
	task.wait(3.1)
	musicPlayers(nil, prev_players)
	local score = math.round(rounds*3*(npcs)*math.log10(rounds*1.2))
	notify("Endless Score: ".. tostring(score), 3, "Aerial Support", loadedPlayer)
end
gameHandlingEventsFolder.SpawnPlayer.OnServerEvent:Connect(function(player)
	if test_server_active == true then
		player.Character:PivotTo(game.Workspace.Maps.StarterMap.teleport2.CFrame)
		notification_event:FireClient(player, "Teleported to test spawn area...", 2.5, "System")
		task.wait(2)
		notification_event:FireClient(player, "Accelerated health regen active for testing...", 2.5, "System")
		return
	end
	table.insert(loadedPlayer, player)
	local character = player.Character
	
	local humanoidRootPart = character.HumanoidRootPart
	musicPlayers(current_music, {player})
	if assets.Helicopter.Attributes["TookOff?"] == true and gameStarted == false then
		setFog({player}, 50, 150)
		humanoidRootPart.CFrame = assets.Helicopter.PositionPart.CFrame
		task.wait(3)
		notification_event:FireClient(player, "Teleported to current mission.", 5, "System")
	else
		humanoidRootPart.CFrame = spawn_area.PositionPart.CFrame
		if gameStarted == true then
			setFog({player}, 50, 150)
			notification_event:FireClient(player, "Teleported to spawn area.", 2.5, "System")
			task.wait(3)
			notification_event:FireClient(player, "Please wait for next wave to spawn in the game!", 4.5, "System")
		end
	end
	player.Character.Humanoid.Died:Once(function()
		table.remove(loadedPlayer, table.find(loadedPlayer, player))
	end)
	return
end)
-- MAIN GAME HANDLER
spawn_area.SpawnAreaFolder.VoteAreas.VoteArea2.Parent = game.ServerStorage.TempStorage
spawn_area.SpawnAreaFolder.VoteAreas.VoteArea1.Parent = game.ServerStorage.TempStorage
spawn_area.SpawnAreaFolder.VoteAreas.VoteArea3.Parent = game.ServerStorage.TempStorage
assets.Helicopter.Model.HelicopterPos:FindFirstChildWhichIsA("Sound").Playing=false
task.wait(15)

while true do
	if test_server_active == true then
		break
	end
	repeat task.wait(1) until #loadedPlayer >= 1
	--musicPlayers("Lobby Theme", loadedPlayer)
	task.wait(3)
	setFog(loadedPlayer, 50, 150)
	local map = game.Workspace.GameMap:FindFirstChildWhichIsA("Folder")
	resetLighting()
	assets.Helicopter.Attributes["TookOff?"]=false
	task.wait(5)
	gameStarted = false
	notify("Refreshing game... (5s)", 5, "GAME", loadedPlayer)
	
	if map then
		map.Parent = game.ServerStorage.Map_Libary
	end
	task.wait(5.1)
	assets.Helicopter.Model.Rotor1.HingeBase.HingeConstraint.AngularVelocity=0
	assets.Helicopter.Model.Rotor2.HingeBase.HingeConstraint.AngularVelocity=0
	assets.Helicopter.Model.HelicopterPos:FindFirstChildWhichIsA("Sound").Playing=false
	game.ServerStorage.TempStorage:FindFirstChild("VoteArea2").Parent = spawn_area.SpawnAreaFolder.VoteAreas
	game.ServerStorage.TempStorage:FindFirstChild("VoteArea1").Parent = spawn_area.SpawnAreaFolder.VoteAreas
	game.ServerStorage.TempStorage:FindFirstChild("VoteArea3").Parent = spawn_area.SpawnAreaFolder.VoteAreas
	maps = map_libary:GetChildren()
	assets.VoteAreas.VoteArea1.ImageLabel.Parent.TextLabel.Text = ""
	assets.VoteAreas.VoteArea2.ImageLabel.Parent.TextLabel.Text = ""
	assets.VoteAreas.VoteArea3.ImageLabel.Parent.TextLabel.Text = ""
	assets.VoteAreas.VoteArea1.ImageLabel.Image=""
	assets.VoteAreas.VoteArea2.ImageLabel.Image=""
	assets.VoteAreas.VoteArea3.ImageLabel.Image=""
	local selected_maps = {}
	print("Starting new game session. (".. tostring(os.time()).. ")")
	for i=1,3 do
		local selected_map = maps[random(1,#maps)]
		table.insert(selected_maps, selected_map)
		table.remove(maps, table.find(maps, selected_map))
		print(selected_map)
		if #maps == 0 then
			for x=1,3-i do
				table.insert(selected_maps, selected_map)
			end
			break
		end
	end

	for i, map in selected_maps do
		assets.VoteAreas["VoteArea"..i].ImageLabel.Image = map.ImageId.Value
	end
	assets.VoteAreas.VoteArea1.ImageLabel.Parent.TextLabel.Text = tostring(selected_maps[1].Name)
	assets.VoteAreas.VoteArea2.ImageLabel.Parent.TextLabel.Text = tostring(selected_maps[2].Name)
	assets.VoteAreas.VoteArea3.ImageLabel.Parent.TextLabel.Text = tostring(selected_maps[3].Name)
	print("Selected maps...")
	
	notify("Map vote starting soon... (10s)", 4.5, "MAP", loadedPlayer)
	task.wait(5)
	notify("Map vote starting soon... (5s)", 4.5, "MAP",loadedPlayer)
	task.wait(5)
	
	notify("Vote for a map! (15s)", 4.5, "MAP",loadedPlayer)
	task.wait(5)
	notify("Vote for a map! (10s)", 4.5,"MAP", loadedPlayer)
	task.wait(5)
	notify("Vote for a map! (5s)", 1.75, "MAP",loadedPlayer)
	task.wait(2)
	notify("Vote for a map! (3s)", .75, "MAP",loadedPlayer)
	task.wait(1)
	notify("Vote for a map! (2s)", .75,"MAP", loadedPlayer)
	task.wait(1)
	notify("Vote for a map! (1s)", .75,"MAP", loadedPlayer)
	task.wait(1)
	notify("Vote for a map! (0s)", .75,"MAP", loadedPlayer)
	local voted = {}
	local voteArea1 = {
		["Votes"] = 0,
		["Map"] = selected_maps[1]
	}
	
	
	for i, part in pairs(workspace:GetPartsInPart(assets.VoteAreas.VoteArea1.TouchPart)) do
		if part.Parent:FindFirstChild("Humanoid") then
			local player = game.Players:GetPlayerFromCharacter(part.Parent)
			if not table.find(voted, player) then
				table.insert(voted, player)
				voteArea1.Votes += 1
			end
		end
	end
	local voteArea2 = {
		["Votes"] = 0,
		["Map"] = selected_maps[2]
	}
	
	for i, part in pairs(workspace:GetPartsInPart(assets.VoteAreas.VoteArea2.TouchPart)) do
		if part.Parent:FindFirstChild("Humanoid") then
			local player = game.Players:GetPlayerFromCharacter(part.Parent)
			if not table.find(voted, player) then
				table.insert(voted, player)
				voteArea2.Votes += 1
			end
		end
	end
	local voteArea3 = {
		["Votes"] = 0,
		["Map"] = selected_maps[3]
	}
	for i, part in pairs(workspace:GetPartsInPart(assets.VoteAreas.VoteArea3.TouchPart)) do
		if part.Parent:FindFirstChild("Humanoid") then
			local player = game.Players:GetPlayerFromCharacter(part.Parent)
			if not table.find(voted, player) then
				table.insert(voted, player)
				voteArea3.Votes += 1
			end
		end
	end
	local selection = nil
	if voteArea3.Votes >= voteArea2.Votes and voteArea3.Votes >= voteArea1.Votes then
		selection = voteArea3.Map
	elseif voteArea2.Votes >= voteArea1.Votes and voteArea2.Votes >= voteArea3.Votes then
		selection = voteArea2.Map
	else
		selection = voteArea1.Map
	end
	assets.VoteAreas.VoteArea1.ImageLabel.Parent.TextLabel.Text = ""
	
	assets.VoteAreas.VoteArea3.ImageLabel.Parent.TextLabel.Text = ""
	assets.VoteAreas.VoteArea1.ImageLabel.Image=""
	
	assets.VoteAreas.VoteArea3.ImageLabel.Image=""
	task.wait(1)
	notify("Map Chosen: ".. tostring(selection.Name), 5, "GAME", loadedPlayer)
	spawn_area.SpawnAreaFolder.VoteAreas.VoteArea2.Parent = game.ServerStorage.TempStorage
	task.wait(3.5)
	notify("Loading Map: ".. tostring(selection.Name), 3, "GAME", loadedPlayer)
	selection.Parent = game.Workspace.GameMap
	task.wait(3.5)
	assets.VoteAreas.VoteArea1.ImageLabel.Parent.TextLabel.Text = "CAMPAIGN"
	assets.VoteAreas.VoteArea3.ImageLabel.Parent.TextLabel.Text = "ENDLESS"
	notify("Vote for Game Mode (15s)", 4.5, "GAMEMODE", loadedPlayer)
	task.wait(5)
	notify("Vote for Game Mode (10s)", 4.5, "GAMEMODE", loadedPlayer)
	task.wait(5)
	notify("Vote for Game Mode (5s)", 1.5, "GAMEMODE", loadedPlayer)
	task.wait(2)
	notify("Vote for Game Mode (3s)", .75, "GAMEMODE", loadedPlayer)
	task.wait(1)
	notify("Vote for Game Mode (2s)", .75, "GAMEMODE", loadedPlayer)
	task.wait(1)
	notify("Vote for Game Mode (1s)", .75, "GAMEMODE", loadedPlayer)
	task.wait(1)
	notify("Vote for Game Mode (0s)", .75, "GAMEMODE", loadedPlayer)
	task.wait(1)
	table.clear(voted)
	local voteArea1_ = {
		["Votes"] = 0,
		["Gamemode"] = "Campaign"
	}
	print(assets.VoteAreas.VoteArea1.TouchPart:GetTouchingParts())
	for i, part in pairs(workspace:GetPartsInPart(assets.VoteAreas.VoteArea1.TouchPart)) do
		
		if part.Parent:FindFirstChild("Humanoid") then
			local player = game.Players:GetPlayerFromCharacter(part.Parent)
			
			if not table.find(voted, player) then
				table.insert(voted, player)
				voteArea1_.Votes += 1
			end
		end
	end
	local voteArea3_ = {
		["Votes"] = 0,
		["Gamemode"] = "Endless"
	}
	for i, part in pairs(workspace:GetPartsInPart(assets.VoteAreas.VoteArea3.TouchPart)) do
		if part.Parent:FindFirstChild("Humanoid") then
			local player = game.Players:GetPlayerFromCharacter(part.Parent)
			if not table.find(voted, player) then
				table.insert(voted, player)
				voteArea3_.Votes += 1
			end
		end
	end
	local selected_gamemode = nil
	if voteArea3_.Votes>=voteArea1_.Votes then
		selected_gamemode = voteArea3_.Gamemode
	else
		selected_gamemode = voteArea1_.Gamemode
	end
	print(selection.Name)
	print(selected_gamemode)
	assets.VoteAreas.VoteArea1.ImageLabel.Parent.TextLabel.Text = ""

	assets.VoteAreas.VoteArea3.ImageLabel.Parent.TextLabel.Text = ""
	assets.VoteAreas.VoteArea1.ImageLabel.Image=""

	assets.VoteAreas.VoteArea3.ImageLabel.Image=""
	notify("Selected gamemode ".. selected_gamemode.. " for ".. tostring(selection.Name).. ".", 5, "GAME", loadedPlayer)
	task.wait(2)
	spawn_area.SpawnAreaFolder.VoteAreas.VoteArea1.Parent = game.ServerStorage.TempStorage
	spawn_area.SpawnAreaFolder.VoteAreas.VoteArea3.Parent = game.ServerStorage.TempStorage
	notify("Configuring assets.", 4.5, "GAME", loadedPlayer)
	task.wait(5)
	notify("Report to transport helicopter. (15s)", 4.5, "GAME", loadedPlayer)
	assets.Helicopter.Doors.Closed.Transparency=1
	assets.Helicopter.Doors.Closed.CanCollide=false
	assets.Helicopter.Doors.Opened.CanCollide = true
	assets.Helicopter.Doors.Opened.Transparency=0
	task.wait(5)
	notify("Report to transport helicopter. (10s)", 4.5, "GAME", loadedPlayer)
	task.wait(5)
	notify("Report to transport helicopter. (5s)", 1.5, "GAME", loadedPlayer)
	task.wait(2)
	notify("Report to transport helicopter. (3s)", .75, "GAME", loadedPlayer)
	task.wait(1)
	notify("Report to transport helicopter. (2s)", .75, "GAME", loadedPlayer)
	task.wait(1)
	notify("Report to transport helicopter. (1s)", .75, "GAME", loadedPlayer)
	task.wait(1)
	notify("Report to transport helicopter. (0s)", .75, "GAME", loadedPlayer)
	task.wait(1)
	assets.Helicopter.Attributes["TookOff?"]=true
	local updatePlrs = table.clone(loadedPlayer)
	for i, child in pairs(updatePlrs) do
		if child.Character then
			task.spawn(function()
				local t = TweenService:Create(child.Character.HumanoidRootPart, TweenInfo.new(1.5, Enum.EasingStyle.Linear), {CFrame=assets.Helicopter.Model.HelicopterPos.CFrame})
				t:Play()
			end)
		end
	end
	
	-- Target values
	local targetAngularVelocity = 20
	local targetVolume = .5

	-- Tween settings
	local tweenInfo = TweenInfo.new(
		2, -- time
		Enum.EasingStyle.Quad,
		Enum.EasingDirection.Out
	)

	-- Tween rotor speeds
	local tweenRotor1 = TweenService:Create(rotor1, tweenInfo, {AngularVelocity = targetAngularVelocity})
	local tweenRotor2 = TweenService:Create(rotor2, tweenInfo, {AngularVelocity = targetAngularVelocity})

	-- Tween sound volume
	local tweenVolume = TweenService:Create(sound, tweenInfo, {Volume = targetVolume})

	-- Play sound
	sound.Playing = true

	-- Play tweens
	tweenRotor1:Play()
	tweenRotor2:Play()
	tweenVolume:Play()
	task.wait(1)
	notify("Transport helicopter is taking off.", 5, "DELTA Radio", loadedPlayer, true)
	assets.Helicopter.Doors.Closed.Transparency=0
	assets.Helicopter.Doors.Closed.CanCollide=true
	assets.Helicopter.Doors.Opened.CanCollide = false
	assets.Helicopter.Doors.Opened.Transparency=1
	task.wait(5)
	notify("Copy DELTA.", 1, "ALPHA Radio", loadedPlayer, true)
	task.wait(1.05)
	musicPlayers("Radio Chatter Jet Pilot To Tower Conversatio (SFX)", loadedPlayer)
	move(assets.Helicopter.Model, assets.Helicopter.PositionPart.Position+Vector3.new(0,200,0), 30)
	task.spawn(function()
		notify("Prepare for aerial drop off in T-Minus ".. math.round((math.abs((assets.Helicopter.PositionPart.Position-selection.Dropoff_Zone.POS.Position).Magnitude))/50).." seconds ALPHA-Team.", 1.5, "DELTA Radio", loadedPlayer, true)
		task.wait(1.55)
		notify("Copy DELTA.", 1.5, "ALPHA Radio", loadedPlayer, true)
		task.wait(1.55)
	end)
	--assets.Helicopter.Model:PivotTo(CFrame.lookAt(assets.Helicopter.PositionPart.Position, (selection.Dropoff_Zone.POS.Position*Vector3.new(1,0,1))+(assets.Helicopter.PositionPart.Position*Vector3.new(0,1,0))))
	POST_POLL.newTimer(math.round((math.abs((assets.Helicopter.PositionPart.Position-selection.Dropoff_Zone.POS.Position).Magnitude))/50), loadedPlayer)
	move(assets.Helicopter.Model, selection.Dropoff_Zone.POS.Position, 50)
	notify("Arrived at zero-minus dropoff point.", 1.5, "DELTA Radio", loadedPlayer, true)
	task.wait(2)
	notify("Copy, cleared for aerial dropoff DELTA.", 2.5, "ALPHA Radio", loadedPlayer, true)
	assets.Helicopter.Doors.Closed.Transparency=1
	assets.Helicopter.Doors.Closed.CanCollide=false
	assets.Helicopter.Doors.Opened.CanCollide = true
	assets.Helicopter.Doors.Opened.Transparency=0
	musicPlayers(nil, updatePlrs)
	task.wait(1)
	for i, plr in pairs(updatePlrs) do
		local char = plr.Character
		
		if not char then
			continue
		end
		if not char.HumanoidRootPart then
			continue
		end
		
		task.spawn(function()
			task.wait(1)
			notification_event:FireClient(plr, "Player has been deployed!", 2, "DELTA Radio", true)
			local t = TweenService:Create(char.HumanoidRootPart, TweenInfo.new(1.5, Enum.EasingStyle.Linear), {CFrame=assets.Helicopter.Model.HelicopterPos.CFrame+(Vector3.new(0, 0, -25))})
			t:Play()
			t.Completed:Wait()
			ParachuteCharacter(char)
		end)
		
	end
	
	
	task.wait(3)
	local difficulty_poll = POST_POLL.new("Difficulty", {"Easy", "Normal", "Hard"}, 10)
	difficulty_poll:Push(loadedPlayer)
	task.wait(10)
	local winner, votes = difficulty_poll:GetWinner()
	notify("Difficulty mode ".. string.lower(winner).. " has been set!", 1.5, "Game", updatePlrs, true)
	difficulty = string.lower(winner)
	task.wait(1)
	
	mapBehaviors[tostring(selected_gamemode)][tostring(selection.Name)]()
	task.wait(1)
	musicPlayers(nil, loadedPlayer)
	assets.Helicopter.PositionPart.CFrame = assets.Helicopter.OriginalCframe
end
