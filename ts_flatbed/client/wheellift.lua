-- Original file: client/wheellift.lua
FBWheel = {}

local api = FlatbedClient
if not api then
    return
end

local selected = nil     -- truck and time of a pending "couple second car" selection
local busy = false       -- an operation is in progress
local carried = {}       -- lift target net id -> record from the previous tick
local motion = {}        -- lift target net id -> attach state (heading, hook, pitch, placed)
local heights = {}       -- truck net id -> current wheel-support height
local dollyMotion = {}   -- lift target net id -> dolly rotation phase

local CAR_CLASSES_NOT_ALLOWED = { [8] = true, [13] = true, [14] = true, [15] = true, [16] = true, [21] = true }

local function wrapAngle(angle)
    return (angle + 180) % 360 - 180
end

-- Measures the second car: wheel contact points, bed-side offsets and overall bounds.
local function dimensions(car)
    local low, high = GetModelDimensions(GetEntityModel(car))
    local front = high.y * 0.65
    local rear = low.y * 0.65
    local bottom = math.min(-0.05, low.z)
    local rearBottom = math.min(-0.05, low.z)
    local halfWidth = (high.x - low.x) * 0.4
    local rearHalfWidth = (high.x - low.x) * 0.4

    for _, entry in ipairs({ { 'wheel_lf', 'front', 0 }, { 'wheel_lr', 'rear', 2 } }) do
        local bone = GetEntityBoneIndexByName(car, entry[1])
        if bone ~= -1 then
            local world = GetWorldPositionOfEntityBone(car, bone)
            local p = GetOffsetFromEntityGivenWorldCoords(car, world.x, world.y, world.z)
            local radius = p.z - low.z
            if GetVehicleNumberOfWheels(car) == 4 then
                local size = GetVehicleWheelTireColliderSize(car, entry[3])
                if FB.finite(size, 0.15, 1.0) then
                    radius = size
                end
            end

            local contact = FB.clamp(p.z - FB.clamp(radius, 0.15, 1.0), -2.5, 0)
            if entry[2] == 'front' and p.y > 0.4 then
                front, bottom, halfWidth = p.y, contact, math.abs(p.x)
            end
            if entry[2] == 'rear' and p.y < -0.4 then
                rear, rearBottom, rearHalfWidth = p.y, contact, math.abs(p.x)
            end
        end
    end

    return {
        front = front,
        rear = rear,
        bottom = bottom,
        rearBottom = rearBottom,
        halfWidth = halfWidth,
        rearHalfWidth = rearHalfWidth,
    }, low, high
end

local function doAction(name, truck, car)
    if busy then
        return
    end

    busy = true
    local ok, err = xpcall(function()
        if not DoesEntityExist(truck) or IsPedInAnyVehicle(PlayerPedId(), false) then
            error('Stand next to the truck.')
        end

        local data = nil

        if name == 'deploy' then
            local low = GetModelDimensions(GetEntityModel(truck))
            data = { rearY = api.profile(truck).rearY, bottom = low.z }
        elseif name == 'attach' then
            if not DoesEntityExist(car) or car == truck or IsEntityAttached(car) then
                error('Select a car that is not attached.')
            end

            if CAR_CLASSES_NOT_ALLOWED[GetVehicleClass(car)] then
                error('The boom is intended for cars, not for this vehicle type.')
            end

            local low, high
            data, low, high = dimensions(car)
            if high.y - low.y > Config.WheelLift.maxLength or high.x - low.x > Config.WheelLift.maxWidth then
                error('This car is too large for the boom.')
            end
        elseif name == 'detach' then
            local record = api.state(truck)
            car = record and api.entity(record.liftTarget) or 0
            if car == 0 then
                error('The second car is not available.')
            end
        end

        local reply = lib.callback.await('ts_flatbed:lift', false, name, api.net(truck), car and api.net(car), data)
        if not reply or not reply.ok then
            error(reply and reply.message or 'No response from the server.')
        end

        api.setState(api.net(truck), reply.state)

        if name == 'detach' and NetworkHasControlOfEntity(car) then
            api.freeCar(car)
            SetVehicleOnGroundProperly(car)
            SetEntityVelocity(car, 0, 0, 0)
        end

        FBBridge.progress({
            duration = Config.Timing.WheelLift,
            label = 'Operating the boom',
            position = 'bottom',
            canCancel = false,
            disable = { move = true, car = true, combat = true },
            anim = Config.Remote.enabled and { dict = Config.Remote.dict, clip = Config.Remote.clip, flag = 49 } or nil,
        })

        local messages = {
            deploy = 'Boom deployed. Place the front wheels of the second car above the wheel supports.',
            stow = 'Boom stowed.',
            attach = 'Second car attached. The front wheels are being lifted.',
            detach = 'Second car released.',
        }
        api.notify(messages[name], 'success')
    end, function(e)
        return tostring(e)
    end)

    busy = false
    if not ok then
        api.notify(err, 'error')
    end
