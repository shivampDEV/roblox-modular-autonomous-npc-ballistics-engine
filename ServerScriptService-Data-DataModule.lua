local module = {
	["DataStoreService"] = game:GetService("DataStoreService"),
	["EncryptionKey"] = "|",
	["ErrorKey"] = "ERROR"
}

function module.getDataStore(name)
	return module.DataStoreService:GetDataStore(name)
	
end

function module.getDataFromDataStoreAsync(dataStore, key)
	local suc, data = pcall(function()
		return dataStore:GetAsync(key)
	end)
	if suc then
		return data
	else
		warn("Data could not be found!")
		return module.ErrorKey
	end
end

function module.saveDataToDataStoreAsync(dataStore, key, data)
	local suc, err = pcall(function()
		dataStore:SetAsync(key, data)
	end)
	if not suc then
		warn("Data could not be saved!")
		warn(err)
	end
end
function module.addDataToDataStoreAsync(dataStore, key, data)
	local current_datastore_data = module.getDataFromDataStoreAsync(dataStore, key)
	
	if current_datastore_data == nil or tostring(current_datastore_data) == module.ErrorKey then
		return nil
	end
	
	local new_save_data = tostring(current_datastore_data).. module.EncryptionKey.. tostring(data)
	module.saveDataToDataStoreAsync(dataStore, key, new_save_data)
	
end

function module.reverseEncryptionData(data)
	local new_data = string.split(tostring(data), module.EncryptionKey)
	return new_data
end
return module
