local stateTimerConstants = {4.0, 2.0}

CreateThread(function()
    while true do
        Wait(100)
        local ped = PlayerPedId()
        local vehicle = GetVehiclePedIsIn(ped, false)
        if not DoesEntityExist(vehicle) then
            Wait(1000)
            goto continue
        end

        local vehicleModel = GetEntityModel(vehicle)
        if not Config.FlatBedModels[vehicleModel] then
            Wait(1000)
            goto continue
        end

        local bedNet = Entity(vehicle).state.bedProp
        if bedNet ~= nil then
            Wait(1000)
            goto continue
        end
        
        TriggerServerEvent('gs_flatbed:CreateBedEntity', NetworkGetNetworkIdFromEntity(vehicle))
        Wait(1000)

        ::continue::
    end
end)

RegisterNetEvent('gs_flatbed:AttachBedToVehicle')
AddEventHandler('gs_flatbed:AttachBedToVehicle', function(vehicleNetId, bedNetId)
    local startTime = GetGameTimer()
    while (not NetworkDoesNetworkIdExist(bedNetId) and GetGameTimer()-startTime < 1000) do
        Wait(10)
    end

    -- If something went wrong and the entity is not networked, retry.
    if (not NetworkDoesNetworkIdExist(bedNetId)) then
        TriggerServerEvent('gs_flatbed:DeleteBedEntity', vehicleNetId, bedNetId)
        return
    end

    local flatbedVehicle = NetworkGetEntityFromNetworkId(vehicleNetId)
    local bedEntity = NetworkGetEntityFromNetworkId(bedNetId)

    while (not DoesEntityExist(bedEntity)) do
        Wait(10)
    end

    local stateCoords = GetFlatbedStatePositions(flatbedVehicle)
    
    AttachEntityToEntity(
        bedEntity,
        flatbedVehicle,
        GetEntityBoneIndexByName(flatbedVehicle, 'chassis'),
        stateCoords[0].pos[1],
        stateCoords[0].pos[2],
        stateCoords[0].pos[3],
        stateCoords[0].rot[1],
        stateCoords[0].rot[2],
        stateCoords[0].rot[3],
        0,
        0,
        1,
        0,
        0,
        1
    )

    -- If something went wrong and the entity is not attached to the vehicle, retry.
    if (not IsEntityAttachedToEntity(bedEntity, flatbedVehicle)) then
        TriggerServerEvent('gs_flatbed:DeleteBedEntity', vehicleNetId, bedNetId)
    end
end)

RegisterNetEvent('gs_flatbed:LowerFlatbedClient')
AddEventHandler('gs_flatbed:LowerFlatbedClient', function(vehicleNetId)
    local flatbedVehicle = NetworkGetEntityFromNetworkId(vehicleNetId)
    LowerFlatbed(flatbedVehicle)
end)

RegisterNetEvent('gs_flatbed:RaiseFlatbedClient')
AddEventHandler('gs_flatbed:RaiseFlatbedClient', function(vehicleNetId)
    local flatbedVehicle = NetworkGetEntityFromNetworkId(vehicleNetId)
    RaiseFlatbed(flatbedVehicle)
end)

RegisterNetEvent('gs_flatbed:AttachVehicleClient')
AddEventHandler('gs_flatbed:AttachVehicleClient', function(vehicleNetId, vehicleToAttachNetId)
    local flatbedVehicle = NetworkGetEntityFromNetworkId(vehicleNetId)
    local vehicleToAttach = NetworkGetEntityFromNetworkId(vehicleToAttachNetId)
    AttachVehicle(flatbedVehicle, vehicleToAttach)
end)

RegisterNetEvent('gs_flatbed:DetachVehicleClient')
AddEventHandler('gs_flatbed:DetachVehicleClient', function(vehicleToAttachNetId)
    local vehicleToAttach = NetworkGetEntityFromNetworkId(vehicleToAttachNetId)
    DetachVehicle(vehicleToAttach)
end)

