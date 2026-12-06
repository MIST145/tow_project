local SHX0_1, SHX1_1
SHX0_1 = {}
function SHX1_1(SHX0_2, SHX1_2, SHX2_2)

  local SHX3_2, SHX4_2, SHX5_2, SHX6_2
  SHX3_2 = SHX0_1
  SHX4_2 = {}
  SHX4_2.data = SHX1_2
  SHX5_2 = GetGameTimer
  SHX5_2 = SHX5_2()
  SHX6_2 = SHX2_2 or SHX6_2
  if not SHX2_2 then
    SHX6_2 = 3000
  end
  SHX5_2 = SHX5_2 + SHX6_2
  SHX4_2.maxAge = SHX5_2
  SHX3_2[SHX0_2] = SHX4_2
end
SaveCache = SHX1_1
function SHX1_1(SHX0_2, SHX1_2, SHX2_2)

  local SHX3_2, SHX4_2, SHX5_2, SHX6_2, SHX7_2
  SHX3_2 = SHX0_1
  SHX3_2 = SHX3_2[SHX0_2]
  if SHX3_2 then
    SHX3_2 = SHX0_1
    SHX3_2 = SHX3_2[SHX0_2]
    SHX3_2 = SHX3_2.maxAge
    SHX4_2 = GetGameTimer
    SHX4_2 = SHX4_2()
    if not (SHX3_2 < SHX4_2) then
      goto SHX_LABEL_27
    end
  end
  SHX3_2 = {}
  SHX4_2 = SHX1_2
  SHX4_2, SHX5_2, SHX6_2, SHX7_2 = SHX4_2()
  SHX3_2[1] = SHX4_2
  SHX3_2[2] = SHX5_2
  SHX3_2[3] = SHX6_2
  SHX3_2[4] = SHX7_2
  SHX4_2 = SaveCache
  SHX5_2 = SHX0_2
  SHX6_2 = SHX3_2
  SHX7_2 = SHX2_2
  SHX4_2(SHX5_2, SHX6_2, SHX7_2)
  SHX4_2 = table.unpack
  SHX5_2 = SHX3_2
  do return SHX4_2(SHX5_2) end
  ::SHX_LABEL_27::
  SHX3_2 = table.unpack
  SHX4_2 = SHX0_1
  SHX4_2 = SHX4_2[SHX0_2]
  SHX4_2 = SHX4_2.data
  return SHX3_2(SHX4_2)
end
UseCache = SHX1_1
