-- # Flatbed Editor # --
-- Ferramenta de configuração: /flatbededitor (requer ACE flatbed.editor)
-- Spawna o modelo localmente (não em rede, sem freeze), deixa posicionar a rampa recolhida/baixada,
-- definir o bone e imprime o bloco pronto para colar em shared/shared.lua.

local Editor = nil -- { vehicle, model, modelName, kind, bone, closed, opened, ramp, rampModel, rampObj, mode, sequence, parts }

local function Notify( kind, key, ... )
	lib.notify( { type = kind, description = locale( key, ... ) } )
end

local function Clamp( value )
	return math.max( 0.0, math.min( 1.0, value ) )
end

local function Fmt( value )
	if not value then return "-" end
	return string.format( "%.3f", value )
end

local function IsEditorAlive()
	return Editor ~= nil and DoesEntityExist( Editor.vehicle )
end

local function CloseEditor()
	if Editor and Editor.testVehicle and DoesEntityExist( Editor.testVehicle ) then
		DeleteEntity( Editor.testVehicle )
	end

	if Editor and Editor.rampObj and DoesEntityExist( Editor.rampObj ) then
		DeleteEntity( Editor.rampObj )
	end

	if Editor and DoesEntityExist( Editor.vehicle ) then
		DeleteEntity( Editor.vehicle )
	end

	Editor = nil
end

local function ApplyArm( position )
	SetVehicleBulldozerArmPosition( Editor.vehicle, position, false )
	ActivatePhysics( Editor.vehicle )
end

local function ApplyBone( bone )
	if GetEntityBoneIndexByName( Editor.vehicle, bone ) == -1 then
		return false
	end

	Editor.bone = bone
	return true
end

-- Esfera vermelha no bone atual
local function StartBoneMarker( vehicle )
	CreateThread( function ()
		while Editor and Editor.vehicle == vehicle and DoesEntityExist( vehicle ) do
			local boneIndex = Editor.bone and GetEntityBoneIndexByName( vehicle, Editor.bone ) or -1
			local c = boneIndex == -1 and GetEntityCoords( vehicle ) or GetWorldPositionOfEntityBone( vehicle, boneIndex )
			DrawMarker( 28, c.x, c.y, c.z, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.12, 0.12, 0.12, 255, 60, 60, 180, false, false, 2, false, nil, nil, false )

			-- esfera azul no ponto do winch (acompanha o bone ou a raiz do veículo)
			if Editor.winch then
				local wx, wy, wz
				if boneIndex == -1 then
					local world = GetOffsetFromEntityInWorldCoords( vehicle, Editor.winch.x, Editor.winch.y, Editor.winch.z )
					wx, wy, wz = world.x, world.y, world.z
				else
					wx, wy, wz = Shared.BoneToWorld( vehicle, boneIndex, Editor.winch )
				end
				DrawMarker( 28, wx, wy, wz, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.12, 0.12, 0.12, 60, 140, 255, 200, false, false, 2, false, nil, nil, false )
			end

			Wait( 0 ) -- DrawMarker precisa de ser chamado todo frame; só corre com o editor ativo
		end
	end )
end

