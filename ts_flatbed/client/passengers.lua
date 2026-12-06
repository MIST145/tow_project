-- Original file: client/passengers.lua
local flatbed = FlatbedClient
if not flatbed then
    return
end

-- Driving controls disabled for the truck driver while a car is being winched.
local DISABLED_DRIVING_CONTROLS = { 59, 60, 63, 64, 71, 72, 76 }

local attachedCargo = nil

CreateThread(function()
    while true do
        local waitMs = 200
        local ped = PlayerPedId()
        local newState = nil
        local playerVehicle = GetVehiclePedIsIn(ped, false)

        if playerVehicle ~= 0 then
            local playerNet = flatbed.net(playerVehicle)

            for truckNet, record in pairs(flatbed.states()) do
                local isTarget = record.target == playerNet
                local isLiftTarget = record.lift and record.liftTarget == playerNet

                if isTarget or isLiftTarget then
                    local truck = flatbed.entity(truckNet)
                    if truck == 0 then
                        break
                    end

                    waitMs = 0

                    if GetPedInVehicleSeat(playerVehicle, -1) == ped then
                        for _, control in ipairs(DISABLED_DRIVING_CONTROLS) do
                            DisableControlAction(0, control, true)
                        end
                    end

                    if not isTarget or not NetworkHasControlOfEntity(playerVehicle) then
                        break
                    end

                    local load = record.load
                    local alreadyAttached = attachedCargo
                        and attachedCargo.car == playerVehicle
                        and attachedCargo.truck == truck
                        and attachedCargo.x == load.x
                        and attachedCargo.y == load.y
                        and attachedCargo.z == load.z
                        and IsEntityAttachedToEntity(playerVehicle, truck)

                    if not alreadyAttached then
                        flatbed.attachCargo(playerVehicle, truck, load, 0)
                    end

                    newState = { car = playerVehicle, truck = truck, x = load.x, y = load.y, z = load.z }
                    SetVehicleHandbrake(playerVehicle, true)
                    break
                end
            end
        end

        attachedCargo = newState
        Wait(waitMs)
    end
end)
