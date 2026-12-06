local SHX0_1, SHX1_1, SHX2_1, SHX3_1, SHX4_1
SHX0_1 = false
SHX1_1 = Citizen.CreateThread
function SHX2_1()

  local SHX0_2, SHX1_2, SHX2_2, SHX3_2, SHX4_2, SHX5_2, SHX6_2, SHX7_2, SHX8_2, SHX9_2, SHX10_2, SHX11_2, SHX12_2
  while true do
    SHX0_2 = 2000
    SHX1_2 = PlayerPedId
    SHX1_2 = SHX1_2()
    SHX2_2 = false
    SHX3_2 = IsPedInAnyVehicle
    SHX4_2 = SHX1_2
    SHX5_2 = false
    SHX3_2 = SHX3_2(SHX4_2, SHX5_2)
    if SHX3_2 then
      SHX3_2 = GetVehiclePedIsIn
      SHX4_2 = SHX1_2
      SHX3_2 = SHX3_2(SHX4_2)
      SHX4_2 = GetEntityState
      SHX5_2 = SHX3_2
      SHX4_2 = SHX4_2(SHX5_2)
      SHX5_2 = GetPedInVehicleSeat
      SHX6_2 = SHX3_2
      SHX7_2 = -1
      SHX5_2 = SHX5_2(SHX6_2, SHX7_2)
      if SHX5_2 == SHX1_2 then
        SHX5_2 = DoesVehicleHaveWinch
        SHX6_2 = SHX3_2
        SHX5_2 = SHX5_2(SHX6_2)
        if SHX5_2 then
          SHX0_2 = 1000
          SHX6_2 = GetRopeLength
          SHX7_2 = SHX4_2.kq_rope
          SHX6_2 = SHX6_2(SHX7_2)
          if SHX6_2 > 2 then
            SHX0_2 = 100
            SHX2_2 = true
            SHX7_2 = SHX0_1
            if not SHX7_2 then
              SHX7_2 = SetKeybindTip
              SHX8_2 = L
              SHX9_2 = "~w~Hold ~{INPUT}~ to winch"
              SHX8_2 = SHX8_2(SHX9_2)
              SHX9_2 = SHX8_2
              SHX8_2 = SHX8_2.gsub
              SHX10_2 = "{INPUT}"
              SHX11_2 = Config.keybinds.winch.name
              SHX8_2, SHX9_2, SHX10_2, SHX11_2, SHX12_2 = SHX8_2(SHX9_2, SHX10_2, SHX11_2)
              SHX7_2(SHX8_2, SHX9_2, SHX10_2, SHX11_2, SHX12_2)
              SHX7_2 = IsControlPressed
              SHX8_2 = 0
              SHX9_2 = Config.keybinds.winch.input
              SHX7_2 = SHX7_2(SHX8_2, SHX9_2)
              if SHX7_2 then
                SHX7_2 = true
                SHX0_1 = SHX7_2
                SHX7_2 = NetworkGetNetworkIdFromEntity
                SHX8_2 = SHX3_2
                SHX7_2 = SHX7_2(SHX8_2)
                SHX8_2 = TriggerServerEvent
                SHX9_2 = "kq_towing:server:setWinching"
                SHX10_2 = SHX4_2.kq_rope_id
                SHX11_2 = SHX7_2
                SHX12_2 = SHX0_1
                SHX8_2(SHX9_2, SHX10_2, SHX11_2, SHX12_2)
                SHX8_2 = Citizen.Wait
                SHX9_2 = 100
                SHX8_2(SHX9_2)
                SHX8_2 = StartWinchThread
                SHX9_2 = SHX3_2
                SHX10_2 = SHX4_2.kq_rope
                SHX11_2 = SHX4_2.kq_rope_id
                SHX8_2(SHX9_2, SHX10_2, SHX11_2)
                SHX8_2 = SetKeybindTip
                SHX9_2 = L
                SHX10_2 = "~w~Release ~{INPUT}~ to stop winching"
                SHX9_2 = SHX9_2(SHX10_2)
                SHX10_2 = SHX9_2
                SHX9_2 = SHX9_2.gsub
                SHX11_2 = "{INPUT}"
                SHX12_2 = Config.keybinds.winch.name
                SHX9_2, SHX10_2, SHX11_2, SHX12_2 = SHX9_2(SHX10_2, SHX11_2, SHX12_2)
                SHX8_2(SHX9_2, SHX10_2, SHX11_2, SHX12_2)
                SHX8_2 = Citizen.Wait
                SHX9_2 = 500
                SHX8_2(SHX9_2)
              end
            else
              SHX7_2 = SetKeybindTip
              SHX8_2 = L
              SHX9_2 = "~w~Release ~{INPUT}~ to stop winching"
              SHX8_2 = SHX8_2(SHX9_2)
              SHX9_2 = SHX8_2
              SHX8_2 = SHX8_2.gsub
              SHX10_2 = "{INPUT}"
              SHX11_2 = Config.keybinds.winch.name
              SHX8_2, SHX9_2, SHX10_2, SHX11_2, SHX12_2 = SHX8_2(SHX9_2, SHX10_2, SHX11_2)
              SHX7_2(SHX8_2, SHX9_2, SHX10_2, SHX11_2, SHX12_2)
              SHX7_2 = IsControlPressed
              SHX8_2 = 0
              SHX9_2 = Config.keybinds.winch.input
              SHX7_2 = SHX7_2(SHX8_2, SHX9_2)
              if not SHX7_2 then
                SHX7_2 = false
                SHX0_1 = SHX7_2
                SHX7_2 = NetworkGetNetworkIdFromEntity
                SHX8_2 = SHX3_2
                SHX7_2 = SHX7_2(SHX8_2)
                SHX8_2 = TriggerServerEvent
                SHX9_2 = "kq_towing:server:setWinching"
                SHX10_2 = SHX4_2.kq_rope_id
                SHX11_2 = SHX7_2
                SHX12_2 = SHX0_1
                SHX8_2(SHX9_2, SHX10_2, SHX11_2, SHX12_2)
              end
            end
          end
        end
      end
    end
    if not SHX2_2 then
      SHX3_2 = ResetKeybindTip
      SHX3_2()
    end
    SHX3_2 = Citizen.Wait
    SHX4_2 = SHX0_2
    SHX3_2(SHX4_2)
  end
