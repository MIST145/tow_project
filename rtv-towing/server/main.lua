RTVTowing = RTVTowing or {}
local T = RTVTowing

local ESX = exports['es_extended']:getSharedObject()

T.State = {
    activeTowRopes = {},
    activeWinches = {},
    bedState = {},
    rampState = {},
    activeRepos = {},
    repoCooldowns = {},
    ropeCounter = 0,
    repoCounter = 0
}

function T.DebugPrint(...)
    if Config.Debug then print(('[%s]'):format(GetCurrentResourceName()), ...) end
end

function T.Notify(src, message, nType)
    TriggerClientEvent('rtv-towing:client:notify', src, message, nType or 'inform')
end

function T.GetPlayer(src)
    return ESX.GetPlayerFromId(src)
end

function T.GetCitizenId(src)
    local player = T.GetPlayer(src)
    if not player then return nil end
    return player.identifier or (player.getIdentifier and player.getIdentifier()) or nil
end

-- Returns a job table in the same format the script always expected.
-- ESX has no built-in duty status: this is read from the 'onduty' statebag
-- (set by your duty script). If it's missing, the player is considered 'not false'.
function T.GetJob(src)
    local player = T.GetPlayer(src)
    if not player or not player.job then return nil end

    local esxJob = player.job
    local onduty = Player(src).state.onduty
    if onduty == nil then onduty = esxJob.onduty end

    return {
        name = esxJob.name,
        label = esxJob.label,
        grade = esxJob.grade,
        grade_name = esxJob.grade_name,
        onduty = onduty,
    }
end

-- Persistent per-player metadata (replaces qbx GetMetadata/SetMetadata).
local function ensureMetaTable()
    MySQL.query.await([[CREATE TABLE IF NOT EXISTS `rtv_towing_player_meta` (
        `citizenid` varchar(64) NOT NULL,
        `meta_key` varchar(64) NOT NULL,
        `meta_value` text NULL,
        PRIMARY KEY (`citizenid`, `meta_key`)
    )]])
end

CreateThread(function()
    while GetResourceState('oxmysql') ~= 'started' do Wait(500) end
    ensureMetaTable()
end)

function T.GetPlayerMeta(src, key)
    local citizenid = T.GetCitizenId(src)
    if not citizenid then return nil end
    return MySQL.scalar.await(
        'SELECT `meta_value` FROM `rtv_towing_player_meta` WHERE `citizenid` = ? AND `meta_key` = ? LIMIT 1',
        { citizenid, key }
    )
end

function T.SetPlayerMeta(src, key, value)
    local citizenid = T.GetCitizenId(src)
    if not citizenid then return false end
    local text = tostring(value)
    MySQL.update.await(
        'INSERT INTO `rtv_towing_player_meta` (`citizenid`, `meta_key`, `meta_value`) VALUES (?, ?, ?) ON DUPLICATE KEY UPDATE `meta_value` = ?',
        { citizenid, key, text, text }
    )
    return true
end

function T.TableContains(list, value)
    for _, v in ipairs(list or {}) do
        if v == value then return true end
    end
    return false
end

function T.PlayerHasJob(src, jobs, requireDuty)
    local job = T.GetJob(src)
    if not job or not job.name then return false end

    if not T.TableContains(jobs, job.name) then return false end
    if requireDuty and job.onduty == false then return false end
    return true
end

function T.HasItem(src, itemName)
    if not itemName then return true end
    local count = exports.ox_inventory:Search(src, 'count', itemName)
    return (count or 0) > 0
end

function T.CanUse(src, action)
    if action == 'repo' then
        return T.PlayerHasJob(src, Config.Jobs.repoJobs, Config.Jobs.requireDuty)
    elseif action == 'bed' then
        if not Config.Jobs.requireJobForBed then return true end
        return T.PlayerHasJob(src, Config.Jobs.bedJobs, false)
    elseif action == 'tow' then
        return T.PlayerHasJob(src, Config.Jobs.towJobs, Config.Jobs.requireDuty) and T.HasItem(src, Config.Items.towRope)
    elseif action == 'winch' then
        if not T.HasItem(src, Config.Items.winch) then return false end
        if Config.Jobs.winchEveryone then return true end
        return T.PlayerHasJob(src, Config.Jobs.towJobs, Config.Jobs.requireDuty)
    end
    return false
