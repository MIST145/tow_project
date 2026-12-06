local Editor = {
    active = false,
    selecting = false,
    moving = false,
    vehicle = nil,
    bed = nil,
    vehicleModel = nil,
    bedModel = nil,
    state = nil,
    states = {},
    mode = 'move',
    moveSpeed = 0.04,
    rotateSpeed = 0.5,
    pos = vector3(0.0, -3.6, 0.22),
    rot = vector3(0.0, 0.0, 0.0),
}

local stateLabels = {
    [0] = '0 - bed raised / spawn position',
    [1] = '1 - bed translated backwards',
    [2] = '2 - bed lowered / loading angle',
}

local function round(value)
    return math.floor(value * 10000 + 0.5) / 10000
end

local function requestModel(modelName)
    local model = type(modelName) == 'number' and modelName or joaat(modelName)
    if not IsModelInCdimage(model) then
        lib.notify({ title = 'Flatbed Editor', description = 'Model not found: ' .. tostring(modelName), type = 'error' })
        return nil
    end

    RequestModel(model)
    local timeout = GetGameTimer() + 5000
    while not HasModelLoaded(model) and GetGameTimer() < timeout do
        Wait(10)
    end

    if not HasModelLoaded(model) then
        lib.notify({ title = 'Flatbed Editor', description = 'Model load timeout: ' .. tostring(modelName), type = 'error' })
        return nil
    end

    return model
end

local function cleanupEditor(showNotify)
    Editor.moving = false
    lib.hideTextUI()

    if Editor.bed and DoesEntityExist(Editor.bed) then
        DeleteEntity(Editor.bed)
    end

    if Editor.vehicle and DoesEntityExist(Editor.vehicle) then
        DeleteEntity(Editor.vehicle)
    end

    Editor.active = false
    Editor.selecting = false
    Editor.vehicle = nil
    Editor.bed = nil
    Editor.vehicleModel = nil
    Editor.bedModel = nil
    Editor.state = nil
    Editor.states = {}
    Editor.mode = 'move'
    Editor.pos = vector3(0.0, -3.6, 0.22)
    Editor.rot = vector3(0.0, 0.0, 0.0)

    if showNotify then
        lib.notify({ title = 'Flatbed Editor', description = 'Tudo eliminado.', type = 'inform' })
    end
end

local function formatState(state, data)
    return string.format(
        '        [%d] = { pos = {%.4f, %.4f, %.4f}, rot = {%.4f, %.4f, %.4f} },',
        state,
        round(data.pos[1]), round(data.pos[2]), round(data.pos[3]),
        round(data.rot[1]), round(data.rot[2]), round(data.rot[3])
    )
end

