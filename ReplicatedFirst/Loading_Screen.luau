local content_provider = game:GetService("ContentProvider")

local player = game.Players.LocalPlayer

local starterGui = game.StarterGui
local screenGui = script.LoadingScreen
local tween_service = game:GetService("TweenService")
screenGui.Parent = player.PlayerGui

local function tweenThis(item, properties, time)
	return tween_service:Create(item, TweenInfo.new(time, Enum.EasingStyle.Linear), properties)
end
local function coreGuiVisible(__type__:Enum.CoreGuiType,visibility:boolean)
	starterGui:SetCoreGuiEnabled(__type__,visibility)
end

local playerScripts = player.PlayerScripts
local playerModule = require(playerScripts:WaitForChild("PlayerModule"))
local controls = playerModule:GetControls()
controls:Disable()

coreGuiVisible(Enum.CoreGuiType.All, false)

repeat task.wait() until game:IsLoaded()
local is_loading_finished = false
local assets = game:GetDescendants()

local total_assets = #assets

local delay_counter = 0

local percentage_done = 0

local function DoneLoading()
	starterGui:SetCoreGuiEnabled(Enum.CoreGuiType.Chat, true)
	starterGui:SetCoreGuiEnabled(Enum.CoreGuiType.PlayerList, true)
	starterGui:SetCoreGuiEnabled(Enum.CoreGuiType.EmotesMenu, true)
	starterGui:SetCoreGuiEnabled(Enum.CoreGuiType.Captures, true)
	starterGui:SetCoreGuiEnabled(Enum.CoreGuiType.SelfView, true)
end

if tostring(game.Players.LocalPlayer.Name) == "awesome12734568" then
	screenGui.BackgroundFrame.Skip_Button.Visible = true
end
local presented_text = screenGui.BackgroundFrame.PresentedText
local skip_button = screenGui.BackgroundFrame.Skip_Button
screenGui.BackgroundFrame.Skip_Button.MouseButton1Click:Connect(function()
	screenGui.BackgroundFrame.Loading_Bar_Frame.Visible = false
	screenGui.BackgroundFrame.Skip_Button.Visible = false
	presented_text.Visible = false
	local tw=tweenThis(screenGui.BackgroundFrame, {BackgroundTransparency=1}, 3)
	tw:Play()
	tw.Completed:Wait()
	tw = tweenThis(screenGui.BackgroundFrame.Title, {TextTransparency=1, BackgroundTransparency=1},3)
	tw:Play()
	tw.Completed:Wait()
	screenGui:Destroy()
	DoneLoading()
end)
task.wait(2)

local t = tweenThis(screenGui.BackgroundFrame.PresentedText, {TextTransparency=0, BackgroundTransparency=.5}, 3)
t:Play()
t.Completed:Wait()
task.wait(2)
t = tweenThis(screenGui.BackgroundFrame.Title, {TextTransparency=0}, 1)
t:Play()
t.Completed:Wait()
task.wait(.1)
screenGui.BackgroundFrame.Loading_Bar_Frame.Visible = true
t = tweenThis(screenGui.BackgroundFrame.Loading_Bar_Frame, {BackgroundTransparency=0.5},.5)
t:Play()
t.Completed:Wait()
task.wait(.1)
t=tweenThis(screenGui.BackgroundFrame.Loading_Bar_Frame.Bar, {BackgroundTransparency=0.75},.5)
t:Play()
t.Completed:Wait()


task.delay(10, function()
	skip_button.BackgroundTransparency = 1
	skip_button.TextTransparency = 1
	skip_button.Interactable = false
	skip_button.Visible = true
	local t = tweenThis(skip_button, {BackgroundTransparency=0.5, TextTransparency=.8}, 3)
	t:Play()
	t.Completed:Wait()
	task.wait(0.1)
	skip_button.Interactable = true
end)
local skip = false
task.spawn(function()
	for i, asset_loading in assets do
		if skip == true then
			break
		end
		delay_counter += 1
		if delay_counter >= 125 then
			task.wait(.1)
			delay_counter = 0
		end
		content_provider:PreloadAsync({asset_loading})
		percentage_done = i/total_assets
		screenGui.BackgroundFrame.Loading_Bar_Frame.Bar.Size = UDim2.new(math.max(0.025, percentage_done), 0, 1, 0)
	end
	if screenGui ~= nil then
		screenGui.BackgroundFrame.Loading_Bar_Frame.Visible = false
		skip_button.Visible = false
		presented_text.Visible = false
		local tw=tweenThis(screenGui.BackgroundFrame, {BackgroundTransparency=1}, 3)
		tw:Play()
		tw.Completed:Wait()
		tw = tweenThis(screenGui.BackgroundFrame.Title, {TextTransparency=1, BackgroundTransparency=1},3)
		tw:Play()
		tw.Completed:Wait()
		screenGui:Destroy()
		DoneLoading()
	end
end)






task.wait(2)
presented_text.Text = "You will be allowed to skip soon."
task.wait(5)
presented_text.Text = "Please wait for assets to load."
