local SHX0_1, SHX1_1
function SHX0_1(SHX0_2, SHX1_2)

  local SHX2_2, SHX3_2, SHX4_2, SHX5_2, SHX6_2, SHX7_2, SHX8_2, SHX9_2, SHX10_2, SHX11_2, SHX12_2, SHX13_2
  while true do
    SHX2_2 = PLACING_ROPE
    if not SHX2_2 then
      break
    end
    SHX2_2 = GetEntityCoords
    SHX3_2 = PlayerPedId
    SHX3_2, SHX4_2, SHX5_2, SHX6_2, SHX7_2, SHX8_2, SHX9_2, SHX10_2, SHX11_2, SHX12_2, SHX13_2 = SHX3_2()
    SHX2_2 = SHX2_2(SHX3_2, SHX4_2, SHX5_2, SHX6_2, SHX7_2, SHX8_2, SHX9_2, SHX10_2, SHX11_2, SHX12_2, SHX13_2)
    SHX3_2 = RayCast
    SHX4_2 = 10
    SHX3_2, SHX4_2, SHX5_2 = SHX3_2(SHX4_2)
    if SHX3_2 then
      SHX6_2 = GetDistanceBetweenCoords
      SHX7_2 = SHX2_2
      SHX8_2 = SHX4_2
      SHX9_2 = true
      SHX6_2 = SHX6_2(SHX7_2, SHX8_2, SHX9_2)
      if SHX0_2 < SHX6_2 then
        SHX7_2 = DrawSphere
        SHX8_2 = SHX4_2
        SHX9_2 = 0.03
        SHX10_2 = 255
        SHX11_2 = 100
        SHX12_2 = 100
        SHX13_2 = 0.5
        SHX7_2(SHX8_2, SHX9_2, SHX10_2, SHX11_2, SHX12_2, SHX13_2)
        if SHX1_2 then
          SHX7_2 = Config.inputType
          if "top-left" == SHX7_2 then
            SHX7_2 = KeybindTip
            SHX8_2 = L
            SHX9_2 = "Press ~{INPUT}~ to cancel"
            SHX8_2 = SHX8_2(SHX9_2)
            SHX9_2 = "\n"
            SHX10_2 = L
            SHX11_2 = "~r~Too far"
            SHX10_2 = SHX10_2(SHX11_2)
            SHX8_2 = SHX8_2 .. SHX9_2 .. SHX10_2
            SHX9_2 = SHX8_2
            SHX8_2 = SHX8_2.gsub
            SHX10_2 = "{INPUT}"
            SHX11_2 = Config.keybinds.cancel.name
            SHX8_2, SHX9_2, SHX10_2, SHX11_2, SHX12_2, SHX13_2 = SHX8_2(SHX9_2, SHX10_2, SHX11_2)
            SHX7_2(SHX8_2, SHX9_2, SHX10_2, SHX11_2, SHX12_2, SHX13_2)
          else
            SHX7_2 = Draw3DText
            SHX8_2 = SHX4_2
            SHX9_2 = L
            SHX10_2 = "~r~Too far"
            SHX9_2 = SHX9_2(SHX10_2)
            SHX10_2 = 0.05
            SHX7_2(SHX8_2, SHX9_2, SHX10_2)
          end
        end
      else
        SHX7_2 = IsEntityAVehicle
        SHX8_2 = SHX5_2
        SHX7_2 = SHX7_2(SHX8_2)
        if not SHX7_2 then
          SHX7_2 = AreCoordsOnGround
          SHX8_2 = SHX4_2
          SHX7_2 = SHX7_2(SHX8_2)
          if SHX7_2 then
            SHX7_2 = DrawSphere
            SHX8_2 = SHX4_2
            SHX9_2 = 0.03
            SHX10_2 = 255
            SHX11_2 = 150
            SHX12_2 = 70
            SHX13_2 = 0.5
            SHX7_2(SHX8_2, SHX9_2, SHX10_2, SHX11_2, SHX12_2, SHX13_2)
            if SHX1_2 then
              SHX7_2 = Config.inputType
              if "top-left" == SHX7_2 then
                SHX7_2 = KeybindTip
                SHX8_2 = L
                SHX9_2 = "Press ~{INPUT}~ to cancel"
                SHX8_2 = SHX8_2(SHX9_2)
                SHX9_2 = "\n"
                SHX10_2 = L
                SHX11_2 = "~y~You can not tie the rope to the ground"
                SHX10_2 = SHX10_2(SHX11_2)
                SHX8_2 = SHX8_2 .. SHX9_2 .. SHX10_2
                SHX9_2 = SHX8_2
                SHX8_2 = SHX8_2.gsub
                SHX10_2 = "{INPUT}"
                SHX11_2 = Config.keybinds.cancel.name
                SHX8_2, SHX9_2, SHX10_2, SHX11_2, SHX12_2, SHX13_2 = SHX8_2(SHX9_2, SHX10_2, SHX11_2)
                SHX7_2(SHX8_2, SHX9_2, SHX10_2, SHX11_2, SHX12_2, SHX13_2)
              else
                SHX7_2 = Draw3DText
                SHX8_2 = SHX4_2
                SHX9_2 = L
                SHX10_2 = "~y~You can not tie the rope to the ground"
                SHX9_2 = SHX9_2(SHX10_2)
                SHX10_2 = 0.05
                SHX7_2(SHX8_2, SHX9_2, SHX10_2)
              end
            end
          end
        else
          SHX7_2 = Contains
          SHX8_2 = Config.blacklistedClasses
          SHX9_2 = GetVehicleClass
          SHX10_2 = SHX5_2
          SHX9_2, SHX10_2, SHX11_2, SHX12_2, SHX13_2 = SHX9_2(SHX10_2)
          SHX7_2 = SHX7_2(SHX8_2, SHX9_2, SHX10_2, SHX11_2, SHX12_2, SHX13_2)
          if not SHX7_2 then
            SHX7_2 = Config.disallowLockedVehicles
            if not SHX7_2 then
              goto SHX_LABEL_168
            end
            SHX7_2 = IsVehicleLocked
            SHX8_2 = SHX5_2
            SHX7_2 = SHX7_2(SHX8_2)
            if not SHX7_2 then
              goto SHX_LABEL_168
            end
          end
          SHX7_2 = DrawSphere
          SHX8_2 = SHX4_2
          SHX9_2 = 0.03
          SHX10_2 = 255
          SHX11_2 = 100
          SHX12_2 = 100
          SHX13_2 = 0.5
          SHX7_2(SHX8_2, SHX9_2, SHX10_2, SHX11_2, SHX12_2, SHX13_2)
          if SHX1_2 then
            SHX7_2 = Config.inputType
            if "top-left" == SHX7_2 then
              SHX7_2 = KeybindTip
              SHX8_2 = L
              SHX9_2 = "Press ~{INPUT}~ to cancel"
              SHX8_2 = SHX8_2(SHX9_2)
              SHX9_2 = "\n"
              SHX10_2 = L
              SHX11_2 = "~r~This vehicle can not be towed"
              SHX10_2 = SHX10_2(SHX11_2)
              SHX8_2 = SHX8_2 .. SHX9_2 .. SHX10_2
              SHX9_2 = SHX8_2
              SHX8_2 = SHX8_2.gsub
              SHX10_2 = "{INPUT}"
              SHX11_2 = Config.keybinds.cancel.name
              SHX8_2, SHX9_2, SHX10_2, SHX11_2, SHX12_2, SHX13_2 = SHX8_2(SHX9_2, SHX10_2, SHX11_2)
              SHX7_2(SHX8_2, SHX9_2, SHX10_2, SHX11_2, SHX12_2, SHX13_2)
            else
              SHX7_2 = Draw3DText
              SHX8_2 = SHX4_2
              SHX9_2 = L
              SHX10_2 = "~r~This vehicle can not be towed"
              SHX9_2 = SHX9_2(SHX10_2)
              SHX10_2 = 0.05
              SHX7_2(SHX8_2, SHX9_2, SHX10_2)
              goto SHX_LABEL_217
              ::SHX_LABEL_168::
              SHX7_2 = DrawSphere
              SHX8_2 = SHX4_2
              SHX9_2 = 0.03
              SHX10_2 = 100
              SHX11_2 = 255
              SHX12_2 = 100
              SHX13_2 = 0.5
              SHX7_2(SHX8_2, SHX9_2, SHX10_2, SHX11_2, SHX12_2, SHX13_2)
              if SHX1_2 then
                SHX7_2 = Config.inputType
                if "top-left" == SHX7_2 then
                  SHX7_2 = KeybindTip
                  SHX8_2 = L
                  SHX9_2 = "Press ~{INPUT}~ to cancel"
                  SHX8_2 = SHX8_2(SHX9_2)
                  SHX9_2 = [[

~w~]]
                  SHX10_2 = SHX1_2
                  SHX8_2 = SHX8_2 .. SHX9_2 .. SHX10_2
                  SHX9_2 = SHX8_2
                  SHX8_2 = SHX8_2.gsub
                  SHX10_2 = "{INPUT}"
                  SHX11_2 = Config.keybinds.cancel.name
                  SHX8_2, SHX9_2, SHX10_2, SHX11_2, SHX12_2, SHX13_2 = SHX8_2(SHX9_2, SHX10_2, SHX11_2)
                  SHX7_2(SHX8_2, SHX9_2, SHX10_2, SHX11_2, SHX12_2, SHX13_2)
                else
                  SHX7_2 = Draw3DText
                  SHX8_2 = SHX4_2
                  SHX9_2 = "~w~"
                  SHX10_2 = SHX1_2
                  SHX9_2 = SHX9_2 .. SHX10_2
                  SHX10_2 = 0.05
                  SHX7_2(SHX8_2, SHX9_2, SHX10_2)
                end
              end
              SHX7_2 = IsControlJustPressed
              SHX8_2 = 0
              SHX9_2 = Config.keybinds.confirm.input
              SHX7_2 = SHX7_2(SHX8_2, SHX9_2)
              if SHX7_2 then
                SHX7_2 = SHX4_2
                SHX8_2 = SHX5_2
                return SHX7_2, SHX8_2
              end
            end
          end
        end
      end
    end
    ::SHX_LABEL_217::
    SHX6_2 = Citizen.Wait
    SHX7_2 = 1
    SHX6_2(SHX7_2)
  end
  SHX2_2 = nil
  SHX3_2 = nil
  return SHX2_2, SHX3_2