local function buildConfigSnippet()
    local lines = {
        ('    [`%s`] = {'):format(Editor.vehicleModel or 'flatbed'),
    }

    for state = 0, 2 do
        if Editor.states[state] then
            lines[#lines + 1] = formatState(state, Editor.states[state])
        else
            lines[#lines + 1] = ('        [%d] = { pos = {0.0, 0.0, 0.0}, rot = {0.0, 0.0, 0.0} }, -- TODO'):format(state)
        end
    end

    lines[#lines + 1] = '    },'
    return table.concat(lines, '\n')
end

local function applyBed()
    if not Editor.vehicle or not DoesEntityExist(Editor.vehicle) then return end
    if not Editor.bed or not DoesEntityExist(Editor.bed) then return end

    AttachEntityToEntity(
        Editor.bed,
        Editor.vehicle,
        GetEntityBoneIndexByName(Editor.vehicle, 'chassis'),
        Editor.pos.x, Editor.pos.y, Editor.pos.z,
        Editor.rot.x, Editor.rot.y, Editor.rot.z,
        false, false, false, true, 2, true
    )
end

local function drawEditorUi()
    local modeLabel = Editor.mode == 'move' and 'MOVE' or Editor.mode == 'rotate' and 'ROTATION' or 'SPEED'
    local helper = Editor.mode == 'speed'
        and '[UP/DOWN] Move speed | [LEFT/RIGHT] Rotate speed'
        or '[Arrows] Move/Rotate | [Scroll] Z Axis'

    lib.showTextUI(
        ('**FLATBED EDITOR**\n\n**STATE:** %s\n**MODE:** %s\n**MOVE SPEED:** %.4f\n**ROT SPEED:** %.4f\n**POS:** %.4f, %.4f, %.4f\n**ROT:** %.4f, %.4f, %.4f\n\n%s\n[H] Mode | [E] Save | [ESC] Cancel'):format(
            tostring(Editor.state),
            modeLabel,
            Editor.moveSpeed,
            Editor.rotateSpeed,
            Editor.pos.x, Editor.pos.y, Editor.pos.z,
            Editor.rot.x, Editor.rot.y, Editor.rot.z,
            helper
        ),
        { position = 'right-center' }
    )
end

local function saveState()
    if Editor.state == nil then return end

    Editor.states[Editor.state] = {
        pos = { round(Editor.pos.x), round(Editor.pos.y), round(Editor.pos.z) },
        rot = { round(Editor.rot.x), round(Editor.rot.y), round(Editor.rot.z) },
    }

    local snippet = buildConfigSnippet()
    lib.setClipboard(snippet)
    print('Flatbed config generated:\n' .. snippet)
    lib.notify({ title = 'Flatbed Editor', description = ('State %d saved. Config copied.'):format(Editor.state), type = 'success' })
end

local function isScrollUp()
    return IsControlJustPressed(0, 15) or IsDisabledControlJustPressed(0, 15) or IsControlJustPressed(0, 241) or IsDisabledControlJustPressed(0, 241)
end

local function isScrollDown()
    return IsControlJustPressed(0, 14) or IsDisabledControlJustPressed(0, 14) or IsControlJustPressed(0, 242) or IsDisabledControlJustPressed(0, 242)
end

local showEditorMenu

local function startAdjustment()
    if Editor.moving then return end
    Editor.moving = true
    Editor.mode = 'move'

    CreateThread(function()
        while Editor.moving do
            Wait(0)

            DisableControlAction(0, 14, true)
            DisableControlAction(0, 15, true)
            DisableControlAction(0, 37, true)
            DisableControlAction(0, 241, true)
            DisableControlAction(0, 242, true)

            if IsControlJustPressed(0, 177) then
                cleanupEditor(true)
                return
            end

            if IsControlJustPressed(0, 74) then
                if Editor.mode == 'move' then
                    Editor.mode = 'rotate'
                elseif Editor.mode == 'rotate' then
                    Editor.mode = 'speed'
                else
                    Editor.mode = 'move'
                end
            end

            local fine = IsControlPressed(0, 21)
            local moveSpeed = fine and Editor.moveSpeed * 0.1 or Editor.moveSpeed
            local rotateSpeed = fine and Editor.rotateSpeed * 0.1 or Editor.rotateSpeed

            if Editor.mode == 'move' then
                if IsControlPressed(0, 172) then Editor.pos += vector3(0.0, moveSpeed, 0.0) end
                if IsControlPressed(0, 173) then Editor.pos -= vector3(0.0, moveSpeed, 0.0) end
                if IsControlPressed(0, 174) then Editor.pos -= vector3(moveSpeed, 0.0, 0.0) end
                if IsControlPressed(0, 175) then Editor.pos += vector3(moveSpeed, 0.0, 0.0) end
                if isScrollUp() then Editor.pos += vector3(0.0, 0.0, moveSpeed * 10.0) end
                if isScrollDown() then Editor.pos -= vector3(0.0, 0.0, moveSpeed * 10.0) end
            elseif Editor.mode == 'rotate' then
                if IsControlPressed(0, 172) then Editor.rot += vector3(rotateSpeed, 0.0, 0.0) end
                if IsControlPressed(0, 173) then Editor.rot -= vector3(rotateSpeed, 0.0, 0.0) end
                if IsControlPressed(0, 174) then Editor.rot -= vector3(0.0, rotateSpeed, 0.0) end
                if IsControlPressed(0, 175) then Editor.rot += vector3(0.0, rotateSpeed, 0.0) end
                if isScrollUp() then Editor.rot += vector3(0.0, 0.0, rotateSpeed * 10.0) end
                if isScrollDown() then Editor.rot -= vector3(0.0, 0.0, rotateSpeed * 10.0) end
            else
                local moveStep = fine and 0.001 or 0.01
                local rotateStep = fine and 0.01 or 0.1

                if IsControlJustPressed(0, 172) then Editor.moveSpeed = round(Editor.moveSpeed + moveStep) end
                if IsControlJustPressed(0, 173) then Editor.moveSpeed = math.max(0.001, round(Editor.moveSpeed - moveStep)) end
                if IsControlJustPressed(0, 175) then Editor.rotateSpeed = round(Editor.rotateSpeed + rotateStep) end
                if IsControlJustPressed(0, 174) then Editor.rotateSpeed = math.max(0.01, round(Editor.rotateSpeed - rotateStep)) end
            end

            applyBed()
            drawEditorUi()

            if IsControlJustPressed(0, 38) then
                Editor.moving = false
                lib.hideTextUI()
                saveState()
                showEditorMenu()
            end
        end
    end)
end

local function spawnBedForState(state)
    if not Editor.vehicle or not DoesEntityExist(Editor.vehicle) then return end

    local model = requestModel(Editor.bedModel)
    if not model then return end

    if Editor.bed and DoesEntityExist(Editor.bed) then
        DeleteEntity(Editor.bed)
    end

    local coords = GetEntityCoords(Editor.vehicle)
    Editor.bed = CreateObject(model, coords.x, coords.y, coords.z - 1.0, true, true, true)
    SetEntityAsMissionEntity(Editor.bed, true, true)
    SetModelAsNoLongerNeeded(model)

    Editor.state = state
    local configured = Config.FlatBedModels[joaat(Editor.vehicleModel)] and Config.FlatBedModels[joaat(Editor.vehicleModel)][state]
    if Editor.states[state] then
        Editor.pos = vector3(Editor.states[state].pos[1], Editor.states[state].pos[2], Editor.states[state].pos[3])
        Editor.rot = vector3(Editor.states[state].rot[1], Editor.states[state].rot[2], Editor.states[state].rot[3])
    elseif configured then
        Editor.pos = vector3(configured.pos[1], configured.pos[2], configured.pos[3])
        Editor.rot = vector3(configured.rot[1], configured.rot[2], configured.rot[3])
    else
        Editor.pos = state == 0 and vector3(0.0, -3.6, 0.22) or state == 1 and vector3(0.0, -7.6, 0.22) or vector3(0.0, -7.8, -0.7)
        Editor.rot = state == 2 and vector3(14.0, 0.0, 0.0) or vector3(0.0, 0.0, 0.0)
    end

    applyBed()
    startAdjustment()
end

showEditorMenu = function()
    if not Editor.active then return end
    Editor.selecting = false

    local options = {
        {
            title = 'Eliminar tudo',
            description = 'Apaga o veiculo e a bed criados por este editor.',
            icon = 'trash',
            onSelect = function()
                cleanupEditor(true)
            end,
        },
    }

    for state = 0, 2 do
        local saved = Editor.states[state] ~= nil
        options[#options + 1] = {
            title = stateLabels[state],
            description = saved and 'Saved. Select to adjust again.' or 'Select to position this bed state.',
            icon = saved and 'check' or 'move-3d',
            onSelect = function()
                Editor.selecting = true
                spawnBedForState(state)
            end,
        }
    end

    options[#options + 1] = {
        title = 'Copy Config.FlatBedModels block',
        icon = 'clipboard',
        onSelect = function()
            Editor.selecting = true
            local snippet = buildConfigSnippet()
            lib.setClipboard(snippet)
            print('Flatbed config generated:\n' .. snippet)
            lib.notify({ title = 'Flatbed Editor', description = 'Config copied.', type = 'success' })
            showEditorMenu()
        end,
    }

    lib.registerContext({
        id = 'gs_flatbed_editor_menu',
        title = ('Flatbed Editor: %s'):format(string.upper(Editor.vehicleModel or '')),
        options = options,
        onExit = function()
            if Editor.active and not Editor.selecting then
                cleanupEditor(true)
            end
            Editor.selecting = false
        end,
    })

    lib.showContext('gs_flatbed_editor_menu')
end

local function openEditor()
    local ped = PlayerPedId()
    local currentVehicle = GetVehiclePedIsIn(ped, false)
    local defaultVehicle = ''

    if DoesEntityExist(currentVehicle) then
        defaultVehicle = string.lower(GetDisplayNameFromVehicleModel(GetEntityModel(currentVehicle)))
    end

    local input = lib.inputDialog('Flatbed Editor', {
        { type = 'input', label = 'Flatbed model', default = defaultVehicle ~= 'carnotfound' and defaultVehicle or '', placeholder = 'flatbed' },
        { type = 'input', label = 'Bed prop model', default = Config.BedModel or 'inm_flatbed_base' },
    })

    if not input or not input[1] or input[1] == '' then return end

    cleanupEditor(false)

    local vehicleModel = input[1]
    local bedModel = input[2] and input[2] ~= '' and input[2] or Config.BedModel
    local model = requestModel(vehicleModel)
    if not model then return end

    local coords = GetEntityCoords(ped)
    local forward = GetEntityForwardVector(ped)
    local spawnCoords = coords + (forward * 5.0)

    Editor.vehicle = CreateVehicle(model, spawnCoords.x, spawnCoords.y, spawnCoords.z, GetEntityHeading(ped), true, false)
    SetEntityAsMissionEntity(Editor.vehicle, true, true)
    FreezeEntityPosition(Editor.vehicle, true)
    SetEntityInvincible(Editor.vehicle, true)
    SetVehicleOnGroundProperly(Editor.vehicle)
    SetModelAsNoLongerNeeded(model)

    Editor.active = true
    Editor.vehicleModel = vehicleModel
    Editor.bedModel = bedModel
    Editor.states = {}
    Editor.moveSpeed = 0.04
    Editor.rotateSpeed = 0.5

    showEditorMenu()
end

RegisterCommand(Config.FlatbedEditorCommand, openEditor, false)
