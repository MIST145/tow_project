local NE = {
    active   = false,
    flatbed  = nil,
    preview  = nil,
    model    = nil,
    bone     = nil,
    boneIdx  = -1,
    ox = 0.0, oy = 0.0, oz = 0.0,
    rx = 0.0, ry = 0.0, rz = 0.0,
    rotMode  = false,
}

local PREVIEW_MODEL = 'sultan'

local function round4(v) return math.floor(v * 10000 + 0.5) / 10000 end

local function requestModel(name)
    local hash = type(name) == 'number' and name or joaat(name)
    if not IsModelInCdimage(hash) then return nil end
    RequestModel(hash)
    local t = GetGameTimer() + 5000
    while not HasModelLoaded(hash) and GetGameTimer() < t do Wait(10) end
    return HasModelLoaded(hash) and hash or nil
end

local function cleanupNE(notify)
    NE.active = false
    lib.hideTextUI()
    if NE.preview and DoesEntityExist(NE.preview) then DeleteEntity(NE.preview) end
    NE.preview = nil; NE.flatbed = nil; NE.model = nil; NE.bone = nil; NE.boneIdx = -1
    NE.ox = 0.0; NE.oy = 0.0; NE.oz = 0.0
    NE.rx = 0.0; NE.ry = 0.0; NE.rz = 0.0
    NE.rotMode = false
    if notify then lib.notify({ title = 'Native Editor', description = 'Editor fechado.', type = 'inform' }) end
end

local function applyAttach()
    AttachEntityToEntity(NE.preview, NE.flatbed, NE.boneIdx,
        NE.ox, NE.oy, NE.oz,
        NE.rx, NE.ry, NE.rz,
        0, 0, false, false, 2, true)
end

local function buildSnippet()
    return string.format(
        "    [`%s`] = {\n        nativeBone   = true,\n        attachBone   = '%s',\n        attachHeight = %.4f,\n        offsetX      = %.4f,\n        offsetY      = %.4f,\n        rotX         = %.4f,\n        rotY         = %.4f,\n        rotZ         = %.4f,\n        lowerStep    = 0.3,\n    },",
        NE.model, NE.bone,
        round4(NE.oz), round4(NE.ox), round4(NE.oy),
        round4(NE.rx), round4(NE.ry), round4(NE.rz)
    )
end

local function buildTextUI()
    if not NE.rotMode then
        return ('**EDIT ATTACH POS — POSICAO**\n\n**Modelo:** %s  **Bone:** %s\n\nX (dir): %.4f  Y (frente): %.4f  Z (altura): %.4f\nRX: %.4f  RY: %.4f  RZ: %.4f\n\n← → Move X | ↑ ↓ Move Y | Scroll Z\n[SHIFT] Precisao fina | [H] Modo Rotacao\n[E] Confirmar | [ESC] Cancelar'):format(
            NE.model, NE.bone,
            round4(NE.ox), round4(NE.oy), round4(NE.oz),
            round4(NE.rx), round4(NE.ry), round4(NE.rz)
        )
    else
        return ('**EDIT ATTACH POS — ROTACAO**\n\n**Modelo:** %s  **Bone:** %s\n\nX (dir): %.4f  Y (frente): %.4f  Z (altura): %.4f\nRX: %.4f  RY: %.4f  RZ: %.4f\n\n← → Rota RX | ↑ ↓ Rota RY | Scroll RZ\n[SHIFT] Precisao fina | [H] Modo Posicao\n[E] Confirmar | [ESC] Cancelar'):format(
            NE.model, NE.bone,
            round4(NE.ox), round4(NE.oy), round4(NE.oz),
            round4(NE.rx), round4(NE.ry), round4(NE.rz)
        )
    end
end

