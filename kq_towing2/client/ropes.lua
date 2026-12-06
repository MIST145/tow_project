local SHX0_1, SHX1_1, SHX2_1
SHX0_1 = {}
ROPES = SHX0_1
SHX0_1 = {}
ROPE_ENTITIES = SHX0_1
SHX0_1 = RegisterNetEvent
SHX1_1 = "kq_towing:client:forceRefresh"
SHX0_1(SHX1_1)
SHX0_1 = AddEventHandler
SHX1_1 = "kq_towing:client:forceRefresh"
function SHX2_1()

  local SHX0_2, SHX1_2
  SHX0_2 = RefreshRopes
  SHX0_2()
end
SHX0_1(SHX1_1, SHX2_1)
SHX0_1 = Citizen.CreateThread
function SHX1_1()

  local SHX0_2, SHX1_2
  while true do
    SHX0_2 = Debug
    SHX1_2 = "Count on refresh"
    SHX0_2(SHX1_2)
    SHX0_2 = RefreshRopes
    SHX0_2()
    SHX0_2 = Citizen.Wait
    SHX1_2 = Config.ropeRefreshTime
    SHX1_2 = 1000 * SHX1_2
    SHX0_2(SHX1_2)
  end
end
SHX0_1(SHX1_1)
function SHX0_1()

  local SHX0_2, SHX1_2, SHX2_2, SHX3_2, SHX4_2, SHX5_2, SHX6_2, SHX7_2, SHX8_2, SHX9_2, SHX10_2, SHX11_2, SHX12_2, SHX13_2, SHX14_2, SHX15_2
  SHX0_2 = pairs
  SHX1_2 = ROPES
  SHX0_2, SHX1_2, SHX2_2, SHX3_2 = SHX0_2(SHX1_2)
  for SHX4_2, SHX5_2 in SHX0_2, SHX1_2, SHX2_2, SHX3_2 do
    SHX6_2 = SHX5_2.rope
    SHX7_2 = json.decode
    SHX8_2 = GetConvar
    SHX9_2 = CONVAR_NAME
    SHX10_2 = "{}"
    SHX8_2, SHX9_2, SHX10_2, SHX11_2, SHX12_2, SHX13_2, SHX14_2, SHX15_2 = SHX8_2(SHX9_2, SHX10_2)
    SHX7_2 = SHX7_2(SHX8_2, SHX9_2, SHX10_2, SHX11_2, SHX12_2, SHX13_2, SHX14_2, SHX15_2)
    SHX8_2 = DoesRopeExist
    SHX9_2 = SHX6_2
    SHX8_2 = SHX8_2(SHX9_2)
    if SHX8_2 then
      SHX8_2 = Debug
      SHX9_2 = "Start delete rope"
      SHX8_2(SHX9_2)
      SHX8_2 = DeleteRope
      SHX9_2 = ROPES
      SHX10_2 = SHX5_2.ropeId
      SHX9_2 = SHX9_2[SHX10_2]
      SHX9_2 = SHX9_2.rope
      SHX8_2(SHX9_2)
      SHX8_2 = pairs
      SHX9_2 = ROPES
      SHX10_2 = SHX5_2.ropeId
      SHX9_2 = SHX9_2[SHX10_2]
      SHX9_2 = SHX9_2.hooks
      SHX8_2, SHX9_2, SHX10_2, SHX11_2 = SHX8_2(SHX9_2)
      for SHX12_2, SHX13_2 in SHX8_2, SHX9_2, SHX10_2, SHX11_2 do
        SHX14_2 = Debug
        SHX15_2 = "Delete object"
        SHX14_2(SHX15_2)
        SHX14_2 = DeleteObject
        SHX15_2 = SHX13_2
        SHX14_2(SHX15_2)
      end
      SHX8_2 = ContainsRopeId
      SHX9_2 = SHX7_2
      SHX10_2 = SHX5_2.ropeId
      SHX8_2 = SHX8_2(SHX9_2, SHX10_2)
      if not SHX8_2 then
        SHX8_2 = SHX5_2.netId1
        if SHX8_2 then
          SHX8_2 = NetworkDoesNetworkIdExist
          SHX9_2 = SHX5_2.netId1
          SHX8_2 = SHX8_2(SHX9_2)
          if SHX8_2 then
            SHX8_2 = NetworkDoesEntityExistWithNetworkId
            SHX9_2 = SHX5_2.netId1
            SHX8_2 = SHX8_2(SHX9_2)
            if SHX8_2 then
              SHX8_2 = NetworkGetEntityFromNetworkId
              SHX9_2 = SHX5_2.netId1
              SHX8_2 = SHX8_2(SHX9_2)
              SHX9_2 = DoesEntityExist
              SHX10_2 = SHX8_2
              SHX9_2 = SHX9_2(SHX10_2)
              if SHX9_2 then
                SHX9_2 = Debug
                SHX10_2 = "Change 1 statebags"
                SHX9_2(SHX10_2)
                SHX9_2 = Entity
                SHX10_2 = SHX8_2
                SHX9_2 = SHX9_2(SHX10_2)
                SHX9_2 = SHX9_2.state
                SHX10_2 = SHX9_2
                SHX9_2 = SHX9_2.set
                SHX11_2 = "kq_attached_to"
                SHX12_2 = nil
                SHX9_2(SHX10_2, SHX11_2, SHX12_2)
                SHX9_2 = Entity
                SHX10_2 = SHX8_2
                SHX9_2 = SHX9_2(SHX10_2)
                SHX9_2 = SHX9_2.state
                SHX10_2 = SHX9_2
                SHX9_2 = SHX9_2.set
                SHX11_2 = "kq_rope"
                SHX12_2 = nil
                SHX9_2(SHX10_2, SHX11_2, SHX12_2)
                SHX9_2 = Entity
                SHX10_2 = SHX8_2
                SHX9_2 = SHX9_2(SHX10_2)
                SHX9_2 = SHX9_2.state
                SHX10_2 = SHX9_2
                SHX9_2 = SHX9_2.set
                SHX11_2 = "kq_winch"
                SHX12_2 = nil
                SHX9_2(SHX10_2, SHX11_2, SHX12_2)
                SHX9_2 = Entity
                SHX10_2 = SHX8_2
                SHX9_2 = SHX9_2(SHX10_2)
                SHX9_2 = SHX9_2.state
                SHX10_2 = SHX9_2
                SHX9_2 = SHX9_2.set
                SHX11_2 = "kq_winch_sub"
                SHX12_2 = nil
                SHX9_2(SHX10_2, SHX11_2, SHX12_2)
                SHX9_2 = Entity
                SHX10_2 = SHX8_2
                SHX9_2 = SHX9_2(SHX10_2)
                SHX9_2 = SHX9_2.state
                SHX10_2 = SHX9_2
                SHX9_2 = SHX9_2.set
                SHX11_2 = "kq_rope_id"
                SHX12_2 = nil
                SHX9_2(SHX10_2, SHX11_2, SHX12_2)
              end
            end
          end
        end
        SHX8_2 = SHX5_2.netId2
        if SHX8_2 then
          SHX8_2 = NetworkDoesNetworkIdExist
          SHX9_2 = SHX5_2.netId2
          SHX8_2 = SHX8_2(SHX9_2)
          if SHX8_2 then
            SHX8_2 = NetworkDoesEntityExistWithNetworkId
            SHX9_2 = SHX5_2.netId2
            SHX8_2 = SHX8_2(SHX9_2)
            if SHX8_2 then
              SHX8_2 = NetworkGetEntityFromNetworkId
              SHX9_2 = SHX5_2.netId2
              SHX8_2 = SHX8_2(SHX9_2)
              SHX9_2 = DoesEntityExist
              SHX10_2 = SHX8_2
              SHX9_2 = SHX9_2(SHX10_2)
              if SHX9_2 then
                SHX9_2 = Debug
                SHX10_2 = "Change 2 statebags"
                SHX9_2(SHX10_2)
                SHX9_2 = Entity
                SHX10_2 = SHX8_2
                SHX9_2 = SHX9_2(SHX10_2)
                SHX9_2 = SHX9_2.state
                SHX10_2 = SHX9_2
                SHX9_2 = SHX9_2.set
                SHX11_2 = "kq_attached_to"
                SHX12_2 = nil
                SHX9_2(SHX10_2, SHX11_2, SHX12_2)
                SHX9_2 = Entity
                SHX10_2 = SHX8_2
                SHX9_2 = SHX9_2(SHX10_2)
                SHX9_2 = SHX9_2.state
                SHX10_2 = SHX9_2
                SHX9_2 = SHX9_2.set
                SHX11_2 = "kq_rope"
                SHX12_2 = nil
                SHX9_2(SHX10_2, SHX11_2, SHX12_2)
                SHX9_2 = Entity
                SHX10_2 = SHX8_2
                SHX9_2 = SHX9_2(SHX10_2)
                SHX9_2 = SHX9_2.state
                SHX10_2 = SHX9_2
                SHX9_2 = SHX9_2.set
                SHX11_2 = "kq_winch"
                SHX12_2 = nil
                SHX9_2(SHX10_2, SHX11_2, SHX12_2)
                SHX9_2 = Entity
                SHX10_2 = SHX8_2
                SHX9_2 = SHX9_2(SHX10_2)
                SHX9_2 = SHX9_2.state
                SHX10_2 = SHX9_2
                SHX9_2 = SHX9_2.set
                SHX11_2 = "kq_winch_sub"
                SHX12_2 = nil
                SHX9_2(SHX10_2, SHX11_2, SHX12_2)
                SHX9_2 = Entity
                SHX10_2 = SHX8_2
                SHX9_2 = SHX9_2(SHX10_2)
                SHX9_2 = SHX9_2.state
                SHX10_2 = SHX9_2
                SHX9_2 = SHX9_2.set
                SHX11_2 = "kq_rope_id"
                SHX12_2 = nil
                SHX9_2(SHX10_2, SHX11_2, SHX12_2)
              end
            end
          end
        end
      end
    end
    SHX8_2 = Debug
    SHX9_2 = "Clear table"
    SHX8_2(SHX9_2)
    SHX8_2 = ROPES
    SHX8_2[SHX4_2] = nil
  end
