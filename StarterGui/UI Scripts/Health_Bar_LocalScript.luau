local bar = script.Parent.Bar
local representation = bar.Representation

local player = game.Players.LocalPlayer
repeat task.wait(0.1) until player.Character.Humanoid ~= nil
local humanoid = player.Character.Humanoid
local health = 100

local tween_service = game:GetService("TweenService")
local tween = TweenInfo.new(0.5, Enum.EasingStyle.Linear, Enum.EasingDirection.In, 0, false)
local t = nil
humanoid:GetPropertyChangedSignal("Health"):Connect(function()
	if (humanoid.Health < 100)  then
		tween_service:Create(representation, TweenInfo.new(1, Enum.EasingStyle.Linear, Enum.EasingDirection.In, 0, false), {BackgroundTransparency = 0}):Play()
		tween_service:Create(bar, TweenInfo.new(1, Enum.EasingStyle.Linear, Enum.EasingDirection.In, 0, false), {BackgroundTransparency = 0}):Play()
	else
		tween_service:Create(representation, TweenInfo.new(1, Enum.EasingStyle.Linear, Enum.EasingDirection.In, 0, false), {BackgroundTransparency = 1}):Play()
		tween_service:Create(bar, TweenInfo.new(1, Enum.EasingStyle.Linear, Enum.EasingDirection.In, 0, false), {BackgroundTransparency = 1}):Play()
	end
	if (t == nil) then
		t = tween_service:Create(representation, tween, {Size = UDim2.new(((humanoid.Health)/health), 0, 1, 0)})
		t:Play()
		
	else
		t:Cancel()
		t = tween_service:Create(representation, tween, {Size = UDim2.new(((humanoid.Health)/health), 0, 1, 0)})
		t:Play()
	end
	
end)
task.wait(1)
humanoid.Health = 50
task.wait(0.05)
humanoid.Health = 100
