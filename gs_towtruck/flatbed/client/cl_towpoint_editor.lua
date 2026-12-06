local Editor = {
    active = false,
    busy = false,
    vehicle = nil,
    modelHash = nil,
    modelName = nil,
    points = {},
}

local MENU_ID = 'gs_towpoint_editor_menu'
local SELECT_RANGE = 30.0
local KEY_SELECT = 38
local KEY_CANCEL = 177
local kinds = { 'default', 'lowered' }

local showMenu

local function notify(description, kind)
    lib.notify({ title = 'Tow Point Editor', description = description, type = kind or 'inform' })
end

local function round(value)
    return math.floor(value * 10000 + 0.5) / 10000
end

local function formatNumber(value)
    local text = string.format('%.4f', round(value))
    text = text:gsub('0+$', '')
    if text:sub(-1) == '.' then
        text = text .. '0'
    end
    return text
end

local function formatVector(point)
    return ('[%s, %s, %s]'):format(formatNumber(point[1]), formatNumber(point[2]), formatNumber(point[3]))
end

local function buildCopyLine()
    return ("[GetHashKey('%s')]: { default: %s, lowered: %s },"):format(
        Editor.modelName,
        formatVector(Editor.points.default),
        formatVector(Editor.points.lowered)
    )
end

local function sameHash(a, b)
    return (a & 0xFFFFFFFF) == (b & 0xFFFFFFFF)
end

local function endSession(message)
    Editor.active = false
    Editor.busy = false
    Editor.vehicle = nil
    Editor.modelHash = nil
    Editor.modelName = nil
    Editor.points = {}

    if message then
        notify(message, 'inform')
    end
end

local function rotationToDirection(rotation)
    local pitch = math.rad(rotation.x)
    local yaw = math.rad(rotation.z)
    local flat = math.abs(math.cos(pitch))
    return vector3(-math.sin(yaw) * flat, math.cos(yaw) * flat, math.sin(pitch))
end

local function raycastFromCamera(distance)
    local origin = GetGameplayCamCoord()
    local direction = rotationToDirection(GetGameplayCamRot(2))
    local destination = origin + direction * distance

    local handle = StartShapeTestRay(
        origin.x, origin.y, origin.z,
        destination.x, destination.y, destination.z,
        -1, PlayerPedId(), 0
    )
    local _, hit, endCoords, _, entity = GetShapeTestResult(handle)

    return hit == true or hit == 1, endCoords, entity
end

local function runLaser(options)
    local startedAt = GetGameTimer()

    CreateThread(function()
        while Editor.active do
            Wait(0)

            if Editor.vehicle and not DoesEntityExist(Editor.vehicle) then
                endSession('The selected vehicle no longer exists.')
                return
            end

            local hit, coords, entity = raycastFromCamera(1000.0)
            local valid = hit and options.validate(coords, entity)

            if hit then
                local ped = GetEntityCoords(PlayerPedId())
                local r, g, b = 0, 255, 0
                if not valid then
                    r, g, b = 255, 0, 0
                end
                DrawLine(ped.x, ped.y, ped.z, coords.x, coords.y, coords.z, r, g, b, 100)
                DrawSphere(coords.x, coords.y, coords.z, 0.1, r, g, b, 0.8)
            end

            BeginTextCommandDisplayHelp('STRING')
            AddTextComponentSubstringPlayerName(options.help)
            EndTextCommandDisplayHelp(0, false, true, -1)

            if GetGameTimer() - startedAt > 300 then
                if IsControlJustPressed(0, KEY_SELECT) then
                    if valid then
                        options.onSelect(coords, entity)
                        return
                    end
                    if options.invalidMessage then
                        notify(options.invalidMessage, 'error')
                    end
                elseif IsControlJustPressed(0, KEY_CANCEL) then
                    options.onCancel()
                    return
                end
            end
        end
    end)
end

local function resolveModelName()
    local guess = string.lower(GetDisplayNameFromVehicleModel(Editor.modelHash) or '')
    if guess == 'carnotfound' then
        guess = ''
    end

    if guess ~= '' and sameHash(joaat(guess), Editor.modelHash) then
        return guess
    end

    local input = lib.inputDialog('Tow Point Editor', {
        {
            type = 'input',
            label = 'Vehicle model name',
            description = 'Spawn name of the selected vehicle',
            default = guess,
            required = true,
        },
    })

    if not input or not input[1] then return nil end

    local name = string.lower((input[1]:gsub('%s+', '')))
    if name == '' or not sameHash(joaat(name), Editor.modelHash) then
        notify('That name does not match the selected vehicle.', 'error')
        return nil
    end

    return name
end

local function ensureBed(vehicle)
    if Entity(vehicle).state.bedProp then return true end

    local netId = NetworkGetNetworkIdFromEntity(vehicle)
    local deadline = GetGameTimer() + 12000

    while GetGameTimer() < deadline do
        TriggerServerEvent('gs_flatbed:CreateBedEntity', netId)

        local retryAt = GetGameTimer() + 2000
        while GetGameTimer() < retryAt do
            if not DoesEntityExist(vehicle) then return false end
            if Entity(vehicle).state.bedProp then
                Wait(1000)
                return true
            end
            Wait(100)
        end
    end

    return false
end

