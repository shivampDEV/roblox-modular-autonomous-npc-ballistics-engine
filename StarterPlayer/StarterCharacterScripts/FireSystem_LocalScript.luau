local plr = game.Players.LocalPlayer

local char = plr.Character

local hum = char:WaitForChild("Humanoid")

local listObj = {
	"Right Arm",
	"Left Arm"
}

for _, rigged_part in pairs(listObj) do
	local area = char:WaitForChild(rigged_part)
	area.LocalTransparencyModifier = 0
	area:GetPropertyChangedSignal("LocalTransparencyModifier"):Connect(function()
		area.LocalTransparencyModifier = 0
	end)
end
