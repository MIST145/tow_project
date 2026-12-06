local SHX0_1, SHX1_1
function SHX0_1(SHX0_2)

  local SHX1_2, SHX2_2, SHX3_2, SHX4_2
  SHX1_2 = UseCache
  SHX2_2 = "entity_state_"
  SHX3_2 = SHX0_2
  SHX2_2 = SHX2_2 .. SHX3_2
  function SHX3_2()

    local SHX0_3, SHX1_3
    SHX0_3 = Entity
    SHX1_3 = SHX0_2
    SHX0_3 = SHX0_3(SHX1_3)
    SHX0_3 = SHX0_3.state
    return SHX0_3
  end
  SHX4_2 = 500
  return SHX1_2(SHX2_2, SHX3_2, SHX4_2)
end
GetEntityState = SHX0_1
function SHX0_1(SHX0_2)

  local SHX1_2, SHX2_2, SHX3_2, SHX4_2
  SHX1_2 = UseCache
  SHX2_2 = "rope_length_"
  SHX3_2 = SHX0_2
  SHX2_2 = SHX2_2 .. SHX3_2
  function SHX3_2()

    local SHX0_3, SHX1_3
    SHX0_3 = DoesRopeExist
    SHX1_3 = SHX0_2
    SHX0_3 = SHX0_3(SHX1_3)
    if not SHX0_3 then
      SHX0_3 = 0
      return SHX0_3
    end
    SHX0_3 = RopeGetDistanceBetweenEnds
    SHX1_3 = SHX0_2
    return SHX0_3(SHX1_3)
  end
  SHX4_2 = 500
  return SHX1_2(SHX2_2, SHX3_2, SHX4_2)
end
GetRopeLength = SHX0_1
function SHX0_1(SHX0_2)

  local SHX1_2, SHX2_2, SHX3_2, SHX4_2
  SHX1_2 = UseCache
  SHX2_2 = "hasWinch_"
  SHX3_2 = SHX0_2
  SHX2_2 = SHX2_2 .. SHX3_2
  function SHX3_2()

    local SHX0_3, SHX1_3
    SHX0_3 = Entity
    SHX1_3 = SHX0_2
    SHX0_3 = SHX0_3(SHX1_3)
    SHX0_3 = SHX0_3.state.kq_winch
    return SHX0_3
  end
  SHX4_2 = 3000
  return SHX1_2(SHX2_2, SHX3_2, SHX4_2)
end
DoesVehicleHaveWinch = SHX0_1
function SHX0_1(SHX0_2)

  local SHX1_2
  if SHX0_2 then
    SHX1_2 = Config.winchLength
    if SHX1_2 then
      SHX1_2 = Config.winchLength
      return SHX1_2
    end
  end
  SHX1_2 = Config.ropeLength
  return SHX1_2
end
GetMaxLength = SHX0_1
function SHX0_1(SHX0_2)

  local SHX1_2, SHX2_2, SHX3_2, SHX4_2, SHX5_2, SHX6_2, SHX7_2, SHX8_2, SHX9_2
  SHX1_2 = PlayerPedId
  SHX1_2 = SHX1_2()
  SHX2_2 = GetEntityCoords
  SHX3_2 = SHX1_2
  SHX2_2 = SHX2_2(SHX3_2)
  SHX3_2 = 0
  SHX4_2 = SHX0_2.z
  SHX5_2 = SHX2_2.z
  SHX5_2 = SHX5_2 - 0.2
  if SHX4_2 > SHX5_2 then
    SHX3_2 = 16
  end
  SHX4_2 = ClearPedTasks
  SHX5_2 = SHX1_2
  SHX4_2(SHX5_2)
  SHX4_2 = Citizen.Wait
  SHX5_2 = 200
  SHX4_2(SHX5_2)
  SHX4_2 = TaskTurnPedToFaceCoord
  SHX5_2 = SHX1_2
  SHX6_2 = SHX0_2
  SHX7_2 = 1000
  SHX8_2 = 1
  SHX9_2 = 1
  SHX4_2(SHX5_2, SHX6_2, SHX7_2, SHX8_2, SHX9_2)
  SHX4_2 = Citizen.Wait
  SHX5_2 = 1000
  SHX4_2(SHX5_2)
  SHX4_2 = PlayAnim
  SHX5_2 = "mp_car_bomb"
  SHX6_2 = "car_bomb_mechanic"
  SHX7_2 = SHX3_2
  SHX4_2(SHX5_2, SHX6_2, SHX7_2)
  SHX4_2 = Citizen.Wait
  SHX5_2 = 2000
  SHX4_2(SHX5_2)
  SHX4_2 = ClearPedTasks
  SHX5_2 = SHX1_2
  SHX4_2(SHX5_2)
