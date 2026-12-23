local items = nil
local item_data = game.ReplicatedStorage.Data_Events:FindFirstChild("SendItemData", true)
item_data.OnClientEvent:Connect(function(item_list)
	items = item_list
end)

repeat task.wait(0.1) until items ~= nil

local assets = {
	["Item_Button"] = script.Parent.Parent.Parent.Item,
	["Event"] =  game.ReplicatedStorage.CurrencyEvents:FindFirstChild("PurchaseEvent", true),
	["UI_List"] = script.Parent,
	["Stats_Frame"] = script.Parent.Parent
}
local player = game.Players.LocalPlayer
local requestInventoryData = game.ReplicatedStorage.Data_Events:FindFirstChild("RequestInventoryData", true)

local function updateUIEquip()
	local check = {tostring(assets.Stats_Frame._Name.Text):match("^(%S+)%s+(%S+)%s+(.*)$")}
	local isAttachment = false
	if check[1] == "Attachment:" then
		isAttachment = true
	end
	repeat task.wait(.1)
		items = requestInventoryData:InvokeServer()
	until items ~= nil
	if isAttachment == true then
		local tool_dictionary = items[tostring(check[3])]
		local attachment = tool_dictionary.Attachments[check[2]]
		local item = attachment
		if item == nil then
			script.Parent.Parent.EquipButton.Text = "Equip"
			script.Parent.Parent.EquipButton.Visible = false
			return
		else
			if item.Equipped == true then
				script.Parent.Parent.EquipButton.Visible = true
				script.Parent.Parent.EquipButton.Text = "Unequip"
				return
			else
				if item.Owned == true then
					script.Parent.Parent.EquipButton.Visible = true
					script.Parent.Parent.EquipButton.Text = "Equip"
					return
				else
					script.Parent.Parent.EquipButton.Visible = false
					return
				end
			end
		end
	end
	local item = items[tostring(assets.Stats_Frame._Name.Text)]
	if item == nil then
		script.Parent.Parent.EquipButton.Text = "Equip"
		script.Parent.Parent.EquipButton.Visible = false
		return
	else
		if item.Equipped == true then
			script.Parent.Parent.EquipButton.Visible = true
			script.Parent.Parent.EquipButton.Text = "Unequip"
			return
		else
			if item.Owned == true then
				script.Parent.Parent.EquipButton.Visible = true
				script.Parent.Parent.EquipButton.Text = "Equip"
				return
			else
				script.Parent.Parent.EquipButton.Visible = false
				return
			end
		end
	end
end

script.Parent.Parent._Name:GetPropertyChangedSignal("Text"):Connect(function()
	local check = {tostring(assets.Stats_Frame._Name.Text):match("^(%S+)%s+(%S+)%s+(.*)$")}
	local isAttachment = false
	if check[1] == "Attachment:" then
		isAttachment = true
	end
	
	if isAttachment == true then
		local tool_dictionary = items[tostring(check[3])]
		local attachment = tool_dictionary.Attachments[check[2]]
		local item = attachment
		if item == nil then
			script.Parent.Text = "Rejoin to Access"
			return
		end
		if item.Owned == nil then
			script.Parent.Text = "Rejoin To Access"
			return
		end
		if item.Owned == false then
			script.Parent.Text = "Buy"
			return
		else
			script.Parent.Text = "Owned"
			return
		end
	end
	local item = items[tostring(assets.Stats_Frame._Name.Text)]
	if item ~= nil then
		item = item.Name
	else
		return
	end
	
	if items[tostring(assets.Stats_Frame._Name.Text)]["Owned"] == false then
		script.Parent.Text = "Buy"
		return
	else
		script.Parent.Text = "Owned"
		return
	end
	
end)


local function purchase(item)
	if script.Parent.Text == "Rejoin To Access" then
		return
	end
	local check = {tostring(assets.Stats_Frame._Name.Text):match("^(%S+)%s+(%S+)%s+(.*)$")}
	local isAttachment = false
	if check[1] == "Attachment:" then
		isAttachment = true
	end
	if isAttachment == true then
		
		local attachment_name = check[2]
		
		assets.Event:FireServer(tostring(check[3]), tostring(attachment_name))
	else
		assets.Event:FireServer(tostring(item))
	end
	
	
	
	task.wait(.1)
	items = requestInventoryData:InvokeServer()
	
	updateUIEquip()

	if isAttachment == true then
		local tool_dictionary = items[tostring(check[3])]
		local attachment = tool_dictionary.Attachments[check[2]]
		local item = attachment
		if item.Owned == false then
			script.Parent.Text = "Buy"
			return
		else
			script.Parent.Text = "Owned"
			return
		end
	end
	
	if items[tostring(assets.Stats_Frame._Name.Text)]["Owned"] == false then
		script.Parent.Text = "Buy"
	else
		script.Parent.Text = "Owned"
		return
	end
end

local function init()
	local item = (assets.Stats_Frame._Name.Text)
	
	
	if item == nil or item == "" then
		return
	end
	if script.Parent.Text == "Owned" then
		return
	end
	purchase(tostring(item))
end

task.wait(0.1)
script.Parent.MouseButton1Click:Connect(function()
	local clone = game.Workspace.Audio.Click:Clone()
	clone.Parent=game.Workspace
	clone:Destroy()
	local check = {tostring(assets.Stats_Frame._Name.Text):match("^(%S+)%s+(%S+)%s+(.*)$")}
	local isAttachment = false
	if check[1] == "Attachment:" then
		isAttachment = true
	end
	if isAttachment == true then
		local tool_dictionary = items[tostring(check[3])]
		local attachment = tool_dictionary.Attachments[check[2]]
		local item = attachment
		if item ~= nil then
			init()
		end
		return
	end
	if items[tostring(assets.Stats_Frame._Name.Text)] ~= nil then
		init()
		return
	else
		return
	end
end)
