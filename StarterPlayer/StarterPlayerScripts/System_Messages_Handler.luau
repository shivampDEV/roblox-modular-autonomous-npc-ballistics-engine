local TextChatServices = game:GetService("TextChatService")
local chatChannel = TextChatServices:FindFirstChild("TextChannels") and TextChatServices.TextChannels:FindFirstChild("RBXGeneral")

local prefix = "System: "

game.ReplicatedStorage.MessagesAsync.DescendantAdded:Connect(function(messageValue)
	if messageValue:IsA("StringValue") then
		if tostring(messageValue.Name) == tostring(game.Players.LocalPlayer.Name) or tostring(messageValue.Name) == "All" then
		else
			return
		end
		local message = messageValue.Value
		local suc, err = pcall(function()
			chatChannel:DisplaySystemMessage(tostring(prefix).. tostring(message))
		end)
		if suc then
			return
		else
			warn("A system message failed.")
		end
	end
end)
