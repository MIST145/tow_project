local SHX0_1, SHX1_1, SHX2_1, SHX3_1, SHX4_1
SHX0_1 = {}
SHX1_1 = SetConvarReplicated
SHX2_1 = CONVAR_NAME
SHX3_1 = json.encode
SHX4_1 = {}
SHX3_1, SHX4_1 = SHX3_1(SHX4_1)
SHX1_1(SHX2_1, SHX3_1, SHX4_1)
SHX1_1 = RegisterNetEvent
SHX2_1 = "kq_towing:server:createRope"
SHX1_1(SHX2_1)
SHX1_1 = AddEventHandler
SHX2_1 = "kq_towing:server:createRope"
function SHX3_1(SHX0_2, SHX1_2, SHX2_2, SHX3_2, SHX4_2, SHX5_2, SHX6_2, SHX7_2, SHX8_2)

  local SHX9_2, SHX10_2, SHX11_2, SHX12_2, SHX13_2, SHX14_2, SHX15_2, SHX16_2
  SHX9_2 = source
  if SHX8_2 then
    SHX10_2 = false
    if SHX7_2 then
      SHX11_2 = RemovePlayerItem
      SHX12_2 = SHX9_2
      SHX13_2 = Config.items.winch
      SHX14_2 = 1
      SHX11_2 = SHX11_2(SHX12_2, SHX13_2, SHX14_2)
      SHX10_2 = SHX11_2
    else
      SHX11_2 = RemovePlayerItem
      SHX12_2 = SHX9_2
      SHX13_2 = Config.items.towingRope
      SHX14_2 = 1
      SHX11_2 = SHX11_2(SHX12_2, SHX13_2, SHX14_2)
      SHX10_2 = SHX11_2
    end
    if not SHX10_2 then
      return
    end
  end
  SHX10_2 = GetGameTimer
  SHX10_2 = SHX10_2()
  SHX11_2 = "_"
  SHX12_2 = math.random
  SHX13_2 = 0
  SHX14_2 = 99999
  SHX12_2 = SHX12_2(SHX13_2, SHX14_2)
  SHX10_2 = SHX10_2 .. SHX11_2 .. SHX12_2
  SHX11_2 = SHX0_1
  SHX12_2 = {}
  SHX12_2.ropeId = SHX10_2
  SHX12_2.coords1 = SHX0_2
  SHX12_2.netId1 = SHX1_2
  SHX12_2.bone1 = SHX2_2
  SHX12_2.coords2 = SHX3_2
  SHX12_2.netId2 = SHX4_2
  SHX12_2.bone2 = SHX5_2
  SHX12_2.length = SHX6_2
  SHX12_2.isWinch = SHX7_2
  SHX12_2.isWinching = false
  SHX12_2.isItem = SHX8_2
  SHX11_2[SHX10_2] = SHX12_2
  SHX11_2 = NetworkGetEntityFromNetworkId
  SHX12_2 = SHX1_2
  SHX11_2 = SHX11_2(SHX12_2)
  SHX12_2 = SetVehicleBodyHealth
  SHX13_2 = SHX11_2
  SHX14_2 = GetVehicleBodyHealth
  SHX15_2 = SHX11_2
  SHX14_2 = SHX14_2(SHX15_2)
  SHX14_2 = SHX14_2 - 0.1
  SHX12_2(SHX13_2, SHX14_2)
  SHX12_2 = NetworkGetEntityFromNetworkId
  SHX13_2 = SHX4_2
  SHX12_2 = SHX12_2(SHX13_2)
  SHX13_2 = SetVehicleBodyHealth
  SHX14_2 = SHX12_2
  SHX15_2 = GetVehicleBodyHealth
  SHX16_2 = SHX12_2
  SHX15_2 = SHX15_2(SHX16_2)
  SHX15_2 = SHX15_2 - 0.1
  SHX13_2(SHX14_2, SHX15_2)
  SHX13_2 = SetConvarReplicated
  SHX14_2 = CONVAR_NAME
  SHX15_2 = json.encode
  SHX16_2 = SHX0_1
  SHX15_2, SHX16_2 = SHX15_2(SHX16_2)
  SHX13_2(SHX14_2, SHX15_2, SHX16_2)
  SHX13_2 = Citizen.Wait
  SHX14_2 = 25
  SHX13_2(SHX14_2)
  SHX13_2 = TriggerClientEvent
  SHX14_2 = "kq_towing:client:forceRefresh"
  SHX15_2 = -1
  SHX13_2(SHX14_2, SHX15_2)
