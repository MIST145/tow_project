-- Original file: shared/math.lua
FB = {}

-- Returns true when value is a finite number inside the optional bounds [low, high].
FB.finite = function(value, low, high)
    if type(value) ~= 'number' or value ~= value or value == math.huge or value == -math.huge then
        return false
    end

    if low and value < low then
        return false
    end

    if high and value > high then
        return false
    end

    return true
end

FB.clamp = function(value, minimum, maximum)
    return math.max(minimum, math.min(maximum, value))
end

FB.lerp = function(a, b, t)
    return a + (b - a) * t
end

-- Pitch angle (radians) of the lifting line between two heights over a horizontal span.
FB.liftPitch = function(span, fromHeight, toHeight, lift)
    local dy = fromHeight - toHeight
    local length = math.sqrt(span * span + dy * dy)
    return math.asin(FB.clamp(lift / length, -0.95, 0.95)) - math.atan(dy, span)
end

-- Deck height at a longitudinal position along the bed.
FB.surface = function(y, geometry)
    local ratio = (y - geometry.toeY) / (geometry.rearY - geometry.toeY)
    return FB.lerp(geometry.groundZ, geometry.deckZ, FB.clamp(ratio, 0.0, 1.0))
end

-- Deck height and tilt (degrees) at a position across the vehicle width.
FB.pose = function(y, geometry, halfSpan, offset)
    local frontZ = FB.surface(y + halfSpan, geometry)
    local rearZ = FB.surface(y - halfSpan, geometry)
    local angle = math.atan(frontZ - rearZ, halfSpan * 2)
    local z = (frontZ + rearZ) * 0.5 - offset * math.cos(angle) + Config.Defaults.cargoLift
    return z, math.deg(angle)
end

FB.validGeometry = function(geometry)
    if type(geometry) ~= 'table' then
        return false
    end

    local keys = { 'rearY', 'toeY', 'deckZ', 'groundZ', 'loadY', 'frontY', 'rampX', 'rampY', 'rampZ', 'rampPitch', 'rampYaw' }
    for _, key in ipairs(keys) do
        local bound = key == 'rampYaw' and 360 or 30
        if not FB.finite(geometry[key], -bound, bound) then
            return false
        end
    end

    return geometry.rearY - geometry.toeY >= 1
end

-- Computes the load position and deck height for a vehicle on the bed.
-- With strict = true it also returns an error message when the vehicle does not fit.
FB.cargoPlan = function(bed, car, geometry, strict)
    local dy = car.y - bed.y
    local dx = car.x - bed.x
    local tolerance = Config.CargoSizeTolerance or 0.15

    local rearOffset = geometry.rearY - bed.y
    local frontOffset = geometry.frontY - car.y

    local loadY = geometry.loadY
    if rearOffset <= frontOffset then
        loadY = FB.clamp(loadY, rearOffset, frontOffset)
    end

    local deckZ = geometry.deckZ - bed.z + Config.Defaults.cargoLift

    if not strict then
        return { y = loadY, z = deckZ }
    end

    if dy > Config.MaxCargoLength + tolerance or dx > Config.MaxCargoWidth + tolerance then
        return nil, string.format(
            'Measured vehicle: %.2f m long, %.2f m wide. Configured maxima: %.2f x %.2f m (+ %.2f m measurement margin). Check the model dimensions and config.',
            dy, dx, Config.MaxCargoLength, Config.MaxCargoWidth, tolerance
        )
    end

    if rearOffset > frontOffset then
        return nil, string.format(
            'Vehicle is %.2f m long; configured cargo bed is %.2f m. Check the rear and front edges with /flatbedafstellen.',
            dy, geometry.frontY - geometry.rearY
        )
    end

    return { y = loadY, z = deckZ }
end
