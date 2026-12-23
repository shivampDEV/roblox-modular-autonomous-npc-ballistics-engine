if not game.Loaded then
	game.Loaded:Wait()
end
local active = false

local loading_frame = script.Parent

local image_label = loading_frame.ImageLabel
local tween_service = game:GetService("TweenService")



loading_frame.ActiveLoading.Changed:Connect(function(value)
	if value == true then
		active = true
		tween_service:Create(loading_frame, TweenInfo.new(2.5, Enum.EasingStyle.Linear), {BackgroundTransparency=0}):Play()
		script.Parent.Visible = true
		while active == true do
			image_label.Rotation += 5
			task.wait()
		end
	elseif value == false then
		tween_service:Create(loading_frame, TweenInfo.new(2.5, Enum.EasingStyle.Linear), {BackgroundTransparency=1}):Play()
		task.wait(2.5)
		script.Parent.Visible=false
		active = false
		task.wait()
		image_label.Rotation=0
	end
end)
