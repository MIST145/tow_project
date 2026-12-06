-- Original file: server/main.lua
local ready = FBBridge.ready()
if not ready then
    return
end

local states = {}          -- truck network id -> truck record
local cargoOwners = {}     -- cargo network id -> truck network id
local actionTimes = {}     -- source -> time of last action
local calibrations = {}    -- model key -> calibration profile
local tokenCounter = 0
local snapshotTimes = {}   -- source -> time of last snapshot
local modelNames = {}      -- model hash -> config model key

for key in pairs(Config.Models) do
    modelNames[joaat(key)] = key
end

local savedCalibrations = LoadResourceFile(GetCurrentResourceName(), 'calibration.json')
if savedCalibrations then
    local ok, decoded = pcall(json.decode, savedCalibrations)
    if ok and type(decoded) == 'table' then
        calibrations = decoded
    end
end

local function entityFromNet(netId)
    if not FB.finite(netId, 1, 65535) or netId % 1 ~= 0 then
        return 0
    end

    local entity = NetworkGetEntityFromNetworkId(netId)
    if entity ~= 0 and DoesEntityExist(entity) then
        return entity
    end

    return 0
end

local function allowed(src)
    if Config.UseAce and not IsPlayerAceAllowed(src, Config.UseAce) then
        return false
    end

    if Config.Jobs then
        local job = FBBridge.job(src)
        local grade = job and Config.Jobs[job.name]
        return grade ~= nil and tonumber(job.grade) >= grade
    end

    return true
end

local function hasPed(src)
    return GetPlayerPed(src) ~= 0
end

local function isEmptyCar(vehicle)
    for _, ped in ipairs(GetAllPeds()) do
        if GetVehiclePedIsIn(ped, false) == vehicle then
            return false
        end
    end

    return true
end

-- Position of car relative to truck, in the truck's local frame.
local function offset(truck, car)
    local d = GetEntityCoords(car) - GetEntityCoords(truck)
    local h = math.rad(GetEntityHeading(truck))
    local x = d.x * math.cos(h) + d.y * math.sin(h)
    local y = -d.x * math.sin(h) + d.y * math.cos(h)
    return x, y, d.z
end

local function wrapAngle(angle)
    return (angle + 180) % 360 - 180
end

local function public(record)
    return {
        id = record.id,
        ramps = record.ramps,
        target = record.target,
        stage = record.stage,
        geometry = record.geometry,
        load = record.load,
        busy = record.busy and true or false,
        model = record.model,
        revision = record.revision,
        operator = (record.busy and record.busy.actor) or record.liftOperator,
        lift = record.lift,
        liftTarget = record.liftTarget,
        liftData = record.liftData,
        liftGeometry = record.liftGeometry,
        remoteActive = record.liftOperator ~= nil,
    }
end

local function sync(record)
    record.revision = (record.revision or 0) + 1
    TriggerClientEvent('ts_flatbed:state', -1, record.id, public(record))
end

local function releaseTarget(record, atOrigin)
    if not record.target then
        return
    end

    local entity = entityFromNet(record.target)
    if entity == 0 or entity ~= record.targetEntity then
        return
    end

    local origin = nil
    if atOrigin then
        origin = record.origin
    end

    TriggerClientEvent('ts_flatbed:restore', -1, record.target, origin, GetEntityModel(entity))

    if origin then
        SetEntityCoords(entity, origin.x, origin.y, origin.z, false, false, false, false)
        SetEntityHeading(entity, origin.heading)
    end
end

local function clearTarget(record)
    if record.target then
        cargoOwners[record.target] = nil
    end

    record.targetEntity = nil
    record.busy = nil
    record.origin = nil
    record.load = nil
    record.stage = nil
    record.target = nil
end

local function clearLift(record)
    if record.liftTarget then
        local entity = entityFromNet(record.liftTarget)
        if entity ~= 0 and entity == record.liftEntity then
            TriggerClientEvent('ts_flatbed:restore', -1, record.liftTarget, nil, GetEntityModel(entity))
        end

        cargoOwners[record.liftTarget] = nil
    end

    record.liftData = nil
    record.liftEntity = nil
    record.liftTarget = nil
end

local function abort(record)
    if record.busy and record.busy.action == 'unload' then
        record.stage = 'loaded'
        record.busy = nil
    else
        releaseTarget(record, true)
        clearTarget(record)
    end

    sync(record)
end

local function fail(message)
    return { ok = false, message = message }
end

