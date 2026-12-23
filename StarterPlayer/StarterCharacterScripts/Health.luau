-- Gradually regenerates the Humanoid's Health over time.
local Testing_Health_Active = true --Activated for test runs....................................

local REGEN_RATE = 50/100 -- Regenerate this fraction of MaxHealth per second.
local REGEN_STEP = 0.5 -- Wait this long between each regeneration step.

--------------------------------------------------------------------------------

local Character = script.Parent
local Humanoid = Character:WaitForChild('Humanoid')


if Testing_Health_Active == true then
	Humanoid.MaxHealth = 1000
	Humanoid.Health = 1000
	Humanoid.Health = Humanoid.MaxHealth
end
--------------------------------------------------------------------------------

while true do
	while Humanoid.Health < Humanoid.MaxHealth do
		local dt = wait(REGEN_STEP)
		local dh = dt*REGEN_RATE*Humanoid.MaxHealth
		Humanoid.Health = math.min(Humanoid.Health + dh, Humanoid.MaxHealth)
	end
	Humanoid.HealthChanged:Wait()
end
