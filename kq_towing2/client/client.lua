local SHX0_1, SHX1_1, SHX2_1, SHX3_1
SHX0_1 = Config
SHX1_1 = Config.ropeLength
SHX1_1 = SHX1_1 + 0.0
SHX0_1.ropeLength = SHX1_1
SHX0_1 = Config
SHX1_1 = Config.winchLength
SHX1_1 = SHX1_1 + 0.0
SHX0_1.winchLength = SHX1_1
SHX0_1 = Config
SHX1_1 = Config.maxTowingSpeed
SHX1_1 = SHX1_1 + 0.0
SHX0_1.maxTowingSpeed = SHX1_1
SHX0_1 = nil
PLACING_ROPE = false
SHX1_1 = RegisterNetEvent
SHX2_1 = "kq_towing:client:startRope"
SHX1_1(SHX2_1)
SHX1_1 = AddEventHandler
SHX2_1 = "kq_towing:client:startRope"
function SHX3_1(SHX0_2, SHX1_2)

  local SHX2_2, SHX3_2, SHX4_2
  SHX2_2 = PLACING_ROPE
  if SHX2_2 then
    return
  end
  SHX2_2 = StartRopeCreation
  SHX3_2 = SHX0_2
  SHX4_2 = SHX1_2
  SHX2_2(SHX3_2, SHX4_2)