local function validTruck(src, netId)
    local truck = entityFromNet(netId)
    if truck == 0 or GetEntityType(truck) ~= 2 or not modelNames[GetEntityModel(truck)] then
        return nil
    end

    if not allowed(src) or not hasPed(src) then
        return nil
    end

    return truck
end

local function allowAction(src, cooldown)
    local now = GetGameTimer()
    local last = actionTimes[src]
    if last and cooldown > now - last then
        return false
    end

    actionTimes[src] = now
    return true
end

lib.callback.register('ts_flatbed:snapshot', function(src)
    local now = GetGameTimer()
    local last = snapshotTimes[src]
    if last and now - last < Config.Timing.SnapshotRate then
        return nil
    end

    snapshotTimes[src] = now

    local records = {}
    for netId, record in pairs(states) do
        records[tostring(netId)] = public(record)
    end

    return { records = records, calibrations = calibrations }
end)

lib.callback.register('ts_flatbed:action', function(src, action, truckNet, targetNet, data)
    if type(action) ~= 'string' or not allowAction(src, Config.Timing.ActionRate) then
        return fail('Wait a moment.')
    end

    local truck = validTruck(src, truckNet)
    if not truck then
        return fail('No access, or you are standing too far from the truck.')
    end

    if GetEntitySpeed(truck) > Config.SpeedLimits.Truck then
        return fail('Stop the truck first.')
    end

    local record = states[truckNet]
    if record and record.entity ~= truck then
        releaseTarget(record, false)
        clearTarget(record)
        clearLift(record)
        states[truckNet] = nil
        record = nil
    end

    if record and (record.busy or record.liftOperator) then
        return fail('The flatbed is already in use.')
    end

    if action == 'rampsOn' then
        if record then
            if record.lift then
                return fail('Unhook the second car and stow the boom first.')
            end

            if record.ramps then
                return fail('The ramps are already in place.')
            end
        end

        if not FB.validGeometry(data) then
            return fail('Invalid alignment or the terrain is too steep.')
        end

        if not record then
            record = { id = truckNet, entity = truck, model = modelNames[GetEntityModel(truck)] }
        end

        record.geometry = data
        record.ramps = true
        states[truckNet] = record
        FreezeEntityPosition(truck, true)
        sync(record)
        return { ok = true }
    end

    if not record then
        return fail('Place the ramps first.')
    end

    if action == 'rampsOff' then
        if not record.ramps then
            return fail('The ramps are already stowed.')
        end

        if record.target and record.stage ~= 'loaded' then
            return fail('Release the winch first.')
        end

        record.ramps = false
        FreezeEntityPosition(truck, false)
        sync(record)
        return { ok = true }
    end

    if action == 'hook' or action == 'secure' then
        if not (record.ramps and not record.target) then
            return fail('Place the ramps and release the previous car first.')
        end

        local other = entityFromNet(targetNet)
        if other == 0 or other == truck or GetEntityType(other) ~= 2
            or cargoOwners[targetNet] or states[targetNet] or modelNames[GetEntityModel(other)] then
            return fail('This vehicle cannot be attached.')
        end

        if GetEntityRoutingBucket(other) ~= GetEntityRoutingBucket(truck) then
            return fail('Vehicle too far away, moving, or still occupied.')
        end

        if #(GetEntityCoords(other) - GetEntityCoords(truck)) > Config.MaxCableLength then
            return fail('Vehicle too far away, moving, or still occupied.')
        end

        if GetEntitySpeed(other) > Config.SpeedLimits.ServerCargo then
            return fail('Vehicle too far away, moving, or still occupied.')
        end

        if not isEmptyCar(other) then
            return fail('Vehicle too far away, moving, or still occupied.')
        end

        if type(data) ~= 'table' or not FB.finite(data.z, -2, 5) then
            return fail('Invalid load height.')
        end

        if data.y ~= nil and not FB.finite(data.y, record.geometry.rearY, record.geometry.frontY) then
            return fail('Invalid load position.')
        end

        local dx, dy, dz = offset(truck, other)
        local angle = math.abs(wrapAngle(GetEntityHeading(other) - GetEntityHeading(truck)))

        if math.abs(dx) > Config.Alignment.ServerSide or angle > Config.Alignment.ServerHeading then
            return fail('Park the vehicle directly behind or on the bed.')
        end

        local geometry = record.geometry

        if action == 'hook' then
            if dy > geometry.toeY + Config.Alignment.HookFront or dy < geometry.toeY - Config.Alignment.HookBehind then
                return fail('Park the vehicle behind the ramps.')
            end
        end

        if action == 'secure' then
            if dy < geometry.rearY or dy > geometry.frontY or math.abs(dz - data.z) > Config.Alignment.DeckHeight then
                return fail('Place the vehicle on the bed first.')
            end
        end

        local otherPos = GetEntityCoords(other)
        record.origin = { x = otherPos.x, y = otherPos.y, z = otherPos.z, heading = GetEntityHeading(other) }
        record.target = targetNet
        record.load = { x = 0, y = data.y or geometry.loadY, z = data.z }
        record.stage = 'hooked'
        record.targetEntity = other
        cargoOwners[targetNet] = truckNet

        if action == 'secure' then
            local truckPos = GetEntityCoords(truck)
            local distance = #(otherPos - truckPos)
            if distance > 9 or math.abs(otherPos.z - truckPos.z - data.z) > 1 then
                clearTarget(record)
                return fail('Place the vehicle on the bed first.')
            end
        else
            sync(record)
            return { ok = true }
        end
    elseif action == 'unhook' then
        if record.stage ~= 'hooked' then
            return fail('There is no loose winch cable connected.')
        end

        clearTarget(record)
        sync(record)
        return { ok = true }
    elseif action == 'release' then
        if not (record.stage == 'loaded' and record.ramps) then
            return fail('Place the ramps before releasing.')
        end

        releaseTarget(record, false)
        clearTarget(record)
        sync(record)
        return { ok = true }
    elseif action ~= 'load' and action ~= 'unload' then
        return fail('Unknown action.')
    end

    -- Common path for load, unload and secure.
    if not (record.ramps and record.target) then
        return fail('Place the ramps and connect a vehicle.')
    end

    if action == 'load' and record.stage ~= 'hooked' then
        return fail('Connect the winch first.')
    end

    if action == 'unload' and record.stage ~= 'loaded' then
        return fail('No secured vehicle present.')
    end

    if action == 'load' and data ~= nil then
        if type(data) ~= 'table' or not FB.finite(data.y, record.geometry.rearY, record.geometry.frontY)
            or not FB.finite(data.z, -2, 5) then
            return fail('Invalid calculated load position.')
        end

        record.load = { x = 0, y = data.y, z = data.z }
    end

    local other = entityFromNet(record.target)
    if other == 0 or other ~= record.targetEntity or not isEmptyCar(other) then
        return fail('Vehicle gone or still occupied.')
    end

    if #(GetEntityCoords(other) - GetEntityCoords(truck)) > Config.MaxCableLength + 2 then
        clearTarget(record)
        sync(record)
        return fail('Vehicle is too far away; cable released.')
    end

    tokenCounter = tokenCounter + 1
    record.busy = { actor = src, token = tokenCounter, at = GetGameTimer(), action = action }
    record.stage = 'moving'
    sync(record)

    return { ok = true, token = tokenCounter, state = public(record) }
end)

