local SHX0_1, SHX1_1
SHX0_1 = Citizen.CreateThread
function SHX1_1()

  local SHX0_2, SHX1_2, SHX2_2, SHX3_2, SHX4_2, SHX5_2, SHX6_2, SHX7_2, SHX8_2, SHX9_2, SHX10_2, SHX11_2, SHX12_2, SHX13_2, SHX14_2, SHX15_2, SHX16_2, SHX17_2, SHX18_2, SHX19_2, SHX20_2, SHX21_2, SHX22_2, SHX23_2, SHX24_2, SHX25_2, SHX26_2, SHX27_2, SHX28_2, SHX29_2
  while true do
    SHX0_2 = 2000
    SHX1_2 = PlayerPedId
    SHX1_2 = SHX1_2()
    SHX2_2 = GetEntityCoords
    SHX3_2 = SHX1_2
    SHX2_2 = SHX2_2(SHX3_2)
    SHX3_2 = IsPlayerUnreachable
    SHX3_2 = SHX3_2()
    if not SHX3_2 then
      SHX3_2 = ROPES
      SHX3_2 = #SHX3_2
      if SHX3_2 > 0 then
        SHX0_2 = 500
      end
      SHX3_2 = pairs
      SHX4_2 = ROPES
      SHX3_2, SHX4_2, SHX5_2, SHX6_2 = SHX3_2(SHX4_2)
      for SHX7_2, SHX8_2 in SHX3_2, SHX4_2, SHX5_2, SHX6_2 do
        SHX9_2 = vector3
        SHX10_2 = SHX8_2.coords1.x
        SHX11_2 = SHX8_2.coords1.y
        SHX12_2 = SHX8_2.coords1.z
        SHX9_2 = SHX9_2(SHX10_2, SHX11_2, SHX12_2)
        SHX10_2 = SHX8_2.netId1
        if SHX10_2 then
          SHX10_2 = NetworkDoesNetworkIdExist
          SHX11_2 = SHX8_2.netId1
          SHX10_2 = SHX10_2(SHX11_2)
          if SHX10_2 then
            SHX10_2 = NetworkGetEntityFromNetworkId
            SHX11_2 = SHX8_2.netId1
            SHX10_2 = SHX10_2(SHX11_2)
            SHX11_2 = GetWorldPositionOfEntityBone
            SHX12_2 = SHX10_2
            SHX13_2 = GetEntityBoneIndexByName
            SHX14_2 = SHX10_2
            SHX15_2 = SHX8_2.bone1
            SHX13_2, SHX14_2, SHX15_2, SHX16_2, SHX17_2, SHX18_2, SHX19_2, SHX20_2, SHX21_2, SHX22_2, SHX23_2, SHX24_2, SHX25_2, SHX26_2, SHX27_2, SHX28_2, SHX29_2 = SHX13_2(SHX14_2, SHX15_2)
            SHX11_2 = SHX11_2(SHX12_2, SHX13_2, SHX14_2, SHX15_2, SHX16_2, SHX17_2, SHX18_2, SHX19_2, SHX20_2, SHX21_2, SHX22_2, SHX23_2, SHX24_2, SHX25_2, SHX26_2, SHX27_2, SHX28_2, SHX29_2)
            SHX9_2 = SHX11_2
          end
        end
        SHX10_2 = vector3
        SHX11_2 = SHX8_2.coords2.x
        SHX12_2 = SHX8_2.coords2.y
        SHX13_2 = SHX8_2.coords2.z
        SHX10_2 = SHX10_2(SHX11_2, SHX12_2, SHX13_2)
        SHX11_2 = SHX8_2.netId2
        if SHX11_2 then
          SHX11_2 = NetworkDoesNetworkIdExist
          SHX12_2 = SHX8_2.netId2
          SHX11_2 = SHX11_2(SHX12_2)
          if SHX11_2 then
            SHX11_2 = NetworkGetEntityFromNetworkId
            SHX12_2 = SHX8_2.netId2
            SHX11_2 = SHX11_2(SHX12_2)
            SHX12_2 = GetWorldPositionOfEntityBone
            SHX13_2 = SHX11_2
            SHX14_2 = GetEntityBoneIndexByName
            SHX15_2 = SHX11_2
            SHX16_2 = SHX8_2.bone2
            SHX14_2, SHX15_2, SHX16_2, SHX17_2, SHX18_2, SHX19_2, SHX20_2, SHX21_2, SHX22_2, SHX23_2, SHX24_2, SHX25_2, SHX26_2, SHX27_2, SHX28_2, SHX29_2 = SHX14_2(SHX15_2, SHX16_2)
            SHX12_2 = SHX12_2(SHX13_2, SHX14_2, SHX15_2, SHX16_2, SHX17_2, SHX18_2, SHX19_2, SHX20_2, SHX21_2, SHX22_2, SHX23_2, SHX24_2, SHX25_2, SHX26_2, SHX27_2, SHX28_2, SHX29_2)
            SHX10_2 = SHX12_2
          end
        end
        SHX11_2 = {}
        SHX12_2 = SHX9_2
        SHX13_2 = SHX10_2
        SHX11_2[1] = SHX12_2
        SHX11_2[2] = SHX13_2
        SHX12_2 = false
        SHX13_2 = pairs
        SHX14_2 = SHX11_2
        SHX13_2, SHX14_2, SHX15_2, SHX16_2 = SHX13_2(SHX14_2)
        for SHX17_2, SHX18_2 in SHX13_2, SHX14_2, SHX15_2, SHX16_2 do
          if not SHX12_2 then
            SHX19_2 = GetDistanceBetweenCoords
            SHX20_2 = SHX2_2
            SHX21_2 = SHX18_2
            SHX22_2 = true
            SHX19_2 = SHX19_2(SHX20_2, SHX21_2, SHX22_2)
            SHX20_2 = 1.5
            if SHX19_2 < SHX20_2 then
              SHX12_2 = true
              SHX0_2 = 1
              SHX20_2 = L
              SHX21_2 = "~w~Hold ~r~[~w~{INPUT}~r~]~w~ to detach the rope"
              SHX20_2 = SHX20_2(SHX21_2)
              SHX21_2 = SHX20_2
              SHX20_2 = SHX20_2.gsub
              SHX22_2 = "{INPUT}"
              SHX23_2 = Config.keybinds.remove.label
              SHX20_2 = SHX20_2(SHX21_2, SHX22_2, SHX23_2)
              SHX21_2 = Config.inputType
              if "top-left" == SHX21_2 then
                SHX21_2 = L
                SHX22_2 = "~w~Hold ~{INPUT}~ to detach the rope"
                SHX21_2 = SHX21_2(SHX22_2)
                SHX22_2 = SHX21_2
                SHX21_2 = SHX21_2.gsub
                SHX23_2 = "{INPUT}"
                SHX24_2 = Config.keybinds.remove.name
                SHX21_2 = SHX21_2(SHX22_2, SHX23_2, SHX24_2)
                SHX20_2 = SHX21_2
              end
              SHX21_2 = CreateKQInput
              SHX22_2 = vector3
              SHX23_2 = 0.0
              SHX24_2 = 0.0
              SHX25_2 = 0.1
              SHX22_2 = SHX22_2(SHX23_2, SHX24_2, SHX25_2)
              SHX22_2 = SHX18_2 + SHX22_2
              SHX23_2 = SHX20_2
              SHX24_2 = Config.keybinds.remove.input
              SHX25_2 = true
              function SHX26_2()

                local SHX0_3, SHX1_3, SHX2_3
                SHX0_3 = TriggerServerEvent
                SHX1_3 = "kq_towing:server:removeRope"
                SHX2_3 = SHX7_2
                SHX0_3(SHX1_3, SHX2_3)
              end
              SHX27_2 = Config.keybinds.remove.duration
              if not SHX27_2 then
                SHX27_2 = 5000
              end
              function SHX28_2()

                local SHX0_3, SHX1_3
                SHX0_3 = PlayRopeUntieAnimation
                SHX1_3 = SHX18_2
                SHX0_3(SHX1_3)
              end
              function SHX29_2()

                local SHX0_3, SHX1_3
                SHX0_3 = ClearPedTasks
                SHX1_3 = SHX1_2
                SHX0_3(SHX1_3)
              end
              SHX21_2(SHX22_2, SHX23_2, SHX24_2, SHX25_2, SHX26_2, SHX27_2, SHX28_2, SHX29_2)
            end
          end
        end
      end
    end
    SHX3_2 = Citizen.Wait
    SHX4_2 = SHX0_2
    SHX3_2(SHX4_2)
  end
end
SHX0_1(SHX1_1)