end
SHX1_1(SHX2_1, SHX3_1)
function SHX1_1(SHX0_2, SHX1_2)

  local SHX2_2, SHX3_2, SHX4_2, SHX5_2, SHX6_2, SHX7_2, SHX8_2, SHX9_2, SHX10_2, SHX11_2, SHX12_2, SHX13_2, SHX14_2, SHX15_2, SHX16_2, SHX17_2, SHX18_2
  SHX2_2 = IsPlayerUnreachable
  SHX2_2 = SHX2_2()
  if SHX2_2 then
    return
  end
  SHX2_2 = RemoveHandWeapons
  SHX2_2()
  PLACING_ROPE = true
  SHX2_2 = WhilePlacing
  SHX2_2()
  SHX2_2 = CreateRopeItemModel
  SHX3_2 = SHX0_2
  SHX2_2 = SHX2_2(SHX3_2)
  SHX3_2 = L
  SHX4_2 = "~w~Press ~g~[~w~{INPUT}~g~]~w~ to attach the rope"
  SHX3_2 = SHX3_2(SHX4_2)
  SHX4_2 = SHX3_2
  SHX3_2 = SHX3_2.gsub
  SHX5_2 = "{INPUT}"
  SHX6_2 = Config.keybinds.confirm.label
  SHX3_2 = SHX3_2(SHX4_2, SHX5_2, SHX6_2)
  SHX4_2 = Config.inputType
  if "top-left" == SHX4_2 then
    SHX4_2 = L
    SHX5_2 = "~w~Press ~{INPUT}~ to attach the rope"
    SHX4_2 = SHX4_2(SHX5_2)
    SHX5_2 = SHX4_2
    SHX4_2 = SHX4_2.gsub
    SHX6_2 = "{INPUT}"
    SHX7_2 = Config.keybinds.confirm.name
    SHX4_2 = SHX4_2(SHX5_2, SHX6_2, SHX7_2)
    SHX3_2 = SHX4_2
  end
  SHX4_2 = GetLookAt
  SHX5_2 = 3
  SHX6_2 = SHX3_2
  SHX4_2, SHX5_2 = SHX4_2(SHX5_2, SHX6_2)
  SHX6_2 = PLACING_ROPE
  if not SHX6_2 then
    SHX6_2 = DeleteObject
    SHX7_2 = SHX2_2
    SHX6_2(SHX7_2)
    return
  end
  SHX6_2 = PlayRopeTieAnimation
  SHX7_2 = SHX4_2
  SHX6_2(SHX7_2)
  SHX6_2 = DeleteObject
  SHX7_2 = SHX2_2
  SHX6_2(SHX7_2)
  SHX6_2 = nil
  if SHX5_2 then
    SHX7_2 = GetNearBone
    SHX8_2 = SHX5_2
    SHX9_2 = SHX4_2
    SHX7_2 = SHX7_2(SHX8_2, SHX9_2)
    SHX6_2 = SHX7_2
  end
  SHX7_2 = CreateTemporaryRope
  SHX8_2 = SHX4_2
  SHX9_2 = SHX5_2
  SHX10_2 = SHX6_2
  SHX11_2 = SHX0_2
  SHX7_2(SHX8_2, SHX9_2, SHX10_2, SHX11_2)
  SHX7_2 = L
  SHX8_2 = "~w~Press ~g~[~w~{INPUT}~g~]~w~ to tie the rope"
  SHX7_2 = SHX7_2(SHX8_2)
  SHX8_2 = SHX7_2
  SHX7_2 = SHX7_2.gsub
  SHX9_2 = "{INPUT}"
  SHX10_2 = Config.keybinds.confirm.label
  SHX7_2 = SHX7_2(SHX8_2, SHX9_2, SHX10_2)
  SHX3_2 = SHX7_2
  SHX7_2 = Config.inputType
  if "top-left" == SHX7_2 then
    SHX7_2 = L
    SHX8_2 = "~w~Press ~{INPUT}~ to tie the rope"
    SHX7_2 = SHX7_2(SHX8_2)
    SHX8_2 = SHX7_2
    SHX7_2 = SHX7_2.gsub
    SHX9_2 = "{INPUT}"
    SHX10_2 = Config.keybinds.confirm.name
    SHX7_2 = SHX7_2(SHX8_2, SHX9_2, SHX10_2)
    SHX3_2 = SHX7_2
  end
  SHX7_2 = GetLookAt
  SHX8_2 = 3
  SHX9_2 = SHX3_2
  SHX7_2, SHX8_2 = SHX7_2(SHX8_2, SHX9_2)
  SHX9_2 = PLACING_ROPE
  if not SHX9_2 then
    SHX9_2 = DeleteRope
    SHX10_2 = SHX0_1
    SHX9_2(SHX10_2)
    return
  end
  SHX9_2 = nil
  if SHX8_2 then
    SHX10_2 = GetNearBone
    SHX11_2 = SHX8_2
    SHX12_2 = SHX7_2
    SHX10_2 = SHX10_2(SHX11_2, SHX12_2)
    SHX9_2 = SHX10_2
  end
  SHX10_2 = PlayRopeTieAnimation
  SHX11_2 = SHX7_2
  SHX10_2(SHX11_2)
  SHX10_2 = SHX0_1
  if nil ~= SHX10_2 then
    SHX10_2 = DeleteRope
    SHX11_2 = SHX0_1
    SHX10_2(SHX11_2)
  end
  PLACING_ROPE = false
  if SHX5_2 == SHX8_2 then
    return
  end
  SHX10_2 = CreateRope
  SHX11_2 = SHX4_2
  SHX12_2 = SHX5_2
  SHX13_2 = SHX6_2
  SHX14_2 = SHX7_2
  SHX15_2 = SHX8_2
  SHX16_2 = SHX9_2
  SHX17_2 = SHX0_2
  SHX18_2 = SHX1_2
  SHX10_2(SHX11_2, SHX12_2, SHX13_2, SHX14_2, SHX15_2, SHX16_2, SHX17_2, SHX18_2)