end
GetLookAt = SHX0_1
function SHX0_1(SHX0_2)

  local SHX1_2, SHX2_2, SHX3_2, SHX4_2, SHX5_2
  SHX1_2 = GetGroundZFor_3dCoord
  SHX2_2 = EasyRound
  SHX3_2 = SHX0_2.x
  SHX2_2 = SHX2_2(SHX3_2)
  SHX3_2 = EasyRound
  SHX4_2 = SHX0_2.y
  SHX3_2 = SHX3_2(SHX4_2)
  SHX4_2 = EasyRound
  SHX5_2 = SHX0_2.z
  SHX5_2 = SHX5_2 + 5.0
  SHX4_2 = SHX4_2(SHX5_2)
  SHX5_2 = true
  SHX1_2, SHX2_2 = SHX1_2(SHX2_2, SHX3_2, SHX4_2, SHX5_2)
  SHX3_2 = math.abs
  SHX4_2 = EasyRound
  SHX5_2 = SHX0_2.z
  SHX4_2 = SHX4_2(SHX5_2)
  SHX4_2 = SHX2_2 - SHX4_2
  SHX3_2 = SHX3_2(SHX4_2)
  SHX4_2 = 0.5
  SHX3_2 = SHX3_2 < SHX4_2
  return SHX3_2