local function PrintFixed()
	local base = Shared.Models[Editor.model]
	local size = base and base.size or Shared.EditorDefaults.size
	local offsets = Editor.offsets or ( base and base.offsets ) or Shared.EditorDefaults.offsets
	local ramp = Editor.ramp

	local lines = { string.format( "\t[`%s`] = {", Editor.modelName ), "\t\ttype = \"fixed\"," }

	if Editor.bone then
		lines[#lines + 1] = string.format( "\t\tbone = \"%s\",", Editor.bone )
	end

	lines[#lines + 1] = string.format( "\t\tattach = %s,", tostring( Editor.attach ~= false ) )
	if ramp then
		lines[#lines + 1] = string.format( "\t\trampModel = \"%s\",", Editor.rampModel )
		lines[#lines + 1] = string.format( "\t\tramp = { x = %.3f, y = %.3f, z = %.3f, pitch = %.2f, roll = %.2f, yaw = %.2f },", ramp.x, ramp.y, ramp.z, ramp.pitch, ramp.roll, ramp.yaw )
	end

	if Editor.winch then
		lines[#lines + 1] = string.format( "\t\twinch = { x = %.2f, y = %.2f, z = %.2f },", Editor.winch.x, Editor.winch.y, Editor.winch.z )
	end

	local hasSteps = false
	for _, step in ipairs( Editor.sequence or {} ) do
		if step.type ~= "ramp" then hasSteps = true end
	end
	if hasSteps then
		lines[#lines + 1] = "\t\tmode = \"menu\","
		lines[#lines + 1] = "\t\tsequence = {"

		for _, step in ipairs( Editor.sequence ) do
			if step.type == "door" then
				lines[#lines + 1] = string.format( "\t\t\t{ type = \"door\", index = %d, time = %d },", step.index, StepTime( step ) )
			elseif step.type == "extra" then
				lines[#lines + 1] = string.format( "\t\t\t{ type = \"extra\", index = %d, show = %s, time = %d },", step.index, tostring( step.show == true ), StepTime( step ) )
			end
		end
		lines[#lines + 1] = "\t\t},"
	end

	lines[#lines + 1] = ""
	lines[#lines + 1] = string.format( "\t\tsize = { width = %s, length = %s, height = %s },", size.width, size.length, size.height )
	if Editor.attach ~= false and offsets then
		lines[#lines + 1] = string.format( "\t\toffsets = { x = %.2f, y = %.2f, z = %.2f },", offsets.x, offsets.y, offsets.z )
	end
	lines[#lines + 1] = "\t},"

	local text = table.concat( lines, "\n" )
	print( "^2[flatbed:editor]^7 copiar para shared/shared.lua (Shared.Models):\n" .. text )

	if lib.setClipboard then
		lib.setClipboard( text )
	end
end

local function PrintConfig()
	if Editor.kind == "fixed" then
		return PrintFixed()
	end

	local base = Shared.Models[Editor.model]
	local size = base and base.size or Shared.EditorDefaults.size
	local offsets = Editor.offsets or ( base and base.offsets ) or Shared.EditorDefaults.offsets

	local lines = { string.format( "\t[`%s`] = {", Editor.modelName ) }

	if Editor.bone ~= Shared.DefaultBone then
		lines[#lines + 1] = string.format( "\t\tbone = \"%s\",", Editor.bone )
	end

	if Editor.winch then
		lines[#lines + 1] = string.format( "\t\twinch = { x = %.2f, y = %.2f, z = %.2f },", Editor.winch.x, Editor.winch.y, Editor.winch.z )
	end

	local hasSteps = false
	for _, step in ipairs( Editor.sequence ) do
		if step.type ~= "ramp" then hasSteps = true end
	end

	if hasSteps or Editor.mode == "menu" then
		lines[#lines + 1] = string.format( "\t\tmode = \"%s\",", Editor.mode )
		lines[#lines + 1] = "\t\tsequence = {"

		for _, step in ipairs( Editor.sequence ) do
			if step.type == "ramp" then
		
			elseif step.type == "door" then
				lines[#lines + 1] = string.format( "\t\t\t{ type = \"door\", index = %d, time = %d },", step.index, StepTime( step ) )
			else
				lines[#lines + 1] = string.format( "\t\t\t{ type = \"extra\", index = %d, show = %s, time = %d },", step.index, tostring( step.show == true ), StepTime( step ) )
			end
		end

		lines[#lines + 1] = "\t\t},"
	end

	lines[#lines + 1] = Editor.closed and string.format( "\t\tclosedCoords = %.3f,", Editor.closed ) or "\t\tclosedCoords = 0.04, -- TODO: falta guardar a posição recolhida"
	lines[#lines + 1] = Editor.opened and string.format( "\t\topenedCoords = %.3f,", Editor.opened ) or "\t\topenedCoords = 0.26, -- TODO: falta guardar a posição baixada"
	lines[#lines + 1] = ""
	lines[#lines + 1] = string.format( "\t\tsize = { width = %s, length = %s, height = %s },", size.width, size.length, size.height )
	lines[#lines + 1] = string.format( "\t\toffsets = { x = %.2f, y = %.2f, z = %.2f }", offsets.x, offsets.y, offsets.z )
	lines[#lines + 1] = "\t},"

	local text = table.concat( lines, "\n" )
	print( "^2[flatbed:editor]^7 copiar para shared/shared.lua (Shared.Models):\n" .. text )

	if lib.setClipboard then
		lib.setClipboard( text )
	end
end

local function SaveToServer()
	if Editor.kind == "fixed" then
		if Editor.attach ~= false and not Editor.offsets then
			return Notify( "error", "editor_need_vehicle" )
		end

		local base = Shared.Models[Editor.model]
		local size = base and base.size or Shared.EditorDefaults.size
		local ramp = Editor.ramp

		return TriggerServerEvent( "flatbed:server:saveModel", Editor.modelName, {
			type = "fixed",
			attach = Editor.attach ~= false,
			bone = Editor.bone or false,
			rampModel = ramp and Editor.rampModel or nil,
			ramp = ramp and { x = ramp.x, y = ramp.y, z = ramp.z, pitch = ramp.pitch, roll = ramp.roll, yaw = ramp.yaw } or nil,
			size = { width = size.width, length = size.length, height = size.height },
			offsets = Editor.attach ~= false and { x = Editor.offsets.x, y = Editor.offsets.y, z = Editor.offsets.z } or nil,
			winch = Editor.winch and { x = Editor.winch.x, y = Editor.winch.y, z = Editor.winch.z } or nil,
			mode = Editor.mode,
			sequence = Editor.sequence
		} )
	end

	if not Editor.closed or not Editor.opened then
		return Notify( "error", "editor_test_missing" )
	end

	local base = Shared.Models[Editor.model]
	local size = base and base.size or Shared.EditorDefaults.size
	local offsets = Editor.offsets or ( base and base.offsets ) or Shared.EditorDefaults.offsets

	TriggerServerEvent( "flatbed:server:saveModel", Editor.modelName, {
		type = "movable",
		bone = Editor.bone,
		closedCoords = Editor.closed,
		openedCoords = Editor.opened,
		size = { width = size.width, length = size.length, height = size.height },
		offsets = { x = offsets.x, y = offsets.y, z = offsets.z },
		winch = Editor.winch and { x = Editor.winch.x, y = Editor.winch.y, z = Editor.winch.z } or nil,
		mode = Editor.mode,
		sequence = Editor.sequence
	} )
end

local OpenMenu

-- Modo de posicionamento: ↑/↓ ajusta, SHIFT rápido, ALT fino, ENTER guarda, BACKSPACE cancela
---@param key "closed"|"opened"
local function PositionMode( key )
	local position = Clamp( Editor[key] or Shared.EditorDefaults[key] )
	ApplyArm( position )

	lib.showTextUI( locale( "editor_help" ) )
	Wait( 300 ) -- evita apanhar o clique/ENTER que abriu o modo

	local confirmed = false
	while IsEditorAlive() do
		Wait( 0 ) -- leitura de teclas por frame; só corre dentro do modo de posicionamento

		DisableControlAction( 0, 27, true ) -- seta cima abre o telemóvel

		local step = Shared.EditorStep.normal
		if IsControlPressed( 0, 21 ) then
			step = Shared.EditorStep.fast
		elseif IsControlPressed( 0, 19 ) then
			step = Shared.EditorStep.fine
		end

		if IsControlPressed( 0, 172 ) then
			position = Clamp( position + step )
		elseif IsControlPressed( 0, 173 ) then
			position = Clamp( position - step )
		end

		ApplyArm( position ) -- reaplicado todo frame para a física seguir o valor

		if IsControlJustPressed( 0, 191 ) then
			confirmed = true
			break
		end

		if IsControlJustPressed( 0, 177 ) then
			break
		end
	end

	lib.hideTextUI()

	if confirmed and IsEditorAlive() then
		Editor[key] = position
		Notify( "success", key == "closed" and "editor_saved_closed" or "editor_saved_opened", Fmt( position ) )
	end
end

local function CopySequence( config )
	local result = {}
	for i, step in ipairs( Shared.GetSequence( config ) ) do
		local copy = {}
		for k, v in pairs( step ) do copy[k] = v end
		result[i] = copy
	end

	return result
end

local function StepTime( step )
	return step.time or ( step.type == "door" and Shared.DefaultDoorTime or Shared.DefaultExtraTime )
end

local function StepLabel( step )
	if step.type == "ramp" then
		return locale( "editor_step_ramp" )
	end

	if step.type == "door" then
		return locale( "editor_step_door", locale( "door_" .. step.index ), StepTime( step ) )
	end

	return locale( "editor_step_extra", step.index, locale( step.show and "editor_show" or "editor_hide" ), StepTime( step ) )
end

local function ApplyStepLocal( step, applied )
	Function:ApplyStep( Editor.vehicle, step, applied )
	Editor.parts[Shared.StepKey( step )] = applied
end

-- Estado "baixado": todos os passos aplicados (usado no posicionamento do veículo)
local function ApplyAllSteps( applied )
	for _, step in ipairs( Editor.sequence or {} ) do
		if step.type ~= "ramp" then
			ApplyStepLocal( step, applied )
		end
	end
end

local function Round( value )
	return math.floor( value * 100 + 0.5 ) / 100
end

local function FmtOffsets( offsets )
	if not offsets then return "-" end
	return string.format( "%.2f, %.2f, %.2f", offsets.x, offsets.y, offsets.z )
end

local ToBoneSpace = Shared.WorldToBone

---@param value number
---@param limit number
local function Limit( value, limit )
	return math.max( -limit, math.min( limit, value ) )
end

local function FmtRamp( ramp )
	if not ramp then return "-" end
	return string.format( "%.2f, %.2f, %.2f | %.1f, %.1f, %.1f", ramp.x, ramp.y, ramp.z, ramp.pitch, ramp.roll, ramp.yaw )
end

local function EditorRampBone()
	if Editor.bone then
		return GetEntityBoneIndexByName( Editor.vehicle, Editor.bone )
	end

	return -1
end

local function RampDefaults()
	local low = GetModelDimensions( GetEntityModel( Editor.vehicle ) )
	local rampLow, rampHigh = GetModelDimensions( joaat( Editor.rampModel ) )

	return { x = 0.0, y = low.y - ( rampHigh.y - rampLow.y ) * 0.5, z = 0.0, pitch = 0.0, roll = 0.0, yaw = 180.0 }
end

---@return boolean
local function EnsureRamp()
	if Editor.rampObj and DoesEntityExist( Editor.rampObj ) then
		return true
	end

	local model = joaat( Editor.rampModel )
	if not IsModelInCdimage( model ) or not pcall( lib.requestModel, model, 10000 ) then
		Notify( "error", "editor_invalid_model", Editor.rampModel )
		return false
	end

	local pos = GetEntityCoords( Editor.vehicle )
	local obj = CreateObjectNoOffset( model, pos.x, pos.y, pos.z, false, false, false )
	if obj == 0 then
		SetModelAsNoLongerNeeded( model )
		Notify( "error", "editor_invalid_model", Editor.rampModel )
		return false
	end

	SetEntityAsMissionEntity( obj, true, true )

	Editor.rampObj = obj
	Editor.rampBaked = false
	Editor.ramp = Editor.ramp or RampDefaults()
	SetModelAsNoLongerNeeded( model )

	Ramp.Unbake( obj, Editor.vehicle, EditorRampBone(), Editor.ramp )

	return true
end

local function AdjustText( values, channels, index )
	local parts = {}

	for i, channel in ipairs( channels ) do
		local text = string.format( channel.rot and "%s %.1f" or "%s %.3f", channel.label, values[channel.key] )
		parts[#parts + 1] = i == index and ( "**> " .. text .. "**" ) or text
	end

	return locale( "editor_adjust_help" ) .. "  \n" .. table.concat( parts, "  |  " )
end

-- ←/→ muda de eixo, ↑/↓ ajusta, SHIFT rápido, ALT fino, ENTER guarda, BACKSPACE cancela
---@param values table
---@param channels table
---@param apply fun( values: table )
---@return boolean confirmed
local function AdjustMode( values, channels, apply )
	local original = {}
	for key, value in pairs( values ) do
		original[key] = value
	end

	local index = 1
	local dirty = true
	local uiDirty = true
	local lastUi = 0
	local confirmed = false

	lib.showTextUI( AdjustText( values, channels, index ) )
	Wait( 300 )

	while IsEditorAlive() do
		Wait( 0 ) -- lê as teclas e aplica o attach; só corre neste modo

		DisableControlAction( 0, 27, true )

		local channel = channels[index]
		local steps = Shared.EditorRampStep[channel.rot and "rot" or "pos"]

		local step = steps.normal
		if IsControlPressed( 0, 21 ) then
			step = steps.fast
		elseif IsControlPressed( 0, 19 ) then
			step = steps.fine
		end

		if IsControlPressed( 0, 172 ) then
			values[channel.key] = Limit( values[channel.key] + step, channel.limit )
			dirty = true
			uiDirty = true
		elseif IsControlPressed( 0, 173 ) then
			values[channel.key] = Limit( values[channel.key] - step, channel.limit )
			dirty = true
			uiDirty = true
		end

		if IsControlJustPressed( 0, 175 ) then
			index = index % #channels + 1
			uiDirty = true
		elseif IsControlJustPressed( 0, 174 ) then
			index = ( index - 2 ) % #channels + 1
			uiDirty = true
		end

		if dirty then
			dirty = false
			apply( values )
		end

		if uiDirty and GetGameTimer() - lastUi >= 100 then
			uiDirty = false
			lastUi = GetGameTimer()
			lib.showTextUI( AdjustText( values, channels, index ) )
		end

		if IsControlJustPressed( 0, 191 ) then
			confirmed = true
			break
		end

		if IsControlJustPressed( 0, 177 ) then
			break
		end
	end

	lib.hideTextUI()

	if not confirmed then
		for key, value in pairs( original ) do
			values[key] = value
		end

		if IsEditorAlive() then
			apply( values )
		end
	end

	return confirmed
end

local function RampMode()
	if not Editor.ramp then Editor.ramp = RampDefaults() end
	if not EnsureRamp() then return end

	if Editor.rampBaked then
		Editor.rampBaked = false
		Ramp.Unbake( Editor.rampObj, Editor.vehicle, EditorRampBone(), Editor.ramp )
	end

	local channels = {
		{ key = "x", label = "X", limit = 20.0 },
		{ key = "y", label = "Y", limit = 20.0 },
		{ key = "z", label = "Z", limit = 20.0 },
		{ key = "pitch", label = locale( "editor_axis_pitch" ), rot = true, limit = 360.0 },
		{ key = "roll", label = locale( "editor_axis_roll" ), rot = true, limit = 360.0 },
		{ key = "yaw", label = locale( "editor_axis_yaw" ), rot = true, limit = 360.0 }
	}

	local confirmed = AdjustMode( Editor.ramp, channels, function ( values )
		if Editor.rampObj and DoesEntityExist( Editor.rampObj ) then
			Ramp.Attach( Editor.rampObj, Editor.vehicle, EditorRampBone(), values )
		end
	end )

	if confirmed and IsEditorAlive() then
		Notify( "success", "editor_saved_ramp", FmtRamp( Editor.ramp ) )
	end
end

local function RampModelDialog()
	local input = lib.inputDialog( locale( "editor_ramp_model_opt" ), {
		{ type = "input", label = locale( "editor_ramp_model_opt" ), default = Editor.rampModel, required = true }
	} )
	if not input or not IsEditorAlive() then return end

	local name = ( input[1] or "" ):lower():gsub( "%s+", "" )
	local model = joaat( name )
	if name == "" or not IsModelInCdimage( model ) or IsModelAVehicle( model ) then
		return Notify( "error", "editor_invalid_model", name )
	end

	Editor.rampModel = name

	if Editor.rampObj and DoesEntityExist( Editor.rampObj ) then
		DeleteEntity( Editor.rampObj )
	end

	Editor.rampObj = nil
	Editor.rampBaked = false

	Notify( "success", "editor_ramp_model_set", name )

	if Editor.ramp then
		EnsureRamp()
	end
end

local function TestModelDialog()
	local input = lib.inputDialog( locale( "editor_test_model_opt" ), {
		{ type = "input", label = locale( "editor_model" ), default = Editor.testModel or "sultan", required = true }
	} )
	if not input or not IsEditorAlive() then return end

	local name = ( input[1] or "" ):lower():gsub( "%s+", "" )
	local model = joaat( name )
	if name == "" or not IsModelInCdimage( model ) or not IsModelAVehicle( model ) then
		return Notify( "error", "editor_invalid_model", name )
	end

	Editor.testModel = name
	Notify( "success", "editor_test_model_set", name )
end


-- Rampa baixada (ou rampa fixa) + veículo de teste atrás do reboque; conduz até à posição final e ENTER guarda os offsets
local function VehiclePositionMode()
	local fixed = Editor.kind == "fixed"
	if fixed and Editor.attach == false then
		Editor.attach = true
	end

	if fixed and Editor.ramp then
		if not EnsureRamp() then return end
	elseif not fixed and not Editor.opened then
		return Notify( "error", "editor_need_opened" )
	end

	local boneIndex = Editor.bone and GetEntityBoneIndexByName( Editor.vehicle, Editor.bone ) or -1
	if Editor.bone and boneIndex == -1 then
		return Notify( "error", "editor_bone_invalid", Editor.bone )
	end

	local testName = Editor.testModel or "sultan"
	local model = joaat( testName )
	if not IsModelInCdimage( model ) or not IsModelAVehicle( model ) or not pcall( lib.requestModel, model, 10000 ) then
		return Notify( "error", "editor_invalid_model", testName )
	end

	if Editor.testVehicle and DoesEntityExist( Editor.testVehicle ) then
		DeleteEntity( Editor.testVehicle )
	end

	if not fixed then
		ApplyArm( Editor.opened )
		ApplyAllSteps( true )
	end

	local back = -9.0
	if fixed and Editor.rampObj and DoesEntityExist( Editor.rampObj ) then
		local rampLow, rampHigh = GetModelDimensions( GetEntityModel( Editor.rampObj ) )
		back = -9.0 - ( rampHigh.y - rampLow.y )
	end

	local coords = GetOffsetFromEntityInWorldCoords( Editor.vehicle, 0.0, back, 0.5 )
	local car = CreateVehicle( model, coords.x, coords.y, coords.z, GetEntityHeading( Editor.vehicle ), false, false )
	SetModelAsNoLongerNeeded( model )
	if car == 0 then
		return Notify( "error", "editor_invalid_model", testName )
	end

	SetVehicleOnGroundProperly( car )
	Editor.testVehicle = car

	if fixed then
		if Editor.rampObj and Editor.ramp then
			Ramp.Bake( Editor.rampObj, Editor.vehicle, EditorRampBone(), Editor.ramp )
			Editor.rampBaked = true
		end
		FreezeEntityPosition( Editor.vehicle, true )
	end

	local ped = PlayerPedId()
	SetPedIntoVehicle( ped, car, -1 )

	lib.showTextUI( locale( "editor_vehicle_help" ) )
	Wait( 300 )

	local confirmed = false
	while IsEditorAlive() and DoesEntityExist( car ) do
		Wait( 0 ) -- mantém a rampa baixada e lê as teclas; só corre neste modo

		if not fixed then
			ApplyArm( Editor.opened )
		end

		if IsControlJustPressed( 0, 191 ) then
			confirmed = true
			break
		end

		if IsControlJustPressed( 0, 177 ) then
			break
		end
	end

	lib.hideTextUI()

	if confirmed and IsEditorAlive() and DoesEntityExist( car ) then
		local carCoords = GetEntityCoords( car )
		local x, y, z

		if boneIndex == -1 then
			local offset = GetOffsetFromEntityGivenWorldCoords( Editor.vehicle, carCoords.x, carCoords.y, carCoords.z )
			x, y, z = offset.x, offset.y, offset.z
		else
			x, y, z = ToBoneSpace( Editor.vehicle, boneIndex, carCoords )
		end

		local minDim = GetModelDimensions( GetEntityModel( car ) )

		-- o attach faz z = -minDim.z + offsets.z, logo offsets.z = z + minDim.z
		Editor.offsets = { x = Round( x ), y = Round( y ), z = Round( z + minDim.z ) }
		Notify( "success", "editor_saved_vehicle", FmtOffsets( Editor.offsets ) )
	end

	if fixed and IsEditorAlive() then
		FreezeEntityPosition( Editor.vehicle, false )

		if Editor.rampObj and DoesEntityExist( Editor.rampObj ) and Editor.ramp then
			Ramp.Unbake( Editor.rampObj, Editor.vehicle, EditorRampBone(), Editor.ramp )
		end

		Editor.rampBaked = false
	end

	if IsEditorAlive() then
		local out = GetOffsetFromEntityInWorldCoords( Editor.vehicle, 4.0, -4.0, 0.0 )
		SetEntityCoords( ped, out.x, out.y, out.z, false, false, false, false )
	end

	if DoesEntityExist( car ) then
		DeleteEntity( car )
	end

	if Editor then Editor.testVehicle = nil end
end

local function CameraRaycast( distance )
	local camRot = GetGameplayCamRot( 2 )
	local camPos = GetGameplayCamCoord()
	local rx, rz = math.rad( camRot.x ), math.rad( camRot.z )
	local dir = vector3( -math.sin( rz ) * math.abs( math.cos( rx ) ), math.cos( rz ) * math.abs( math.cos( rx ) ), math.sin( rx ) )
	local dest = camPos + dir * distance

	local ray = StartShapeTestRay( camPos.x, camPos.y, camPos.z, dest.x, dest.y, dest.z, -1, PlayerPedId(), 0 )
	local _, hit, endCoords, _, entityHit = GetShapeTestResult( ray )

	return hit == 1, endCoords, entityHit
end

-- Laser da câmara: E escolhe o ponto do winch no flatbed (guardado no espaço do bone), BACKSPACE cancela
local function WinchPointMode()
	local boneIndex = Editor.kind == "fixed" and EditorRampBone() or GetEntityBoneIndexByName( Editor.vehicle, Editor.bone )
	if Editor.bone and boneIndex == -1 then
		return Notify( "error", "editor_bone_invalid", Editor.bone )
	end

	lib.showTextUI( locale( "editor_winch_help" ) )
	Wait( 300 ) -- evita apanhar o clique que abriu o modo

	local picked = nil
	while IsEditorAlive() do
		Wait( 0 ) -- laser e teclas por frame; só corre dentro deste modo

		DisableControlAction( 0, 24, true )

		local hit, coords, entity = CameraRaycast( 20.0 )
		local valid = hit and entity == Editor.vehicle

		if hit then
			DrawLine( GetEntityCoords( PlayerPedId() ).x, GetEntityCoords( PlayerPedId() ).y, GetEntityCoords( PlayerPedId() ).z, coords.x, coords.y, coords.z, valid and 0 or 255, valid and 255 or 0, 0, 200 )
			DrawMarker( 28, coords.x, coords.y, coords.z, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.1, 0.1, 0.1, valid and 0 or 255, valid and 255 or 0, 0, 200, false, false, 2, false, nil, nil, false )
		end

		if valid and IsControlJustPressed( 0, 38 ) then
			picked = coords
			break
		end

		if IsControlJustPressed( 0, 177 ) then
			break
		end
	end

	lib.hideTextUI()

	if picked and IsEditorAlive() then
		local x, y, z
		if boneIndex == -1 then
			local offset = GetOffsetFromEntityGivenWorldCoords( Editor.vehicle, picked.x, picked.y, picked.z )
			x, y, z = offset.x, offset.y, offset.z
		else
			x, y, z = Shared.WorldToBone( Editor.vehicle, boneIndex, picked )
		end
		Editor.winch = { x = Round( x ), y = Round( y ), z = Round( z ) }
		Notify( "success", "editor_saved_winch", FmtOffsets( Editor.winch ) )
	end
end

local function Move( from, to )
	local position = from
	while IsEditorAlive() and position ~= to do
		position = Shared.StepToward( position, to )
		ApplyArm( position )
		Wait( Shared.AnimationDelay )
	end
end

-- Igual ao runtime: baixar = ordem da lista; subir = ordem inversa; passos já no estado final são saltados
---@param lowered boolean
local function RunSequence( lowered )
	if Editor.kind ~= "fixed" and ( not Editor.closed or not Editor.opened ) then
		return Notify( "error", "editor_test_missing" )
	end

	local ordered = lowered and Editor.sequence or Shared.Reversed( Editor.sequence )

	for _, step in ipairs( ordered ) do
		if not IsEditorAlive() then return end

		if step.type == "ramp" then
			if Editor.kind ~= "fixed" then
				Move( lowered and Editor.closed or Editor.opened, lowered and Editor.opened or Editor.closed )
			end
		elseif ( Editor.parts[Shared.StepKey( step )] or false ) ~= lowered then
			ApplyStepLocal( step, lowered )
			Wait( StepTime( step ) )
		end
	end
end

local function TestAnimation()
	RunSequence( true )
	Wait( 500 )
	RunSequence( false )
end

local function BoneDialog()
	local fixed = Editor.kind == "fixed"

	local input = lib.inputDialog( locale( "editor_bone_opt" ), {
		{ type = "input", label = locale( "editor_bone" ), default = Editor.bone, required = not fixed }
	} )
	if not input or not IsEditorAlive() then return end

	local bone = ( input[1] or "" ):gsub( "%s+", "" )

	if fixed and bone == "" then
		Editor.bone = nil
		Notify( "success", "editor_bone_cleared" )
	else
		if bone == "" or not ApplyBone( bone ) then
			return Notify( "error", "editor_bone_invalid", bone )
		end

		Notify( "success", "editor_bone_set", bone )
	end

	if fixed and Editor.rampObj and DoesEntityExist( Editor.rampObj ) and Editor.ramp then
		Ramp.Attach( Editor.rampObj, Editor.vehicle, EditorRampBone(), Editor.ramp )
	end
end

---@param modelName string
---@param bone? string
---@param kind? "movable"|"fixed"
---@param rampModel? string
local function SpawnVehicle( modelName, bone, kind, rampModel )
	local model = joaat( modelName )
	if not IsModelInCdimage( model ) or not IsModelAVehicle( model ) then
		return false
	end

	if not pcall( lib.requestModel, model, 10000 ) then
		return false
	end

	CloseEditor()

	local fixed = kind == "fixed"

	local ped = PlayerPedId()
	local coords = GetOffsetFromEntityInWorldCoords( ped, 0.0, 8.0, 0.0 )
	local vehicle = CreateVehicle( model, coords.x, coords.y, coords.z, GetEntityHeading( ped ), false, false )
	SetModelAsNoLongerNeeded( model )

	if vehicle == 0 then
		return false
	end

	SetVehicleOnGroundProperly( vehicle )
	SetVehicleHandbrake( vehicle, true ) -- sem freeze: o braço da rampa é movido pela física
	SetVehicleEngineOn( vehicle, false, true, true )

	local base = Shared.Models[model]

	local ramp
	if fixed and base and base.type == "fixed" and base.ramp then
		ramp = {
			x = base.ramp.x, y = base.ramp.y, z = base.ramp.z,
			pitch = base.ramp.pitch, roll = base.ramp.roll, yaw = base.ramp.yaw
		}
	end

	local mode, sequence = fixed and "menu" or "auto", fixed and {} or { { type = "ramp" } }
	if not fixed and base and base.type ~= "fixed" then
		mode = Shared.GetMode( base )
		sequence = CopySequence( base )
	end

	Editor = {
		vehicle = vehicle,
		model = model,
		modelName = modelName,
		kind = fixed and "fixed" or "movable",
		bone = ( not fixed ) and Shared.DefaultBone or nil,
		closed = base and base.closedCoords,
		opened = base and base.openedCoords,
		offsets = base and base.offsets or ( fixed and Shared.EditorDefaults.offsets or nil ),
		attach = not ( fixed and base and base.attach == false ),
		winch = base and base.winch or nil,
		ramp = ramp,
		rampModel = rampModel or ( base and base.rampModel ) or Shared.Ramp.model,
		testModel = "sultan",
		mode = fixed and "menu" or mode,
		sequence = base and CopySequence( base ) or sequence,
		parts = {}
	}

	local baseBone = base and ( ( base.type == "fixed" ) == fixed ) and base.bone or nil
	local wantedBone = bone or baseBone or ( ( not fixed ) and Shared.DefaultBone or nil )
	if wantedBone and not ApplyBone( wantedBone ) then
		Notify( "error", "editor_bone_invalid", wantedBone )
	end

	StartBoneMarker( vehicle )

	if fixed and Editor.ramp then
		CreateThread( EnsureRamp )
	end

	return true
end

local function SpawnDialog()
	local input = lib.inputDialog( locale( "editor_spawn_title" ), {
		{ type = "input", label = locale( "editor_model" ), placeholder = "flatbed3", required = true },
		{ type = "input", label = locale( "editor_bone" ), description = locale( "editor_bone_hint", Shared.DefaultBone ) .. " | " .. locale( "editor_bone_hint_fixed" ) },
		{
			type = "select",
			label = locale( "editor_type" ),
			options = {
				{ value = "movable", label = locale( "editor_type_movable" ) },
				{ value = "fixed", label = locale( "editor_type_fixed" ) }
			},
			default = "movable",
			required = true
		},
		{ type = "input", label = locale( "editor_ramp_model_opt" ), description = locale( "editor_ramp_hint" ), default = Shared.Ramp.model }
	} )
	if not input then return end

	local modelName = ( input[1] or "" ):lower():gsub( "%s+", "" )
	local bone = ( input[2] or "" ):gsub( "%s+", "" )
	if bone == "" then bone = nil end

	local kind = input[3] == "fixed" and "fixed" or "movable"

	local rampModel = ( input[4] or "" ):lower():gsub( "%s+", "" )
	if rampModel == "" then rampModel = Shared.Ramp.model end

	if kind == "fixed" and ( not IsModelInCdimage( joaat( rampModel ) ) or IsModelAVehicle( joaat( rampModel ) ) ) then
		return Notify( "error", "editor_invalid_model", rampModel )
	end

	if not SpawnVehicle( modelName, bone, kind, rampModel ) then
		return Notify( "error", "editor_invalid_model", modelName )
	end

	OpenMenu()
end

local OpenSequenceMenu

local function UsedKey( key )
	for _, step in ipairs( Editor.sequence ) do
		if step.type ~= "ramp" and Shared.StepKey( step ) == key then return true end
	end

	return false
end

---@param kind "door"|"extra"
local function AddStep( kind )
	local options = {}

	if kind == "door" then
		for index = 0, 7 do
			if GetIsDoorValid( Editor.vehicle, index ) and not UsedKey( "door:" .. index ) then
				options[#options + 1] = { value = tostring( index ), label = locale( "door_" .. index ) }
			end
		end
	else
		for index = 0, 20 do
			if DoesExtraExist( Editor.vehicle, index ) and not UsedKey( "extra:" .. index ) then
				options[#options + 1] = { value = tostring( index ), label = locale( "editor_extra_n", index ) }
			end
		end
	end

	if #options == 0 then
		return Notify( "error", kind == "door" and "editor_no_free_door" or "editor_no_free_extra" )
	end

	local fields = { { type = "select", label = locale( kind == "door" and "editor_door_pick" or "editor_extra_pick" ), options = options, required = true } }
	if kind == "extra" then
		fields[#fields + 1] = { type = "checkbox", label = locale( "editor_show_check" ), checked = true }
	end
	fields[#fields + 1] = { type = "number", label = locale( "editor_time" ), default = kind == "door" and Shared.DefaultDoorTime or Shared.DefaultExtraTime, min = 0, max = 5000, precision = 0 }

	local input = lib.inputDialog( locale( kind == "door" and "editor_add_door" or "editor_add_extra" ), fields )
	if not input or not IsEditorAlive() then return end

	local step = { type = kind, index = tonumber( input[1] ) }
	if kind == "extra" then
		step.show = input[2] == true
		step.time = math.floor( input[3] or 0 )
	else
		step.time = math.floor( input[2] or 0 )
	end

	-- entra antes da rampa
	local position = #Editor.sequence + 1
	for i, other in ipairs( Editor.sequence ) do
		if other.type == "ramp" then
			position = i
			break
		end
	end

	table.insert( Editor.sequence, position, step )
	Notify( "success", "editor_step_added" )
end

local function EditStep( step )
	local fields = {}
	if step.type == "extra" then
		fields[#fields + 1] = { type = "checkbox", label = locale( "editor_show_check" ), checked = step.show == true }
	end
	fields[#fields + 1] = { type = "number", label = locale( "editor_time" ), default = StepTime( step ), min = 0, max = 5000, precision = 0 }

	local input = lib.inputDialog( locale( "editor_edit_step" ), fields )
	if not input then return end

	if step.type == "extra" then
		step.show = input[1] == true
		step.time = math.floor( input[2] or 0 )
	else
		step.time = math.floor( input[1] or 0 )
	end
end

local function OpenStepMenu( index )
	local step = Editor.sequence[index]
	if not step then return end

	local options = {}

	if index > 1 then
		options[#options + 1] = {
			title = locale( "editor_move_up" ), icon = "arrow-up",
			onSelect = function ()
				Editor.sequence[index], Editor.sequence[index - 1] = Editor.sequence[index - 1], Editor.sequence[index]
				CreateThread( OpenSequenceMenu )
			end
		}
	end

	if index < #Editor.sequence then
		options[#options + 1] = {
			title = locale( "editor_move_down" ), icon = "arrow-down",
			onSelect = function ()
				Editor.sequence[index], Editor.sequence[index + 1] = Editor.sequence[index + 1], Editor.sequence[index]
				CreateThread( OpenSequenceMenu )
			end
		}
	end

	if step.type ~= "ramp" then
		options[#options + 1] = {
			title = locale( "editor_edit_step" ), icon = "pen",
			onSelect = function ()
				CreateThread( function ()
					EditStep( step )
					OpenStepMenu( index )
				end )
			end
		}
		options[#options + 1] = {
			title = locale( "editor_test_step" ), icon = "play",
			onSelect = function ()
				CreateThread( function ()
					if IsEditorAlive() then ApplyStepLocal( step, not Editor.parts[Shared.StepKey( step )] ) end
					OpenStepMenu( index )
				end )
			end
		}
		options[#options + 1] = {
			title = locale( "editor_remove_step" ), icon = "trash",
			onSelect = function ()
				CreateThread( function ()
					if IsEditorAlive() and Editor.parts[Shared.StepKey( step )] then ApplyStepLocal( step, false ) end
					table.remove( Editor.sequence, index )
					OpenSequenceMenu()
				end )
			end
		}
	end

	lib.registerContext( { id = "flatbed_editor_step", title = StepLabel( step ), menu = "flatbed_editor_sequence", options = options } )
	lib.showContext( "flatbed_editor_step" )
end

OpenSequenceMenu = function ()
	if not IsEditorAlive() then return end

	local options = {}

	for index, step in ipairs( Editor.sequence ) do
		options[#options + 1] = {
			title = index .. ". " .. StepLabel( step ),
			icon = step.type == "ramp" and "truck-ramp-box" or ( step.type == "door" and "door-open" or "puzzle-piece" ),
			onSelect = function () CreateThread( function () OpenStepMenu( index ) end ) end
		}
	end

	options[#options + 1] = {
		title = locale( "editor_add_door" ), icon = "plus",
		onSelect = function () CreateThread( function () AddStep( "door" ) OpenSequenceMenu() end ) end
	}
	options[#options + 1] = {
		title = locale( "editor_add_extra" ), icon = "plus",
		onSelect = function () CreateThread( function () AddStep( "extra" ) OpenSequenceMenu() end ) end
	}
	options[#options + 1] = {
		title = locale( "editor_test_sequence" ), icon = "play",
		onSelect = function ()
			CreateThread( function ()
				RunSequence( true )
				Wait( 500 )
				RunSequence( false )
				OpenSequenceMenu()
			end )
		end
	}

	lib.registerContext( { id = "flatbed_editor_sequence", title = locale( "editor_sequence_opt" ), menu = "flatbed_editor", options = options } )
	lib.showContext( "flatbed_editor_sequence" )
end

-- onSelect corre numa thread própria para poder usar Wait/loops sem bloquear o menu
local function Run( func )
	return function ()
		CreateThread( function ()
			if not IsEditorAlive() then return end
			func()
			if IsEditorAlive() then OpenMenu() end
		end )
	end
end

OpenMenu = function ()
	if not IsEditorAlive() then return end

	local saveOption = {
		title = locale( "editor_save_opt" ),
		icon = "floppy-disk",
		onSelect = Run( SaveToServer )
	}

	local options

	if Editor.kind == "fixed" then
		options = {
			{
				title = Editor.ramp and "Desativar rampa" or "Ativar rampa",
				description = Editor.ramp and "A rampa está ativa neste modelo" or "Modelo fixo sem rampa física",
				icon = "truck-ramp-box",
				onSelect = function ()
					if Editor.ramp then
						if Editor.rampObj and DoesEntityExist( Editor.rampObj ) then DeleteEntity( Editor.rampObj ) end
						Editor.rampObj, Editor.ramp, Editor.rampBaked = nil, nil, false
						for i = #Editor.sequence, 1, -1 do if Editor.sequence[i].type == "ramp" then table.remove( Editor.sequence, i ) end end
					else
						Editor.ramp = RampDefaults()
						Editor.sequence[#Editor.sequence + 1] = { type = "ramp" }
						EnsureRamp()
					end
					OpenMenu()
				end
			},
			{
				title = Editor.attach ~= false and "Desativar attach de veículos" or "Ativar attach de veículos",
				description = "Permite prender veículos diretamente à plataforma",
				icon = "car-side",
				onSelect = function () Editor.attach = not ( Editor.attach ~= false ); if Editor.attach and not Editor.offsets then Editor.offsets = Shared.EditorDefaults.offsets end; OpenMenu() end
			},
			{
				title = locale( "editor_ramp_model_opt" ),
				description = locale( "editor_current", Editor.rampModel ),
				icon = "cube",
				onSelect = Run( RampModelDialog )
			},
			{
				title = locale( "editor_ramp_opt" ),
				description = locale( "editor_current", FmtRamp( Editor.ramp ) ),
				icon = "up-down-left-right",
				onSelect = Run( RampMode )
			},
			{
				title = locale( "editor_winch_opt" ),
				description = locale( "editor_current", FmtOffsets( Editor.winch ) ),
				icon = "link",
				onSelect = Run( WinchPointMode )
			},
			{
				title = locale( "editor_sequence_opt" ),
				description = locale( "editor_sequence_count", #Editor.sequence ),
				icon = "list-ol",
				onSelect = function () CreateThread( OpenSequenceMenu ) end
			},
			{
				title = locale( "editor_test_model_opt" ),
				description = locale( "editor_current", Editor.testModel or "sultan" ),
				icon = "car",
				onSelect = Run( TestModelDialog )
			},
			{
				title = locale( "editor_vehicle_opt_fixed" ),
				description = locale( "editor_current", FmtOffsets( Editor.offsets ) ),
				icon = "car-side",
				onSelect = Run( VehiclePositionMode )
			},
			{
				title = locale( "editor_bone_opt" ),
				description = locale( "editor_current", Editor.bone or "-" ),
				icon = "bone",
				onSelect = Run( BoneDialog )
			},
		}

		-- O editor só mostra ferramentas correspondentes às funcionalidades ativas.
		local hiddenTitles = {}
		if not Editor.ramp then
			hiddenTitles[locale( "editor_ramp_model_opt" )] = true
			hiddenTitles[locale( "editor_ramp_opt" )] = true
		end
		if Editor.attach == false then
			hiddenTitles[locale( "editor_vehicle_opt_fixed" )] = true
		end
		for i = #options, 1, -1 do
			if hiddenTitles[options[i].title] then table.remove( options, i ) end
		end

		if Shared.EditorPersist then
			options[#options + 1] = saveOption
		end

		options[#options + 1] = {
			title = locale( "editor_print" ),
			icon = "terminal",
			onSelect = Run( PrintConfig )
		}
		options[#options + 1] = {
			title = locale( "editor_respawn" ),
			icon = "car",
			onSelect = function () CreateThread( SpawnDialog ) end
		}
		options[#options + 1] = {
			title = locale( "editor_close" ),
			icon = "xmark",
			onSelect = CloseEditor
		}
	else
		options = {
			{
				title = locale( "editor_closed_opt" ),
				description = locale( "editor_current", Fmt( Editor.closed ) ),
				icon = "arrow-up",
				onSelect = Run( function () PositionMode( "closed" ) end )
			},
			{
				title = locale( "editor_opened_opt" ),
				description = locale( "editor_current", Fmt( Editor.opened ) ),
				icon = "arrow-down",
				onSelect = Run( function () PositionMode( "opened" ) end )
			},
			{
				title = locale( "editor_vehicle_opt" ),
				description = locale( "editor_current", FmtOffsets( Editor.offsets ) ),
				icon = "car-side",
				onSelect = Run( VehiclePositionMode )
			},
			{
				title = locale( "editor_winch_opt" ),
				description = locale( "editor_current", FmtOffsets( Editor.winch ) ),
				icon = "link",
				onSelect = Run( WinchPointMode )
			},
			{
				title = locale( "editor_mode_opt" ),
				description = locale( "editor_current", locale( "editor_mode_" .. Editor.mode ) ),
				icon = "sliders",
				onSelect = Run( function ()
					Editor.mode = Editor.mode == "auto" and "menu" or "auto"
					Notify( "success", "editor_mode_set", locale( "editor_mode_" .. Editor.mode ) )
				end )
			},
			{
				title = locale( "editor_sequence_opt" ),
				description = locale( "editor_sequence_count", #Editor.sequence ),
				icon = "list-ol",
				onSelect = function () CreateThread( OpenSequenceMenu ) end
			},
			{
				title = locale( "editor_bone_opt" ),
				description = locale( "editor_current", Editor.bone ),
				icon = "bone",
				onSelect = Run( BoneDialog )
			},
			{
				title = locale( "editor_test" ),
				icon = "play",
				onSelect = Run( TestAnimation )
			},
			{
				title = locale( "editor_print" ),
				icon = "terminal",
				onSelect = Run( PrintConfig )
			},
			{
				title = locale( "editor_respawn" ),
				icon = "car",
				onSelect = function () CreateThread( SpawnDialog ) end
			},
			{
				title = locale( "editor_close" ),
				icon = "xmark",
				onSelect = CloseEditor
			},
		}

		if Shared.EditorPersist then
			table.insert( options, #options - 2, saveOption ) -- antes de imprimir / novo modelo / fechar
		end
	end

	lib.registerContext( {
		id = "flatbed_editor",
		title = locale( "editor_title", Editor.modelName ),
		options = options
	} )

	lib.showContext( "flatbed_editor" )
end

RegisterNetEvent( "flatbed:client:openEditor", function ()
	if IsEditorAlive() then
		return OpenMenu()
	end

	SpawnDialog()
end )

AddEventHandler( "onResourceStop", function ( resourceName )
	if resourceName ~= GetCurrentResourceName() then return end

	lib.hideTextUI()
	CloseEditor()
end )
