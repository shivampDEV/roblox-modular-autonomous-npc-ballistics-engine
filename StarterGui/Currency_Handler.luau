local currency_text_label = script.Parent.Currency_Text_Label
local currency_frame = script.Parent


local values = {
	["Currency"] = currency_frame.Currency,
	["Visibility"] = currency_frame.Visibility
}
local events = {
	["CurrencyChange"] = game.ReplicatedStorage.CurrencyEvents.CurrencyChange
}
values.Visibility.Changed:Connect(function()
	currency_frame.Visible = values.Visibility.Value
end)
values.Currency.Changed:Connect(function()
	local string = "$".. tostring(values.Currency.Value)
	currency_text_label.Text = string
end)

events.CurrencyChange.OnClientEvent:Connect(function(data)
	values.Currency.Value = tonumber(data)
end)

repeat task.wait(0.1) until game.Workspace.Misc:FindFirstChild(tostring(game.Players.LocalPlayer.Name)) ~= nil

local playerData = game.Workspace.Misc:FindFirstChild(tostring(game.Players.LocalPlayer.Name))

repeat task.wait(0.1) until playerData:FindFirstChild("Currency") ~= nil

local data = playerData["Currency"]

currency_text_label.Text = "$".. tostring(data.Value)