end
SHX1_1(SHX2_1, SHX3_1)
SHX1_1 = RegisterNetEvent
SHX2_1 = "kq_towing:server:removeRope"
SHX1_1(SHX2_1)
SHX1_1 = AddEventHandler
SHX2_1 = "kq_towing:server:removeRope"
function SHX3_1(SHX0_2)

  local SHX1_2, SHX2_2, SHX3_2, SHX4_2, SHX5_2
  SHX1_2 = source
  SHX2_2 = SHX0_1
  SHX2_2 = SHX2_2[SHX0_2]
  if SHX2_2 then
    SHX2_2 = SHX0_1
    SHX2_2 = SHX2_2[SHX0_2]
    SHX2_2 = SHX2_2.isItem
    if SHX2_2 then
      SHX2_2 = SHX0_1
      SHX2_2 = SHX2_2[SHX0_2]
      SHX2_2 = SHX2_2.isWinch
      if SHX2_2 then
        SHX2_2 = AddPlayerItem
        SHX3_2 = SHX1_2
        SHX4_2 = Config.items.winch
        SHX5_2 = 1
        SHX2_2(SHX3_2, SHX4_2, SHX5_2)
      else
        SHX2_2 = AddPlayerItem
        SHX3_2 = SHX1_2
        SHX4_2 = Config.items.towingRope
        SHX5_2 = 1
        SHX2_2(SHX3_2, SHX4_2, SHX5_2)
      end
    end
  end
  SHX2_2 = SHX0_1
  SHX2_2[SHX0_2] = nil
  SHX2_2 = SetConvarReplicated
  SHX3_2 = CONVAR_NAME
  SHX4_2 = json.encode
  SHX5_2 = SHX0_1
  SHX4_2, SHX5_2 = SHX4_2(SHX5_2)
  SHX2_2(SHX3_2, SHX4_2, SHX5_2)
  SHX2_2 = Citizen.Wait
  SHX3_2 = 25
  SHX2_2(SHX3_2)
  SHX2_2 = TriggerClientEvent
  SHX3_2 = "kq_towing:client:forceRefresh"
  SHX4_2 = -1
  SHX2_2(SHX3_2, SHX4_2)
end
SHX1_1(SHX2_1, SHX3_1)
SHX1_1 = RegisterNetEvent
SHX2_1 = "kq_towing:server:setWinching"
SHX1_1(SHX2_1)
SHX1_1 = AddEventHandler
SHX2_1 = "kq_towing:server:setWinching"
function SHX3_1(SHX0_2, SHX1_2, SHX2_2)

  local SHX3_2, SHX4_2, SHX5_2, SHX6_2, SHX7_2, SHX8_2, SHX9_2, SHX10_2
  SHX3_2 = NetworkGetEntityFromNetworkId
  SHX4_2 = SHX1_2
  SHX3_2 = SHX3_2(SHX4_2)
  SHX4_2 = pairs
  SHX5_2 = SHX0_1
  SHX4_2, SHX5_2, SHX6_2, SHX7_2 = SHX4_2(SHX5_2)
  for SHX8_2, SHX9_2 in SHX4_2, SHX5_2, SHX6_2, SHX7_2 do
    SHX10_2 = SHX9_2.ropeId
    if SHX10_2 == SHX0_2 then
      SHX10_2 = SHX0_1
      SHX10_2 = SHX10_2[SHX8_2]
      SHX10_2.isWinching = SHX2_2
    end
  end
  SHX4_2 = Entity
  SHX5_2 = SHX3_2
  SHX4_2 = SHX4_2(SHX5_2)
  SHX4_2 = SHX4_2.state
  SHX4_2.kq_is_winching = SHX2_2
  SHX4_2 = SetConvarReplicated
  SHX5_2 = CONVAR_NAME
  SHX6_2 = json.encode
  SHX7_2 = SHX0_1
  SHX6_2, SHX7_2, SHX8_2, SHX9_2, SHX10_2 = SHX6_2(SHX7_2)
  SHX4_2(SHX5_2, SHX6_2, SHX7_2, SHX8_2, SHX9_2, SHX10_2)
end
SHX1_1(SHX2_1, SHX3_1)
SHX1_1 = RegisterNetEvent
SHX2_1 = "kq_towing:server:setWinchLength"
SHX1_1(SHX2_1)
SHX1_1 = AddEventHandler
SHX2_1 = "kq_towing:server:setWinchLength"
function SHX3_1(SHX0_2, SHX1_2)

  local SHX2_2, SHX3_2, SHX4_2, SHX5_2, SHX6_2, SHX7_2, SHX8_2
  SHX2_2 = pairs
  SHX3_2 = SHX0_1
  SHX2_2, SHX3_2, SHX4_2, SHX5_2 = SHX2_2(SHX3_2)
  for SHX6_2, SHX7_2 in SHX2_2, SHX3_2, SHX4_2, SHX5_2 do
    SHX8_2 = SHX7_2.ropeId
    if SHX8_2 == SHX0_2 then
      SHX8_2 = SHX0_1
      SHX8_2 = SHX8_2[SHX6_2]
      SHX8_2.length = SHX1_2
    end
  end
  SHX2_2 = SetConvarReplicated
  SHX3_2 = CONVAR_NAME
  SHX4_2 = json.encode
  SHX5_2 = SHX0_1
  SHX4_2, SHX5_2, SHX6_2, SHX7_2, SHX8_2 = SHX4_2(SHX5_2)
  SHX2_2(SHX3_2, SHX4_2, SHX5_2, SHX6_2, SHX7_2, SHX8_2)
end
SHX1_1(SHX2_1, SHX3_1)
function SHX1_1(SHX0_2, SHX1_2)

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
Contains = SHX1_1
function SHX1_1(SHX0_2)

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
L = SHX1_1
