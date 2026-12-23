local data_module = require(game.ServerScriptService.Data.DataModule)

local datastores = {
	["Currency"] = data_module.getDataStore("Currency_0009"),
	["Items"] = data_module.getDataStore("Items_Table_0009"),
	["Settings"] = data_module.getDataStore("Settings__0009")
}
local events = {
	["CurrencyChange"] = game.ReplicatedStorage.CurrencyEvents.CurrencyChange,
	["PurchaseEvent"] = game.ReplicatedStorage.CurrencyEvents:FindFirstChild("PurchaseEvent", true),
	["SendItemData"] = game.ReplicatedStorage.Data_Events:FindFirstChild("SendItemData", true),
	["SendSettingsData"] = game.ReplicatedStorage.Data_Events:FindFirstChild("SendSettingInfo", true),
	["EquipToolEvent"] = game.ReplicatedStorage.Data_Events:FindFirstChild("EquipToolEvent", true),
	["RequestInventoryData"] = game.ReplicatedStorage.Data_Events:FindFirstChild("RequestInventoryData", true)
}

local serverstorage = game.ServerStorage
local tool_folder = serverstorage.Tools
local attachment_folder = serverstorage.Attachments

local function getDefaultDataStructure()
	local items = {
		["Desert Eagle"] = {
			["Table"] = "Desert Eagle",
			["Name"] = "Pistol",
			["Price"] = 150,
			["Stats"] = {
				["Damage"] = 40,
				["Reload_Speed"] = 3,
				["Ammo_Per_Mag"] = 4,
				["Mags"] = 50,
				["Firerate"] = 0.65
			},
			["Type"]="Secondary",
			["Attachments"] = {
				["Holographic"] = {
					["Multiplier"] = 1.5,
					["Price"] = 100,
					["Type"] = "Scope",
					["Owned"] = false,
					["Equipped"] = false
				}
			},
			["Owned"] = true,
			["Equipped"] = false
		},
		["Assault Rifle"] = {
			["Table"] = "Assault Rifle",
			["Name"] = "AR",
			["Price"] = 450,
			["Stats"] = {
				["Damage"] = 30,
				["Reload_Speed"] = 3,
				["Ammo_Per_Mag"] = 20,
				["Mags"] = 30,
				["Firerate"] = 0.25
			},
			["Type"]="Gun",
			["Attachments"] = {
				["RedDot2.5x"] = {
					["Multiplier"] = 2.5,
					["Price"] = 100,
					["Type"] = "Scope",
					["Owned"] = false,
					["Equipped"] = false
				}
			},
			["Owned"] = false,
			["Equipped"] = false
		},
		["Dragunov Sniper"] = {
			["Table"] = "Dragunov Sniper",
			["Name"] = "Dragunov",
			["Price"] = 850,
			["Stats"] = {
				["Damage"] = 100,
				["Reload_Speed"] = 5,
				["Ammo_Per_Mag"] = 5,
				["Mags"] = 30,
				["Firerate"] = 1
			},
			["Type"]="Gun",
			["Attachments"] = {
				["RedDot2.5x"] = {
					["Multiplier"] = 2.5,
					["Price"] = 300,
					["Type"] = "Scope",
					["Owned"] = true,
					["Equipped"] = false
				}
			},
			["Owned"] = false,
			["Equipped"] = false
		},
		["FAMAE SMG"] = {
			["Table"] = "FAMAE SMG",
			["Name"] = "SMG",
			["Price"] = 700,
			["Stats"] = {
				["Damage"] = 8,
				["Reload_Speed"] = 3,
				["Ammo_Per_Mag"] = 35,
				["Mags"] = 50,
				["Firerate"] = 0.1
			},
			["Attachments"] = {
				["Holographic"] = {
					["Multiplier"] = 1.5,
					["Price"] = 100,
					["Type"] = "Scope",
					["Owned"] = true,
					["Equipped"] = true
				},
				["RedDot2.5x"] = {
					["Multiplier"] = 2.5,
					["Price"] = 150,
					["Type"] = "Scope",
					["Owned"] = false,
					["Equipped"] = false
				}
			},
			["Type"]="Gun",
			["Owned"] = true,
			["Equipped"] = true
		},
		["Axe"] = {
			["Table"] = "Axe",
			["Name"] = "Axe",
			["Price"] = 250,
			["Stats"] = {
				["Damage"] = 40,
				["Reload_Speed"] = 1.1,
				["Ammo_Per_Mag"] = 0,
				["Mags"] = 0,
				["Firerate"] = 1.1
			},
			["Type"]="Melee",
			["Owned"] = false,
			["Equipped"] = false
		}
	}
	return items