end
StartRopeCreation = SHX1_1
function SHX1_1()

  local SHX0_2, SHX1_2
  SHX0_2 = Citizen.CreateThread
  function SHX1_2()

    local SHX0_3, SHX1_3, SHX2_3, SHX3_3, SHX4_3
    while true do
      SHX0_3 = PLACING_ROPE
      if not SHX0_3 then
        break
      end
      SHX0_3 = DisableInputs
      SHX0_3()
      SHX0_3 = Config.inputType
      if "top-left" ~= SHX0_3 then
        SHX0_3 = KeybindTip
        SHX1_3 = L
        SHX2_3 = "Press ~{INPUT}~ to cancel"
        SHX1_3 = SHX1_3(SHX2_3)
        SHX2_3 = SHX1_3
        SHX1_3 = SHX1_3.gsub
        SHX3_3 = "{INPUT}"
        SHX4_3 = Config.keybinds.cancel.name
        SHX1_3, SHX2_3, SHX3_3, SHX4_3 = SHX1_3(SHX2_3, SHX3_3, SHX4_3)
        SHX0_3(SHX1_3, SHX2_3, SHX3_3, SHX4_3)
      end
      SHX0_3 = IsControlJustReleased
      SHX1_3 = 0
      SHX2_3 = Config.keybinds.cancel.input
      SHX0_3 = SHX0_3(SHX1_3, SHX2_3)
      if SHX0_3 then
        PLACING_ROPE = false
      end
      SHX0_3 = PlayerPedId
      SHX0_3 = SHX0_3()
      SHX1_3 = GetEntitySpeed
      SHX2_3 = SHX0_3
      SHX1_3 = SHX1_3(SHX2_3)
      if SHX1_3 > 11 then
        SHX2_3 = true
        PLACING_ROPE = false
        SHX3_3 = Citizen.CreateThread
        function SHX4_3()

          local SHX0_4, SHX1_4, SHX2_4, SHX3_4, SHX4_4, SHX5_4, SHX6_4, SHX7_4, SHX8_4
          while true do
            SHX0_4 = SHX2_3
            if not SHX0_4 then
              break
            end
            SHX0_4 = Citizen.Wait
            SHX1_4 = 100
            SHX0_4(SHX1_4)
            SHX0_4 = GetEntityVelocity
            SHX1_4 = SHX0_3
            SHX0_4 = SHX0_4(SHX1_4)
            SHX1_4 = SetEntityVelocity
            SHX2_4 = SHX0_3
            SHX3_4 = SHX0_4.x
            SHX3_4 = SHX3_4 * 1.15
            SHX4_4 = SHX0_4.y
            SHX4_4 = SHX4_4 * 1.15
            SHX5_4 = SHX0_4.z
            SHX5_4 = SHX5_4 * 1.15
            SHX1_4(SHX2_4, SHX3_4, SHX4_4, SHX5_4)
            SHX1_4 = SetPedToRagdoll
            SHX2_4 = SHX0_3
            SHX3_4 = 1000
            SHX4_4 = 1000
            SHX5_4 = 0
            SHX6_4 = true
            SHX7_4 = true
            SHX8_4 = true
            SHX1_4(SHX2_4, SHX3_4, SHX4_4, SHX5_4, SHX6_4, SHX7_4, SHX8_4)
          end
        end
        SHX3_3(SHX4_3)
        SHX3_3 = Citizen.Wait
        SHX4_3 = 1000
        SHX3_3(SHX4_3)
        SHX2_3 = false
      end
      SHX2_3 = Citizen.Wait
      SHX3_3 = 1
      SHX2_3(SHX3_3)
    end
  end
  SHX0_2(SHX1_2)
