-- Original file: shared/config_version.lua
FBConfigValid = true

local function fail(message)
    FBConfigValid = false
    print('^1[ts_flatbed] ' .. message .. '^7')
end

if Config.Version ~= '1.1.2' then
    fail(string.format(
        'Config version %s; required: 1.1.2. Use the new config.lua and re-apply your own settings.',
        tostring(Config.Version or 'missing')
    ))
    return
end

local function validateNumber(name, value, minimum, maximum)
    if type(value) ~= 'number' or value ~= value or value < minimum or maximum < value then
        fail(name .. ': expected a number between ' .. minimum .. ' and ' .. maximum)
    end
end

if type(Config.Timing) ~= 'table' then
    fail('Config.Timing is missing or is not a table.')
else
    validateNumber('Config.Timing.ModelLoad', Config.Timing.ModelLoad, 1, 600000)
    validateNumber('Config.Timing.Restore', Config.Timing.Restore, 1, 600000)
    validateNumber('Config.Timing.Selection', Config.Timing.Selection, 1, 600000)
    validateNumber('Config.Timing.Secure', Config.Timing.Secure, 1, 600000)
    validateNumber('Config.Timing.MinimumWinch', Config.Timing.MinimumWinch, 1, 600000)
    validateNumber('Config.Timing.RampAndHook', Config.Timing.RampAndHook, 1, 600000)
    validateNumber('Config.Timing.WheelLift', Config.Timing.WheelLift, 1, 600000)
    validateNumber('Config.Timing.LiftGrace', Config.Timing.LiftGrace, 1, 600000)
    validateNumber('Config.Timing.ObstacleCheck', Config.Timing.ObstacleCheck, 1, 600000)
    validateNumber('Config.Timing.SnapshotRate', Config.Timing.SnapshotRate, 1, 600000)
    validateNumber('Config.Timing.ActionRate', Config.Timing.ActionRate, 1, 600000)
    validateNumber('Config.Timing.OperationReserve', Config.Timing.OperationReserve, 1, 600000)
end

if type(Config.SpeedLimits) ~= 'table' then
    fail('Config.SpeedLimits is missing or is not a table.')
else
    validateNumber('Config.SpeedLimits.Truck', Config.SpeedLimits.Truck, 0, 10)
    validateNumber('Config.SpeedLimits.LiftTruck', Config.SpeedLimits.LiftTruck, 0, 10)
    validateNumber('Config.SpeedLimits.Cargo', Config.SpeedLimits.Cargo, 0, 10)
    validateNumber('Config.SpeedLimits.ServerCargo', Config.SpeedLimits.ServerCargo, 0, 10)
    validateNumber('Config.SpeedLimits.LiftCargo', Config.SpeedLimits.LiftCargo, 0, 10)
end

if type(Config.Alignment) ~= 'table' then
    fail('Config.Alignment is missing or is not a table.')
else
    validateNumber('Config.Alignment.SecureSide', Config.Alignment.SecureSide, 0, 30)
    validateNumber('Config.Alignment.DeckEdge', Config.Alignment.DeckEdge, 0, 30)
    validateNumber('Config.Alignment.DeckHeight', Config.Alignment.DeckHeight, 0, 30)
    validateNumber('Config.Alignment.HookSide', Config.Alignment.HookSide, 0, 30)
    validateNumber('Config.Alignment.HookFront', Config.Alignment.HookFront, 0, 30)
    validateNumber('Config.Alignment.Heading', Config.Alignment.Heading, 0, 180)
    validateNumber('Config.Alignment.ServerSide', Config.Alignment.ServerSide, 0, 30)
    validateNumber('Config.Alignment.ServerHeading', Config.Alignment.ServerHeading, 0, 180)
    validateNumber('Config.Alignment.HookBehind', Config.Alignment.HookBehind, 0, 30)
    validateNumber('Config.Alignment.LiftSide', Config.Alignment.LiftSide, 0, 30)
    validateNumber('Config.Alignment.LiftLongitudinal', Config.Alignment.LiftLongitudinal, 0, 30)
    validateNumber('Config.Alignment.LiftHeight', Config.Alignment.LiftHeight, 0, 30)
    validateNumber('Config.Alignment.Finish', Config.Alignment.Finish, 0, 30)
end

validateNumber('Config.OperationTimeout', Config.OperationTimeout, 1, 3600000)
validateNumber('Config.PullSpeed', Config.PullSpeed, 0.01, 20)

if FBConfigValid then
    local minimumTimeout = Config.Timing.OperationReserve + math.max(Config.Timing.Secure, Config.Timing.MinimumWinch)
    if Config.OperationTimeout <= minimumTimeout then
        fail('OperationTimeout must be greater than OperationReserve plus Secure/MinimumWinch.')
    end

    if Config.SpeedLimits.ServerCargo < Config.SpeedLimits.Cargo
        or Config.Alignment.ServerHeading < Config.Alignment.Heading
        or Config.Alignment.ServerSide < math.max(Config.Alignment.SecureSide, Config.Alignment.HookSide) then
        fail('Server margins must not be stricter than the corresponding client margins.')
    end
end
