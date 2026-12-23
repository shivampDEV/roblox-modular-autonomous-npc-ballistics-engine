
local players = {}
local textChatService = game:GetService("TextChatService")
local cmd = "!system"

local function findPlayerInstanceWithString(string)
	local found = nil
	for i, child in pairs(game.Players:GetChildren()) do
		if tostring(child.Name) == tostring(string) and found == nil then
			
			found = tostring(child.Name)
		end
	end
	
	if found == nil then
		for i, child in pairs(game.Players:GetChildren()) do
			
			if string.match(tostring(child.Name), string) ~= nil and found == nil then
				found = tostring(child.Name)
			end
		end
	end
	return found
end

local function sendSystemMessage(message, reciever)
	local msg = Instance.new("StringValue")
	msg.Name = tostring(reciever)
	msg.Value = tostring(message)
	msg.Parent = game.ReplicatedStorage.MessagesAsync
	task.spawn(function()
		task.wait(3)
		msg:Destroy()
	end)
end
local wl = {"awesome12734568"}
local function cmd_(player,msg)
	
	if (tostring(player.Name) == "awesome12734568" or tostring(player.Name) == "Siddude122") then
	else
		if table.find(wl, tostring(player.Name)) ~= nil then
			local lower_msg = string.lower(msg)
			local listed_msg = string.split(lower_msg, " ")
			local original_msg = string.split(msg, " ")
			
			if listed_msg[1] == "!system" then
				if listed_msg[2] == "deploy" then
					game.ReplicatedStorage.Misc.deploy:FireClient(player)
				end
			end
		end
		return
	end
	local commands__stuff = "Commands: \n!system commands\n!system give [tool] [player/all]\n!system to [map object]\n!system pvp [on/off]\n!system spawn [rig]\n!system deploy"
	local lower_msg = string.lower(msg)
	local listed_msg = string.split(lower_msg, " ")
	local original_msg = string.split(msg, " ")
	if (listed_msg[1] == cmd) then
		if listed_msg[2] == "wl" then
			if (listed_msg[3]) ~= nil then
				if game.Players:FindFirstChild(tostring(listed_msg[3])) ~= nil then
					table.insert(wl, listed_msg[3])
				end
			end
		end
		if listed_msg[2] == "bring" then
			for i, plr_ in pairs(game.Players:GetChildren()) do
				if (plr_.Character ~= nil) then
					plr_.Character.HumanoidRootPart.Position = player.Character.HumanoidRootPart.Position
				end
			end
		end
		if listed_msg[2] == "commands" then
			sendSystemMessage(commands__stuff, player)
			return
		end
		if listed_msg[2] == "deploy" then
			player.Character:PivotTo(game.Workspace.Maps.StarterMap.teleport1.CFrame)
			return
		end
		if listed_msg[2] == "test" then
			player.Character:PivotTo(game.Workspace.Maps.StarterMap.teleport2.CFrame)
			return
		end
		if listed_msg[2] == "to" then
			player.Character.HumanoidRootPart.Position = game.Workspace:FindFirstChild(original_msg[3], true).Position
			return
		end
		if listed_msg[2] == "give" then
			local m = ""
			for i, child in pairs(original_msg) do
				if i>3 then
					if (m == "") then
						m = m.. original_msg[i]
					else
						m = m.. " ".. original_msg[i]
					end
				end
			end
			if (game.ServerStorage.Tools:FindFirstChild(m)) ~= nil then
				if (listed_msg[3] == "all") then
					for z, child in pairs(game.Players:GetChildren()) do
						local tool = game.ServerStorage.Tools:FindFirstChild(m):Clone()
						tool.Parent = child.Backpack
					end
					sendSystemMessage("You have been given a tool!", "All")
					return
				end
				if (listed_msg[3] == "me") then
					local tool = game.ServerStorage.Tools:FindFirstChild(m):Clone()
					tool.Parent = player.Backpack
					sendSystemMessage("You have been given a tool!", tostring(player.Name))
					return
				end
				local found = findPlayerInstanceWithString(tostring(original_msg[3]))

				if found ~= nil then
					local tool = game.ServerStorage.Tools:FindFirstChild(m):Clone()
					local child = game.Players:FindFirstChild(found)
					tool.Parent = child.Backpack
					sendSystemMessage("Tool given successfully!", tostring(player.Name))
					sendSystemMessage("You have been given a tool!", tostring(child.Name))
					return
				end
				sendSystemMessage("Could not find player!", tostring(player.Name))
				return
			else
				sendSystemMessage("Could not find the tool!", tostring(player.Name))
				return
			end
		end


		if (listed_msg[2] == "pvp") then
			if(listed_msg[3] == "on") then
				if game.ServerScriptService.Weapons.PvP.Value == true then
					return
				end
				game.ServerScriptService.Weapons.PvP.Value = true
				sendSystemMessage("PvP has been turned on!", "All")
			elseif(listed_msg[3] == "off") then
				if game.ServerScriptService.Weapons.PvP.Value == false then
					return
				end
				game.ServerScriptService.Weapons.PvP.Value = false
				sendSystemMessage("PvP has been turned off!", "All")

			end
		end
	end
end
local function init(player)
	players[#players+1] = tostring(player.Name)
	task.spawn(function()
		local commands__stuff = "Commands: \n!system commands\n!system give [tool] [player/all]\n!system to [map object]\n!system pvp [on/off]\n!system spawn [rig]\n!system deploy"
		repeat task.wait(.1) until player.Character ~= nil
		if tostring(player.Name) == "awesome12734568" then
			sendSystemMessage(commands__stuff, player)
		end
		player.Chatted:Connect(function(msg)
			cmd_(player, msg)
		end)
		
	end)

end

game.ReplicatedStorage.Misc.AdminCommand.OnServerEvent:Connect(function(player, msg)
	cmd_(player, msg)
end)

game.Players.PlayerAdded:Connect(function(player)
	
	init(player)
end)
game.Players.PlayerRemoving:Connect(function(player)
	table.remove(players, (table.find(players, tostring(player.Name))))
end)

--
task.wait(3)

for i, plr in pairs(game.Players:GetChildren()) do
	if table.find(players, tostring(plr.Name)) == nil then
		init(plr)
	end
end