end
WhilePlacing = SHX1_1
function SHX1_1(SHX0_2, SHX1_2, SHX2_2, SHX3_2)

  local SHX4_2, SHX5_2, SHX6_2, SHX7_2, SHX8_2, SHX9_2, SHX10_2, SHX11_2, SHX12_2, SHX13_2, SHX14_2, SHX15_2, SHX16_2, SHX17_2, SHX18_2, SHX19_2, SHX20_2, SHX21_2
  SHX4_2 = PlayerPedId
  SHX4_2 = SHX4_2()
  SHX5_2 = SHX0_1
  if nil ~= SHX5_2 then
    SHX5_2 = DeleteRope
    SHX6_2 = SHX0_1
    SHX5_2(SHX6_2)
    SHX5_2 = nil
    SHX0_1 = SHX5_2
  end
  SHX5_2 = RopeLoadTextures
  SHX5_2()
  while true do
    SHX5_2 = RopeAreTexturesLoaded
    SHX5_2 = SHX5_2()
    if SHX5_2 then
      break
    end
    SHX5_2 = Citizen.Wait
    SHX6_2 = 50
    SHX5_2(SHX6_2)
  end
  SHX5_2 = 1
  if SHX3_2 then
    SHX5_2 = 4
  end
  SHX6_2 = GetMaxLength
  SHX7_2 = SHX3_2
  SHX6_2 = SHX6_2(SHX7_2)
  SHX7_2 = AddRope
  SHX8_2 = GetEntityCoords
  SHX9_2 = SHX4_2
  SHX8_2 = SHX8_2(SHX9_2)
  SHX9_2 = 0.0
  SHX10_2 = 0.0
  SHX11_2 = 0.0
  SHX12_2 = SHX6_2 * 0.2
  SHX13_2 = SHX5_2
  SHX14_2 = SHX6_2 * 0.75
  SHX15_2 = 0.1
  SHX16_2 = 10.0
  SHX17_2 = true
  SHX18_2 = false
  SHX19_2 = true
  SHX20_2 = 1.0
  SHX21_2 = false
  SHX7_2 = SHX7_2(SHX8_2, SHX9_2, SHX10_2, SHX11_2, SHX12_2, SHX13_2, SHX14_2, SHX15_2, SHX16_2, SHX17_2, SHX18_2, SHX19_2, SHX20_2, SHX21_2)
  SHX0_1 = SHX7_2
  if SHX1_2 then
    SHX7_2 = AttachEntitiesToRope
    SHX8_2 = SHX0_1
    SHX9_2 = SHX4_2
    SHX10_2 = SHX1_2
    SHX11_2 = 0.0
    SHX12_2 = 0.0
    SHX13_2 = 0.0
    SHX14_2 = 0.0
    SHX15_2 = 0.0
    SHX16_2 = 0.1
    SHX17_2 = SHX6_2
    SHX18_2 = true
    SHX19_2 = true
    SHX20_2 = "IK_L_Hand"
    SHX21_2 = SHX2_2
    SHX7_2(SHX8_2, SHX9_2, SHX10_2, SHX11_2, SHX12_2, SHX13_2, SHX14_2, SHX15_2, SHX16_2, SHX17_2, SHX18_2, SHX19_2, SHX20_2, SHX21_2)
  else
    SHX7_2 = CreateTemporaryHook
    SHX8_2 = SHX0_2
    SHX9_2 = SHX1_2
    SHX7_2 = SHX7_2(SHX8_2, SHX9_2)
    SHX8_2 = AttachEntitiesToRope
    SHX9_2 = SHX0_1
    SHX10_2 = SHX7_2
    SHX11_2 = SHX4_2
    SHX12_2 = SHX0_2.x
    SHX13_2 = SHX0_2.y
    SHX14_2 = SHX0_2.z
    SHX14_2 = SHX14_2 + 0.0
    SHX15_2 = GetEntityCoords
    SHX16_2 = SHX4_2
    SHX15_2 = SHX15_2(SHX16_2)
    SHX16_2 = SHX6_2
    SHX17_2 = false
    SHX18_2 = false
    SHX19_2 = "IK_R_Hand"
    SHX20_2 = nil
    SHX8_2(SHX9_2, SHX10_2, SHX11_2, SHX12_2, SHX13_2, SHX14_2, SHX15_2, SHX16_2, SHX17_2, SHX18_2, SHX19_2, SHX20_2)
  end