end

function FBWheel.menu(truck)
    local record = api.state(truck) or {}

    lib.registerContext({
        id = 'ts_flatbed_lift_menu',
        title = 'Boom • Second car',
        options = {
            {
                title = record.lift and 'Stow boom' or 'Deploy boom',
                icon = 'truck-pickup',
                disabled = record.ramps or record.busy or record.liftTarget ~= nil or record.remoteActive,
                onSelect = function()
                    doAction(record.lift and 'stow' or 'deploy', truck)
                end,
            },
            {
                title = 'Attach second car',
                description = 'Front wheels above the boom, nose toward the truck.',
                icon = 'link',
                disabled = not record.lift or record.liftTarget ~= nil or record.remoteActive,
                onSelect = function()
                    selected = { truck = truck, at = GetGameTimer() }
                    lib.showTextUI('[ALT] Choose the second car • [BACKSPACE] Cancel')
                end,
            },
            {
                title = 'Detach second car',
                icon = 'link-slash',
                disabled = not record.liftTarget or record.remoteActive,
                onSelect = function()
                    doAction('detach', truck)
                end,
            },
        },
    })

    lib.showContext('ts_flatbed_lift_menu')
end

RegisterCommand('flatbedlepel', function()
    if not Config.WheelLift.enabled then
        return
    end

    local truck = api.closestTruck()
    if truck then
        FBWheel.menu(truck)
    else
        api.notify('No flatbed nearby.', 'error')
    end
end, false)

-- Simple metal construction drawn with real 3D faces in the game world.
local FACES = { { 1, 2, 3, 4 }, { 5, 8, 7, 6 }, { 1, 5, 6, 2 }, { 2, 6, 7, 3 }, { 3, 7, 8, 4 }, { 4, 8, 5, 1 } }
local CORNERS = { { -1, -1, -1 }, { 1, -1, -1 }, { 1, 1, -1 }, { -1, 1, -1 }, { -1, -1, 1 }, { 1, -1, 1 }, { 1, 1, 1 }, { -1, 1, 1 } }

-- Draws a double-sided triangle so it is visible from both sides.
local function drawTriangle(a, b, c, red, green, blue)
    DrawPoly(a.x, a.y, a.z, b.x, b.y, b.z, c.x, c.y, c.z, red, green, blue, 255)
    DrawPoly(c.x, c.y, c.z, b.x, b.y, b.z, a.x, a.y, a.z, red, green, blue, 255)
end

-- A box centred at (x, y, z) in the truck's local frame. truck may also be a function
-- that maps local coordinates to world coordinates.
local function box(truck, x, y, z, sx, sy, sz, yaw, yellow)
    local v = {}
    local c, s = math.cos(yaw or 0), math.sin(yaw or 0)

    for i, k in ipairs(CORNERS) do
        local dx, dy = k[1] * sx * 0.5, k[2] * sy * 0.5
        local px = x + dx * c - dy * s
        local py = y + dx * s + dy * c
        local pz = z + k[3] * sz * 0.5
        v[i] = (type(truck) == 'function' and truck(px, py, pz)) or GetOffsetFromEntityInWorldCoords(truck, px, py, pz)
    end

    for i, f in ipairs(FACES) do
        local tone = i == 2 and 95 or 55
        local red, green, blue = tone, tone, tone + 5
        if yellow then
            red, green, blue = 200, 160, 20
        end

        drawTriangle(v[f[1]], v[f[2]], v[f[3]], red, green, blue)
        drawTriangle(v[f[1]], v[f[3]], v[f[4]], red, green, blue)
    end