end
local item_database = getDefaultDataStructure()

local activeFunctions = {}
local item_table_spreadsheet = {} -- ALL PLAYER INVENTORY DATA

local function backpackToolToPlayer(player:Player, tool_name:string, db_name:string)
	local tool = tool_folder:FindFirstChild(tool_name)
	local clone = tool:Clone()
	clone.Parent = game.Workspace
	local player_db = item_table_spreadsheet[tostring(player.UserId)]
	if player_db[db_name]["Attachments"] ~= nil then
		local connectors = clone.Connectors
		for attachment, attachment_settings in pairs(player_db[db_name]["Attachments"]) do
			if attachment_settings.Equipped == true then
				if attachment_folder:FindFirstChild(attachment) == nil then
					continue
				end
				local a_clone = attachment_folder:FindFirstChild(attachment):Clone()
				a_clone.Parent = clone
				a_clone.Connector.CFrame = connectors[attachment_settings.Type].CFrame
				local weld_constraint = Instance.new("WeldConstraint")
				
				weld_constraint.Part0 = connectors[attachment_settings.Type]
				weld_constraint.Part1 = a_clone.PrimaryPart
				weld_constraint.Parent = clone.Barrel
				a_clone.PrimaryPart.Anchored = false
				clone.Barrel.Anchored = false
			end
			--if attachment_settings.Equipped == true then
				--Handle Attachments Here
			--end
		end
	end
	task.wait()
	clone.Parent = player.Backpack
end
local function equipAllRequestedToolsToPlayer(player:Player)
	for i, tool in pairs(player.Backpack:GetChildren()) do
		if tool:IsA("Tool") then
			tool:Destroy()
		end
	end
	for i, tool in pairs(player.Character:GetChildren()) do
		if tool:IsA("Tool") then
			tool:Destroy()
		end
	end
	for name, settings in pairs(item_table_spreadsheet[tostring(player.UserId)]) do
		if settings.Owned == true and settings.Equipped == true then
			backpackToolToPlayer(player, settings.Name, name)
		end
	end
end
events.EquipToolEvent.OnServerEvent:Connect(function(player, tool, boolean)
	local check = {tostring(tool):match("^(%S+)%s+(%S+)%s+(.*)$")}
	local isAttachment = false
	if check[1] == "Attachment:" then
		isAttachment = true
	end
	if isAttachment == true then
		local tool_dictionary = item_table_spreadsheet[tostring(player.UserId)][tostring(check[3])]
		local attachment = tool_dictionary.Attachments[check[2]]
		for attachment_name, attachment_settings in pairs(tool_dictionary.Attachments) do
			if attachment_settings.Equipped == true and attachment_settings.Type == attachment.Type then
				attachment_settings.Equipped=false
			end
		end
		if attachment.Owned == false then
			attachment.Equipped = false
		else
			attachment.Equipped = boolean
		end
		return
	end
	
	if boolean == true then
		
		local player_db = item_table_spreadsheet[tostring(player.UserId)]
		if player_db == nil then
			return
		end

		if player_db[tostring(tool)].Owned == false then
			return
		end

		for key, value in pairs(player_db) do
			if value.Type == player_db[tool].Type then
				value.Equipped = false
				if player.Backpack:FindFirstChild(value.Name) ~= nil then
					player.Backpack:FindFirstChild(value.Name):Destroy()
				elseif player.Character:FindFirstChild(value.Name) ~= nil then
					player.Character:FindFirstChild(value.Name):Destroy()
				end
			end
		end
		
		player_db[tostring(tool)].Equipped = true
		backpackToolToPlayer(player, player_db[tostring(tool)].Name, tostring(tool))
	else
		local player_db = item_table_spreadsheet[tostring(player.UserId)]
		if player_db == nil then
			return
		end
		if player_db[tostring(tool)] == nil then
			return
		end
		if player_db[tostring(tool)].Owned == true then
			player_db[tostring(tool)].Equipped = false
		end
		if player.Backpack:FindFirstChild(player_db[tostring(tool)].Name) ~= nil then
			player.Backpack:FindFirstChild(player_db[tostring(tool)].Name):Destroy()
		elseif player.Character:FindFirstChild(player_db[tostring(tool)].Name) ~= nil then
			player.Character:FindFirstChild(player_db[tostring(tool)].Name):Destroy()
		end
	end
end)
local function addValueToPlayer(player:Player, value_type, value_given, name_of_value)
	local player_folder = script.PlayerData:FindFirstChild(tostring(player.Name))
	if (player_folder == nil) then
		return nil
	end
	
	local value = Instance.new(tostring(value_type))
	value.Name = tostring(name_of_value)
	value.Value = value_given
	value.Parent = player_folder
	return value
