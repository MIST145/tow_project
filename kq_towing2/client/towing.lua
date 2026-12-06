local SHX0_1, SHX1_1, SHX2_1, SHX3_1
SHX0_1 = {}
SHX1_1 = nil
SHX2_1 = Citizen.CreateThread
function SHX3_1()

  local SHX0_2, SHX1_2, SHX2_2, SHX3_2, SHX4_2, SHX5_2, SHX6_2, SHX7_2, SHX8_2, SHX9_2, SHX10_2
  while true do
    SHX0_2 = 3000
    SHX1_2 = PlayerPedId
    SHX1_2 = SHX1_2()
    SHX2_2 = IsPedInAnyVehicle
    SHX3_2 = SHX1_2
    SHX2_2 = SHX2_2(SHX3_2)
    if SHX2_2 then
      SHX0_2 = 2000
      SHX2_2 = GetVehiclePedIsIn
      SHX3_2 = SHX1_2
      SHX2_2 = SHX2_2(SHX3_2)
      SHX3_2 = GetPedInVehicleSeat
      SHX4_2 = SHX2_2
      SHX5_2 = -1
      SHX3_2 = SHX3_2(SHX4_2, SHX5_2)
      if SHX3_2 == SHX1_2 then
        SHX0_2 = 500
        SHX3_2 = Entity
        SHX4_2 = SHX2_2
        SHX3_2 = SHX3_2(SHX4_2)
        SHX3_2 = SHX3_2.state
        SHX4_2 = SHX3_2.kq_attached_to
        if nil ~= SHX4_2 then
          SHX5_2 = DoesEntityExist
          SHX6_2 = SHX4_2
          SHX5_2 = SHX5_2(SHX6_2)
          if SHX5_2 then
            SHX5_2 = SHX0_1
            SHX5_2 = SHX5_2[SHX2_2]
            if not SHX5_2 then
              SHX5_2 = Config.maxTowingSpeed
              if SHX5_2 and SHX5_2 > 0 then
                SHX6_2 = SetEntityMaxSpeed
                SHX7_2 = SHX2_2
                SHX8_2 = SHX5_2 / 2.3
                SHX6_2(SHX7_2, SHX8_2)
                SHX6_2 = SHX0_1
                SHX6_2[SHX2_2] = true
              end
            end
            SHX5_2 = Config.toweeAutopilot
            if SHX5_2 then
              SHX5_2 = SHX3_2.kq_winch_sub
              if not SHX5_2 then
                SHX5_2 = Debug
                SHX6_2 = "Start autopilot check"
                SHX7_2 = SHX4_2
                SHX5_2(SHX6_2, SHX7_2)
                SHX5_2 = GetPedInVehicleSeat
                SHX6_2 = SHX4_2
                SHX7_2 = -1
                SHX5_2 = SHX5_2(SHX6_2, SHX7_2)
                if 0 == SHX5_2 then
                  SHX5_2 = Debug
                  SHX6_2 = "Get nearest player to entity"
                  SHX7_2 = SHX4_2
                  SHX5_2(SHX6_2, SHX7_2)
                  SHX5_2 = GetEntityCoords
                  SHX6_2 = SHX4_2
                  SHX5_2 = SHX5_2(SHX6_2)
                  SHX6_2 = GetNearestPlayerToEntity
                  SHX7_2 = SHX4_2
                  SHX6_2 = SHX6_2(SHX7_2)
                  if nil ~= SHX6_2 and SHX6_2 > 0 then
                    SHX7_2 = Debug
                    SHX8_2 = "No near player. Do autopilot logic"
                    SHX7_2(SHX8_2)
                    SHX7_2 = NetworkGetPlayerCoords
                    SHX7_2 = SHX7_2()
                    SHX8_2 = GetDistanceBetweenCoords
                    SHX9_2 = SHX5_2
                    SHX10_2 = SHX7_2
                    SHX8_2 = SHX8_2(SHX9_2, SHX10_2)
                    if SHX8_2 >= 4.0 then
                      SHX8_2 = Debug
                      SHX9_2 = "Get player distance"
                      SHX8_2(SHX9_2)
                      SHX8_2 = SHX1_1
                      if nil == SHX8_2 then
                        SHX8_2 = Debug
                        SHX9_2 = "Create new driver"
                        SHX8_2(SHX9_2)
                        SHX8_2 = CreateDriverPed
                        SHX9_2 = SHX2_2
                        SHX10_2 = SHX4_2
                        SHX8_2(SHX9_2, SHX10_2)
                      end
                    else
                      SHX8_2 = SHX1_1
                      if nil ~= SHX8_2 then
                        SHX8_2 = Debug
                        SHX9_2 = "Delete driver 1"
                        SHX8_2(SHX9_2)
                        SHX8_2 = DeletePed
                        SHX9_2 = SHX1_1
                        SHX8_2(SHX9_2)
                        SHX8_2 = nil
                        SHX1_1 = SHX8_2
                      end
                    end
                  end
                end
              end
            end
          end
        else
          SHX5_2 = SHX1_1
          if nil ~= SHX5_2 then
            SHX5_2 = Debug
            SHX6_2 = "Delete driver 2"
            SHX5_2(SHX6_2)
            SHX5_2 = DeletePed
            SHX6_2 = SHX1_1
            SHX5_2(SHX6_2)
            SHX5_2 = nil
            SHX1_1 = SHX5_2
          end
          SHX5_2 = SHX0_1
          SHX5_2 = SHX5_2[SHX2_2]
          if SHX5_2 then
            SHX5_2 = SetEntityMaxSpeed
            SHX6_2 = SHX2_2
            SHX7_2 = 9999.0
            SHX5_2(SHX6_2, SHX7_2)
            SHX5_2 = SHX0_1
            SHX5_2[SHX2_2] = false
            SHX5_2 = Citizen.CreateThread
            function SHX6_2()

              local SHX0_3, SHX1_3, SHX2_3
              SHX0_3 = Citizen.Wait
              SHX1_3 = 1000
              SHX0_3(SHX1_3)
              SHX0_3 = SetEntityMaxSpeed
              SHX1_3 = SHX2_2
              SHX2_3 = 9999.0
              SHX0_3(SHX1_3, SHX2_3)
            end
            SHX5_2(SHX6_2)
          end
        end
      else
        SHX3_2 = SHX1_1
        if nil ~= SHX3_2 then
          SHX3_2 = Debug
          SHX4_2 = "Delete driver 3"
          SHX3_2(SHX4_2)
          SHX3_2 = DeletePed
          SHX4_2 = SHX1_1
          SHX3_2(SHX4_2)
          SHX3_2 = nil
          SHX1_1 = SHX3_2
        end
      end
    else
      SHX2_2 = SHX1_1
      if nil ~= SHX2_2 then
        SHX2_2 = Debug
        SHX3_2 = "Delete driver 4"
        SHX2_2(SHX3_2)
        SHX2_2 = DeletePed
        SHX3_2 = SHX1_1
        SHX2_2(SHX3_2)
        SHX2_2 = nil
        SHX1_1 = SHX2_2
      end
    end
    SHX2_2 = Citizen.Wait
    SHX3_2 = SHX0_2
    SHX2_2(SHX3_2)
  end