end
DeleteRopes = SHX0_1
function SHX0_1(SHX0_2, SHX1_2)

  local SHX2_2, SHX3_2, SHX4_2, SHX5_2, SHX6_2, SHX7_2, SHX8_2
  SHX2_2 = pairs
  SHX3_2 = SHX0_2
  SHX2_2, SHX3_2, SHX4_2, SHX5_2 = SHX2_2(SHX3_2)
  for SHX6_2, SHX7_2 in SHX2_2, SHX3_2, SHX4_2, SHX5_2 do
    SHX8_2 = SHX7_2.ropeId
    if SHX8_2 == SHX1_2 then
      SHX8_2 = true
      return SHX8_2
    end
  end
  SHX2_2 = false
  return SHX2_2
end
ContainsRopeId = SHX0_1
function SHX0_1()

  local SHX0_2, SHX1_2
  SHX0_2 = Citizen.CreateThread
  function SHX1_2()

    local SHX0_3, SHX1_3, SHX2_3, SHX3_3, SHX4_3, SHX5_3, SHX6_3, SHX7_3, SHX8_3, SHX9_3, SHX10_3, SHX11_3, SHX12_3, SHX13_3, SHX14_3, SHX15_3, SHX16_3, SHX17_3, SHX18_3, SHX19_3, SHX20_3, SHX21_3, SHX22_3, SHX23_3, SHX24_3, SHX25_3, SHX26_3, SHX27_3, SHX28_3, SHX29_3, SHX30_3, SHX31_3, SHX32_3
    SHX0_3 = Debug
    SHX1_3 = "Trigger refresh"
    SHX0_3(SHX1_3)
    SHX0_3 = DeleteRopes
    SHX0_3()
    SHX0_3 = {}
    SHX1_3 = Debug
    SHX2_3 = "Get convar"
    SHX1_3(SHX2_3)
    SHX1_3 = json.decode
    SHX2_3 = GetConvar
    SHX3_3 = CONVAR_NAME
    SHX4_3 = "{}"
    SHX2_3, SHX3_3, SHX4_3, SHX5_3, SHX6_3, SHX7_3, SHX8_3, SHX9_3, SHX10_3, SHX11_3, SHX12_3, SHX13_3, SHX14_3, SHX15_3, SHX16_3, SHX17_3, SHX18_3, SHX19_3, SHX20_3, SHX21_3, SHX22_3, SHX23_3, SHX24_3, SHX25_3, SHX26_3, SHX27_3, SHX28_3, SHX29_3, SHX30_3, SHX31_3, SHX32_3 = SHX2_3(SHX3_3, SHX4_3)
    SHX1_3 = SHX1_3(SHX2_3, SHX3_3, SHX4_3, SHX5_3, SHX6_3, SHX7_3, SHX8_3, SHX9_3, SHX10_3, SHX11_3, SHX12_3, SHX13_3, SHX14_3, SHX15_3, SHX16_3, SHX17_3, SHX18_3, SHX19_3, SHX20_3, SHX21_3, SHX22_3, SHX23_3, SHX24_3, SHX25_3, SHX26_3, SHX27_3, SHX28_3, SHX29_3, SHX30_3, SHX31_3, SHX32_3)
    SHX2_3 = pairs
    SHX3_3 = SHX1_3
    SHX2_3, SHX3_3, SHX4_3, SHX5_3 = SHX2_3(SHX3_3)
    for SHX6_3, SHX7_3 in SHX2_3, SHX3_3, SHX4_3, SHX5_3 do
      SHX8_3 = ROPES
      SHX9_3 = SHX7_3.ropeId
      SHX8_3 = SHX8_3[SHX9_3]
      if SHX8_3 then
        SHX8_3 = ROPES
        SHX9_3 = SHX7_3.ropeId
        SHX8_3 = SHX8_3[SHX9_3]
        SHX8_3 = SHX8_3.rope
        SHX9_3 = DoesRopeExist
        SHX10_3 = SHX8_3
        SHX9_3 = SHX9_3(SHX10_3)
        if SHX9_3 then
          SHX9_3 = Debug
          SHX10_3 = "Delete rope"
          SHX9_3(SHX10_3)
          SHX9_3 = DeleteRope
          SHX10_3 = ROPES
          SHX11_3 = SHX7_3.ropeId
          SHX10_3 = SHX10_3[SHX11_3]
          SHX10_3 = SHX10_3.rope
          SHX9_3(SHX10_3)
          SHX9_3 = pairs
          SHX10_3 = ROPES
          SHX11_3 = SHX7_3.ropeId
          SHX10_3 = SHX10_3[SHX11_3]
          SHX10_3 = SHX10_3.hooks
          SHX9_3, SHX10_3, SHX11_3, SHX12_3 = SHX9_3(SHX10_3)
          for SHX13_3, SHX14_3 in SHX9_3, SHX10_3, SHX11_3, SHX12_3 do
            SHX15_3 = Debug
            SHX16_3 = "Delete hook"
            SHX15_3(SHX16_3)
            SHX15_3 = DeleteObject
            SHX16_3 = SHX14_3
            SHX15_3(SHX16_3)
          end
        end
      end
      SHX8_3 = {}
      SHX9_3 = vector3
      SHX10_3 = SHX7_3.coords1.x
      SHX11_3 = SHX7_3.coords1.y
      SHX12_3 = SHX7_3.coords1.z
      SHX9_3 = SHX9_3(SHX10_3, SHX11_3, SHX12_3)
      SHX10_3 = nil
      SHX11_3 = SHX7_3.netId1
      if SHX11_3 then
        SHX11_3 = NetworkDoesNetworkIdExist
        SHX12_3 = SHX7_3.netId1
        SHX11_3 = SHX11_3(SHX12_3)
        if SHX11_3 then
          SHX11_3 = NetworkDoesEntityExistWithNetworkId
          SHX12_3 = SHX7_3.netId1
          SHX11_3 = SHX11_3(SHX12_3)
          if SHX11_3 then
            SHX11_3 = NetworkGetEntityFromNetworkId
            SHX12_3 = SHX7_3.netId1
            SHX11_3 = SHX11_3(SHX12_3)
            SHX12_3 = table.insert
            SHX13_3 = SHX0_3
            SHX14_3 = SHX11_3
            SHX12_3(SHX13_3, SHX14_3)
            SHX12_3 = DoesEntityExist
            SHX13_3 = SHX11_3
            SHX12_3 = SHX12_3(SHX13_3)
            if SHX12_3 then
              SHX10_3 = SHX11_3
            end
          end
        end
      end
      if not SHX10_3 then
        SHX11_3 = SHX7_3.netId1
        if not SHX11_3 then
          SHX11_3 = CreateTemporaryHook
          SHX12_3 = SHX9_3
          SHX13_3 = nil
          SHX11_3 = SHX11_3(SHX12_3, SHX13_3)
          SHX10_3 = SHX11_3
          SHX11_3 = table.insert
          SHX12_3 = SHX8_3
          SHX13_3 = SHX10_3
          SHX11_3(SHX12_3, SHX13_3)
        end
      end
      SHX11_3 = vector3
      SHX12_3 = SHX7_3.coords2.x
      SHX13_3 = SHX7_3.coords2.y
      SHX14_3 = SHX7_3.coords2.z
      SHX11_3 = SHX11_3(SHX12_3, SHX13_3, SHX14_3)
      SHX12_3 = nil
      SHX13_3 = SHX7_3.netId2
      if SHX13_3 then
        SHX13_3 = NetworkDoesNetworkIdExist
        SHX14_3 = SHX7_3.netId2
        SHX13_3 = SHX13_3(SHX14_3)
        if SHX13_3 then
          SHX13_3 = NetworkDoesEntityExistWithNetworkId
          SHX14_3 = SHX7_3.netId2
          SHX13_3 = SHX13_3(SHX14_3)
          if SHX13_3 then
            SHX13_3 = NetworkGetEntityFromNetworkId
            SHX14_3 = SHX7_3.netId2
            SHX13_3 = SHX13_3(SHX14_3)
            SHX14_3 = table.insert
            SHX15_3 = SHX0_3
            SHX16_3 = SHX13_3
            SHX14_3(SHX15_3, SHX16_3)
            SHX14_3 = DoesEntityExist
            SHX15_3 = SHX13_3
            SHX14_3 = SHX14_3(SHX15_3)
            if SHX14_3 then
              SHX12_3 = SHX13_3
            end
          end
        end
      end
      if not SHX12_3 then
        SHX13_3 = SHX7_3.netId2
        if not SHX13_3 then
          SHX13_3 = CreateTemporaryHook
          SHX14_3 = SHX11_3
          SHX15_3 = nil
          SHX13_3 = SHX13_3(SHX14_3, SHX15_3)
          SHX12_3 = SHX13_3
          SHX13_3 = table.insert
          SHX14_3 = SHX8_3
          SHX15_3 = SHX12_3
          SHX13_3(SHX14_3, SHX15_3)
        end
      end
      SHX13_3 = RopeLoadTextures
      SHX13_3()
      while true do
        SHX13_3 = RopeAreTexturesLoaded
        SHX13_3 = SHX13_3()
        if SHX13_3 then
          break
        end
        SHX13_3 = Citizen.Wait
        SHX14_3 = 50
        SHX13_3(SHX14_3)
      end
      SHX13_3 = 1
      SHX14_3 = SHX7_3.isWinch
      if SHX14_3 then
        SHX13_3 = 4
      end
      SHX14_3 = GetMaxLength
      SHX15_3 = SHX7_3.isWinch
      SHX14_3 = SHX14_3(SHX15_3)
      SHX15_3 = DoesEntityExist
      SHX16_3 = SHX10_3
      SHX15_3 = SHX15_3(SHX16_3)
      if SHX15_3 then
        SHX15_3 = DoesEntityExist
        SHX16_3 = SHX12_3
        SHX15_3 = SHX15_3(SHX16_3)
        if SHX15_3 then
          SHX15_3 = GetDistanceBetweenCoords
          SHX16_3 = GetEntityCoords
          SHX17_3 = SHX10_3
          SHX16_3 = SHX16_3(SHX17_3)
          SHX17_3 = GetEntityCoords
          SHX18_3 = SHX12_3
          SHX17_3 = SHX17_3(SHX18_3)
          SHX18_3 = true
          SHX15_3 = SHX15_3(SHX16_3, SHX17_3, SHX18_3)
          SHX16_3 = SHX14_3 * 1.5
          if SHX15_3 < SHX16_3 then
            SHX15_3 = AddRope
            SHX16_3 = GetEntityCoords
            SHX17_3 = SHX10_3
            SHX16_3 = SHX16_3(SHX17_3)
            SHX17_3 = 0.0
            SHX18_3 = 0.0
            SHX19_3 = 0.0
            SHX20_3 = 0.0
            SHX21_3 = SHX13_3
            SHX22_3 = SHX7_3.length
            SHX23_3 = 0.5
            SHX24_3 = 1.0
            SHX25_3 = false
            SHX26_3 = false
            SHX27_3 = false
            SHX28_3 = 1.0
            SHX29_3 = false
            SHX15_3 = SHX15_3(SHX16_3, SHX17_3, SHX18_3, SHX19_3, SHX20_3, SHX21_3, SHX22_3, SHX23_3, SHX24_3, SHX25_3, SHX26_3, SHX27_3, SHX28_3, SHX29_3)
            SHX16_3 = Debug
            SHX17_3 = "Created rope"
            SHX18_3 = SHX15_3
            SHX16_3(SHX17_3, SHX18_3)
            SHX7_3.rope = SHX15_3
            SHX7_3.hooks = SHX8_3
            SHX16_3 = ROPES
            SHX17_3 = SHX7_3.ropeId
            SHX16_3[SHX17_3] = SHX7_3
            SHX16_3 = Entity
            SHX17_3 = SHX10_3
            SHX16_3 = SHX16_3(SHX17_3)
            SHX16_3 = SHX16_3.state
            SHX17_3 = SHX16_3
            SHX16_3 = SHX16_3.set
            SHX18_3 = "kq_attached_to"
            SHX19_3 = SHX12_3
            SHX16_3(SHX17_3, SHX18_3, SHX19_3)
            SHX16_3 = Entity
            SHX17_3 = SHX12_3
            SHX16_3 = SHX16_3(SHX17_3)
            SHX16_3 = SHX16_3.state
            SHX17_3 = SHX16_3
            SHX16_3 = SHX16_3.set
            SHX18_3 = "kq_attached_to"
            SHX19_3 = SHX10_3
            SHX16_3(SHX17_3, SHX18_3, SHX19_3)
            SHX16_3 = Entity
            SHX17_3 = SHX10_3
            SHX16_3 = SHX16_3(SHX17_3)
            SHX16_3 = SHX16_3.state
            SHX17_3 = SHX16_3
            SHX16_3 = SHX16_3.set
            SHX18_3 = "kq_rope"
            SHX19_3 = SHX15_3
            SHX16_3(SHX17_3, SHX18_3, SHX19_3)
            SHX16_3 = Entity
            SHX17_3 = SHX10_3
            SHX16_3 = SHX16_3(SHX17_3)
            SHX16_3 = SHX16_3.state
            SHX17_3 = SHX16_3
            SHX16_3 = SHX16_3.set
            SHX18_3 = "kq_winch"
            SHX19_3 = SHX7_3.isWinch
            SHX16_3(SHX17_3, SHX18_3, SHX19_3)
            SHX16_3 = Entity
            SHX17_3 = SHX10_3
            SHX16_3 = SHX16_3(SHX17_3)
            SHX16_3 = SHX16_3.state
            SHX17_3 = SHX16_3
            SHX16_3 = SHX16_3.set
            SHX18_3 = "kq_winch_sub"
            SHX19_3 = SHX7_3.isWinch
            SHX16_3(SHX17_3, SHX18_3, SHX19_3)
            SHX16_3 = Entity
            SHX17_3 = SHX10_3
            SHX16_3 = SHX16_3(SHX17_3)
            SHX16_3 = SHX16_3.state
            SHX17_3 = SHX16_3
            SHX16_3 = SHX16_3.set
            SHX18_3 = "kq_rope_id"
            SHX19_3 = SHX7_3.ropeId
            SHX16_3(SHX17_3, SHX18_3, SHX19_3)
            SHX16_3 = Entity
            SHX17_3 = SHX12_3
            SHX16_3 = SHX16_3(SHX17_3)
            SHX16_3 = SHX16_3.state
            SHX17_3 = SHX16_3
            SHX16_3 = SHX16_3.set
            SHX18_3 = "kq_winch_sub"
            SHX19_3 = SHX7_3.isWinch
            SHX16_3(SHX17_3, SHX18_3, SHX19_3)
            SHX16_3 = SHX7_3.isWinch
            if not SHX16_3 then
              SHX16_3 = Entity
              SHX17_3 = SHX12_3
              SHX16_3 = SHX16_3(SHX17_3)
              SHX16_3 = SHX16_3.state
              SHX17_3 = SHX16_3
              SHX16_3 = SHX16_3.set
              SHX18_3 = "kq_rope"
              SHX19_3 = SHX15_3
              SHX16_3(SHX17_3, SHX18_3, SHX19_3)
              SHX16_3 = Entity
              SHX17_3 = SHX12_3
              SHX16_3 = SHX16_3(SHX17_3)
              SHX16_3 = SHX16_3.state
              SHX17_3 = SHX16_3
              SHX16_3 = SHX16_3.set
              SHX18_3 = "kq_rope_id"
              SHX19_3 = SHX7_3.ropeId
              SHX16_3(SHX17_3, SHX18_3, SHX19_3)
            end
            SHX16_3 = Debug
            SHX17_3 = "Attach rope to "
            SHX18_3 = SHX10_3
            SHX19_3 = SHX12_3
            SHX16_3(SHX17_3, SHX18_3, SHX19_3)
            SHX16_3 = Debug
            SHX17_3 = "Entity1 exists"
            SHX18_3 = DoesEntityExist
            SHX19_3 = SHX10_3
            SHX18_3 = SHX18_3(SHX19_3)
            SHX19_3 = GetEntityCoords
            SHX20_3 = SHX10_3
            SHX19_3, SHX20_3, SHX21_3, SHX22_3, SHX23_3, SHX24_3, SHX25_3, SHX26_3, SHX27_3, SHX28_3, SHX29_3, SHX30_3, SHX31_3, SHX32_3 = SHX19_3(SHX20_3)
            SHX16_3(SHX17_3, SHX18_3, SHX19_3, SHX20_3, SHX21_3, SHX22_3, SHX23_3, SHX24_3, SHX25_3, SHX26_3, SHX27_3, SHX28_3, SHX29_3, SHX30_3, SHX31_3, SHX32_3)
            SHX16_3 = Debug
            SHX17_3 = "Entity2 exists"
            SHX18_3 = DoesEntityExist
            SHX19_3 = SHX12_3
            SHX18_3 = SHX18_3(SHX19_3)
            SHX19_3 = GetEntityCoords
            SHX20_3 = SHX12_3
            SHX19_3, SHX20_3, SHX21_3, SHX22_3, SHX23_3, SHX24_3, SHX25_3, SHX26_3, SHX27_3, SHX28_3, SHX29_3, SHX30_3, SHX31_3, SHX32_3 = SHX19_3(SHX20_3)
            SHX16_3(SHX17_3, SHX18_3, SHX19_3, SHX20_3, SHX21_3, SHX22_3, SHX23_3, SHX24_3, SHX25_3, SHX26_3, SHX27_3, SHX28_3, SHX29_3, SHX30_3, SHX31_3, SHX32_3)
            SHX16_3 = IsEntityPositionFrozen
            SHX17_3 = SHX10_3
            SHX16_3 = SHX16_3(SHX17_3)
            if not SHX16_3 then
              SHX16_3 = IsEntityPositionFrozen
              SHX17_3 = SHX12_3
              SHX16_3 = SHX16_3(SHX17_3)
              if not SHX16_3 then
                SHX16_3 = Debug
                SHX17_3 = SHX7_3.bone1
                SHX18_3 = SHX7_3.bone2
                SHX16_3(SHX17_3, SHX18_3)
                SHX16_3 = GetWorldPositionOfEntityBone
                SHX17_3 = SHX10_3
                SHX18_3 = GetEntityBoneIndexByName
                SHX19_3 = SHX10_3
                SHX20_3 = SHX7_3.bone1
                SHX18_3, SHX19_3, SHX20_3, SHX21_3, SHX22_3, SHX23_3, SHX24_3, SHX25_3, SHX26_3, SHX27_3, SHX28_3, SHX29_3, SHX30_3, SHX31_3, SHX32_3 = SHX18_3(SHX19_3, SHX20_3)
                SHX16_3 = SHX16_3(SHX17_3, SHX18_3, SHX19_3, SHX20_3, SHX21_3, SHX22_3, SHX23_3, SHX24_3, SHX25_3, SHX26_3, SHX27_3, SHX28_3, SHX29_3, SHX30_3, SHX31_3, SHX32_3)
                SHX17_3 = GetWorldPositionOfEntityBone
                SHX18_3 = SHX12_3
                SHX19_3 = GetEntityBoneIndexByName
                SHX20_3 = SHX12_3
                SHX21_3 = SHX7_3.bone2
                SHX19_3, SHX20_3, SHX21_3, SHX22_3, SHX23_3, SHX24_3, SHX25_3, SHX26_3, SHX27_3, SHX28_3, SHX29_3, SHX30_3, SHX31_3, SHX32_3 = SHX19_3(SHX20_3, SHX21_3)
                SHX17_3 = SHX17_3(SHX18_3, SHX19_3, SHX20_3, SHX21_3, SHX22_3, SHX23_3, SHX24_3, SHX25_3, SHX26_3, SHX27_3, SHX28_3, SHX29_3, SHX30_3, SHX31_3, SHX32_3)
                SHX18_3 = GetDistanceBetweenCoords
                SHX19_3 = SHX16_3
                SHX20_3 = SHX17_3
                SHX21_3 = true
                SHX18_3 = SHX18_3(SHX19_3, SHX20_3, SHX21_3)
                SHX19_3 = SHX14_3 * 1.5
                if SHX18_3 < SHX19_3 then
                  SHX18_3 = Debug
                  SHX19_3 = "before attach"
                  SHX18_3(SHX19_3)
                  SHX18_3 = AttachEntitiesToRope
                  SHX19_3 = SHX15_3
                  SHX20_3 = SHX10_3
                  SHX21_3 = SHX12_3
                  SHX22_3 = 0.0
                  SHX23_3 = 0.0
                  SHX24_3 = -0.1
                  SHX25_3 = 0.0
                  SHX26_3 = 0.0
                  SHX27_3 = -0.1
                  SHX28_3 = SHX7_3.length
                  SHX29_3 = false
                  SHX30_3 = false
                  SHX31_3 = SHX7_3.bone1
                  if not SHX31_3 then
                    SHX31_3 = nil
                  end
                  SHX32_3 = SHX7_3.bone2
                  if not SHX32_3 then
                    SHX32_3 = nil
                  end
                  SHX18_3(SHX19_3, SHX20_3, SHX21_3, SHX22_3, SHX23_3, SHX24_3, SHX25_3, SHX26_3, SHX27_3, SHX28_3, SHX29_3, SHX30_3, SHX31_3, SHX32_3)
                  SHX18_3 = Debug
                  SHX19_3 = "after attach"
                  SHX18_3(SHX19_3)
                else
                  SHX18_3 = Debug
                  SHX19_3 = "distance too great"
                  SHX18_3(SHX19_3)
                end
              else
                SHX16_3 = GetWorldPositionOfEntityBone
                SHX17_3 = SHX10_3
                SHX18_3 = GetEntityBoneIndexByName
                SHX19_3 = SHX10_3
                SHX20_3 = SHX7_3.bone1
                SHX18_3, SHX19_3, SHX20_3, SHX21_3, SHX22_3, SHX23_3, SHX24_3, SHX25_3, SHX26_3, SHX27_3, SHX28_3, SHX29_3, SHX30_3, SHX31_3, SHX32_3 = SHX18_3(SHX19_3, SHX20_3)
                SHX16_3 = SHX16_3(SHX17_3, SHX18_3, SHX19_3, SHX20_3, SHX21_3, SHX22_3, SHX23_3, SHX24_3, SHX25_3, SHX26_3, SHX27_3, SHX28_3, SHX29_3, SHX30_3, SHX31_3, SHX32_3)
                SHX17_3 = GetDistanceBetweenCoords
                SHX18_3 = SHX16_3
                SHX19_3 = SHX11_3
                SHX20_3 = true
                SHX17_3 = SHX17_3(SHX18_3, SHX19_3, SHX20_3)
                SHX18_3 = SHX14_3 * 1.5
                if SHX17_3 < SHX18_3 then
                  SHX17_3 = AttachEntitiesToRope
                  SHX18_3 = SHX15_3
                  SHX19_3 = SHX10_3
                  SHX20_3 = SHX12_3
                  SHX21_3 = 0.0
                  SHX22_3 = 0.0
                  SHX23_3 = -0.1
                  SHX24_3 = SHX11_3
                  SHX25_3 = SHX7_3.length
                  SHX26_3 = false
                  SHX27_3 = false
                  SHX28_3 = SHX7_3.bone1
                  if not SHX28_3 then
                    SHX28_3 = nil
                  end
                  SHX29_3 = SHX7_3.bone2
                  if not SHX29_3 then
                    SHX29_3 = nil
                  end
                  SHX17_3(SHX18_3, SHX19_3, SHX20_3, SHX21_3, SHX22_3, SHX23_3, SHX24_3, SHX25_3, SHX26_3, SHX27_3, SHX28_3, SHX29_3)
                end
              end
            else
              SHX16_3 = IsEntityPositionFrozen
              SHX17_3 = SHX12_3
              SHX16_3 = SHX16_3(SHX17_3)
              if not SHX16_3 then
                SHX16_3 = GetWorldPositionOfEntityBone
                SHX17_3 = SHX12_3
                SHX18_3 = GetEntityBoneIndexByName
                SHX19_3 = SHX12_3
                SHX20_3 = SHX7_3.bone2
                SHX18_3, SHX19_3, SHX20_3, SHX21_3, SHX22_3, SHX23_3, SHX24_3, SHX25_3, SHX26_3, SHX27_3, SHX28_3, SHX29_3, SHX30_3, SHX31_3, SHX32_3 = SHX18_3(SHX19_3, SHX20_3)
                SHX16_3 = SHX16_3(SHX17_3, SHX18_3, SHX19_3, SHX20_3, SHX21_3, SHX22_3, SHX23_3, SHX24_3, SHX25_3, SHX26_3, SHX27_3, SHX28_3, SHX29_3, SHX30_3, SHX31_3, SHX32_3)
                SHX17_3 = GetDistanceBetweenCoords
                SHX18_3 = SHX9_3
                SHX19_3 = SHX16_3
                SHX20_3 = true
                SHX17_3 = SHX17_3(SHX18_3, SHX19_3, SHX20_3)
                SHX18_3 = SHX14_3 * 1.5
                if SHX17_3 < SHX18_3 then
                  SHX17_3 = AttachEntitiesToRope
                  SHX18_3 = SHX15_3
                  SHX19_3 = SHX10_3
                  SHX20_3 = SHX12_3
                  SHX21_3 = SHX9_3
                  SHX22_3 = 0.0
                  SHX23_3 = 0.0
                  SHX24_3 = -0.1
                  SHX25_3 = SHX7_3.length
                  SHX26_3 = false
                  SHX27_3 = false
                  SHX28_3 = SHX7_3.bone1
                  if not SHX28_3 then
                    SHX28_3 = nil
                  end
                  SHX29_3 = SHX7_3.bone2
                  if not SHX29_3 then
                    SHX29_3 = nil
                  end
                  SHX17_3(SHX18_3, SHX19_3, SHX20_3, SHX21_3, SHX22_3, SHX23_3, SHX24_3, SHX25_3, SHX26_3, SHX27_3, SHX28_3, SHX29_3)
                end
              else
                SHX16_3 = GetDistanceBetweenCoords
                SHX17_3 = SHX9_3
                SHX18_3 = SHX11_3
                SHX19_3 = true
                SHX16_3 = SHX16_3(SHX17_3, SHX18_3, SHX19_3)
                SHX17_3 = SHX14_3 * 1.5
                if SHX16_3 < SHX17_3 then
                  SHX16_3 = AttachEntitiesToRope
                  SHX17_3 = SHX15_3
                  SHX18_3 = SHX10_3
                  SHX19_3 = SHX12_3
                  SHX20_3 = SHX9_3
                  SHX21_3 = SHX11_3
                  SHX22_3 = SHX7_3.length
                  SHX23_3 = false
                  SHX24_3 = false
                  SHX25_3 = SHX7_3.bone1
                  if not SHX25_3 then
                    SHX25_3 = nil
                  end
                  SHX26_3 = SHX7_3.bone2
                  if not SHX26_3 then
                    SHX26_3 = nil
                  end
                  SHX16_3(SHX17_3, SHX18_3, SHX19_3, SHX20_3, SHX21_3, SHX22_3, SHX23_3, SHX24_3, SHX25_3, SHX26_3)
                end
              end
            end
            SHX16_3 = Debug
            SHX17_3 = "Rope attached"
            SHX16_3(SHX17_3)
            SHX16_3 = SHX7_3.isWinching
            if SHX16_3 then
              SHX16_3 = RopeGetDistanceBetweenEnds
              SHX17_3 = SHX15_3
              SHX16_3 = SHX16_3(SHX17_3)
              if SHX16_3 > 2 then
                SHX17_3 = SetRopeLengthChangeRate
                SHX18_3 = SHX15_3
                SHX19_3 = 1.0
                SHX17_3(SHX18_3, SHX19_3)
                SHX17_3 = StartRopeWinding
                SHX18_3 = SHX15_3
                SHX17_3(SHX18_3)
                SHX17_3 = StartWinchThread
                SHX18_3 = SHX10_3
                SHX19_3 = SHX15_3
                SHX20_3 = SHX7_3.ropeId
                SHX17_3(SHX18_3, SHX19_3, SHX20_3)
              end
            end
          end
        end
      else
        SHX15_3 = Debug
        SHX16_3 = "One of the entities does not exist"
        SHX15_3(SHX16_3)
      end
    end
    ROPE_ENTITIES = SHX0_3
  end
  SHX0_2(SHX1_2)
end
RefreshRopes = SHX0_1