end
SHX1_1(SHX2_1)
function SHX1_1(SHX0_2, SHX1_2, SHX2_2)

  local SHX3_2, SHX4_2
  SHX3_2 = Citizen.CreateThread
  function SHX4_2()

    local SHX0_3, SHX1_3, SHX2_3, SHX3_3, SHX4_3, SHX5_3, SHX6_3
    while true do
      SHX0_3 = Entity
      SHX1_3 = SHX0_2
      SHX0_3 = SHX0_3(SHX1_3)
      SHX0_3 = SHX0_3.state.kq_is_winching
      if not SHX0_3 then
        break
      end
      SHX0_3 = DoesRopeExist
      SHX1_3 = SHX1_2
      SHX0_3 = SHX0_3(SHX1_3)
      if not SHX0_3 then
        break
      end
      SHX0_3 = RopeGetDistanceBetweenEnds
      SHX1_3 = SHX1_2
      SHX0_3 = SHX0_3(SHX1_3)
      if SHX0_3 <= 2 then
        SHX1_3 = NetworkGetNetworkIdFromEntity
        SHX2_3 = SHX0_2
        SHX1_3 = SHX1_3(SHX2_3)
        SHX2_3 = TriggerServerEvent
        SHX3_3 = "kq_towing:server:setWinching"
        SHX4_3 = Entity
        SHX5_3 = SHX0_2
        SHX4_3 = SHX4_3(SHX5_3)
        SHX4_3 = SHX4_3.state.kq_rope_id
        SHX5_3 = SHX1_3
        SHX6_3 = false
        SHX2_3(SHX3_3, SHX4_3, SHX5_3, SHX6_3)
      else
        SHX1_3 = TriggerServerEvent
        SHX2_3 = "kq_towing:server:setWinchLength"
        SHX3_3 = SHX2_2
        SHX4_3 = SHX0_3
        SHX1_3(SHX2_3, SHX3_3, SHX4_3)
      end
      SHX1_3 = Citizen.Wait
      SHX2_3 = 500
      SHX1_3(SHX2_3)
    end
  end
  SHX3_2(SHX4_2)
end
StartWinchThread = SHX1_1
SHX1_1 = AddStateBagChangeHandler
SHX2_1 = "kq_is_winching"
SHX3_1 = nil
function SHX4_1(SHX0_2, SHX1_2, SHX2_2)

  local SHX3_2, SHX4_2, SHX5_2, SHX6_2, SHX7_2, SHX8_2
  SHX3_2 = GetEntityFromStateBagName
  SHX4_2 = SHX0_2
  SHX3_2 = SHX3_2(SHX4_2)
  if 0 ~= SHX3_2 then
    SHX4_2 = DoesEntityExist
    SHX5_2 = SHX3_2
    SHX4_2 = SHX4_2(SHX5_2)
    if SHX4_2 then
      goto SHX_LABEL_12
    end
  end
  do return end
  ::SHX_LABEL_12::
  SHX4_2 = Entity
  SHX5_2 = SHX3_2
  SHX4_2 = SHX4_2(SHX5_2)
  SHX4_2 = SHX4_2.state.kq_rope_id
  SHX5_2 = ROPES
  SHX5_2 = SHX5_2[SHX4_2]
  if SHX5_2 then
    SHX5_2 = ROPES
    SHX5_2 = SHX5_2[SHX4_2]
    SHX5_2 = SHX5_2.rope
    SHX6_2 = ROPES
    SHX6_2 = SHX6_2[SHX4_2]
    SHX6_2.isWinching = SHX2_2
    SHX6_2 = SetRopeLengthChangeRate
    SHX7_2 = SHX5_2
    SHX8_2 = 1.0
    SHX6_2(SHX7_2, SHX8_2)
    if SHX2_2 then
      SHX6_2 = StartRopeWinding
      SHX7_2 = SHX5_2
      SHX6_2(SHX7_2)
    else
      SHX6_2 = StopRopeWinding
      SHX7_2 = SHX5_2
      SHX6_2(SHX7_2)
    end
  end
end
SHX1_1(SHX2_1, SHX3_1, SHX4_1)