end
SHX2_1(SHX3_1)
SHX2_1 = Citizen.CreateThread
function SHX3_1()

  local SHX0_2, SHX1_2, SHX2_2, SHX3_2, SHX4_2, SHX5_2, SHX6_2, SHX7_2, SHX8_2
  while true do
    SHX0_2 = 3000
    SHX1_2 = PlayerPedId
    SHX1_2 = SHX1_2()
    SHX2_2 = IsPedInAnyVehicle
    SHX3_2 = SHX1_2
    SHX2_2 = SHX2_2(SHX3_2)
    if SHX2_2 then
      SHX0_2 = 2000
      SHX2_2 = GetVehiclePedIsIn
      SHX3_2 = SHX1_2
      SHX2_2 = SHX2_2(SHX3_2)
      SHX3_2 = GetPedInVehicleSeat
      SHX4_2 = SHX2_2
      SHX5_2 = -1
      SHX3_2 = SHX3_2(SHX4_2, SHX5_2)
      if SHX3_2 == SHX1_2 then
        SHX0_2 = 500
        SHX3_2 = IsVehicleAttached
        SHX4_2 = SHX2_2
        SHX3_2 = SHX3_2(SHX4_2)
        if SHX3_2 then
          SHX0_2 = 1
          SHX4_2 = GetVehicleEngineHealth
          SHX5_2 = SHX2_2
          SHX4_2 = SHX4_2(SHX5_2)
          SHX5_2 = GetVehicleBodyHealth
          SHX6_2 = SHX2_2
          SHX5_2 = SHX5_2(SHX6_2)
          SHX4_2 = SHX4_2 + SHX5_2
          SHX5_2 = Debug
          SHX6_2 = SHX4_2
          SHX5_2(SHX6_2)
          if 2000.0 == SHX4_2 then
            SHX5_2 = DeleteRope
            SHX6_2 = SHX3_2
            SHX5_2(SHX6_2)
            SHX5_2 = SetVehicleBodyHealth
            SHX6_2 = SHX2_2
            SHX7_2 = GetVehicleBodyHealth
            SHX8_2 = SHX2_2
            SHX7_2 = SHX7_2(SHX8_2)
            SHX7_2 = SHX7_2 - 0.1
            SHX5_2(SHX6_2, SHX7_2)
            SHX5_2 = RefreshRopes
            SHX5_2()
          end
        end
      end
    end
    SHX2_2 = Citizen.Wait
    SHX3_2 = SHX0_2
    SHX2_2(SHX3_2)
  end
