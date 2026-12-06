local SHX0_1, SHX1_1
SHX0_1 = {}
SHX0_1.holding = false
SHX0_1.timeLeft = 100000
function SHX1_1(SHX0_2, SHX1_2, SHX2_2, SHX3_2, SHX4_2, SHX5_2, SHX6_2, SHX7_2)

  local SHX8_2, SHX9_2, SHX10_2, SHX11_2, SHX12_2, SHX13_2, SHX14_2, SHX15_2
  SHX8_2 = SHX0_2
  SHX9_2 = type
  SHX10_2 = SHX0_2
  SHX9_2 = SHX9_2(SHX10_2)
  if "number" == SHX9_2 then
    SHX9_2 = GetEntityCoords
    SHX10_2 = SHX0_2
    SHX9_2 = SHX9_2(SHX10_2)
    SHX8_2 = SHX9_2
  end
  SHX9_2 = Config.inputType
  if "top-left" == SHX9_2 then
    SHX9_2 = KeybindTip
    SHX10_2 = SHX1_2
    SHX9_2(SHX10_2)
  else
    SHX9_2 = Config.inputType
    if "help-text" == SHX9_2 then
      SHX9_2 = FloatingText
      SHX10_2 = SHX8_2
      SHX11_2 = SHX1_2
      SHX9_2(SHX10_2, SHX11_2)
    elseif SHX3_2 then
      SHX9_2 = SHX0_1.holding
      if SHX9_2 then
        SHX9_2 = math.floor
        SHX10_2 = SHX0_1.timeLeft
        SHX10_2 = SHX5_2 - SHX10_2
        SHX10_2 = SHX10_2 / SHX5_2
        SHX10_2 = SHX10_2 * 15
        SHX9_2 = SHX9_2(SHX10_2)
        if SHX9_2 <= 0 then
          SHX9_2 = 1
        end
        SHX10_2 = SHX1_2
        SHX11_2 = [[

~r~]]
        SHX10_2 = SHX10_2 .. SHX11_2
        SHX1_2 = SHX10_2
        SHX10_2 = 1
        SHX11_2 = 15
        SHX12_2 = 1
        for SHX13_2 = SHX10_2, SHX11_2, SHX12_2 do
          if SHX9_2 == SHX13_2 then
            SHX14_2 = SHX1_2
            SHX15_2 = "~w~"
            SHX14_2 = SHX14_2 .. SHX15_2
            SHX1_2 = SHX14_2
          end
          SHX14_2 = SHX1_2
          SHX15_2 = "|"
          SHX14_2 = SHX14_2 .. SHX15_2
          SHX1_2 = SHX14_2
        end
      end
      SHX9_2 = Draw3DText
      SHX10_2 = SHX8_2
      SHX11_2 = SHX1_2
      SHX12_2 = 0.042
      SHX9_2(SHX10_2, SHX11_2, SHX12_2)
    else
      SHX9_2 = Draw3DText
      SHX10_2 = SHX8_2
      SHX11_2 = SHX1_2
      SHX12_2 = 0.042
      SHX9_2(SHX10_2, SHX11_2, SHX12_2)
    end
  end
  if SHX3_2 then
    SHX9_2 = SHX0_1.holding
    if not SHX9_2 then
      SHX0_1.timeLeft = SHX5_2
    end
    SHX9_2 = HoldDownInput
    SHX10_2 = SHX2_2
    SHX11_2 = SHX4_2
    SHX12_2 = SHX5_2
    SHX13_2 = SHX6_2
    SHX14_2 = SHX7_2
    SHX9_2(SHX10_2, SHX11_2, SHX12_2, SHX13_2, SHX14_2)
  else
    SHX9_2 = IsControlJustReleased
    SHX10_2 = 0
    SHX11_2 = SHX2_2
    SHX9_2 = SHX9_2(SHX10_2, SHX11_2)
    if SHX9_2 then
      SHX9_2 = SHX4_2
      SHX9_2()
    end
  end
end
CreateKQInput = SHX1_1
function SHX1_1(SHX0_2, SHX1_2, SHX2_2, SHX3_2, SHX4_2)

  local SHX5_2, SHX6_2, SHX7_2
  SHX5_2 = IsControlJustPressed
  SHX6_2 = 0
  SHX7_2 = SHX0_2
  SHX5_2 = SHX5_2(SHX6_2, SHX7_2)
  if SHX5_2 then
    SHX5_2 = Citizen.CreateThread
    function SHX6_2()

      local SHX0_3, SHX1_3, SHX2_3, SHX3_3
      SHX0_3 = GetGameTimer
      SHX0_3 = SHX0_3()
      SHX1_3 = SHX3_2
      SHX1_3()
      while true do
        SHX1_3 = IsControlPressed
        SHX2_3 = 0
        SHX3_3 = SHX0_2
        SHX1_3 = SHX1_3(SHX2_3, SHX3_3)
        if not SHX1_3 then
          break
        end
        SHX0_1.holding = true
        SHX1_3 = SHX2_2
        SHX1_3 = SHX0_3 + SHX1_3
        SHX2_3 = GetGameTimer
        SHX2_3 = SHX2_3()
        SHX1_3 = SHX1_3 - SHX2_3
        SHX0_1.timeLeft = SHX1_3
        SHX1_3 = Citizen.Wait
        SHX2_3 = 10
        SHX1_3(SHX2_3)
        SHX1_3 = GetGameTimer
        SHX1_3 = SHX1_3()
        SHX2_3 = SHX2_2
        SHX1_3 = SHX1_3 - SHX2_3
        if SHX0_3 < SHX1_3 then
          SHX0_1.holding = false
          SHX1_3 = SHX1_2
          return SHX1_3()
        end
      end
      SHX1_3 = SHX4_2
      SHX1_3()
      SHX0_1.holding = false
    end
    SHX5_2(SHX6_2)
  end
end
HoldDownInput = SHX1_1
function SHX1_1(SHX0_2, SHX1_2)

  local SHX2_2, SHX3_2, SHX4_2, SHX5_2, SHX6_2, SHX7_2, SHX8_2
  SHX2_2 = AddTextEntry
  SHX3_2 = "KqFloatingHelpNotification"
  SHX4_2 = SHX1_2
  SHX2_2(SHX3_2, SHX4_2)
  SHX2_2 = SetFloatingHelpTextWorldPosition
  SHX3_2 = 1
  SHX4_2 = SHX0_2
  SHX2_2(SHX3_2, SHX4_2)
  SHX2_2 = SetFloatingHelpTextStyle
  SHX3_2 = 1
  SHX4_2 = 1
  SHX5_2 = 2
  SHX6_2 = -1
  SHX7_2 = 3
  SHX8_2 = 2
  SHX2_2(SHX3_2, SHX4_2, SHX5_2, SHX6_2, SHX7_2, SHX8_2)
  SHX2_2 = BeginTextCommandDisplayHelp
  SHX3_2 = "KqFloatingHelpNotification"
  SHX2_2(SHX3_2)
  SHX2_2 = EndTextCommandDisplayHelp
  SHX3_2 = 2
  SHX4_2 = false
  SHX5_2 = false
  SHX6_2 = -1
  SHX2_2(SHX3_2, SHX4_2, SHX5_2, SHX6_2)
end
FloatingText = SHX1_1
