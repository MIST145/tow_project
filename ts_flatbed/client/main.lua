-- Original file: client/main.lua
local ready = FBBridge.ready()
if not ready then
    return
end

local states = {}          -- truck net id -> state, from the server
local rampsByTruck = {}    -- truck net id -> { entity = ramp object }
local calibrations = {}    -- model key -> calibration, from the server
local modelNames = {}      -- model hash -> config model key
local modelHashes = {}     -- model hashes of all flatbed models
local rampDims = nil       -- cached ramp model bounds { low, high }
local pendingRestore = {}  -- truck net id -> { origin, model, untilTime }

for key in pairs(Config.Models) do
    modelNames[joaat(key)] = key
    modelHashes[#modelHashes + 1] = joaat(key)
end

local function wrapAngle(angle)
    return (angle + 180) % 360 - 180
end

local function stopRemoteAnimation()
    if Config.Remote.enabled then
        StopAnimTask(PlayerPedId(), Config.Remote.dict, Config.Remote.clip, 2.0)
    end
end

local function notify(description, kind)
    FBBridge.notify({
        title = 'TroyScripts • Flatbed',
        description = description,
        type = kind or 'inform',
    })
end

local function netToVeh(netId)
    if netId and NetworkDoesEntityExistWithNetworkId(netId) then
        return NetToVeh(netId)
    end

    return 0
end

local function vehToNet(vehicle)
    if not NetworkGetEntityIsNetworked(vehicle) then
        return nil
    end

    return VehToNet(vehicle)
end

local function stateOf(vehicle)
    return states[vehToNet(vehicle)]
end

-- Requests network control of an entity, waiting up to Config.ControlTimeout.
local function requestControl(entity)
    if not DoesEntityExist(entity) then
        return false
    end

    local deadline = GetGameTimer() + Config.ControlTimeout
    repeat
        if NetworkHasControlOfEntity(entity) then
            return true
        end

        NetworkRequestControlOfEntity(entity)
        Wait(0)

        if deadline < GetGameTimer() then
            break
        end
    until not DoesEntityExist(entity)

    return false
end

-- True when any seat of the vehicle is occupied.
local function occupied(vehicle)
    for seat = -1, GetVehicleMaxNumberOfPassengers(vehicle) - 1 do
        if not IsVehicleSeatFree(vehicle, seat, false) then
            return true
        end
    end

    return false
end

-- Loads the ramp model and caches its bounds. Returns false when it cannot be loaded.
local function ensureRampModel()
    local hash = joaat(Config.RampModel)

    if rampDims and HasModelLoaded(hash) and HasCollisionForModelLoaded(hash) then
        return true
    end

    if not (IsModelInCdimage(hash) and IsModelValid(hash)) then
        notify('Ramp model is missing: ' .. Config.RampModel, 'error')
        return false
    end

    if not pcall(lib.requestModel, hash, Config.Timing.ModelLoad) then
        notify('The ramps could not be loaded.', 'error')
        return false
    end

    local deadline = GetGameTimer() + Config.Timing.ModelLoad
    repeat
        RequestCollisionForModel(hash)
        if HasCollisionForModelLoaded(hash) then
            break
        end

        Wait(0)
    until deadline < GetGameTimer()

    if not HasCollisionForModelLoaded(hash) then
        notify('The ramp collision model could not be loaded.', 'error')
        return false
    end

    local low, high = GetModelDimensions(hash)
    rampDims = { low = low, high = high }
    return true
end

-- Deck profile of a truck: defaults from the model bounds, overridden by the config and by calibration.
local function profileFor(truck)
    local low = GetModelDimensions(GetEntityModel(truck))
    local defaults = Config.Defaults

    local profile = {
        rearY = low.y + defaults.rearInset,
        deckZ = low.z + defaults.deckHeightFromBottom,
        loadY = low.y + defaults.rearInset + defaults.loadFromRear,
        frontY = low.y + defaults.rearInset + defaults.frontFromRear,
        rampX = defaults.rampX,
        rampY = defaults.rampY,
        rampZ = defaults.rampZ,
        rampPitch = defaults.rampPitch,
        rampYaw = defaults.rampYaw,
    }

    local key = modelNames[GetEntityModel(truck)]
    for field, value in pairs(Config.Profiles[key] or {}) do
        profile[field] = value
    end
    for field, value in pairs(calibrations[key] or {}) do
        profile[field] = value
    end

    return profile
end

-- Casts a ray and waits up to 500 ms for the result. Returns hit, endPoint, entity.
local function rayCast(from, to, flags, ignore)
    local handle = StartShapeTestRay(from.x, from.y, from.z, to.x, to.y, to.z, flags, ignore or 0, 7)
    local deadline = GetGameTimer() + 500

    repeat
        local status, hit, endPoint, _, entity = GetShapeTestResult(handle)
        if status == 2 then
            return hit == 1, endPoint, entity
        end

        if status == 0 then
            return false
        end

        Wait(0)
    until deadline < GetGameTimer()

    return false
end

-- Lowers the deck profile onto the real ground behind the truck, when the deck is close enough to it.
local function adjustDeckFromGround(truck, profile)
    local key = modelNames[GetEntityModel(truck)]
    if calibrations[key] then
        return
    end

    local preset = Config.Profiles[key]
    if preset and preset.deckZ then
        return
    end

    local from = GetOffsetFromEntityInWorldCoords(truck, 0.55, profile.rearY + 1.4, profile.deckZ + 3.0)
    local to = GetOffsetFromEntityInWorldCoords(truck, 0.55, profile.rearY + 1.4, profile.deckZ - 1.0)
    local hit, point, entity = rayCast(from, to, 2, PlayerPedId())

    if hit and entity == truck then
        local ground = GetOffsetFromEntityGivenWorldCoords(truck, point.x, point.y, point.z)
        if math.abs(ground.z - profile.deckZ) < 1.2 then
            profile.deckZ = ground.z
        end
    end
end

-- Computes the ramp geometry for a truck. A temporary ramp object is created only to measure
-- its pivot offset, then removed. Returns nil and a notification when the ramp cannot be placed.
local function computeRampGeometry(truck)
    if not ensureRampModel() then
        return nil
    end

    local profile = profileFor(truck)
    adjustDeckFromGround(truck, profile)

    local low, high = rampDims.low, rampDims.high
    local rampLength = high.y - low.y

    local behind = GetOffsetFromEntityInWorldCoords(truck, 0, profile.rearY - rampLength, profile.deckZ)
    local found, groundZ = GetGroundZFor_3dCoord(behind.x, behind.y, behind.z + 3.0, false)
    if not found then
        notify('No ground found behind the truck.', 'error')
        return nil
    end

    local ground = GetOffsetFromEntityGivenWorldCoords(truck, behind.x, behind.y, groundZ)
    local rise = profile.deckZ - ground.z
    if rise <= 0.1 or rise >= rampLength * 0.65 then
        notify('Unsuitable height difference. Level the truck or use /flatbedafstellen.', 'error')
        return nil
    end

    local angle = math.asin(rise / rampLength) - math.atan(Config.RampNativeRise, rampLength)
    local yawBase = Config.RampHighEnd == -1 and 180.0 or 0.0
    local yaw = yawBase + profile.rampYaw
    local pitch = math.deg(angle) + profile.rampPitch

    local truckPos = GetEntityCoords(truck)
    local ramp = CreateObjectNoOffset(joaat(Config.RampModel), truckPos.x, truckPos.y, truckPos.z + 15, false, false, false)
    if ramp == 0 then
        notify('The ramp could not be created.', 'error')
        return nil
    end

    SetEntityVisible(ramp, false, false)
    SetEntityCollision(ramp, false, false)
    SetEntityRotation(ramp, pitch, 0.0, yaw, 2, true)

    local endY = Config.RampHighEnd == -1 and low.y or high.y
    local pivot = GetOffsetFromEntityInWorldCoords(ramp, 0.0, endY, high.z)
    local delta = pivot - GetEntityCoords(ramp)
    DeleteEntity(ramp)

    return {
        rearY = profile.rearY,
        toeY = profile.rearY - math.sqrt(rampLength * rampLength - rise * rise),
        deckZ = profile.deckZ,
        groundZ = ground.z,
        loadY = profile.loadY,
        frontY = profile.frontY,
        rampX = -delta.x + profile.rampX,
        rampY = profile.rearY - delta.y + profile.rampY,
        rampZ = profile.deckZ - delta.z + profile.rampZ,
        rampPitch = pitch,
        rampYaw = yaw,
    }
end

local function removeRampObject(netId)
    local ramp = rampsByTruck[netId]
    if ramp and DoesEntityExist(ramp.entity) then
        DeleteEntity(ramp.entity)
    end

    rampsByTruck[netId] = nil
end

local function attachToTruck(entity, truck, pos, yaw)
    AttachEntityToEntity(entity, truck, -1, pos.x, pos.y, pos.z, yaw or 0.0, 0.0, 0.0, false, false, false, false, 2, true)
end

-- Releases a car from the bed and optionally places it at a position.
local function freeCar(vehicle, pos)
    if vehicle == 0 or not DoesEntityExist(vehicle) then
        return
    end

    DetachEntity(vehicle, true, true)
    SetVehicleHandbrake(vehicle, false)

    if pos then
        SetEntityCoordsNoOffset(vehicle, pos.x, pos.y, pos.z, false, false, false)
        SetEntityHeading(vehicle, pos.heading)
        SetEntityVelocity(vehicle, 0.0, 0.0, 0.0)
    end
end

-- Checks whether a car can be loaded onto the truck's bed. Returns ok, message and, on success,
-- the load position z and y.
local function validateCar(car, truck, secure, requireFit)
    if not (car ~= 0 and car ~= truck and DoesEntityExist(car) and vehToNet(car)) then
        return false, 'Invalid vehicle.'
    end

    if IsEntityAttached(car) or modelNames[GetEntityModel(car)] then
        return false, 'This vehicle is already attached or is a flatbed itself.'
    end

    if occupied(car) then
        return false, 'Have everyone exit the vehicle.'
    end

    if GetEntitySpeed(car) > Config.SpeedLimits.Cargo then
        return false, 'The vehicle must be stationary.'
    end

    local class = GetVehicleClass(car)
    if class == 14 or class == 15 or class == 16 or class == 21 then
        return false, 'This vehicle type cannot go on the bed.'
    end

    local low, high = GetModelDimensions(GetEntityModel(car))

    local state = stateOf(truck)
    if not state or not state.geometry then
        return false, 'Place the ramps first.'
    end

    local g = state.geometry
    local carPos = GetEntityCoords(car)
    local off = GetOffsetFromEntityGivenWorldCoords(truck, carPos.x, carPos.y, carPos.z)

    if secure then
        local lateral = math.abs(off.x) > Config.Alignment.SecureSide
        local tooFarBack = off.y + low.y < g.rearY - Config.Alignment.DeckEdge
        local tooFarForward = off.y + high.y > g.frontY + Config.Alignment.DeckEdge
        local wrongHeight = math.abs(off.z + low.z - g.deckZ) > Config.Alignment.DeckHeight

        if lateral or tooFarBack or tooFarForward or wrongHeight then
            return false, 'Place the vehicle straight and fully on the bed.'
        end
    else
        local distance = #(carPos - GetEntityCoords(truck))

        if math.abs(off.x) > Config.Alignment.HookSide
            or off.y + high.y > g.toeY + Config.Alignment.HookFront
            or distance > Config.MaxCableLength then
            return false, 'Park the car straight behind the ramps, nose toward the truck.'
        end
    end

    local headingDiff = wrapAngle(GetEntityHeading(car) - GetEntityHeading(truck))
    if math.abs(headingDiff) > Config.Alignment.Heading then
        return false, 'The car must face the same direction as the truck.'
    end

    local plan, reason = FB.cargoPlan(low, high, g, requireFit or secure)
    if not plan then
        print(string.format('[ts_flatbed] Model %s | %s | min %s | max %s', GetEntityModel(car), reason, low, high))
        return false, reason
    end

    return true, nil, plan.z, plan.y
end

RegisterNetEvent('ts_flatbed:state', function(netId, state)
    if source ~= 65535 then
        return
    end

    states[netId] = state or nil

    if state then
        if state.target then
            pendingRestore[state.target] = nil
        end

        if state.liftTarget then
            pendingRestore[state.liftTarget] = nil
        end

        if state.ramps then
            return
        end
    end

    removeRampObject(netId)
end)

RegisterNetEvent('ts_flatbed:calibrations', function(data)
    if source ~= 65535 then
        return
    end

    calibrations = data
end)

local currentOp = nil     -- the operation in progress, if any

-- True when no vehicle or person is inside the loading strip behind the truck.
local function hasClearSpace(truck, car, geometry)
    local groundZ = geometry.groundZ
    local player = PlayerPedId()

    for _, poolName in ipairs({ 'CVehicle', 'CPed' }) do
        for _, entity in ipairs(GetGamePool(poolName)) do
            if entity ~= truck and entity ~= car and entity ~= player then
                local off = GetOffsetFromEntityGivenWorldCoords(truck, GetEntityCoords(entity))
                if math.abs(off.x) < 1.6 and off.y < geometry.frontY and off.y > geometry.toeY - 7
                    and math.abs(off.z - groundZ) < 4 then
                    return false
                end
            end
        end
    end

    return true
end

-- Runs a loading, unloading or securing operation using the server's reply.
local function runOperation(action, truck, reply)
    local state = reply.state
    local token = reply.token
    local car = netToVeh(state.target)
    local truckNet = state.id

    local origin = nil
    if car ~= 0 then
        local pos = GetEntityCoords(car)
        origin = { x = pos.x, y = pos.y, z = pos.z, heading = GetEntityHeading(car) }
    end

    currentOp = {
        id = truckNet,
        car = car,
        action = action,
        token = token,
        state = state,
        origin = origin,
    }

    local completed = false

    local ok, err = xpcall(function()
        if car == 0 or not (requestControl(truck) and requestControl(car)) then
            error('No network control. Try again when the driver has exited.')
        end

        if occupied(car) or not hasClearSpace(truck, car, state.geometry) then
            error('Keep the loading strip clear of vehicles and people.')
        end

        local geometry = state.geometry
        local carPos = GetEntityCoords(car)
        local carLocal = GetOffsetFromEntityGivenWorldCoords(truck, carPos.x, carPos.y, carPos.z)
        local low, high = GetModelDimensions(GetEntityModel(car))
        local halfWheelbase = (high.y - low.y) * 0.32

        local targetY
        if action == 'unload' then
            targetY = geometry.toeY - high.y - 0.75
        else
            targetY = state.load.y
        end

        local duration
        if action == 'secure' then
            duration = Config.Timing.Secure
        else
            duration = math.max(Config.Timing.MinimumWinch, math.abs(targetY - carLocal.y) / Config.PullSpeed * 1000)
        end

        if duration > Config.OperationTimeout - Config.Timing.OperationReserve then
            error('Car too far away for this winch speed.')
        end

        if Config.Remote.enabled then
            lib.requestAnimDict(Config.Remote.dict, Config.Timing.ModelLoad)
            SetCurrentPedWeapon(PlayerPedId(), joaat('WEAPON_UNARMED'), true)
            TaskPlayAnim(PlayerPedId(), Config.Remote.dict, Config.Remote.clip, 3.0, 3.0, -1, 49, 0.0, false, false, false)
        end

        local startTime = GetGameTimer()
        local lastCheck = startTime
        lib.showTextUI('[BACKSPACE] Cancel loading/unloading', { icon = 'truck-ramp-box' })

        while true do
            Wait(0)
            local now = GetGameTimer()

            DisablePlayerFiring(PlayerId(), true)
            DisableControlAction(0, 24, true)
            DisableControlAction(0, 25, true)
            DisableControlAction(0, 23, true)

            if IsControlJustPressed(0, 177) then
                error('Winch stopped.')
            end

            if not (DoesEntityExist(truck) and DoesEntityExist(car)) then
                error('Vehicle disappeared.')
            end

            local serverState = states[truckNet]
            if not (serverState and serverState.busy and serverState.target == state.target) then
                error('Loading order ended by the server.')
            end

            if not NetworkHasControlOfEntity(car) then
                error('Network control lost; loading stopped.')
            end

            if GetEntitySpeed(truck) > Config.SpeedLimits.Truck then
                error('Stay next to the stationary truck.')
            end

            local ped = PlayerPedId()
            if FBBridge.dead(ped) or IsPedRagdoll(ped) or IsPedInAnyVehicle(ped, false)
                or #(GetEntityCoords(ped) - GetEntityCoords(truck)) > Config.ServerDistance - 1 then
                error('Stay next to the stationary truck.')
            end

            if now - lastCheck > Config.Timing.ObstacleCheck then
                if not occupied(car) and hasClearSpace(truck, car, geometry) then
                    lastCheck = now
                else
                    error('Loading strip blocked or vehicle occupied.')
                end
            end

            local t = FB.clamp((now - startTime) / duration, 0, 1)
            local y = FB.lerp(carLocal.y, targetY, t)

            local z, pitch = FB.pose(y, geometry, halfWheelbase, low.z)
            if action == 'secure' then
                z = FB.lerp(carLocal.z, state.load.z, t)
                pitch = 0
            else
                local basePose = FB.pose(carLocal.y, geometry, halfWheelbase, low.z)
                z = z + (carLocal.z - basePose) * (1 - FB.clamp(t * 8, 0, 1))
            end

            attachToTruck(car, truck, { x = carLocal.x * (1 - t), y = y, z = z }, pitch)
            SetVehicleHandbrake(car, true)

            if t >= 1 then
                break
            end
        end

        if action == 'unload' then
            freeCar(car)
            SetVehicleOnGroundProperly(car)
            SetEntityVelocity(car, 0.0, 0.0, 0.0)
        else
            attachToTruck(car, truck, state.load, 0)
        end

        completed = true
    end, function(e)
        return tostring(e)
    end)

    lib.hideTextUI()
    stopRemoteAnimation()

    if not ok then
        if car ~= 0 and DoesEntityExist(car) and NetworkHasControlOfEntity(car) then
            if action == 'unload' then
                if DoesEntityExist(truck) then
                    attachToTruck(car, truck, state.load, 0)
                end
            else
                freeCar(car, origin)
            end
        end

        notify(err, 'error')
    end

    TriggerServerEvent('ts_flatbed:finish', truckNet, token, completed)
    currentOp = nil

    if completed then
        if action == 'unload' then
            notify('Vehicle unloaded.', 'success')
        else
            notify('Vehicle is secured on the bed.', 'success')
        end
    end
end

local dispatching = false   -- an action is being prepared or sent to the server

local ACTION_SUCCESS_MESSAGES = {
    rampsOn = 'Ramps placed. The truck is secured.',
    rampsOff = 'Ramps stowed.',
    hook = 'Winch connected. Now choose Retrieve winch on the truck.',
    unhook = 'Winch released.',
    release = 'Vehicle released on the bed.',
}

-- Prepares an action on the client, asks the server, and starts the operation when it is accepted.
local function dispatchAction(action, truck, carEntity)
    if dispatching or currentOp then
        return
    end

    dispatching = true
    local ok, err = xpcall(function()
        if not DoesEntityExist(truck) or not vehToNet(truck) then
            return
        end

        if IsPedInAnyVehicle(PlayerPedId(), false) then
            notify('Get out first.', 'error')
            return
        end

        if GetEntitySpeed(truck) > Config.SpeedLimits.Truck then
            notify('Bring the truck to a stop.', 'error')
            return
        end

        local data = nil

        if action == 'rampsOn' then
            if math.abs(GetEntityPitch(truck)) > Config.MaxSlope or math.abs(GetEntityRoll(truck)) > Config.MaxSlope then
                notify('Park the truck on flat ground.', 'error')
                return
            end

            local geometry = computeRampGeometry(truck)
            if not geometry then
                return
            end

            if not FB.validGeometry(geometry) then
                notify('Alignment invalid. Use /flatbedafstellen.', 'error')
                return
            end

            data = geometry
        elseif action == 'rampsOff' then
            local state = stateOf(truck)
            if state then
                if not hasClearSpace(truck, netToVeh(state.target), state.geometry) then
                    notify('Someone or a vehicle is at the ramps.', 'error')
                    return
                end
            end
        elseif action == 'hook' or action == 'secure' then
            local valid, message, z, y = validateCar(carEntity, truck, action == 'secure', action == 'secure')
            if not valid then
                notify(message, 'error')
                return
            end

            data = { z = z, y = y }
        elseif action == 'load' then
            local state = stateOf(truck)
            if not state then
                return
            end

            local valid, message, z, y = validateCar(netToVeh(state.target), truck, false, true)
            if not valid then
                notify(message, 'error')
                return
            end

            data = { z = z, y = y }
        end

        if action == 'rampsOn' or action == 'rampsOff' or action == 'hook' then
            local progressOk = FBBridge.progress({
                duration = Config.Timing.RampAndHook,
                label = action == 'hook' and 'Connect the winch' or 'Moving the ramps',
                position = 'bottom',
                canCancel = true,
                disable = { move = true, car = true, combat = true },
                anim = { dict = 'amb@world_human_vehicle_mechanic@male@base', clip = 'base' },
            })
            if not progressOk then
                return
            end
        end

        local reply = lib.callback.await(
            'ts_flatbed:action',
            false,
            action,
            vehToNet(truck),
            carEntity and vehToNet(carEntity),
            data
        )

        if not (reply and reply.ok) then
            notify(reply and reply.message or 'Server does not respond.', 'error')
            return
        end

        if reply.token then
            states[vehToNet(truck)] = reply.state
            runOperation(action, truck, reply)
        else
            notify(ACTION_SUCCESS_MESSAGES[action] or 'Ready.', 'success')
        end
    end, function(e)
        return tostring(e)
    end)

    dispatching = false
    if not ok then
        print('[ts_flatbed] ' .. err)
        notify('Action failed. See F8 for details.', 'error')
    end
end

local frozenTrucks = {}    -- trucks currently frozen by this client
local remoteCars = {}      -- car net id -> { car, truck, revision } for cars carried by the winch
local remoteProps = {}     -- operator source -> prop attached to their hand
local attachSelection = nil -- a pending "couple the second car" selection
local measureTruck = nil   -- truck whose measurement guides are shown

RegisterNetEvent('ts_flatbed:restore', function(netId, origin, model)
    if source ~= 65535 then
        return
    end

    local truck = netToVeh(netId)
    pendingRestore[netId] = {
        origin = origin,
        model = model,
        untilTime = GetGameTimer() + Config.Timing.Restore,
    }

    if truck ~= 0 and GetEntityModel(truck) == model and NetworkHasControlOfEntity(truck) then
        freeCar(truck, origin)
        pendingRestore[netId] = nil
    end

    remoteCars[netId] = nil
end)

local function startAttachSelection(truck, secure)
    attachSelection = { truck = truck, secure = secure, at = GetGameTimer() }
    lib.showTextUI('[ALT] Choose the vehicle • [BACKSPACE] Cancel', { icon = 'link' })
end

-- The nearest vehicle that is a configured flatbed, within ServerDistance.
local function nearestModelVehicle()
    local best = nil
    local bestDistance = Config.ServerDistance
    local playerPos = GetEntityCoords(PlayerPedId())

    for _, vehicle in ipairs(GetGamePool('CVehicle')) do
        if modelNames[GetEntityModel(vehicle)] then
            local distance = #(GetEntityCoords(vehicle) - playerPos)
            if bestDistance > distance then
                best = vehicle
                bestDistance = distance
            end
        end
    end

    return best
end

local function showMenu(truck)
    local record = stateOf(truck) or {}

    lib.registerContext({
        id = 'ts_flatbed_menu',
        title = 'TroyScripts • Flatbed',
        options = {
            {
                title = record.ramps and 'Stow ramps' or 'Place ramps',
                icon = 'truck-ramp-box',
                disabled = record.busy or record.lift or (record.target and record.stage ~= 'loaded'),
                onSelect = function()
                    dispatchAction(record.ramps and 'rampsOff' or 'rampsOn', truck)
                end,
            },
            {
                title = 'Connect winch to vehicle',
                icon = 'link',
                disabled = not record.ramps or record.target ~= nil,
                onSelect = function()
                    startAttachSelection(truck, false)
                end,
            },
            {
                title = 'Retrieve winch / load vehicle',
                icon = 'angles-up',
                disabled = record.stage ~= 'hooked',
                onSelect = function()
                    dispatchAction('load', truck)
                end,
            },
            {
                title = 'Release winch',
                icon = 'link-slash',
                disabled = record.stage ~= 'hooked',
                onSelect = function()
                    dispatchAction('unhook', truck)
                end,
            },
            {
                title = 'Lock vehicle on the bed',
                icon = 'lock',
                disabled = not record.ramps or record.target ~= nil,
                onSelect = function()
                    startAttachSelection(truck, true)
                end,
            },
            {
                title = 'Unload vehicle with winch',
                icon = 'angles-down',
                disabled = not record.ramps or record.stage ~= 'loaded',
                onSelect = function()
                    dispatchAction('unload', truck)
                end,
            },
            {
                title = 'Release vehicle on the bed',
                description = 'To drive off yourself.',
                icon = 'unlock',
                disabled = not record.ramps or record.stage ~= 'loaded',
                onSelect = function()
                    dispatchAction('release', truck)
                end,
            },
            {
                title = 'Boom for second car',
                description = 'Deploy, couple and release.',
                icon = 'truck-pickup',
                disabled = not Config.WheelLift.enabled or record.ramps,
                onSelect = function()
                    FBWheel.menu(truck)
                end,
            },
        },
    })

    lib.showContext('ts_flatbed_menu')
end

RegisterCommand('flatbed', function()
    local truck = nearestModelVehicle()
    if truck then
        showMenu(truck)
    else
        notify('No supported flatbed nearby.', 'error')
    end
end, false)

RegisterCommand('flatbedafstellen', function()
    local truck = nearestModelVehicle()
    if not (truck and vehToNet(truck)) then
        notify('Stand next to the flatbed.', 'error')
        return
    end

    local reply = lib.callback.await('ts_flatbed:admin', false, vehToNet(truck))
    if not (reply and reply.ok) then
        notify(reply and reply.message or 'No response.', 'error')
        return
    end

    local profile = profileFor(truck)
    adjustDeckFromGround(truck, profile)

    local fieldDefs = {
        { 'rearY', 'Rear edge of bed (Y)' },
        { 'deckZ', 'Top of bed (Z)' },
        { 'loadY', 'Middle of loaded car (Y)' },
        { 'frontY', 'Front edge of bed (Y)' },
        { 'rampX', 'Ramp correction left/right' },
        { 'rampY', 'Ramp correction front/back' },
        { 'rampZ', 'Ramp correction height' },
        { 'rampPitch', 'Slope angle correction' },
        { 'rampYaw', 'Direction correction' },
    }

    local inputFields = {}
    for _, def in ipairs(fieldDefs) do
        inputFields[#inputFields + 1] = {
            type = 'number',
            label = def[2],
            default = profile[def[1]],
            required = true,
            precision = 3,
            step = 0.05,
        }
    end

    local input = FBBridge.input('Adjust flatbed • meters / degrees', inputFields)
    if not input then
        return
    end

    local values = {}
    for index, def in ipairs(fieldDefs) do
        values[def[1]] = input[index]
    end

    local saved = lib.callback.await('ts_flatbed:admin', false, vehToNet(truck), values)
    local message
    if saved and saved.ok then
        message = 'Calibration saved. Place the ramps again.'
    else
        message = (saved and saved.message) or 'No response.'
    end

    notify(message, (saved and saved.ok) and 'success' or 'error')
end, false)

RegisterCommand('flatbedmeten', function()
    local truck = nearestModelVehicle()
    if not truck then
        notify('No flatbed nearby.', 'error')
        return
    end

    local reply = lib.callback.await('ts_flatbed:admin', false, vehToNet(truck))
    if not (reply and reply.ok) then
        notify('No calibration rights.', 'error')
        return
    end

    if measureTruck == truck then
        measureTruck = nil
    else
        measureTruck = truck
    end

    local model = GetEntityModel(truck)
    local low, high = GetModelDimensions(model)
    print(string.format('[ts_flatbed] Model: %s | min: %s | max: %s', modelNames[model], low, high))

    if measureTruck then
        notify('Measurement display on. Red marker: rear edge; green: load position. /flatbedmeten turns it off.')
    else
        notify('Measurement display off.')
    end
end, false)

-- Vehicle interaction targets, the calibration snapshot and the main state loop.
CreateThread(function()
    FBBridge.addVehicle({
        {
            name = 'ts_flatbed_control',
            label = 'Operate flatbed',
            icon = 'fa-solid fa-truck-ramp-box',
            distance = Config.InteractionDistance,
            canInteract = function(entity)
                return modelNames[GetEntityModel(entity)] ~= nil
                    and currentOp == nil
                    and not IsPedInAnyVehicle(PlayerPedId(), false)
            end,
            onSelect = function(data)
                showMenu(data.entity)
            end,
        },
    })

    FBBridge.addVehicle({
        {
            name = 'ts_flatbed_select',
            label = 'Couple this vehicle',
            icon = 'fa-solid fa-link',
            distance = Config.InteractionDistance,
            canInteract = function()
                return attachSelection ~= nil
            end,
            onSelect = function(data)
                local selection = attachSelection
                attachSelection = nil
                lib.hideTextUI()
                if selection then
                    dispatchAction(selection.secure and 'secure' or 'hook', selection.truck, data.entity)
                end
            end,
        },
    })

    local snapshot = lib.callback.await('ts_flatbed:snapshot', false)
    if snapshot then
        calibrations = snapshot.calibrations or {}

        for netIdKey, record in pairs(snapshot.records or {}) do
            local netId = tonumber(netIdKey)
            local current = states[netId]
            local keep = current and (current.revision or 0) > (record.revision or 0)
            if not keep then
                states[netId] = record
            end
        end
    end

    while true do
        Wait(400)

        local ped = PlayerPedId()
        local pos = GetEntityCoords(ped)
        local keepRamps = {}
        local frozenNext = {}
        local carriedNext = {}

        for netId, state in pairs(states) do
            local truck = netToVeh(netId)

            if truck ~= 0 and modelNames[GetEntityModel(truck)] == state.model then
                if state.ramps or state.remoteActive then
                    frozenNext[truck] = true
                    FreezeEntityPosition(truck, true)
                end

                if state.ramps then
                    local distance = #(GetEntityCoords(truck) - pos)
                    if distance < Config.StreamDistance then
                        keepRamps[netId] = true

                        local ramp = rampsByTruck[netId]
                        if ramp and not (DoesEntityExist(ramp.entity) and ramp.truck == truck) then
                            removeRampObject(netId)
                        end

                        if not rampsByTruck[netId] and ensureRampModel() and states[netId] == state
                            and DoesEntityExist(truck) then
                            local geometry = state.geometry
                            local truckPos = GetEntityCoords(truck)
                            local obj = CreateObjectNoOffset(joaat(Config.RampModel), truckPos.x, truckPos.y, truckPos.z, false, false, false)
                            if obj ~= 0 then
                                SetEntityAsMissionEntity(obj, true, true)
                                AttachEntityToEntity(obj, truck, -1,
                                    geometry.rampX, geometry.rampY, geometry.rampZ,
                                    geometry.rampPitch, 0.0, geometry.rampYaw,
                                    false, false, false, false, 2, true)
                                ProcessEntityAttachments(truck)
                                DetachEntity(obj, false, true)
                                SetEntityCollision(obj, true, true)
                                SetEntityLoadCollisionFlag(obj, true)
                                FreezeEntityPosition(obj, true)
                                rampsByTruck[netId] = { entity = obj, truck = truck }
                            end
                        end
                    end
                end

                if state.target then
                    local car = netToVeh(state.target)
                    if car ~= 0 then
                        if state.stage == 'loaded' or state.stage == 'moving' then
                            carriedNext[state.target] = { car = car, truck = truck, revision = state.revision }
                        end

                        if state.stage == 'loaded' and NetworkHasControlOfEntity(car) then
                            local remote = remoteCars[state.target]
                            local alreadyHeld = IsEntityAttachedToEntity(car, truck)
                                and remote ~= nil and remote.revision == state.revision

                            if not alreadyHeld then
                                attachToTruck(car, truck, state.load, 0)
                            end

                            SetVehicleHandbrake(car, true)
                        end
                    end
                end
            end
        end

        for netId in pairs(rampsByTruck) do
            local ramp = rampsByTruck[netId]
            if not (keepRamps[netId] and DoesEntityExist(ramp.truck)) then
                removeRampObject(netId)
            end
        end

        for truck in pairs(frozenTrucks) do
            if not frozenNext[truck] and DoesEntityExist(truck) then
                FreezeEntityPosition(truck, false)
            end
        end

        for netId, record in pairs(remoteCars) do
            if not carriedNext[netId] and DoesEntityExist(record.car)
                and NetworkHasControlOfEntity(record.car)
                and IsEntityAttachedToEntity(record.car, record.truck) then
                freeCar(record.car)
            end
        end

        remoteCars = carriedNext
        frozenTrucks = frozenNext

        for netId, record in pairs(pendingRestore) do
            local truck = netToVeh(netId)
            if GetGameTimer() > record.untilTime then
                pendingRestore[netId] = nil
            elseif truck ~= 0 and GetEntityModel(truck) == record.model and NetworkHasControlOfEntity(truck) then
                freeCar(truck, record.origin)
                pendingRestore[netId] = nil
            end
        end
    end
end)

-- Hand props for the operators of an active winch, so the animation shows a remote in the hand.
CreateThread(function()
    if not Config.Remote.enabled then
        return
    end

    local propModel = joaat(Config.Remote.model)

    while true do
        Wait(250)

        local nearby = {}
        for _, state in pairs(states) do
            if state.busy or state.remoteActive then
                local operator = state.operator
                if operator then
                    local player = GetPlayerFromServerId(operator)
                    if player ~= -1 then
                        local ped = GetPlayerPed(player)
                        if DoesEntityExist(ped) and not IsEntityDead(ped) then
                            local distance = #(GetEntityCoords(ped) - GetEntityCoords(PlayerPedId()))
                            if distance < Config.StreamDistance then
                                nearby[operator] = ped
                            end
                        end
                    end
                end
            end
        end

        for operator, prop in pairs(remoteProps) do
            if not (nearby[operator] and IsEntityAttachedToEntity(prop, nearby[operator])) then
                if DoesEntityExist(prop) then
                    DeleteEntity(prop)
                end
                remoteProps[operator] = nil
            end
        end

        for operator, ped in pairs(nearby) do
            if not remoteProps[operator] and IsModelInCdimage(propModel) and pcall(lib.requestModel, propModel, 2000) then
                local pos = GetEntityCoords(ped)
                local prop = CreateObjectNoOffset(propModel, pos.x, pos.y, pos.z, false, false, false)
                if prop ~= 0 then
                    SetEntityCollision(prop, false, false)
                    AttachEntityToEntity(prop, ped, GetPedBoneIndex(ped, Config.Remote.bone),
                        Config.Remote.offset.x, Config.Remote.offset.y, Config.Remote.offset.z,
                        Config.Remote.rotation.x, Config.Remote.rotation.y, Config.Remote.rotation.z,
                        false, false, false, true, 2, true)
                    remoteProps[operator] = prop
                end
                SetModelAsNoLongerNeeded(propModel)
            end
        end
    end
end)

-- Attachment selection timeout, bed guides for the connected cars, and the measurement overlay.
CreateThread(function()
    while true do
        local waitMs = 400

        if attachSelection then
            waitMs = 0
            local expired = GetGameTimer() - attachSelection.at > Config.Timing.Selection
            local cancelled = IsControlJustPressed(0, 177)
            if cancelled or expired or not DoesEntityExist(attachSelection.truck) or IsEntityDead(PlayerPedId()) then
                attachSelection = nil
                lib.hideTextUI()
            end
        end

        for netId, state in pairs(states) do
            if state.target and (state.stage == 'hooked' or state.stage == 'moving') then
                local truck = netToVeh(netId)
                local car = netToVeh(state.target)

                if truck ~= 0 and car ~= 0 then
                    local distance = #(GetEntityCoords(truck) - GetEntityCoords(PlayerPedId()))
                    if distance < Config.StreamDistance then
                        waitMs = 0

                        local geometry = state.geometry
                        local _, high = GetModelDimensions(GetEntityModel(car))
                        local frontEdge = GetOffsetFromEntityInWorldCoords(truck, 0.0, geometry.frontY - 0.25, geometry.deckZ + 0.25)
                        local carEdge = GetOffsetFromEntityInWorldCoords(car, 0.0, high.y - 0.15, 0.0)

                        for _, offsetZ in ipairs({ 0.0, 0.008, -0.008 }) do
                            DrawLine(frontEdge.x, frontEdge.y, frontEdge.z + offsetZ,
                                carEdge.x, carEdge.y, carEdge.z + offsetZ,
                                75, 75, 75, 255)
                        end
                    end
                end
            end
        end

        if measureTruck and DoesEntityExist(measureTruck) then
            waitMs = 0

            local state = stateOf(measureTruck)
            local geometry = (state and state.geometry) or profileFor(measureTruck)

            for index, value in ipairs({ geometry.rearY, geometry.loadY, geometry.frontY }) do
                local marker = GetOffsetFromEntityInWorldCoords(measureTruck, 0, value, geometry.deckZ + 0.08)
                DrawMarker(28, marker.x, marker.y, marker.z, 0, 0, 0, 0, 0, 0, 0.16, 0.16, 0.16,
                    index == 1 and 255 or 0, index == 2 and 255 or 0, index == 3 and 255 or 0, 200,
                    false, false, 2, false, nil, nil, false)
            end

            local bone = GetPedBoneCoords(PlayerPedId(), 14201, 0, 0, 0)
            local point = GetOffsetFromEntityGivenWorldCoords(measureTruck, bone.x, bone.y, bone.z)

            SetTextFont(0)
            SetTextScale(0.0, 0.33)
            SetTextColour(255, 255, 255, 255)
            SetTextOutline()
            BeginTextCommandDisplayText('STRING')
            AddTextComponentSubstringPlayerName(string.format(
                'Flatbed measure | left foot X %.3f / Y %.3f / Z %.3f~n~Red: rear edge | Green: load position | Blue: front edge',
                point.x, point.y, point.z))
            EndTextCommandDisplayText(0.02, 0.78)
        end

        Wait(waitMs)
    end
end)

FlatbedClient = {
    entity = netToVeh,
    net = vehToNet,
    state = stateOf,
    profile = profileFor,
    control = requestControl,
    notify = notify,
    occupied = occupied,
    closestTruck = nearestModelVehicle,
    freeCar = freeCar,
    attachCargo = attachToTruck,
    states = function()
        return states
    end,
    setState = function(netId, state)
        states[netId] = state
    end,
}

AddEventHandler('onResourceStop', function(resourceName)
    if resourceName ~= GetCurrentResourceName() then
        return
    end

    lib.hideTextUI()
    stopRemoteAnimation()

    for _, prop in pairs(remoteProps) do
        if DoesEntityExist(prop) then
            DeleteEntity(prop)
        end
    end

    if GetResourceState('ox_target') == 'started' then
        FBBridge.removeVehicle('ts_flatbed_control')
        FBBridge.removeVehicle('ts_flatbed_select')
    end

    for netId in pairs(rampsByTruck) do
        removeRampObject(netId)
    end

    for truck in pairs(frozenTrucks) do
        if DoesEntityExist(truck) then
            FreezeEntityPosition(truck, false)
        end
    end

    if currentOp and DoesEntityExist(currentOp.car) and NetworkHasControlOfEntity(currentOp.car) then
        local origin = nil
        if currentOp.action ~= 'unload' then
            origin = currentOp.origin
        end
        freeCar(currentOp.car, origin)
    end

    for _, record in pairs(remoteCars) do
        if DoesEntityExist(record.car) and NetworkHasControlOfEntity(record.car) then
            freeCar(record.car)
        end
    end

    for _, state in pairs(states) do
        local car = netToVeh(state.target)
        if car ~= 0 and NetworkHasControlOfEntity(car) and IsEntityAttachedToEntity(car, netToVeh(state.id)) then
            freeCar(car)
        end
    end
end)