lib.callback.register('ts_flatbed:lift', function(src, action, truckNet, targetNet, data)
    if not Config.WheelLift.enabled or type(action) ~= 'string' or not allowAction(src, Config.Timing.ActionRate) then
        return fail('Wait a moment.')
    end

    local truck = validTruck(src, truckNet)
    if not truck or GetEntitySpeed(truck) > Config.SpeedLimits.LiftTruck then
        return fail('Stand next to the stationary truck.')
    end

    local record = states[truckNet]
    if record and record.entity ~= truck then
        releaseTarget(record, false)
        clearTarget(record)
        clearLift(record)
        states[truckNet] = nil
        record = nil
    end

    if record and (record.busy or record.liftOperator or record.ramps) then
        return fail('Store the ramps and wait until the operation is done.')
    end

    if action == 'deploy' then
        if record and record.lift then
            return fail('The boom is already deployed.')
        end

        if type(data) ~= 'table' or not FB.finite(data.rearY, -15, 0) or not FB.finite(data.bottom, -4, 2) then
            return fail('Invalid boom position.')
        end

        if not record then
            record = { id = truckNet, entity = truck, model = modelNames[GetEntityModel(truck)] }
        end

        record.lift = true
        record.liftGeometry = { rearY = data.rearY, bottom = data.bottom }
        states[truckNet] = record
    else
        if not record or not record.lift then
            return fail('Deploy the boom first.')
        end

        if action == 'stow' then
            if record.liftTarget then
                return fail('Unhook the second car first.')
            end

            record.lift = false
        elseif action == 'attach' then
            if record.liftTarget then
                return fail('A car is already attached to the boom.')
            end

            local other = entityFromNet(targetNet)
            if other == 0 or other == truck or GetEntityType(other) ~= 2
                or cargoOwners[targetNet] or modelNames[GetEntityModel(other)] then
                return fail('This car cannot be attached to the boom.')
            end

            if GetEntitySpeed(other) > Config.SpeedLimits.LiftCargo
                or GetEntityRoutingBucket(other) ~= GetEntityRoutingBucket(truck) then
                return fail('The car must be standing still in the same world.')
            end

            local maxWidthHalf = Config.WheelLift.maxWidth * 0.5
            if type(data) ~= 'table' or not FB.finite(data.front, 0.4, Config.WheelLift.maxLength)
                or not FB.finite(data.rear, -Config.WheelLift.maxLength, -0.4)
                or not FB.finite(data.bottom, -2.5, 0) or not FB.finite(data.halfWidth, 0.5, maxWidthHalf)
                or data.front - data.rear > Config.WheelLift.maxLength then
                return fail('Invalid vehicle dimensions.')
            end

            if data.rearBottom ~= nil and not FB.finite(data.rearBottom, -2.5, 0) then
                return fail('Invalid rear wheel dimensions.')
            end

            if data.rearHalfWidth ~= nil and not FB.finite(data.rearHalfWidth, 0.5, maxWidthHalf) then
                return fail('Invalid rear wheel dimensions.')
            end

            local dx, dy, dz = offset(truck, other)
            local angle = math.abs(wrapAngle(GetEntityHeading(other) - GetEntityHeading(truck)))
            local boomTargetY = record.liftGeometry.rearY - Config.WheelLift.reach - data.front

            if math.abs(dx) > Config.Alignment.LiftSide
                or math.abs(dy - boomTargetY) > Config.Alignment.LiftLongitudinal
                or angle > Config.Alignment.ServerHeading
                or math.abs(dz + data.bottom - record.liftGeometry.bottom - Config.WheelLift.loweredHeight) > Config.Alignment.LiftHeight
                or #(GetEntityCoords(other) - GetEntityCoords(truck)) > Config.MaxCableLength then
                return fail('Position the front wheels directly above the boom, nose toward the truck.')
            end

            record.liftEntity = other
            record.liftTarget = targetNet
            record.liftData = {
                front = data.front,
                rear = data.rear,
                bottom = data.bottom,
                halfWidth = data.halfWidth,
                rearBottom = data.rearBottom or data.bottom,
                rearHalfWidth = data.rearHalfWidth or data.halfWidth,
            }
            cargoOwners[targetNet] = truckNet
        elseif action == 'detach' then
            if not record.liftTarget then
                return fail('No car is attached to the boom.')
            end

            clearLift(record)
        else
            return fail('Unknown boom action.')
        end
    end

    record.liftUntil = GetGameTimer() + Config.Timing.WheelLift + Config.Timing.LiftGrace
    record.liftOperator = src
    FreezeEntityPosition(truck, true)
    sync(record)
    return { ok = true, state = public(record) }
end)