end

-- Draws the boom: a rear arm and a lifting head with two side plates.
local function drawLift(truck, record, height, yaw)
    local g = record.liftGeometry
    local armEnd = g.rearY - Config.WheelLift.reach
    local armBase = g.rearY + 0.35
    local headZ = g.bottom + height

    box(truck, 0, (armBase + armEnd) * 0.5, headZ - 0.10, 0.24, armBase - armEnd, 0.18, 0)
    box(truck, 0, armBase, headZ + 0.12, 0.45, 0.40, 0.45, 0)

    local halfWidth = (record.liftData and record.liftData.halfWidth) or 0.85
    local angle = math.rad(yaw or 0)
    local c, s = math.cos(angle), math.sin(angle)

    local function part(x, y, z, sx, sy, sz, color)
        box(truck, x * c - y * s, armEnd + x * s + y * c, headZ + z, sx, sy, sz, angle, color)
    end

    part(0, 0.28, -0.06, halfWidth * 2 + 0.65, 0.18, 0.16)
    for _, side in ipairs({ -1, 1 }) do
        local x = halfWidth * side
        part(x, -0.13, -0.04, 0.16, 0.9, 0.12)
        part(x, -0.04, 0.0, 0.62, 0.62, 0.06)
        part(x, -0.39, 0.06, 0.65, 0.12, 0.14, true)
        part(x, 0.23, 0.06, 0.65, 0.12, 0.14, true)
    end
end

-- Draws the two small dollies under the rear wheels of the second car.
local function drawDollies(car, record)
    local cfg = Config.WheelLift.dollies
    if not (cfg and cfg.enabled) then
        return
    end

    local data = record.liftData
    local pos = GetEntityCoords(car)
    local heading = math.rad(GetEntityHeading(car))
    local cosH, sinH = math.cos(heading), math.sin(heading)

    local previous = dollyMotion[record.liftTarget]
    local phase = (previous and previous.phase) or 0
    if previous then
        local dx, dy = pos.x - previous.pos.x, pos.y - previous.pos.y
        if dx * dx + dy * dy < 25 then
            phase = (phase + (-dx * sinH + dy * cosH) / cfg.wheelRadius) % (math.pi * 2)
        end
    end
    dollyMotion[record.liftTarget] = { pos = pos, phase = phase }

    local dollyHeight = cfg.height
    local radius = cfg.wheelRadius

    for _, side in ipairs({ -1, 1 }) do
        local contact = GetOffsetFromEntityInWorldCoords(car,
            (data.rearHalfWidth or data.halfWidth) * side,
            data.rear,
            data.rearBottom or data.bottom)

        -- Local dolly coordinates -> world coordinates, relative to this wheel's contact point.
        local function toWorld(a, b, c)
            return vector3(
                contact.x + a * cosH - b * sinH,
                contact.y + a * sinH + b * cosH,
                contact.z - dollyHeight + c
            )
        end

        box(toWorld, 0, 0, dollyHeight - 0.025, 0.58, 0.7, 0.05, 0)
        box(toWorld, 0, -0.3, dollyHeight + 0.055, 0.6, 0.1, 0.11, 0, true)
        box(toWorld, 0, 0.3, dollyHeight + 0.055, 0.6, 0.1, 0.11, 0, true)

        for _, outer in ipairs({ -0.34, 0.34 }) do
            for _, inner in ipairs({ -0.24, 0.24 }) do
                box(toWorld, outer, inner, (dollyHeight + radius) * 0.5, 0.06, 0.07, dollyHeight - radius, 0)

                -- Tread: twelve segments that rotate with the phase.
                for i = 0, 11 do
                    local a1 = i * math.pi / 6 + phase
                    local a2 = (i + 1) * math.pi / 6 + phase

                    local p1 = toWorld(outer - 0.045, inner + math.sin(a1) * radius, radius + math.cos(a1) * radius)
                    local p2 = toWorld(outer + 0.045, inner + math.sin(a1) * radius, radius + math.cos(a1) * radius)
                    local p3 = toWorld(outer - 0.045, inner + math.sin(a2) * radius, radius + math.cos(a2) * radius)
                    local p4 = toWorld(outer + 0.045, inner + math.sin(a2) * radius, radius + math.cos(a2) * radius)

                    drawTriangle(p1, p2, p4, 24, 24, 27)
                    drawTriangle(p1, p4, p3, 24, 24, 27)

                    local hub = (i % 3 == 0) and 170 or 65
                    drawTriangle(toWorld(outer - 0.045, inner, radius), p3, p1, hub, hub, hub)
                    drawTriangle(toWorld(outer + 0.045, inner, radius), p2, p4, hub, hub, hub)
                end
            end
        end
    end