function LowerFlatbed(flatbedVehicle)
    if not DoesFlatbedHaveBedAndNotMoving(flatbedVehicle) then return end

    local modelConfig = Config.FlatBedModels[GetEntityModel(flatbedVehicle)]
    Entity(flatbedVehicle).state:set('bedMoving', true, true)
    PlaySoundEffect(flatbedVehicle)

    if modelConfig.nativeBone then
        local step = 0.0
        local target = modelConfig.lowerStep or 0.3
        CreateThread(function()
            while step <= target do
                SetVehicleBulldozerArmPosition(flatbedVehicle, step, true)
                step = step + 0.005
                Wait(16)
            end
            Entity(flatbedVehicle).state:set('bedLowered', true, true)
            Entity(flatbedVehicle).state:set('bedMoving', false, true)
            ReleaseSoundEffect()
            -- manter posicao final aplicada
            while Entity(flatbedVehicle).state.bedLowered do
                SetVehicleBulldozerArmPosition(flatbedVehicle, target, true)
                Wait(100)
            end
        end)
        return
    end

    local stateCoords = GetFlatbedStatePositions(flatbedVehicle)
    local bedNet = Entity(flatbedVehicle).state.bedProp
    local bedEntity = NetworkGetEntityFromNetworkId(bedNet)
    local LERP_VALUE = 0.0
    local state = 0
    CreateThread(function()
        while true do
            if state == 2 then
                Entity(flatbedVehicle).state:set('bedLowered', true, true)
                Entity(flatbedVehicle).state:set('bedMoving', false, true)
                ReleaseSoundEffect()
                return
            end
            local offsetPos = {}
            local offsetRot = {}
            for i = 1, 3 do
                offsetPos[i] = lerp(stateCoords[state].pos[i], stateCoords[state + 1].pos[i], LERP_VALUE)
                offsetRot[i] = lerp(stateCoords[state].rot[i], stateCoords[state + 1].rot[i], LERP_VALUE)
            end
            AttachEntityToEntity(bedEntity, flatbedVehicle, GetEntityBoneIndexByName(flatbedVehicle, 'chassis'),
                offsetPos[1], offsetPos[2], offsetPos[3], offsetRot[1], offsetRot[2], offsetRot[3], 0, 0, 1, 0, 0, 1)
            LERP_VALUE = LERP_VALUE + (1.0 * GetFrameTime()) / stateTimerConstants[state + 1]
            if LERP_VALUE >= 1.0 then
                LERP_VALUE = 0.0
                state = state + 1
            end
            Wait(0)
        end
    end)
end

function RaiseFlatbed(flatbedVehicle)
    if not DoesFlatbedHaveBedAndNotMoving(flatbedVehicle) then return end

    local modelConfig = Config.FlatBedModels[GetEntityModel(flatbedVehicle)]
    Entity(flatbedVehicle).state:set('bedMoving', true, true)
    PlaySoundEffect(flatbedVehicle)

    if modelConfig.nativeBone then
        local target = modelConfig.lowerStep or 0.3
        local step = target
        CreateThread(function()
            while step >= 0.001 do
                SetVehicleBulldozerArmPosition(flatbedVehicle, step, true)
                step = step - 0.005
                Wait(16)
            end
            SetVehicleBulldozerArmPosition(flatbedVehicle, 0.0, true)
            Entity(flatbedVehicle).state:set('bedLowered', false, true)
            Entity(flatbedVehicle).state:set('bedMoving', false, true)
            ReleaseSoundEffect()
            -- manter posicao 0 aplicada
            while not Entity(flatbedVehicle).state.bedLowered do
                SetVehicleBulldozerArmPosition(flatbedVehicle, 0.0, true)
                Wait(100)
            end
        end)
        return
    end

    local stateCoords = GetFlatbedStatePositions(flatbedVehicle)
    local bedNet = Entity(flatbedVehicle).state.bedProp
    local bedEntity = NetworkGetEntityFromNetworkId(bedNet)
    local LERP_VALUE = 0.0
    local state = 2
    CreateThread(function()
        while true do
            if state == 0 then
                Entity(flatbedVehicle).state:set('bedLowered', false, true)
                Entity(flatbedVehicle).state:set('bedMoving', false, true)
                ReleaseSoundEffect()
                return
            end
            local offsetPos = {}
            local offsetRot = {}
            for i = 1, 3 do
                offsetPos[i] = lerp(stateCoords[state].pos[i], stateCoords[state - 1].pos[i], LERP_VALUE)
                offsetRot[i] = lerp(stateCoords[state].rot[i], stateCoords[state - 1].rot[i], LERP_VALUE)
            end
            AttachEntityToEntity(bedEntity, flatbedVehicle, GetEntityBoneIndexByName(flatbedVehicle, 'chassis'),
                offsetPos[1], offsetPos[2], offsetPos[3], offsetRot[1], offsetRot[2], offsetRot[3], 0, 0, 1, 0, 0, 1)
            LERP_VALUE = LERP_VALUE + (1.0 * GetFrameTime()) / stateTimerConstants[state]
            if LERP_VALUE >= 1.0 then
                LERP_VALUE = 0.0
                state = state - 1
            end
            Wait(0)
        end
    end)