local function waitForBed(vehicle, lowered, timeout)
    local deadline = GetGameTimer() + timeout

    while GetGameTimer() < deadline do
        if not DoesEntityExist(vehicle) then return false end

        local state = Entity(vehicle).state
        if not state.bedMoving and (state.bedLowered == true) == lowered then
            return true
        end

        Wait(100)
    end

    return false
end

local function moveBed(vehicle, lowered)
    local state = Entity(vehicle).state

    if state.bedMoving then
        local settled = GetGameTimer() + 15000
        while Entity(vehicle).state.bedMoving and GetGameTimer() < settled do
            Wait(100)
        end
    end

    if (Entity(vehicle).state.bedLowered == true) == lowered and not Entity(vehicle).state.bedMoving then
        return true
    end

    if IsFlatbedUsingRope(vehicle) then return false end

    if lowered then
        OriginLowerFlatbed(vehicle)
    else
        OriginRaiseFlatbed(vehicle)
    end

    if not waitForBed(vehicle, lowered, 20000) then return false end

    Wait(300)
    return true
end

local function pickPosition(kind)
    Editor.busy = true

    CreateThread(function()
        local vehicle = Editor.vehicle
        if not vehicle then return end

        notify(('Setting the bed to the %s position...'):format(kind))

        if not moveBed(vehicle, kind == 'lowered') then
            notify('The bed did not reach the requested position.', 'error')
            Editor.busy = false
            showMenu()
            return
        end

        runLaser({
            help = ('Press ~INPUT_CONTEXT~ to set the %s point | ~INPUT_CELLPHONE_CANCEL~ to go back'):format(kind),
            validate = function()
                return DoesEntityExist(vehicle)
            end,
            onSelect = function(coords)
                local offset = GetOffsetFromEntityGivenWorldCoords(vehicle, coords.x, coords.y, coords.z)
                Editor.points[kind] = { round(offset.x), round(offset.y), round(offset.z) }
                notify(('%s point saved: %s'):format(kind, formatVector(Editor.points[kind])), 'success')
                Editor.busy = false
                showMenu()
            end,
            onCancel = function()
                Editor.busy = false
                showMenu()
            end,
        })
    end)
end

local function copyConfig()
    Editor.busy = true

    CreateThread(function()
        Wait(100)

        local line = buildCopyLine()
        print(line)
        lib.setClipboard(line)
        notify('Config line copied to the clipboard.', 'success')

        Editor.busy = false
        showMenu()
    end)
end

showMenu = function()
    if not Editor.active then return end

    local options = {
        {
            title = 'Model',
            description = Editor.modelName,
            icon = 'truck',
            readOnly = true,
        },
    }

    for _, kind in ipairs(kinds) do
        local point = Editor.points[kind]
        options[#options + 1] = {
            title = kind,
            description = point
                and ('%s - select to redo'):format(formatVector(point))
                or 'Moves the bed, then pick the point with the laser',
            icon = point and 'check' or 'crosshairs',
            onSelect = function()
                pickPosition(kind)
            end,
        }
    end

    if Editor.points.default and Editor.points.lowered then
        options[#options + 1] = {
            title = 'COPY',
            description = 'Print to the console and copy to the clipboard',
            icon = 'clipboard',
            onSelect = copyConfig,
        }
    end

    lib.registerContext({
        id = MENU_ID,
        title = ('Tow Point Editor: %s'):format(string.upper(Editor.modelName)),
        options = options,
        onExit = function()
            if Editor.active and not Editor.busy then
                endSession('Editor closed.')
            end
        end,
    })

    lib.showContext(MENU_ID)
end

local function beginSession(vehicle)
    Editor.vehicle = vehicle
    Editor.modelHash = GetEntityModel(vehicle)
    Editor.points = {}
    Editor.busy = true

    CreateThread(function()
        local name = resolveModelName()
        if not name then
            endSession()
            return
        end
        Editor.modelName = name

        notify('Preparing the bed...')
        if not ensureBed(vehicle) then
            endSession('Could not create the bed for this vehicle.')
            return
        end

        Editor.busy = false
        showMenu()
    end)
end

local function startEditor()
    if Editor.active then
        notify('The editor is already active.', 'error')
        return
    end

    Editor.active = true
    Editor.busy = true

    notify('Aim at a flatbed and press E to select it. Backspace cancels.')

    runLaser({
        help = 'Press ~INPUT_CONTEXT~ to select the vehicle | ~INPUT_CELLPHONE_CANCEL~ to cancel',
        invalidMessage = ('Aim at a networked vehicle listed in Config.FlatBedModels within %d m.'):format(SELECT_RANGE),
        validate = function(_, entity)
            if not entity or entity == 0 or not DoesEntityExist(entity) then return false end
            if not IsEntityAVehicle(entity) then return false end
            if not Config.FlatBedModels[GetEntityModel(entity)] then return false end
            if not NetworkGetEntityIsNetworked(entity) then return false end
            return #(GetEntityCoords(PlayerPedId()) - GetEntityCoords(entity)) <= SELECT_RANGE
        end,
        onSelect = function(_, entity)
            beginSession(entity)
        end,
        onCancel = function()
            endSession('Editor closed.')
        end,
    })
end

RegisterCommand(Config.TowPointEditorCommand or 'gsropeeditor', startEditor, false)