end
PlayRopeTieAnimation = SHX0_1
function SHX0_1(SHX0_2)

  local SHX1_2, SHX2_2
  SHX1_2 = Citizen.CreateThread
  function SHX2_2()

    local SHX0_3, SHX1_3, SHX2_3, SHX3_3, SHX4_3, SHX5_3, SHX6_3, SHX7_3, SHX8_3
    SHX0_3 = PlayerPedId
    SHX0_3 = SHX0_3()
    SHX1_3 = GetEntityCoords
    SHX2_3 = SHX0_3
    SHX1_3 = SHX1_3(SHX2_3)
    SHX2_3 = 0
    SHX3_3 = SHX0_2.z
    SHX4_3 = SHX1_3.z
    SHX4_3 = SHX4_3 - 0.2
    if SHX3_3 > SHX4_3 then
      SHX2_3 = 16
    end
    SHX3_3 = ClearPedTasks
    SHX4_3 = SHX0_3
    SHX3_3(SHX4_3)
    SHX3_3 = Citizen.Wait
    SHX4_3 = 200
    SHX3_3(SHX4_3)
    SHX3_3 = TaskTurnPedToFaceCoord
    SHX4_3 = SHX0_3
    SHX5_3 = SHX0_2
    SHX6_3 = 1000
    SHX7_3 = 1
    SHX8_3 = 1
    SHX3_3(SHX4_3, SHX5_3, SHX6_3, SHX7_3, SHX8_3)
    SHX3_3 = Citizen.Wait
    SHX4_3 = 1000
    SHX3_3(SHX4_3)
    SHX3_3 = PlayAnim
    SHX4_3 = "mp_car_bomb"
    SHX5_3 = "car_bomb_mechanic"
    SHX6_3 = SHX2_3
    SHX3_3(SHX4_3, SHX5_3, SHX6_3)
  end
  SHX1_2(SHX2_2)
end
PlayRopeUntieAnimation = SHX0_1
function SHX0_1(SHX0_2, SHX1_2, SHX2_2, SHX3_2)

  local SHX4_2, SHX5_2, SHX6_2, SHX7_2, SHX8_2, SHX9_2, SHX10_2, SHX11_2, SHX12_2, SHX13_2
  SHX4_2 = vector3
  SHX5_2 = SHX0_2
  SHX6_2 = SHX1_2
  SHX7_2 = SHX2_2
  SHX4_2 = SHX4_2(SHX5_2, SHX6_2, SHX7_2)
  SHX5_2 = GetGamePool
  SHX6_2 = "CVehicle"
  SHX5_2 = SHX5_2(SHX6_2)
  SHX6_2 = -1
  SHX7_2 = -1
  SHX8_2 = 1
  SHX9_2 = #SHX5_2
  SHX10_2 = 1
  for SHX11_2 = SHX8_2, SHX9_2, SHX10_2 do
    SHX12_2 = GetEntityCoords
    SHX13_2 = SHX5_2[SHX11_2]
    SHX12_2 = SHX12_2(SHX13_2)
    SHX13_2 = SHX12_2 - SHX4_2
    SHX13_2 = #SHX13_2
    if -1 == SHX6_2 or SHX6_2 > SHX13_2 and SHX3_2 >= SHX13_2 then
      SHX7_2 = SHX5_2[SHX11_2]
      SHX6_2 = SHX13_2
    end
  end
  SHX8_2 = SHX7_2
  SHX9_2 = SHX6_2
  return SHX8_2, SHX9_2
end
GetNearestVehicle = SHX0_1
function SHX0_1(SHX0_2, SHX1_2)

  local SHX2_2, SHX3_2, SHX4_2, SHX5_2, SHX6_2, SHX7_2, SHX8_2
  SHX2_2 = ipairs
  SHX3_2 = SHX0_2
  SHX2_2, SHX3_2, SHX4_2, SHX5_2 = SHX2_2(SHX3_2)
  for SHX6_2, SHX7_2 in SHX2_2, SHX3_2, SHX4_2, SHX5_2 do
    if SHX7_2 == SHX1_2 then
      SHX8_2 = true
      return SHX8_2
    end
  end
  SHX2_2 = false
  return SHX2_2
end
Contains = SHX0_1
function SHX0_1(...)

  local SHX0_2, SHX1_2
  SHX0_2 = Config.debug
  if SHX0_2 then
    SHX0_2 = print
    SHX1_2 = ...
    SHX0_2(SHX1_2)
  end
end
Debug = SHX0_1
function SHX0_1(SHX0_2)

  local SHX1_2, SHX2_2, SHX3_2, SHX4_2
  SHX1_2 = GetHashKey
  SHX2_2 = SHX0_2
  SHX1_2 = SHX1_2(SHX2_2)
  SHX2_2 = RequestModel
  SHX3_2 = SHX1_2
  SHX2_2(SHX3_2)
  SHX2_2 = 0
  while true do
    SHX3_2 = HasModelLoaded
    SHX4_2 = SHX1_2
    SHX3_2 = SHX3_2(SHX4_2)
    if not (not SHX3_2 and SHX2_2 < 100) then
      break
    end
    SHX3_2 = Citizen.Wait
    SHX4_2 = 10
    SHX3_2(SHX4_2)
    SHX2_2 = SHX2_2 + 1
  end
