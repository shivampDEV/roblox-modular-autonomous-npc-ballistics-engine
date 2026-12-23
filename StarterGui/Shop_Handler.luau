local items = nil
local item_data = game.ReplicatedStorage.Data_Events:FindFirstChild("SendItemData", true)
item_data.OnClientEvent:Connect(function(item_list)
	items = item_list
end)

repeat task.wait(0.1) until items ~= nil
local connections = {}

local function addValue(name, value, parent, r)
	local new_value = Instance.new("StringValue")
	new_value.Value = tostring(value)
	new_value.Name = name
	new_value.Parent = parent
	if r == nil then
		return
	else
		return new_value
	end
end

local assets = {
	["Item_Button"] = script.Parent.Parent.Item,
	["Event"] = nil,
	["UI_List"] = script.Parent,
	["Stats_Frame"] = script.Parent.Parent.Stats,
	["ViewPortFrame"] = script.Parent.Parent.CamFrame,
	["ToolFolder"] = script.Parent.Parent.Tools,
	["AttachmentFrame"] = {
		["Scopes"] = script.Parent.Parent.Attachments.Scopes,
		["Other"] = script.Parent.Parent.Attachments.Other
	}
}

for i, child in pairs(assets.UI_List:GetChildren()) do
	if (child:IsA("TextButton")) then
		child:Destroy()
	end
end
local attachmentBtn = script.AttachmentButton
task.wait()
items = nil
repeat 
	items = game.ReplicatedStorage.Data_Events.RequestInventoryData:InvokeServer()
	task.wait(.1)
until items ~= nil

local function sortList(type:string)
	for i, ui in pairs(script.Parent:GetChildren()) do
		if ui:IsA("TextButton") then
			if ui.__Type__ then
				if ui.__Type__.Value == type then
					ui.Visible = true
				else
					ui.Visible = false
				end
			else
				ui.Visible = false
			end
		end
	end
end
script.Parent.Parent.Primary.MouseButton1Click:Connect(function()
	sortList("Gun")
	script.Parent.Type.Text = "Primary"
	assets.AttachmentFrame.Scopes.Parent.Visible = false
end)
script.Parent.Parent.Secondary.MouseButton1Click:Connect(function()
	sortList("Secondary")
	script.Parent.Type.Text = "Secondary"
	assets.AttachmentFrame.Scopes.Parent.Visible = false
end)
script.Parent.Parent.Melee.MouseButton1Click:Connect(function()
	sortList("Melee")
	script.Parent.Type.Text = "Melee"
	assets.AttachmentFrame.Scopes.Parent.Visible = false
end)
script.Parent.Parent.__Tools__.MouseButton1Click:Connect(function()
	sortList("Tool")
	script.Parent.Type.Text = "Tool"
	assets.AttachmentFrame.Scopes.Parent.Visible = false
end)
for i, child in pairs(items) do
	
	local button = assets.Item_Button:Clone()
	button.Name = child.Name
	button.Text = child.Table
	button.LayoutOrder = 10
	addValue("Name", child.Name, button)
	addValue("Table", child.Table, button)
	addValue("Price", child.Price, button)
	addValue("Damage", child.Stats.Damage, button)
	addValue("Reload Speed", child.Stats.Reload_Speed, button)
	addValue("Ammo Per Mag", child.Stats.Ammo_Per_Mag, button)
	addValue("Mags", child.Stats.Mags, button)
	addValue("Firerate", child.Stats.Firerate, button)
	addValue("__Type__", child.Type, button)
	button.Parent = assets.UI_List
	button.Visible = true
	connections[#connections+1] = button.MouseButton1Click:Connect(function()
		
		for i, child in pairs(assets.AttachmentFrame.Scopes:GetChildren()) do
			if child:IsA("TextButton") then
				child:Destroy()
			end
		end
		for i, child in pairs(assets.AttachmentFrame.Other:GetChildren()) do
			if child:IsA("TextButton") then
				child:Destroy()
			end
		end
		
		local clone = game.Workspace.Audio.Click:Clone()
		clone.Parent=game.Workspace
		clone:Destroy()
		assets.Stats_Frame._Name.Text = button.Table.Value
		assets.Stats_Frame.Price.Text = "$".. button.Price.Value
		assets.Stats_Frame.Damage.Text = "DMG: ".. button.Damage.Value
		assets.Stats_Frame.Reload_Speed.Text = "Reload: ".. button["Reload Speed"].Value.. "s"
		assets.Stats_Frame.Ammo_Per_Mag.Text = "Ammo/Mag: ".. button["Ammo Per Mag"].Value
		assets.Stats_Frame.Mags.Text = "Mags: ".. button.Mags.Value
		assets.Stats_Frame.Firerate.Text = "Firerate: ".. button.Firerate.Value.. "s"
		if assets.ViewPortFrame:FindFirstChildWhichIsA("Model") ~= nil then assets.ViewPortFrame:FindFirstChildWhichIsA("Model"):Destroy() end
		assets.ToolFolder[tostring(button.Name)]:Clone().Parent=assets.ViewPortFrame
		
		-- Attachment Handle
		
		if child.Attachments ~= nil then
			assets.AttachmentFrame.Scopes.Visible = true
			assets.AttachmentFrame.Scopes.Parent.Visible = true
			assets.AttachmentFrame.Other.Visible = true
			
			for attach_name, attachment in pairs(child.Attachments) do
				local attachmentBtnClone = attachmentBtn:Clone()
				attachmentBtnClone.Text = attach_name
				if attachment.Type == "Scope" then
					attachmentBtnClone.Parent = assets.AttachmentFrame.Scopes
					attachmentBtnClone.LayoutOrder = 3
				else
					attachmentBtnClone.Parent = assets.AttachmentFrame.Other
					attachmentBtnClone.LayoutOrder = 3
				end
				
				connections[#connections+1] = attachmentBtnClone.MouseButton1Click:Connect(function()
					local parentedConnection = child.Table
					local clone = game.Workspace.Audio.Click:Clone()
					local a_name = attach_name
					clone.Parent=game.Workspace
					clone:Destroy()
					assets.Stats_Frame._Name.Text = "Attachment: "..attach_name.. " ".. parentedConnection
					assets.Stats_Frame.Price.Text = "$".. tostring(attachment.Price)
					if attachment.Type == "Scope" then
						assets.Stats_Frame.Damage.Text = "Multiplier: ".. tostring(attachment.Multiplier)
					else

					end
					assets.Stats_Frame.Reload_Speed.Text = "Type: ".. tostring(attachment.Type)
					
					assets.Stats_Frame.Ammo_Per_Mag.Text = ""
					assets.Stats_Frame.Mags.Text = ""
					assets.Stats_Frame.Firerate.Text = ""
					
					if assets.ViewPortFrame:FindFirstChildWhichIsA("Model") ~= nil then assets.ViewPortFrame:FindFirstChildWhichIsA("Model"):Destroy() end
					local s,e=pcall(function()
						assets.ToolFolder[tostring(a_name)]:Clone().Parent=assets.ViewPortFrame
					end)
					if not s then
						warn(e)
					end
				end)
			end
		else
			assets.AttachmentFrame.Scopes.Parent.Visible = false
		end
	end)
	
	task.wait()
end
sortList("Gun")
