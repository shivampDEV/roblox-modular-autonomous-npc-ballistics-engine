local player = game.Players.LocalPlayer
task.wait(2)
repeat task.wait(0.1) until player.Character ~= nil
local character = player.Character
local frame = script.Parent

character.Humanoid:GetPropertyChangedSignal("Health"):Connect(function()
	frame.BackgroundTransparency = (tonumber(character.Humanoid.Health))/100
end)