AddEventHandler('gs_flatbed:EditPos', function(flatbedVehicle)
    if NE.active then cleanupNE(false) end

    local modelHash = GetEntityModel(flatbedVehicle)
    local modelName = string.lower(GetDisplayNameFromVehicleModel(modelHash))
    local cfg       = Config.FlatBedModels[modelHash]
    local defBone   = (cfg and cfg.attachBone) or 'misc_a'

    local input = lib.inputDialog('Edit Attach Pos — ' .. modelName, {
        { type = 'input', label = 'Nome do bone', default = defBone, placeholder = 'misc_a / misc_z' },
    })
    if not input or not input[1] or input[1] == '' then return end

    local boneName = input[1]
    local boneIdx  = GetEntityBoneIndexByName(flatbedVehicle, boneName)
    if boneIdx == -1 then
        lib.notify({ title = 'Native Editor', description = 'Bone "' .. boneName .. '" nao encontrado.', type = 'error' })
        return
    end

    local preHash = requestModel(PREVIEW_MODEL)
    if not preHash then
        lib.notify({ title = 'Native Editor', description = 'Falha ao carregar modelo preview.', type = 'error' })
        return
    end

    local bonePos = GetWorldPositionOfEntityBone(flatbedVehicle, boneIdx)
    NE.preview = CreateVehicle(preHash, bonePos.x, bonePos.y, bonePos.z + 1.0, GetEntityHeading(flatbedVehicle), true, false)
    SetEntityAsMissionEntity(NE.preview, true, true)
    SetEntityInvincible(NE.preview, true)
    SetModelAsNoLongerNeeded(preHash)

    NE.active   = true
    NE.flatbed  = flatbedVehicle
    NE.model    = modelName
    NE.bone     = boneName
    NE.boneIdx  = boneIdx
    NE.oz       = (cfg and cfg.attachHeight) or 0.0

    applyAttach()

    CreateThread(function()
        while NE.active do
            Wait(0)

            if IsControlJustPressed(0, 177) then cleanupNE(true); return end

            -- alternar modo
            if IsControlJustPressed(0, 74) then -- H
                NE.rotMode = not NE.rotMode
            end

            local fine = IsControlPressed(0, 21)
            local spd  = fine and 0.005 or 0.05
            local rspd = fine and 0.5   or 5.0
            local changed = false

            if not NE.rotMode then
                -- setas: X e Y; scroll: Z
                if IsControlPressed(0, 174) then NE.ox = NE.ox - spd; changed = true end -- seta esq
                if IsControlPressed(0, 175) then NE.ox = NE.ox + spd; changed = true end -- seta dir
                if IsControlPressed(0, 172) then NE.oy = NE.oy + spd; changed = true end -- seta cima (frente)
                if IsControlPressed(0, 173) then NE.oy = NE.oy - spd; changed = true end -- seta baixo (tras)
                if IsControlJustPressed(0, 241) then NE.oz = NE.oz + spd; changed = true end -- scroll up
                if IsControlJustPressed(0, 242) then NE.oz = NE.oz - spd; changed = true end -- scroll down
            else
                -- setas: RX e RY; scroll: RZ
                if IsControlPressed(0, 174) then NE.rx = NE.rx - rspd; changed = true end
                if IsControlPressed(0, 175) then NE.rx = NE.rx + rspd; changed = true end
                if IsControlPressed(0, 172) then NE.ry = NE.ry + rspd; changed = true end
                if IsControlPressed(0, 173) then NE.ry = NE.ry - rspd; changed = true end
                if IsControlJustPressed(0, 241) then NE.rz = NE.rz + rspd; changed = true end
                if IsControlJustPressed(0, 242) then NE.rz = NE.rz - rspd; changed = true end
            end

            if changed then applyAttach() end

            lib.showTextUI(buildTextUI(), { position = 'right-center' })

            if IsControlJustPressed(0, 38) then -- E
                lib.hideTextUI()
                local snippet = buildSnippet()
                lib.setClipboard(snippet)
                print('\n[NativeBone Editor] Config gerado:\n' .. snippet .. '\n')
                lib.notify({ title = 'Native Editor', description = 'Config copiado para clipboard!', type = 'success' })
                cleanupNE(false)
                return
            end
        end
    end)
end)
