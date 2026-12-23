local module = {
	["Termination_Event"] = game.ServerStorage:FindFirstChild("Terminate_Tasks"),
	["Lighting_Service"] = game:GetService("Lighting"),
	["Tween_Service"] = game:GetService("TweenService"),
	["ServerStorage"] = game.ServerStorage,
	["ReplicatedStorage"] = game.ReplicatedStorage,
	["Workspace_Dependencies"] = {
		["StarterMap"] = game.Workspace:FindFirstChild("StarterMap")
	},
	["Workspace"] = game.Workspace
}

function module.tween(duration, item, properties, repeats, reverse)
	if (repeats == nil) then
		repeats = 0
	end
	if (reverse == nil) then
		reverse = false
	end
	local info = TweenInfo.new(duration, Enum.EasingStyle.Linear, Enum.EasingDirection.InOut, repeats, reverse)
	local tween = module.Tween_Service:Create(item, info, properties)
	tween:Play()
	return tween
end
return module