end
AreCoordsOnGround = SHX0_1
function SHX0_1(SHX0_2)

  local SHX1_2, SHX2_2, SHX3_2, SHX4_2
  SHX1_2 = UseCache
  SHX2_2 = "raycast"
  function SHX3_2()

    local SHX0_3, SHX1_3, SHX2_3, SHX3_3, SHX4_3, SHX5_3, SHX6_3, SHX7_3, SHX8_3, SHX9_3
    SHX0_3 = GetGameplayCamCoord
    SHX0_3 = SHX0_3()
    SHX1_3 = StartShapeTestSweptSphere
    SHX2_3 = SHX0_3
    SHX3_3 = GetLookAtCoords
    SHX4_3 = SHX0_2
    if not SHX4_3 then
      SHX4_3 = 6
    end
    SHX3_3 = SHX3_3(SHX4_3)
    SHX4_3 = 0.05
    SHX5_3 = 4294967295
    SHX6_3 = PlayerPedId
    SHX6_3 = SHX6_3()
    SHX7_3 = 1
    SHX1_3 = SHX1_3(SHX2_3, SHX3_3, SHX4_3, SHX5_3, SHX6_3, SHX7_3)
    SHX2_3 = GetShapeTestResult
    SHX3_3 = SHX1_3
    SHX2_3, SHX3_3, SHX4_3, SHX5_3, SHX6_3 = SHX2_3(SHX3_3)
    if SHX6_3 then
      SHX7_3 = NetworkGetEntityIsNetworked
      SHX8_3 = SHX6_3
      SHX7_3 = SHX7_3(SHX8_3)
      if not SHX7_3 then
        SHX6_3 = nil
      else
        SHX7_3 = IsEntityAVehicle
        SHX8_3 = SHX6_3
        SHX7_3 = SHX7_3(SHX8_3)
        if not SHX7_3 then
          SHX6_3 = nil
          SHX3_3 = false
        end
      end
    end
    SHX7_3 = SHX3_3
    SHX8_3 = SHX4_3
    SHX9_3 = SHX6_3
    return SHX7_3, SHX8_3, SHX9_3
  end
  SHX4_2 = 10
  return SHX1_2(SHX2_2, SHX3_2, SHX4_2)
