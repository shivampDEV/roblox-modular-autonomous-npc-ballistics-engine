local Ragdoll = {}

local storedMotors = {}

function Ragdoll:Ragdoll(character)
	if storedMotors[character] then
		return
	end
	
	storedMotors[character] = {}
	
	local humanoid = character:FindFirstChildOfClass("Humanoid")
	if humanoid then
		humanoid.PlatformStand = true
	end
	
	for _, motor in ipairs(character:GetDescendants()) do
		if motor:IsA("Motor6D") then
			if motor.Part0 and motor.Part1 then
				table.insert(storedMotors[character], {
					Name = motor.Name,
					Part0 = motor.Part0,
					Part1 = motor.Part1,
					C0 = motor.C0,
					C1 = motor.C1,
					Parent = motor.Parent
				})
				
				local attachment0 = Instance.new("Attachment")
				attachment0.CFrame = motor.C0
				attachment0.Parent = motor.Part0
				
				local attachment1 = Instance.new("Attachment")
				attachment1.CFrame = motor.C1
				attachment1.Parent = motor.Part1
				
				local socket = Instance.new("BallSocketConstraint")
				socket.Attachment0 = attachment0
				socket.Attachment1 = attachment1
				socket.Parent = motor.Parent
				
				motor:Destroy()
			end
		end
	end
end

function Ragdoll:Unragdoll(character)
	local data = storedMotors[character]
	if not data then
		return
	end
	
	for _, obj in ipairs(character:GetDescendants()) do
		if obj:IsA("BallSocketConstraint") or obj:IsA("Attachment") then
			obj:Destroy()
		end
	end
	
	for _, info in ipairs(data) do
		local motor = Instance.new("Motor6D")
		motor.Name = info.Name
		motor.Part0 = info.Part0
		motor.Part1 = info.Part1
		motor.C0 = info.C0
		motor.C1 = info.C1
		motor.Parent = info.Parent
	end
	
	local humanoid = character:FindFirstChildOfClass("Humanoid")
	if humanoid then
		humanoid.PlatformStand = false
	end
	
	storedMotors[character] = nil
end

return Ragdoll