end

-- Positions the second car on the boom and attaches it to the truck.
local function attachCar(truck, car, record, height)
    local g = record.liftGeometry
    local data = record.liftData

    local hook = { x = 0, y = g.rearY - Config.WheelLift.reach, z = g.bottom + height }
    local hookWorld = GetOffsetFromEntityInWorldCoords(truck, hook.x, hook.y, hook.z)

    local carHeading = GetEntityHeading(car)
    local motionState = motion[record.liftTarget]
    local span = data.front - data.rear

    -- Keep the previous heading while the hook has not moved much.
    if motionState and #(hookWorld - motionState.hook) < 4 then
        local a = math.rad(motionState.heading)
        local hx = motionState.hook.x + math.sin(a) * span
        local hy = motionState.hook.y - math.cos(a) * span
        carHeading = GetHeadingFromVector_2d(hookWorld.x - hx, hookWorld.y - hy)
    end

    local truckHeading = GetEntityHeading(truck)
    local relative = wrapAngle(carHeading - truckHeading)
    local angle = FB.clamp(relative, -Config.WheelLift.maxAngle, Config.WheelLift.maxAngle)
    local heading = truckHeading + angle
    local rad = math.rad(heading)

    local centreX = hookWorld.x + math.sin(rad) * span
    local centreY = hookWorld.y - math.cos(rad) * span
    local ground, groundZ = GetGroundZFor_3dCoord(centreX, centreY, hookWorld.z + 4.0, false)

    local dollyHeight = 0.0
    local dollies = Config.WheelLift.dollies
    if dollies and dollies.enabled and dollies.height then
        dollyHeight = dollies.height
    end

    local pitch
    if ground then
        pitch = math.deg(FB.liftPitch(span, data.bottom, data.rearBottom or data.bottom,
            hookWorld.z - groundZ - dollyHeight))
    elseif motionState and motionState.pitch then
        pitch = motionState.pitch
    else
        pitch = 8.0
    end

    local pitchRad = math.rad(pitch - GetEntityPitch(car))
    local yawRad = math.rad(angle)
    local cosP, sinP = math.cos(pitchRad), math.sin(pitchRad)
    local cosY, sinY = math.cos(yawRad), math.sin(yawRad)

    -- Offset of the front contact point along the car's pitched axis.
    local frontX = data.front * cosP - data.bottom * sinP
    local frontZ = data.front * sinP + data.bottom * cosP

    local px = hook.x + sinY * frontX
    local py = hook.y - cosY * frontX
    local pz = hook.z - frontZ

    local now = GetGameTimer()
    local placed = motionState and motionState.placed

    -- Recently detached: wait a moment before attaching again, to avoid flicker.
    local attached = IsEntityAttachedToEntity(car, truck)
    local cooldown = (not attached) and placed and (now - placed.at < 50)

    if not cooldown then
        AttachEntityToEntity(car, truck, -1, px, py, pz, pitch, 0, angle, false, false, true, false, 2, true)
        placed = { x = px, y = py, z = pz, pitch = pitch, yaw = angle, at = now }
    end

    SetVehicleHandbrake(car, false)

    motion[record.liftTarget] = {
        heading = heading,
        hook = hookWorld,
        pitch = pitch + GetEntityPitch(truck),
        placed = placed,
    }
