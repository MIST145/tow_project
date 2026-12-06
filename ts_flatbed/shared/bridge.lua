-- Original file: shared/bridge.lua
FBBridge = {}

-- Verifies that ts_bridge is running, exposes API 1 and provides every feature this resource needs.
FBBridge.ready = function()
    if FBConfigValid == false then
        return false
    end

    if GetResourceState('ts_bridge') ~= 'started' then
        print('^1[ts_flatbed] Start ts_bridge before ts_flatbed.^7')
        return false
    end

    local ok, api = pcall(function()
        return exports.ts_bridge:GetStatus()
    end)

    local requiredFeatures
    if IsDuplicityVersion() then
        requiredFeatures = { 'GetJob' }
    else
        requiredFeatures = { 'Notify', 'IsDead', 'AddGlobalVehicle', 'RemoveGlobalVehicle', 'ProgressCircle', 'InputDialog' }
    end

    if not ok or type(api) ~= 'table' or api.api ~= 1 or api.ready == false or type(api.features) ~= 'table' then
        print('^1[ts_flatbed] ts_bridge API 1 is unavailable or the bridge configuration is invalid.^7')
        return false
    end

    for _, feature in ipairs(requiredFeatures) do
        if not api.features[feature] then
            print('^1[ts_flatbed] Missing bridge function: ' .. feature .. '. Update ts_bridge.^7')
            return false
        end
    end

    return true
end

FBBridge.notify = function(message)
    return exports.ts_bridge:Notify(message)
end

FBBridge.progress = function(options)
    return exports.ts_bridge:ProgressCircle(options)
end

FBBridge.input = function(title, fields)
    return exports.ts_bridge:InputDialog(title, fields)
end

FBBridge.addVehicle = function(vehicle)
    return exports.ts_bridge:AddGlobalVehicle(vehicle)
end

FBBridge.removeVehicle = function(vehicle)
    if GetResourceState('ts_bridge') == 'started' then
        return exports.ts_bridge:RemoveGlobalVehicle(vehicle)
    end
end

FBBridge.dead = function(playerId)
    return exports.ts_bridge:IsDead(playerId)
end

FBBridge.job = function(playerId)
    local ok, job = pcall(function()
        return exports.ts_bridge:GetJob(playerId)
    end)

    if not ok or not job then
        return nil
    end

    return job
end