end
CreateTemporaryRope = SHX1_1
function SHX1_1(SHX0_2, SHX1_2)

  local SHX2_2, SHX3_2, SHX4_2, SHX5_2, SHX6_2, SHX7_2, SHX8_2, SHX9_2, SHX10_2, SHX11_2, SHX12_2, SHX13_2, SHX14_2, SHX15_2, SHX16_2
  SHX2_2 = "prop_roadpole_01a"
  SHX3_2 = DoRequestModel
  SHX4_2 = SHX2_2
  SHX3_2(SHX4_2)
  SHX3_2 = CreateObject
  SHX4_2 = SHX2_2
  SHX5_2 = SHX0_2
  SHX6_2 = 0
  SHX7_2 = 1
  SHX8_2 = 0
  SHX3_2 = SHX3_2(SHX4_2, SHX5_2, SHX6_2, SHX7_2, SHX8_2)
  SHX4_2 = SetEntityAsMissionEntity
  SHX5_2 = SHX3_2
  SHX6_2 = 1
  SHX7_2 = 1
  SHX4_2(SHX5_2, SHX6_2, SHX7_2)
  SHX4_2 = SetEntityDynamic
  SHX5_2 = SHX3_2
  SHX6_2 = false
  SHX4_2(SHX5_2, SHX6_2)
  SHX4_2 = SetEntityCompletelyDisableCollision
  SHX5_2 = SHX3_2
  SHX6_2 = true
  SHX7_2 = false
  SHX4_2(SHX5_2, SHX6_2, SHX7_2)
  SHX4_2 = SetEntityCollision
  SHX5_2 = SHX3_2
  SHX6_2 = false
  SHX7_2 = false
  SHX4_2(SHX5_2, SHX6_2, SHX7_2)
  if SHX1_2 then
    SHX4_2 = GetOffsetFromEntityGivenWorldCoords
    SHX5_2 = SHX1_2
    SHX6_2 = SHX0_2
    SHX4_2 = SHX4_2(SHX5_2, SHX6_2)
    SHX5_2 = AttachEntityToEntity
    SHX6_2 = SHX3_2
    SHX7_2 = SHX1_2
    SHX8_2 = 0
    SHX9_2 = vector3
    SHX10_2 = SHX4_2.x
    SHX11_2 = SHX4_2.y
    SHX12_2 = SHX4_2.z
    SHX9_2 = SHX9_2(SHX10_2, SHX11_2, SHX12_2)
    SHX10_2 = vector3
    SHX11_2 = 0.0
    SHX12_2 = 0.0
    SHX13_2 = 0.0
    SHX10_2 = SHX10_2(SHX11_2, SHX12_2, SHX13_2)
    SHX11_2 = 1
    SHX12_2 = 0
    SHX13_2 = false
    SHX14_2 = 0
    SHX15_2 = 0
    SHX16_2 = 1
    SHX5_2(SHX6_2, SHX7_2, SHX8_2, SHX9_2, SHX10_2, SHX11_2, SHX12_2, SHX13_2, SHX14_2, SHX15_2, SHX16_2)
  else
    SHX4_2 = FreezeEntityPosition
    SHX5_2 = SHX3_2
    SHX6_2 = true
    SHX4_2(SHX5_2, SHX6_2)
  end
  SHX4_2 = SetEntityAlpha
  SHX5_2 = SHX3_2
  SHX6_2 = 0
  SHX7_2 = 0
  SHX4_2(SHX5_2, SHX6_2, SHX7_2)
  return SHX3_2