end

CreateThread(function()
    if not Config.WheelLift.enabled then
        return
    end

    FBBridge.addVehicle({
        {
            name = 'ts_flatbed_select_lift',
            label = 'Couple to the boom',
            icon = 'fa-solid fa-truck-pickup',
            distance = Config.InteractionDistance,
            canInteract = function()
                return selected ~= nil
            end,
            onSelect = function(entity)
                local chosen = selected
                selected = nil
                lib.hideTextUI()
                if chosen then
                    doAction('attach', chosen.truck, entity.entity)
                end
            end,
        },
    })

    while true do
        local waitMs = 300
        local nextCarried = {}

        if selected then
            waitMs = 0
            if not IsControlJustPressed(0, 177) then
                if not (GetGameTimer() - selected.at > Config.Timing.Selection) and DoesEntityExist(selected.truck) then
                    goto continueSelection
                end
            end
            selected = nil
            lib.hideTextUI()
        end
        ::continueSelection::

        local pos = GetEntityCoords(PlayerPedId())

        for netId, state in pairs(api.states()) do
            local truck = api.entity(netId)

            if state.lift then
                if state.liftGeometry and truck ~= 0 then
                    local distance = #(GetEntityCoords(truck) - pos)
                    local targetHeight = (state.liftTarget and Config.WheelLift.raisedHeight) or Config.WheelLift.loweredHeight

                    local current = heights[netId] or Config.WheelLift.loweredHeight
                    local step = FB.clamp(targetHeight - current, -GetFrameTime() * 0.3, GetFrameTime() * 0.3)
                    current = current + step
                    heights[netId] = current

                    local carEntity = api.entity(state.liftTarget)
                    if carEntity ~= 0 then
                        waitMs = 0

                        local owner = NetworkHasControlOfEntity(carEntity)
                        local first = owner and not carried[state.liftTarget]

                        nextCarried[state.liftTarget] = { car = carEntity, truck = truck, owner = owner }

                        if owner then
                            if first then
                                motion[state.liftTarget] = nil
                            end

                            attachCar(truck, carEntity, state, current)

                            if first then
                                SetEntityInvincible(carEntity, false)
                                SetEntityCanBeDamaged(carEntity, true)
                                SetVehicleCanBeVisiblyDamaged(carEntity, true)
                                SetVehicleCanBreak(carEntity, true)
                            end
                        else
                            motion[state.liftTarget] = nil
                        end

                        SetEntityCollision(carEntity, true, true)
                        SetEntityNoCollisionEntity(carEntity, truck, true)
                        SetEntityNoCollisionEntity(truck, carEntity, true)
                    end

                    if distance < Config.WheelLift.renderDistance then
                        waitMs = 0

                        local yaw = 0
                        if carEntity ~= 0 then
                            yaw = wrapAngle(GetEntityHeading(carEntity) - GetEntityHeading(truck))
                        end

                        drawLift(truck, state, current, yaw)

                        if carEntity ~= 0 then
                            drawDollies(carEntity, state)
                        end
                    end
                end
            else
                heights[netId] = nil
            end
        end

        for netId, record in pairs(carried) do
            if not nextCarried[netId] then
                if DoesEntityExist(record.car) and NetworkHasControlOfEntity(record.car)
                    and IsEntityAttachedToEntity(record.car, record.truck) then
                    api.freeCar(record.car)
                end

                motion[netId] = nil
                dollyMotion[netId] = nil
            end
        end

        carried = nextCarried
        Wait(waitMs)
    end
end)

AddEventHandler('onResourceStop', function(resourceName)
    if resourceName ~= GetCurrentResourceName() then
        return
    end

    FBBridge.removeVehicle('ts_flatbed_select_lift')

    for _, record in pairs(carried) do
        if DoesEntityExist(record.car) and NetworkHasControlOfEntity(record.car) then
            api.freeCar(record.car)
        end
    end
end)