end

function lerp(start, finish, amount)
    return (1 - amount) * start + amount * finish
end

function AttachVehicle(flatbedVehicle, vehicleToAttach)
    if not DoesEntityExist(vehicleToAttach) then return end
    if not DoesFlatbedHaveBedAndNotMoving(flatbedVehicle) then return end

    local modelConfig = Config.FlatBedModels[GetEntityModel(flatbedVehicle)]

    if modelConfig.nativeBone then
        local boneName  = modelConfig.attachBone or 'misc_a'
        local boneIndex = GetEntityBoneIndexByName(flatbedVehicle, boneName)
        local ox = modelConfig.offsetX      or 0.0
        local oy = modelConfig.offsetY      or 0.0
        local oz = modelConfig.attachHeight or 0.0
        local rx = modelConfig.rotX         or 0.0
        local ry = modelConfig.rotY         or 0.0
        local rz = modelConfig.rotZ         or 0.0
        AttachEntityToEntity(vehicleToAttach, flatbedVehicle, boneIndex,
            ox, oy, oz, rx, ry, rz, 0, 0, false, false, 2, true)
        SetVehicleEngineOn(vehicleToAttach, false, true, true)
        SetVehicleUndriveable(vehicleToAttach, true)
        return
    end

    local bedNet = Entity(flatbedVehicle).state.bedProp
    local bedToAttachTo = NetworkGetEntityFromNetworkId(bedNet)
    local vehicleRotation = GetEntityRotation(vehicleToAttach, 2)
    local bedRotation = GetEntityRotation(bedToAttachTo, 2)
    local rotationOffsetZ = vehicleRotation.z - bedRotation.z
    local vehicleCoords = GetEntityCoords(vehicleToAttach)
    local bedOffsetCoords = GetOffsetFromEntityGivenWorldCoords(bedToAttachTo, vehicleCoords.x, vehicleCoords.y, vehicleCoords.z)
    AttachEntityToEntity(vehicleToAttach, bedToAttachTo, 0,
        bedOffsetCoords.x, bedOffsetCoords.y, bedOffsetCoords.z + 0.025,
        0.0, 0.0, rotationOffsetZ, 0, 0, false, false, 2, true)
end

function DetachVehicle(vehicleToDetach)
    if not DoesEntityExist(vehicleToDetach) then return end

    local coords = GetEntityCoords(vehicleToDetach)
    local heading = GetEntityHeading(vehicleToDetach)

    DetachEntity(vehicleToDetach, false, false)

    SetEntityCoords(vehicleToDetach, coords.x, coords.y, coords.z, false, false, false, false)
    SetEntityHeading(vehicleToDetach, heading)
    FreezeEntityPosition(vehicleToDetach, false)
    SetVehicleUndriveable(vehicleToDetach, false)
    SetVehicleEngineOn(vehicleToDetach, true, true, false)
end

function DoesFlatbedHaveBedAndNotMoving(vehicle)
    local bedProp = Entity(vehicle).state.bedProp
    local hasBed = bedProp ~= nil  -- -1 = nativeBone sentinel, qualquer valor ~= nil é válido
    local isMoving = Entity(vehicle).state.bedMoving
    return hasBed and not isMoving
end

local soundId = nil
function PlaySoundEffect(entity)
    if soundId ~= nil then
        StopSound(soundId)
        ReleaseSoundId(soundId)
    end

    soundId = GetSoundId()
    local audioName = 'OPENING'
    local audioRef = 'DOOR_GARAGE'
    PlaySoundFromEntity(soundId, audioName, entity, audioRef, false, false);
end

function ReleaseSoundEffect()
    if soundId == nil then
        return
    end

    StopSound(soundId)
    ReleaseSoundId(soundId)
    soundId = nil
end

function GetFlatbedStatePositions(entity)
    if not DoesEntityExist(entity) then return end

    local vehicleModel = GetEntityModel(entity)
    if (not Config.FlatBedModels[vehicleModel]) then return end

    local stateCoords = Config.FlatBedModels[vehicleModel]
    return stateCoords
end