end

function T.GetVehicleFromNetId(vehicleNet)
    vehicleNet = tonumber(vehicleNet)

    if not vehicleNet or vehicleNet == 0 then
        return 0
    end

    local vehicles = GetAllVehicles()

    for _, vehicle in ipairs(vehicles or {}) do
        if DoesEntityExist(vehicle) and GetEntityType(vehicle) == 2 then
            local netId = NetworkGetNetworkIdFromEntity(vehicle)

            if tonumber(netId) == vehicleNet then
                return vehicle
            end
        end
    end

    return 0
end

function T.GetVehicleFromNetIdSafe(vehicleNet)
    return T.GetVehicleFromNetId(vehicleNet)
end

-- Replaces qbx_vehiclekeys:GiveKeys. Adjust the provider in Config.VehicleKeys.provider.
function T.GiveKeysToVehicle(src, vehicle, skipNotification)
    local provider = Config.VehicleKeys.provider or 'qs-vehiclekeys'
    local plate = tostring(GetVehicleNumberPlateText(vehicle) or ''):gsub('^%s+', ''):gsub('%s+$', '')

    if provider == 'qs-vehiclekeys' then
        return exports['qs-vehiclekeys']:GiveKeys(src, plate)
    elseif provider == 'wasabi_carlock' then
        return exports.wasabi_carlock:GiveKey(src, plate)
    elseif provider == 'custom' then
        if T.CustomGiveKeys then
            return T.CustomGiveKeys(src, vehicle, plate, skipNotification)
        end
        print('[rtv-towing] VehicleKeys provider is custom, but T.CustomGiveKeys is not defined.')
        return false
    end

    print(('[rtv-towing] Unknown VehicleKeys provider: %s'):format(tostring(provider)))
    return false
end

function T.GiveVehicleKeys(src, vehicleNet, skipNotification)
    if not Config.VehicleKeys or not Config.VehicleKeys.enabled then return false end

    local vehicle = T.GetVehicleFromNetId(vehicleNet)
    if vehicle == 0 then
        T.Notify(src, 'Could not give vehicle keys: vehicle not found.', 'error')
        return false
    end

    local shouldSkipNotification = skipNotification
    if shouldSkipNotification == nil then shouldSkipNotification = Config.VehicleKeys.skipNotification == true end

    T.GiveKeysToVehicle(src, vehicle, shouldSkipNotification == true)

    if Config.VehicleKeys.notifyInEld ~= false then
        T.Notify(src, Config.VehicleKeys.keyMessage or 'You have received vehicle keys.', 'success')
    end

    return true
end

lib.callback.register('rtv-towing:server:canUse', function(src, action)
    return T.CanUse(src, action)
end)

lib.callback.register('rtv-towing:server:hasRemote', function(src)
    if not Config.Items.remote then return true end
    local count = exports.ox_inventory:Search(src, 'count', Config.Items.remote)
    return (count or 0) > 0
end)

AddEventHandler('playerDropped', function()
    local src = source
    local S = T.State
    local rope = S.activeTowRopes[src]
    if rope then TriggerClientEvent('rtv-towing:client:removeTowRope', -1, rope.id) end
    local winch = S.activeWinches[src]
    if winch then TriggerClientEvent('rtv-towing:client:removeWinch', -1, winch.id) end
    S.activeTowRopes[src] = nil
    S.activeWinches[src] = nil
    S.activeRepos[src] = nil
end)

exports('CanUseTow', function(src) return T.CanUse(src, 'tow') end)
exports('CanUseWinch', function(src) return T.CanUse(src, 'winch') end)
exports('CanUseBed', function(src) return T.CanUse(src, 'bed') end)
exports('CanUseRepo', function(src) return T.CanUse(src, 'repo') end)
exports('IsVehicleOnBed', function(vehicleNet) return T.State.bedState[vehicleNet] ~= nil end)
exports('GetBedState', function() return T.State.bedState end)
exports('GetRampState', function() return T.State.rampState end)
exports('GetRepoState', function(src) return T.State.activeRepos[src] end)