end

local function getValueFromPlayer(player:Player, name_of_value:string)
	local player_folder = script.PlayerData:FindFirstChild(tostring(player.Name))
	local instance = player_folder:FindFirstChild(tostring(name_of_value))

	return instance
end







local cd={}
local cd_duration = 1
events.RequestInventoryData.OnServerInvoke = function(player:Player)
	local userId = player.UserId
	local currentTime = os.clock()
	
	local lastTime = cd[tostring(userId)] or 0
	local elapsed = currentTime-lastTime
	
	if elapsed < cd_duration then
		return
	end
	cd[tostring(userId)] = currentTime
	
	return item_table_spreadsheet[tostring(player.UserId)]
end
events.PurchaseEvent.OnServerEvent:Connect(function(player:Player, item, attachment) --Purchasing
	if attachment == nil then
		local __item__ = item_database[tostring(item)]
		local __price__ = __item__.Price

		if item_table_spreadsheet[tostring(player.UserId)][tostring(item)].Owned == true then
			return
		else
			local __player__currency__ = getValueFromPlayer(player, "Currency")
			if __player__currency__.Value >= __price__ then
				__player__currency__.Value -= __price__
				item_table_spreadsheet[tostring(player.UserId)][tostring(item)].Owned = true
			end
		end
	else
		
		local __item__ = item_database[tostring(item)]["Attachments"][tostring(attachment)]
		local __price__ = __item__.Price
		
		if item_table_spreadsheet[tostring(player.UserId)][tostring(item)]["Attachments"][tostring(attachment)].Owned == true then
			return
		else
			local __player__currency__ = getValueFromPlayer(player, "Currency")
			if __player__currency__.Value >= __price__ then
				__player__currency__.Value -= __price__
				item_table_spreadsheet[tostring(player.UserId)][tostring(item)]["Attachments"][tostring(attachment)].Owned = true
			end
		end
	end
end)
local function init_data_handler(player:Player)
	table.insert(activeFunctions, tostring(player.Name)) -- Just checks if player's function is active

	events.SendItemData:FireClient(player, getDefaultDataStructure())


	local player_data = {
		["ServerFile"] = nil,
		["Item_table"] = {},
		["Currency"] = 0,
		["Settings"] = "0.8|0.1"
	}


	local retries = 10
	local item_table --Player Inventory Stuff


	while task.wait(1) do
		local s,item_data = pcall(function()
			return datastores.Items:GetAsync(player.UserId)
		end)
		
		if s then
			if item_data ~= nil then
				item_table = item_data
				break
			else
				item_table = getDefaultDataStructure()
				break
			end
		else
			retries -= 1
		end
		if retries <= 0 then
			break
		end

	end

	if retries <= 0 then
		player:Kick("Player data did not load properly. Please rejoin.")
	end
	local updated_table = getDefaultDataStructure()

	for tool, value in pairs(item_table) do
		for key, v in pairs(value) do
			if (key == "Owned" or key == "Equipped") then
				updated_table[tool][key] = v
			end
			if key == "Attachments" then
				for k,val in pairs(v) do
					for attachmentsetting, value1 in pairs(val) do
						if attachmentsetting == "Owned" or attachmentsetting == "Equipped" then
							updated_table[tool][key][k][attachmentsetting] = value1
						end
					end
					
				end
			end
		end
	end
	item_table_spreadsheet[tostring(player.UserId)] = updated_table

	-- Settings
	local settings_data = data_module.getDataFromDataStoreAsync(datastores.Settings, player.UserId)
	if settings_data == nil then
		settings_data = "0.8|0.1"
		data_module.saveDataToDataStoreAsync(datastores.Settings, player.UserId, settings_data)
	end
	local retries = 10
	local currency --Player Currency


	while task.wait(1) do
		local s,c = pcall(function()
			return datastores.Currency:GetAsync(player.UserId)
		end)
		if s then
			if c ~= nil then
				currency = c
				break
			else
				currency = 1500
				break
			end
		else
			retries -= 1
		end
		if retries <= 0 then
			break
		end

	end

	if retries <= 0 then
		player:Kick("Player data did not load properly. Please rejoin.")
	end
	player_data.Item_table = item_table
	player_data.Currency = tonumber(currency)
	player_data.Settings = settings_data



	player.CharacterAdded:Connect(function()

		repeat task.wait(0.1) until script.PlayerData:FindFirstChild(tostring(player.Name)) ~= nil

		events.SendItemData:FireClient(player, player_data.Item_table) --Sends basic item data to player
		equipAllRequestedToolsToPlayer(player)
	end)
	
	events.SendItemData:FireClient(player, player_data.Item_table) --Sends basic item data to player
	
	local folder_c = Instance.new("Folder")
	folder_c.Name = tostring(player.Name)
	folder_c.Parent = script.PlayerData

	player_data.ServerFile = folder_c

	--Add Player Data Values

	-- Settings
	addValueToPlayer(player_data.ServerFile, "StringValue", player_data.Settings, "Settings")
	events.SendSettingsData:FireClient(player, settings_data)



	--Currency
	addValueToPlayer(player_data.ServerFile, "NumberValue", player_data.Currency, "Currency")

	local currency_value = getValueFromPlayer(player, "Currency")
	currency_value.Changed:Connect(function()
		events.CurrencyChange:FireClient(player, currency_value.Value)
	end)
	events.CurrencyChange:FireClient(player, currency_value.Value)
	task.wait(1)
	equipAllRequestedToolsToPlayer(player)
