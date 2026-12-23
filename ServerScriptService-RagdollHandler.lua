local players = game.Players

local ragdoll = require(script.Ragdoll)

local __init__players__ = {}
local function init(player:Player)
	if table.find(__init__players__, player) ~= nil then
		return
	end
	table.insert(__init__players__, player)
	
	
	player.CharacterAdded:Connect(function(character)
		local hum = character:WaitForChild("Humanoid")
		local ragdolled = false
		hum:GetPropertyChangedSignal("Health"):Connect(function()
			if script.Parent.PvP.Value == false then
				return
			end
			if hum.Health <= 1 then
				ragdoll:Ragdoll(character)
				ragdolled=true
			else
				if ragdolled==false then
					return
				end
				ragdoll:Unragdoll(character)
				ragdolled=false
			end
		end)
	end)
end

game.Players.PlayerAdded:Connect(function(player)
	init(player)
end)

task.wait(5)

for _, player in pairs(game.Players:GetPlayers()) do
	if table.find(__init__players__, player)==nil then
		init(player)
	end
end