end
SHX2_1(SHX3_1)
function SHX2_1(SHX0_2)

  local SHX1_2, SHX2_2, SHX3_2, SHX4_2
  SHX1_2 = UseCache
  SHX2_2 = "IsVehicleAttached_"
  SHX3_2 = SHX0_2
  SHX2_2 = SHX2_2 .. SHX3_2
  function SHX3_2()

    local SHX0_3, SHX1_3
    SHX0_3 = Entity
    SHX1_3 = SHX0_2
    SHX0_3 = SHX0_3(SHX1_3)
    SHX0_3 = SHX0_3.state
    SHX1_3 = SHX0_3.kq_rope
    return SHX1_3
  end
  SHX4_2 = 500
  return SHX1_2(SHX2_2, SHX3_2, SHX4_2)
end
IsVehicleAttached = SHX2_1
SHX2_1 = Citizen.CreateThread
function SHX3_1()

  local SHX0_2, SHX1_2, SHX2_2, SHX3_2, SHX4_2, SHX5_2, SHX6_2
  while true do
    SHX0_2 = 2000
    SHX1_2 = IsPedGettingIntoAVehicle
    SHX2_2 = PlayerPedId
    SHX2_2, SHX3_2, SHX4_2, SHX5_2, SHX6_2 = SHX2_2()
    SHX1_2 = SHX1_2(SHX2_2, SHX3_2, SHX4_2, SHX5_2, SHX6_2)
    if SHX1_2 then
      SHX0_2 = 100
    end
    SHX1_2 = SHX1_1
    if nil ~= SHX1_2 then
      SHX1_2 = Debug
      SHX2_2 = "Driver ped exists, check if outside car or jacked"
      SHX3_2 = SHX1_1
      SHX1_2(SHX2_2, SHX3_2)
      SHX1_2 = IsPedInAnyVehicle
      SHX2_2 = SHX1_1
      SHX1_2 = SHX1_2(SHX2_2)
      if SHX1_2 then
        SHX1_2 = IsPedBeingJacked
        SHX2_2 = SHX1_1
        SHX1_2 = SHX1_2(SHX2_2)
        if not SHX1_2 then
          goto SHX_LABEL_35
        end
      end
      SHX1_2 = Debug
      SHX2_2 = "Delete driver 5"
      SHX1_2(SHX2_2)
      SHX1_2 = DeletePed
      SHX2_2 = SHX1_1
      SHX1_2(SHX2_2)
      SHX1_2 = nil
      SHX1_1 = SHX1_2
      goto SHX_LABEL_56
      ::SHX_LABEL_35::
      SHX1_2 = Debug
      SHX2_2 = "Get driver vehicle"
      SHX1_2(SHX2_2)
      SHX1_2 = GetVehiclePedIsIn
      SHX2_2 = SHX1_1
      SHX1_2 = SHX1_2(SHX2_2)
      SHX0_2 = 1
      SHX2_2 = SetVehicleEngineOn
      SHX3_2 = SHX1_2
      SHX4_2 = false
      SHX5_2 = true
      SHX6_2 = false
      SHX2_2(SHX3_2, SHX4_2, SHX5_2, SHX6_2)
      SHX2_2 = SetVehicleBrake
      SHX3_2 = SHX1_2
      SHX4_2 = false
      SHX2_2(SHX3_2, SHX4_2)
      SHX2_2 = SetVehicleHandbrake
      SHX3_2 = SHX1_2
      SHX4_2 = false
      SHX2_2(SHX3_2, SHX4_2)
    end
    ::SHX_LABEL_56::
    SHX1_2 = Citizen.Wait
    SHX2_2 = SHX0_2
    SHX1_2(SHX2_2)
  end