end
RayCast = SHX0_1
function SHX0_1(SHX0_2)

  local SHX1_2, SHX2_2, SHX3_2, SHX4_2, SHX5_2, SHX6_2, SHX7_2, SHX8_2, SHX9_2, SHX10_2, SHX11_2, SHX12_2
  SHX1_2 = GetGameplayCamRot
  SHX2_2 = 0
  SHX1_2 = SHX1_2(SHX2_2)
  SHX2_2 = SHX1_2.x
  SHX3_2 = SHX1_2.z
  SHX4_2 = math.pi
  SHX4_2 = SHX2_2 * SHX4_2
  SHX2_2 = SHX4_2 / 180
  SHX4_2 = math.pi
  SHX4_2 = SHX3_2 * SHX4_2
  SHX3_2 = SHX4_2 / 180
  SHX4_2 = GetEntityCoords
  SHX5_2 = PlayerPedId
  SHX5_2, SHX6_2, SHX7_2, SHX8_2, SHX9_2, SHX10_2, SHX11_2, SHX12_2 = SHX5_2()
  SHX4_2 = SHX4_2(SHX5_2, SHX6_2, SHX7_2, SHX8_2, SHX9_2, SHX10_2, SHX11_2, SHX12_2)
  SHX5_2 = vector3
  SHX6_2 = 0.0
  SHX7_2 = 0.0
  SHX8_2 = 0.5
  SHX5_2 = SHX5_2(SHX6_2, SHX7_2, SHX8_2)
  SHX4_2 = SHX4_2 + SHX5_2
  if not SHX0_2 then
    SHX0_2 = 8
  end
  SHX5_2 = math.sin
  SHX6_2 = SHX2_2
  SHX5_2 = SHX5_2(SHX6_2)
  SHX5_2 = SHX5_2 * SHX0_2
  SHX6_2 = SHX4_2.z
  SHX5_2 = SHX5_2 + SHX6_2
  SHX6_2 = math.abs
  SHX7_2 = math.cos
  SHX8_2 = SHX2_2
  SHX7_2 = SHX7_2(SHX8_2)
  SHX7_2 = SHX7_2 * SHX0_2
  SHX6_2 = SHX6_2(SHX7_2)
  SHX7_2 = math.sin
  SHX8_2 = SHX3_2
  SHX7_2 = SHX7_2(SHX8_2)
  SHX7_2 = -SHX7_2
  SHX7_2 = SHX7_2 * SHX6_2
  SHX8_2 = SHX4_2.x
  SHX7_2 = SHX7_2 + SHX8_2
  SHX8_2 = math.cos
  SHX9_2 = SHX3_2
  SHX8_2 = SHX8_2(SHX9_2)
  SHX8_2 = SHX8_2 * SHX6_2
  SHX9_2 = SHX4_2.y
  SHX8_2 = SHX8_2 + SHX9_2
  SHX9_2 = vector3
  SHX10_2 = SHX7_2
  SHX11_2 = SHX8_2
  SHX12_2 = SHX5_2
  return SHX9_2(SHX10_2, SHX11_2, SHX12_2)
end
GetLookAtCoords = SHX0_1
function SHX0_1(SHX0_2)

  local SHX1_2, SHX2_2
  SHX0_2 = SHX0_2 * 10
  SHX1_2 = SHX0_2 % 0.1
  SHX1_2 = SHX0_2 - SHX1_2
  SHX2_2 = SHX0_2 % 1
  SHX2_2 = SHX0_2 - SHX2_2
  SHX1_2 = SHX1_2 - SHX2_2
  SHX2_2 = 0.5
  if SHX1_2 < SHX2_2 then
    SHX1_2 = SHX0_2 % 1
    SHX0_2 = SHX0_2 - SHX1_2
  else
    SHX1_2 = SHX0_2 % 1
    SHX1_2 = SHX0_2 - SHX1_2
    SHX0_2 = SHX1_2 + 1
  end
  SHX1_2 = SHX0_2 / 10
  return SHX1_2
end
EasyRound = SHX0_1