end
DoRequestModel = SHX0_1
function SHX0_1(SHX0_2, SHX1_2)

  local SHX2_2, SHX3_2, SHX4_2, SHX5_2, SHX6_2, SHX7_2, SHX8_2, SHX9_2, SHX10_2, SHX11_2, SHX12_2, SHX13_2, SHX14_2, SHX15_2, SHX16_2, SHX17_2, SHX18_2, SHX19_2, SHX20_2, SHX21_2, SHX22_2, SHX23_2, SHX24_2
  SHX2_2 = {}
  SHX3_2 = "attach_male"
  SHX4_2 = "neon_f"
  SHX5_2 = "overheat"
  SHX6_2 = "overheat2"
  SHX7_2 = "overheat_2"
  SHX8_2 = "rope_attach_a"
  SHX9_2 = "rope_attach_b"
  SHX10_2 = "overheat"
  SHX11_2 = "engine"
  SHX12_2 = "bonnet"
  SHX13_2 = "bumper_f"
  SHX14_2 = "transmission_f"
  SHX15_2 = "attach_female"
  SHX16_2 = "neon_b"
  SHX17_2 = "tow_arm"
  SHX18_2 = "tow_mount_a"
  SHX19_2 = "tow_mount_b"
  SHX20_2 = "bumper_r"
  SHX21_2 = "exhaust"
  SHX22_2 = "boot"
  SHX23_2 = "petroltank"
  SHX24_2 = "chassis_dummy"
  SHX2_2[1] = SHX3_2
  SHX2_2[2] = SHX4_2
  SHX2_2[3] = SHX5_2
  SHX2_2[4] = SHX6_2
  SHX2_2[5] = SHX7_2
  SHX2_2[6] = SHX8_2
  SHX2_2[7] = SHX9_2
  SHX2_2[8] = SHX10_2
  SHX2_2[9] = SHX11_2
  SHX2_2[10] = SHX12_2
  SHX2_2[11] = SHX13_2
  SHX2_2[12] = SHX14_2
  SHX2_2[13] = SHX15_2
  SHX2_2[14] = SHX16_2
  SHX2_2[15] = SHX17_2
  SHX2_2[16] = SHX18_2
  SHX2_2[17] = SHX19_2
  SHX2_2[18] = SHX20_2
  SHX2_2[19] = SHX21_2
  SHX2_2[20] = SHX22_2
  SHX2_2[21] = SHX23_2
  SHX2_2[22] = SHX24_2
  SHX3_2 = 999.9
  SHX4_2 = "chassis_dummy"
  SHX5_2 = pairs
  SHX6_2 = SHX2_2
  SHX5_2, SHX6_2, SHX7_2, SHX8_2 = SHX5_2(SHX6_2)
  for SHX9_2, SHX10_2 in SHX5_2, SHX6_2, SHX7_2, SHX8_2 do
    SHX11_2 = GetWorldPositionOfEntityBone
    SHX12_2 = SHX0_2
    SHX13_2 = GetEntityBoneIndexByName
    SHX14_2 = SHX0_2
    SHX15_2 = SHX10_2
    SHX13_2, SHX14_2, SHX15_2, SHX16_2, SHX17_2, SHX18_2, SHX19_2, SHX20_2, SHX21_2, SHX22_2, SHX23_2, SHX24_2 = SHX13_2(SHX14_2, SHX15_2)
    SHX11_2 = SHX11_2(SHX12_2, SHX13_2, SHX14_2, SHX15_2, SHX16_2, SHX17_2, SHX18_2, SHX19_2, SHX20_2, SHX21_2, SHX22_2, SHX23_2, SHX24_2)
    SHX12_2 = SHX11_2.x
    if 0.0 ~= SHX12_2 then
      SHX12_2 = SHX11_2.x
      if 0 ~= SHX12_2 then
        SHX12_2 = SHX11_2.x
        if nil ~= SHX12_2 then
          SHX12_2 = SHX11_2.x
          if not (SHX12_2 > 20.0) then
            SHX12_2 = SHX11_2.x
            if not (SHX12_2 < -20) then
              SHX12_2 = SHX11_2.z
              if not (SHX12_2 > 20) then
                SHX12_2 = SHX11_2.z
                if not (SHX12_2 < -20) then
                  goto SHX_LABEL_69
                end
              end
            end
          end
          SHX12_2 = GetDistanceBetweenCoords
          SHX13_2 = SHX1_2
          SHX14_2 = SHX11_2
          SHX15_2 = true
          SHX12_2 = SHX12_2(SHX13_2, SHX14_2, SHX15_2)
          if SHX3_2 > SHX12_2 then
            SHX3_2 = SHX12_2
            SHX4_2 = SHX10_2
          end
        end
      end
    end
    ::SHX_LABEL_69::
  end
  return SHX4_2
end
GetNearBone = SHX0_1
function SHX0_1(SHX0_2)

  local SHX1_2
  SHX1_2 = Locale
  if SHX1_2 then
    SHX1_2 = Locale
    SHX1_2 = SHX1_2[SHX0_2]
    if SHX1_2 then
      SHX1_2 = Locale
      SHX1_2 = SHX1_2[SHX0_2]
      return SHX1_2
    end
  end
  return SHX0_2
end
L = SHX0_1