end
CreateTemporaryHook = SHX1_1
function SHX1_1(SHX0_2)

  local SHX1_2, SHX2_2, SHX3_2, SHX4_2, SHX5_2, SHX6_2, SHX7_2, SHX8_2, SHX9_2, SHX10_2, SHX11_2, SHX12_2, SHX13_2, SHX14_2, SHX15_2, SHX16_2, SHX17_2, SHX18_2, SHX19_2, SHX20_2
  SHX1_2 = Config.ropeProps.towing
  if SHX0_2 then
    SHX2_2 = Config.ropeProps
    SHX1_2 = SHX2_2.winch
  end
  SHX2_2 = SHX1_2.prop
  SHX3_2 = PlayerPedId
  SHX3_2 = SHX3_2()
  SHX4_2 = DoRequestModel
  SHX5_2 = SHX2_2
  SHX4_2(SHX5_2)
  SHX4_2 = CreateObject
  SHX5_2 = SHX2_2
  SHX6_2 = GetEntityCoords
  SHX7_2 = SHX3_2
  SHX6_2 = SHX6_2(SHX7_2)
  SHX7_2 = 1
  SHX8_2 = 1
  SHX9_2 = 0
  SHX4_2 = SHX4_2(SHX5_2, SHX6_2, SHX7_2, SHX8_2, SHX9_2)
  SHX5_2 = SetEntityAsMissionEntity
  SHX6_2 = SHX4_2
  SHX7_2 = 1
  SHX8_2 = 1
  SHX5_2(SHX6_2, SHX7_2, SHX8_2)
  SHX5_2 = SetEntityDynamic
  SHX6_2 = SHX4_2
  SHX7_2 = false
  SHX5_2(SHX6_2, SHX7_2)
  SHX5_2 = SetEntityCompletelyDisableCollision
  SHX6_2 = SHX4_2
  SHX7_2 = true
  SHX8_2 = false
  SHX5_2(SHX6_2, SHX7_2, SHX8_2)
  SHX5_2 = SetEntityCollision
  SHX6_2 = SHX4_2
  SHX7_2 = false
  SHX8_2 = false
  SHX5_2(SHX6_2, SHX7_2, SHX8_2)
  SHX5_2 = SHX1_2.bone
  SHX6_2 = SHX1_2.offset
  SHX7_2 = SHX1_2.rotation
  SHX8_2 = GetPedBoneIndex
  SHX9_2 = SHX3_2
  SHX10_2 = SHX5_2
  SHX8_2 = SHX8_2(SHX9_2, SHX10_2)
  SHX9_2 = AttachEntityToEntity
  SHX10_2 = SHX4_2
  SHX11_2 = SHX3_2
  SHX12_2 = SHX8_2
  SHX13_2 = SHX6_2
  SHX14_2 = SHX7_2
  SHX15_2 = true
  SHX16_2 = false
  SHX17_2 = false
  SHX18_2 = false
  SHX19_2 = 2
  SHX20_2 = true
  SHX9_2(SHX10_2, SHX11_2, SHX12_2, SHX13_2, SHX14_2, SHX15_2, SHX16_2, SHX17_2, SHX18_2, SHX19_2, SHX20_2)
  return SHX4_2
end
CreateRopeItemModel = SHX1_1
function SHX1_1(SHX0_2, SHX1_2, SHX2_2, SHX3_2, SHX4_2, SHX5_2, SHX6_2, SHX7_2)

  local SHX8_2, SHX9_2, SHX10_2, SHX11_2, SHX12_2, SHX13_2, SHX14_2, SHX15_2, SHX16_2, SHX17_2, SHX18_2, SHX19_2, SHX20_2, SHX21_2
  SHX8_2 = nil
  SHX9_2 = nil
  if SHX1_2 then
    SHX10_2 = NetworkGetNetworkIdFromEntity
    SHX11_2 = SHX1_2
    SHX10_2 = SHX10_2(SHX11_2)
    SHX8_2 = SHX10_2
  end
  if SHX4_2 then
    SHX10_2 = NetworkGetNetworkIdFromEntity
    SHX11_2 = SHX4_2
    SHX10_2 = SHX10_2(SHX11_2)
    SHX9_2 = SHX10_2
  end
  SHX10_2 = GetDistanceBetweenCoords
  SHX11_2 = SHX0_2
  SHX12_2 = SHX3_2
  SHX13_2 = true
  SHX10_2 = SHX10_2(SHX11_2, SHX12_2, SHX13_2)
  SHX10_2 = SHX10_2 + 1.5
  SHX11_2 = TriggerServerEvent
  SHX12_2 = "kq_towing:server:createRope"
  SHX13_2 = SHX0_2
  SHX14_2 = SHX8_2
  SHX15_2 = SHX2_2
  SHX16_2 = SHX3_2
  SHX17_2 = SHX9_2
  SHX18_2 = SHX5_2
  SHX19_2 = SHX10_2
  SHX20_2 = SHX6_2
  SHX21_2 = SHX7_2
  SHX11_2(SHX12_2, SHX13_2, SHX14_2, SHX15_2, SHX16_2, SHX17_2, SHX18_2, SHX19_2, SHX20_2, SHX21_2)
  SHX11_2 = Citizen.Wait
  SHX12_2 = 100
  SHX11_2(SHX12_2)
  SHX11_2 = RefreshRopes
  SHX11_2()
end
CreateRope = SHX1_1