end
SHX2_1(SHX3_1)
function SHX2_1(SHX0_2, SHX1_2)

  local SHX2_2, SHX3_2, SHX4_2, SHX5_2, SHX6_2, SHX7_2, SHX8_2, SHX9_2
  SHX2_2 = Config.toweeAutopilot
  if not SHX2_2 then
    return
  end
  SHX2_2 = "a_c_rabbit_01"
  SHX3_2 = Debug
  SHX4_2 = "request ped model"
  SHX3_2(SHX4_2)
  SHX3_2 = DoRequestModel
  SHX4_2 = SHX2_2
  SHX3_2(SHX4_2)
  SHX3_2 = Debug
  SHX4_2 = "vehs"
  SHX5_2 = SHX0_2
  SHX6_2 = SHX1_2
  SHX3_2(SHX4_2, SHX5_2, SHX6_2)
  SHX3_2 = GetPedInVehicleSeat
  SHX4_2 = SHX1_2
  SHX5_2 = -1
  SHX3_2 = SHX3_2(SHX4_2, SHX5_2)
  if 0 == SHX3_2 then
    SHX3_2 = CreatePedInsideVehicle
    SHX4_2 = SHX1_2
    SHX5_2 = 4
    SHX6_2 = SHX2_2
    SHX7_2 = -1
    SHX8_2 = false
    SHX9_2 = false
    SHX3_2 = SHX3_2(SHX4_2, SHX5_2, SHX6_2, SHX7_2, SHX8_2, SHX9_2)
    SHX1_1 = SHX3_2
    SHX3_2 = SetModelAsNoLongerNeeded
    SHX4_2 = SHX2_2
    SHX3_2(SHX4_2)
    SHX3_2 = SetPedConfigFlag
    SHX4_2 = SHX1_1
    SHX5_2 = 429
    SHX6_2 = true
    SHX3_2(SHX4_2, SHX5_2, SHX6_2)
    SHX3_2 = SetEntityVisible
    SHX4_2 = SHX1_1
    SHX5_2 = false
    SHX6_2 = 0
    SHX3_2(SHX4_2, SHX5_2, SHX6_2)
    SHX3_2 = SetPedCanRagdoll
    SHX4_2 = SHX1_1
    SHX5_2 = false
    SHX3_2(SHX4_2, SHX5_2)
    SHX3_2 = SetEntityInvincible
    SHX4_2 = SHX1_1
    SHX5_2 = true
    SHX3_2(SHX4_2, SHX5_2)
    SHX3_2 = TaskVehicleFollow
    SHX4_2 = SHX1_1
    SHX5_2 = SHX1_2
    SHX6_2 = SHX0_2
    SHX7_2 = Config.maxTowingSpeed
    SHX7_2 = SHX7_2 * 2
    SHX8_2 = 16777216
    SHX9_2 = 8
    SHX3_2(SHX4_2, SHX5_2, SHX6_2, SHX7_2, SHX8_2, SHX9_2)
    SHX3_2 = Citizen.CreateThread
    function SHX4_2()

      local SHX0_3, SHX1_3, SHX2_3, SHX3_3, SHX4_3, SHX5_3
      SHX0_3 = 2500
      while SHX0_3 > 0 do
        SHX0_3 = SHX0_3 - 20
        SHX1_3 = Debug
        SHX2_3 = "Set vehicle engine off"
        SHX3_3 = SHX1_2
        SHX1_3(SHX2_3, SHX3_3)
        SHX1_3 = SetVehicleEngineOn
        SHX2_3 = SHX1_2
        SHX3_3 = false
        SHX4_3 = true
        SHX5_3 = false
        SHX1_3(SHX2_3, SHX3_3, SHX4_3, SHX5_3)
        SHX1_3 = Citizen.Wait
        SHX2_3 = 20
        SHX1_3(SHX2_3)
      end
    end
    SHX3_2(SHX4_2)
  end
end
CreateDriverPed = SHX2_1
