local player = game.Players.LocalPlayer

repeat task.wait(0.1) until player.Character ~= nil

local character = player.Character

local humanoid_root_part = character:FindFirstChild("HumanoidRootPart")

task.wait(1)
local raincloud = game.Workspace.Assets.RainCloudFireSystem
repeat task.wait(0.1) until raincloud.__PrimaryPart__ ~= nil
local primary_part = raincloud.__PrimaryPart__

local audio = primary_part:FindFirstChildWhichIsA("Sound")

local __particle_emitter__ = {
	["Self"] = primary_part.ParticleEmitter,
	["Rate"] = primary_part.ParticleEmitter.Rate
}

local events = {}
__particle_emitter__.Self.Enabled=false

local function rain_cloud()
	__particle_emitter__.Self.Enabled=true
	audio.Playing=true
	events[#events+1] = game:GetService("RunService").Heartbeat:Connect(function()
		primary_part.Position = humanoid_root_part.Position + Vector3.new(0, 42, 0)
	end)
end

local function clear_rain_cloud()
	audio.Playing=false
	__particle_emitter__.Self.Enabled=false
	for i, event in pairs(events) do
		local s,e=pcall(function() event:Disconnect() end)
	end
	
end

task.wait(2)
rain_cloud()