RegisterNetEvent('ts_flatbed:finish', function(truckNet, token, success)
    local src = source
    local record = states[truckNet]
    if not (record and record.busy and record.busy.actor == src and record.busy.token == token) then
        return
    end

    if success ~= true then
        abort(record)
        return
    end

    local truck = entityFromNet(truckNet)
    local target = entityFromNet(record.target)
    if truck == 0 or record.entity ~= truck or target == 0 or record.targetEntity ~= target
        or not hasPed(src) or not isEmptyCar(target) then
        abort(record)
        return
    end

    if #(GetEntityCoords(target) - GetEntityCoords(truck)) > Config.MaxCableLength + 2 then
        abort(record)
        return
    end

    local x, y, z = offset(truck, target)
    local action = record.busy.action

    if action ~= 'unload' then
        if math.abs(x - record.load.x) > Config.Alignment.Finish
            or math.abs(y - record.load.y) > Config.Alignment.Finish
            or math.abs(z - record.load.z) > Config.Alignment.Finish then
            abort(record)
            return
        end
    else
        if math.abs(x) > Config.Alignment.ServerSide or y > record.geometry.toeY then
            abort(record)
            return
        end
    end

    if action == 'unload' then
        releaseTarget(record, false)
        clearTarget(record)
    else
        record.origin = nil
        record.busy = nil
        record.stage = 'loaded'
    end

    sync(record)
end)

