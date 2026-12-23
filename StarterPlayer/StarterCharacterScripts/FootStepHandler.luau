local character = game.Players.LocalPlayer.Character
local hrp = character:WaitForChild("HumanoidRootPart")
local hum = character:WaitForChild("Humanoid")
hrp:WaitForChild("Running").PlaybackSpeed = (hum.WalkSpeed * 1.2)/16.25
hrp:WaitForChild("Running").Volume = ((hum.WalkSpeed * 1.2)/16.25) * 0.4
hum:GetPropertyChangedSignal("WalkSpeed"):Connect(function()
	local divisor = (hum.WalkSpeed * 1.2)/16.25
	local volume_divisor = divisor * 0.75
	hrp:WaitForChild("Running").PlaybackSpeed = divisor
	hrp:WaitForChild("Running").Volume = volume_divisor
end)
hum:GetPropertyChangedSignal("FloorMaterial"):Connect(function()
	if (hum.FloorMaterial) == Enum.Material.Concrete or (hum.FloorMaterial) == Enum.Material.Plastic then
		hrp:WaitForChild("Running").SoundId = script["Concrete Footsteps"].SoundId
		hrp:WaitForChild("Jumping").SoundId = script["SCP:SL Old Sound - Jump"].SoundId
	end
	if (hum.FloorMaterial) == Enum.Material.Grass or (hum.FloorMaterial) == Enum.Material.Snow or (hum.FloorMaterial) == Enum.Material.LeafyGrass then
		hrp:WaitForChild("Running").SoundId = script["Footsteps - Grass"].SoundId
		hrp:WaitForChild("Jumping").SoundId = script["Body Fall Hay 2 (SFX)"].SoundId
	end
	if (hum.FloorMaterial) == Enum.Material.Ground  then
		hrp:WaitForChild("Running").SoundId = script["Rocks Dirt Impacts In Ground 23 (SFX)"].SoundId
		hrp:WaitForChild("Jumping").SoundId = script["Body Fall Hay 2 (SFX)"].SoundId
	end
	if (hum.FloorMaterial) == Enum.Material.Asphalt then
		hrp:WaitForChild("Running").SoundId = script["Foot Stomp 3 (SFX)"].SoundId
		hrp:WaitForChild("Jumping").SoundId = script["SCP:SL Old Sound - Jump"].SoundId
	end
	if (hum.FloorMaterial) == Enum.Material.Wood or (hum.FloorMaterial) == Enum.Material.WoodPlanks then
		hrp:WaitForChild("Running").SoundId = script["GMod Wood Footsteps"].SoundId
		hrp:WaitForChild("Jumping").SoundId = script["SCP:SL Old Sound - Jump"].SoundId
	end
	if (hum.FloorMaterial) == Enum.Material.Metal or (hum.FloorMaterial) == Enum.Material.CorrodedMetal then
		hrp:WaitForChild("Running").SoundId = script["GMod Metal Footsteps"].SoundId
		hrp:WaitForChild("Jumping").SoundId = script["Jumping Metal Rattle 1 (SFX)"].SoundId
	end
end)

hrp:WaitForChild("Died").SoundId = script["Death Noise"].SoundId