end


game.Players.PlayerAdded:Connect(function(player)
	init_data_handler(player)
end)

task.wait(5)

for i, plr in pairs(game.Players:GetChildren()) do
	if table.find(activeFunctions, tostring(plr.Name)) == nil then
		init_data_handler(plr)
	end
end

events.SendSettingsData.OnServerEvent:Connect(function(player, data, type)
	local settings_data = getValueFromPlayer(player, "Settings")
	local settings_table = string.split(tostring(settings_data.Value), "|")
	settings_table[type] = tostring(data)
	local new_data_string = ""
	for i, child in pairs(settings_table) do
		if new_data_string == "" then
			new_data_string = tostring(child)
		else
			new_data_string = new_data_string.. "|".. tostring(child)
		end
	end
	settings_data.Value = tostring(new_data_string)
end)

local function saveData(player:Player)
	local currency_data = getValueFromPlayer(player, "Currency")
	data_module.saveDataToDataStoreAsync(datastores.Currency, player.UserId, currency_data.Value)
	local settings_data = getValueFromPlayer(player, "Settings")
	data_module.saveDataToDataStoreAsync(datastores.Settings, player.UserId, tostring(settings_data.Value))

	data_module.saveDataToDataStoreAsync(datastores.Items, player.UserId, item_table_spreadsheet[tostring(player.UserId)])
end
game.Players.PlayerRemoving:Connect(function(player)
	saveData(player)
end)

game:BindToClose(function()
	if game:GetService("RunService"):IsStudio() then
		task.wait(2)
		return
	end
	local playersLeft = game.Players:GetPlayers()
	local threads = {}
	
	for _, player in ipairs(playersLeft) do
		local thread = task.spawn(function()
			saveData(player)
		end)
		table.insert(threads, thread)
	end
	local allDone = false
	while not allDone do
		allDone = true
		for _, thread in ipairs(threads) do
			if coroutine.status(thread) ~= "dead" then
				allDone = false
				break
			end
		end
		if not allDone then
			task.wait(0.1)
		end
	end
	print("All data has been saved with server closure.")
end)