AddEventHandler('playerDropped', function()
    local src = source
    actionTimes[src] = nil
    snapshotTimes[src] = nil

    for _, record in pairs(states) do
        if record.busy and record.busy.actor == src then
            abort(record)
        end

        if record.liftOperator == src then
            record.liftOperator = nil
            if not record.ramps and DoesEntityExist(record.entity) then
                FreezeEntityPosition(record.entity, false)
            end
            sync(record)
        end
    end
end)

CreateThread(function()
    while true do
        Wait(1000)

        for truckNet, record in pairs(states) do
            local truck = entityFromNet(truckNet)
            local valid = truck ~= 0 and truck == record.entity
                and modelNames[GetEntityModel(truck)] == record.model

            if not valid then
                releaseTarget(record, false)
                clearTarget(record)
                clearLift(record)
                states[truckNet] = nil
                TriggerClientEvent('ts_flatbed:state', -1, truckNet, false)
            else
                if record.busy and (GetGameTimer() - record.busy.at > Config.OperationTimeout
                    or not hasPed(record.busy.actor)) then
                    abort(record)
                end

                if record.target and entityFromNet(record.target) ~= record.targetEntity then
                    clearTarget(record)
                    sync(record)
                end

                if record.liftTarget and entityFromNet(record.liftTarget) ~= record.liftEntity then
                    clearLift(record)
                    sync(record)
                end

                if record.liftOperator and GetGameTimer() > record.liftUntil then
                    record.liftOperator = nil
                    if not record.ramps then
                        FreezeEntityPosition(truck, false)
                    end
                    sync(record)
                end

                if record.ramps then
                    FreezeEntityPosition(truck, true)
                end

                if record.stage == 'hooked' and record.target then
                    local targetEntity = entityFromNet(record.target)
                    if #(GetEntityCoords(targetEntity) - GetEntityCoords(truck)) > Config.MaxCableLength + 2 then
                        clearTarget(record)
                        sync(record)
                    end
                end

                if not record.ramps and not record.target and not record.lift and not record.liftOperator then
                    states[truckNet] = nil
                    TriggerClientEvent('ts_flatbed:state', -1, truckNet, false)
                end
            end
        end
    end
end)

lib.callback.register('ts_flatbed:admin', function(src, truckNet, params)
    if not IsPlayerAceAllowed(src, Config.AdminAce) then
        return fail('No calibration rights.')
    end

    local truck = entityFromNet(truckNet)
    if truck == 0 or not modelNames[GetEntityModel(truck)] or not hasPed(src) then
        return fail('Stand next to the truck.')
    end

    local key = modelNames[GetEntityModel(truck)]

    if params == nil then
        return { ok = true, profile = calibrations[key] }
    end

    local state = states[truckNet]
    if state and (state.target or state.ramps or state.lift) then
        return fail('Store the ramps and boom and empty the cargo bed.')
    end

    if type(params) ~= 'table' then
        return fail('Invalid values.')
    end

    local values = {}
    for _, field in ipairs({ 'rearY', 'deckZ', 'loadY', 'frontY', 'rampX', 'rampY', 'rampZ', 'rampPitch', 'rampYaw' }) do
        local bound = field == 'rampYaw' and 360 or 20
        if not FB.finite(params[field], -bound, bound) then
            return fail('Invalid calibration value: ' .. field)
        end

        values[field] = params[field]
    end

    if values.loadY <= values.rearY or values.frontY <= values.loadY then
        return fail('Load position must be between the rear and front edge.')
    end

    local previous = calibrations[key]
    calibrations[key] = values

    local saved = SaveResourceFile(GetCurrentResourceName(), 'calibration.json', json.encode(calibrations, { indent = true }), -1)
    if not saved then
        calibrations[key] = previous
        return fail('Saving failed; check the resource write permissions.')
    end

    TriggerClientEvent('ts_flatbed:calibrations', -1, calibrations)
    return { ok = true }
end)

AddEventHandler('onResourceStop', function(resourceName)
    if resourceName ~= GetCurrentResourceName() then
        return
    end

    for _, record in pairs(states) do
        if DoesEntityExist(record.entity) then
            FreezeEntityPosition(record.entity, false)
        end

        releaseTarget(record, record.busy ~= nil)
        clearLift(record)
    end
end)
