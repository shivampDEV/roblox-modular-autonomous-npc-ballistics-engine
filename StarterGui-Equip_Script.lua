local items = nil
local item_data = game.ReplicatedStorage.Data_Events:FindFirstChild("SendItemData", true)
item_data.OnClientEvent:Connect(function(item_list)
	items = item_list
end)
local requestInventoryData = game.ReplicatedStorage.Data_Events:FindFirstChild("RequestInventoryData", true)
local equip_event = game.ReplicatedStorage.Data_Events.EquipToolEvent







local stats_frame = script.Parent.Parent

local buffer_ = false
script.Parent.Visible = false

local function updateUIEquip()
	local lastitems = table.clone(items)
	items = requestInventoryData:InvokeServer()
	if items == nil then
		items = table.clone(lastitems)
	end
	
	local check = {tostring(stats_frame._Name.Text):match("^(%S+)%s+(%S+)%s+(.*)$")}
	local isAttachment = false
	if check[1] == "Attachment:" then
		isAttachment = true
	end
	
	if isAttachment == true then
		local tool_dictionary = items[tostring(check[3])]
		local attachment = tool_dictionary.Attachments[check[2]]
		local item = attachment
		if item == nil then
			script.Parent.Text = "Equip"
			script.Parent.Visible = false
			return
		else
			if item.Equipped == true then
				script.Parent.Visible = true
				script.Parent.Text = "Unequip"
				return
			else
				if item.Owned == true then
					script.Parent.Visible = true
					script.Parent.Text = "Equip"
					return
				else
					script.Parent.Visible = false
					return
				end
			end
		end
	end
	
	local item = items[tostring(stats_frame._Name.Text)]
	if item == nil then
		script.Parent.Text = "Equip"
		script.Parent.Visible = false
		return
	else
		if item.Equipped == true then
			script.Parent.Visible = true
			script.Parent.Text = "Unequip"
			return
		else
			if item.Owned == true then
				script.Parent.Visible = true
				script.Parent.Text = "Equip"
				return
			else
				script.Parent.Visible = false
				return
			end
		end
	end
end

stats_frame._Name:GetPropertyChangedSignal("Text"):Connect(function()
	updateUIEquip()
end)

script.Parent.Parent.BuyButton.MouseButton1Click:Connect(function()
	local i
	repeat task.wait(.1)
		i = requestInventoryData:InvokeServer()
	until i ~= nil
	items=i
	updateUIEquip()
end)
script.Parent.MouseButton1Click:Connect(function()
	if buffer_ == true then
		return
	end
	if stats_frame._Name.Text ~= "" then
		local check = {tostring(stats_frame._Name.Text):match("^(%S+)%s+(%S+)%s+(.*)$")}
		local isAttachment = false
		if check[1] == "Attachment:" then
			isAttachment = true
		end
		--Attachments Only
		if isAttachment == true then
			local tool_dictionary = items[tostring(check[3])]
			local attachment = tool_dictionary.Attachments[check[2]]
			local item = attachment
			if item.Owned == false then
				buffer_ = true
				task.wait(1)
				buffer_ = false
				updateUIEquip()
				return
			end
			if item.Equipped == false then
				equip_event:FireServer(tostring(stats_frame._Name.Text), true)
				script.Parent.Text = "Unequip"
				buffer_ = true
				task.wait(2)
				buffer_ = false
				updateUIEquip()
				return
			else
				equip_event:FireServer(tostring(stats_frame._Name.Text), false)
				script.Parent.Text = "Equip"
				buffer_ = true
				task.wait(2)
				buffer_ = false
				updateUIEquip()
				return
			end
		end
		updateUIEquip()
		--Break Off
		if items[tostring(stats_frame._Name.Text)]["Owned"] == false then
			buffer_ = true
			task.wait(1)
			buffer_ = false
			updateUIEquip()
			return
		end
		
		if items[tostring(stats_frame._Name.Text)]["Equipped"] == false then
			
			equip_event:FireServer(tostring(stats_frame._Name.Text), true)
			script.Parent.Text = "Unequip"
			buffer_ = true
			task.wait(2)
			buffer_ = false
			updateUIEquip()
			return
		else
			
			equip_event:FireServer(tostring(stats_frame._Name.Text), false)
			buffer_ = true
			script.Parent.Text = "Equip"
			task.wait(2)
			buffer_ = false
			updateUIEquip()
			return
		end
		
	else
		buffer_ = true
		task.wait(1)
		buffer_ = false
		updateUIEquip()
		return
	end
end)
