Function = {}

---@param entity number
---@param timeout? number ms (por defeito 3000)
---@return boolean
function Function:RequestControl( entity, timeout )
	local deadline = GetGameTimer() + ( timeout or 3000 )

	NetworkRequestControlOfEntity( entity )
	while not NetworkHasControlOfEntity( entity ) do
		if GetGameTimer() > deadline then
			return false
		end

		NetworkRequestControlOfEntity( entity )
		Wait( 50 )
	end

	return true
end

---@param flatbedEntity number
---@return boolean
function Function:IsAutoMode( flatbedEntity )
	local config = Shared.Models[GetEntityModel( flatbedEntity )]
	return config ~= nil and config.type ~= "fixed" and Shared.GetMode( config ) == "auto"
end

-- Aplica um passo (porta/extra) ao veículo. Correr no cliente com controlo da entidade.
---@param vehicle number
---@param step { type: string, index: number, show?: boolean }
---@param applied boolean
function Function:ApplyStep( vehicle, step, applied )
	if step.type == "door" then
		if applied then
			SetVehicleDoorOpen( vehicle, step.index, false, false )
		else
			SetVehicleDoorShut( vehicle, step.index, false )
		end
	elseif step.type == "extra" then
		if not DoesExtraExist( vehicle, step.index ) then return end

		-- aplicado = estado `show` do passo; desfeito = o oposto
		local visible = applied == ( step.show == true )
		if IsVehicleExtraTurnedOn( vehicle, step.index ) ~= visible then
			SetVehicleExtra( vehicle, step.index, not visible )
		end
	end
end

---@param flatbedEntity number
---@return boolean
function Function:IsFixed( flatbedEntity )
	local config = Shared.Models[GetEntityModel( flatbedEntity )]

	return config ~= nil and config.type == "fixed"
end

---@param flatbedEntity number
---@return number
function Function:GetBoneIndex( flatbedEntity )
	local model = GetEntityModel( flatbedEntity )
	local config = Shared.Models[model]

	if config and config.type == "fixed" then
		if config.bone then
			local bone = GetEntityBoneIndexByName( flatbedEntity, config.bone )
			if bone ~= -1 then return bone end
		end

		-- -1 não é um índice válido de bone para AttachEntityToEntity em todos os modelos.
		-- 0 representa a raiz do veículo e permite attach em plataformas fixas sem bone dedicado.
		return 0
	end

	return GetEntityBoneIndexByName( flatbedEntity, Shared.GetBoneName( model ) )
end

---@param flatbedEntity number
function Function:IsVehicleInBed( flatbedEntity )
	local flatbedModel = GetEntityModel( flatbedEntity )
	local modelConfig = Shared.Models[flatbedModel]
	if not modelConfig then
		return nil
	end

	local flatbedSize = modelConfig.size
	if modelConfig.type == "fixed" and ( modelConfig.attach == false or not modelConfig.offsets ) then return nil end

	local localCenter
	if modelConfig.type == "fixed" then
		localCenter = vector3( modelConfig.offsets.x, modelConfig.offsets.y, modelConfig.offsets.z )
	else
		local boneIndex = GetEntityBoneIndexByName( flatbedEntity, Shared.GetBoneName( flatbedModel ) )
		if boneIndex == -1 then
			return nil
		end

		local centerPos = GetWorldPositionOfEntityBone( flatbedEntity, boneIndex )
		localCenter = GetOffsetFromEntityGivenWorldCoords( flatbedEntity, centerPos )
	end

	local vehiclePool = GetGamePool( "CVehicle" )
	local vehicleClosest = table.find_if( vehiclePool, function ( vehicle )
		if not DoesEntityExist( vehicle ) or vehicle == flatbedEntity then
			return false
		end

		local relativePos = GetOffsetFromEntityGivenWorldCoords( flatbedEntity, GetEntityCoords( vehicle ) )

		local diffX = math.abs( relativePos.x - localCenter.x )
		local diffY = math.abs( relativePos.y - localCenter.y )
		local diffZ = math.abs( relativePos.z - localCenter.z )

		return
			diffX <= flatbedSize.width and
			diffY <= flatbedSize.length and
			diffZ <= flatbedSize.height
	end )

	if vehicleClosest == nil then
		return
	end

	return NetworkGetNetworkIdFromEntity( vehicleClosest )
end

---@param flatbedEntity number
function Function:AttachVehicleToBed( flatbedEntity )
	local vehicleNetId = self:IsVehicleInBed( flatbedEntity )
	if not vehicleNetId then
		return
	end

	local vehicleEntity = NetworkGetEntityFromNetworkId( vehicleNetId )
	if not DoesEntityExist( vehicleEntity ) then
		return
	end

	if not self:RequestControl( vehicleEntity ) then
		return
	end

	local vehicleModel = GetEntityModel( vehicleEntity )
	local vehicleCoords = GetEntityCoords( vehicleEntity )
	local vehicleRotation = GetEntityRotation( vehicleEntity, 2 )

	local flatbedModel = GetEntityModel( flatbedEntity )
	local flatbedRotation = GetEntityRotation( flatbedEntity, 2 )
	local flatbedBone = self:GetBoneIndex( flatbedEntity )
	local flatbedOffset = Shared.Models[flatbedModel].offsets

	local rotationOffsetZ = math.abs( vehicleRotation.z - flatbedRotation.z )
	if Shared.Models[flatbedModel].type == "fixed" then
		rotationOffsetZ = ( ( vehicleRotation.z - flatbedRotation.z + 180.0 ) % 360.0 ) - 180.0
	end
	local minDim, maxDim = GetModelDimensions( vehicleModel )

	AttachEntityToEntity(
		vehicleEntity,
		flatbedEntity,
		flatbedBone,
		flatbedOffset.x,
		flatbedOffset.y,
		-minDim.z + flatbedOffset.z,
		0.0,
		0.0,
		rotationOffsetZ,
		false,
		false,
		false,
		false,
		2,
		true
	)

	SetVehicleEngineOn( vehicleEntity, false, false, true )

	Entity( flatbedEntity ).state:set( "flatbed:attached", true, true )
	Entity( flatbedEntity ).state:set( "flatbed:vehicle", vehicleNetId, true )
end

---@param flatbedEntity number
function Function:DetachVehicleToBed( flatbedEntity )
	local isVehicleAttached = Entity( flatbedEntity ).state["flatbed:attached"]
	if not isVehicleAttached then
		return
	end

	local vehicleNetId = Entity( flatbedEntity ).state["flatbed:vehicle"]
	local vehicleEntity = NetworkGetEntityFromNetworkId( vehicleNetId )

	if not DoesEntityExist( vehicleEntity ) then
		return
	end

	if not self:RequestControl( vehicleEntity ) then
		return
	end

	local vehicleCoords = GetEntityCoords( vehicleEntity )
	local vehicleRotation = GetEntityRotation( vehicleEntity, 2 )

	DetachEntity( vehicleEntity, false, false )

	SetEntityCoordsNoOffset( vehicleEntity, vehicleCoords.x, vehicleCoords.y, vehicleCoords.z, false, false, false )
	SetEntityRotation( vehicleEntity, vehicleRotation.x, vehicleRotation.y, vehicleRotation.z, 2, true )

	Entity( flatbedEntity ).state:set( "flatbed:attached", false, true )
	Entity( flatbedEntity ).state:set( "flatbed:vehicle", nil, true )
end

function Function:IsVehicleAttached( flatbedEntity )
	local vehicleNetId = Entity( flatbedEntity ).state["flatbed:vehicle"] or nil
	local vehicleNetworkExist = NetworkDoesEntityExistWithNetworkId( vehicleNetId )
	if not vehicleNetworkExist then
		return false
	end

	local vehicleEntity = NetworkGetEntityFromNetworkId( vehicleNetId )
	local vehicleExist = DoesEntityExist( vehicleEntity )
	if not vehicleExist then
		return false
	end

	return true
end

---@param flatbedEntity number
---@param coords vector3
function Function:CanInteractWithWheels( flatbedEntity, coords )
	local rearLeftWheel = GetEntityBoneIndexByName( flatbedEntity, "wheel_lr" )
	local rearRightWheel = GetEntityBoneIndexByName( flatbedEntity, "wheel_rr" )

	local leftWheelCoord = GetEntityBonePosition_2( flatbedEntity, rearLeftWheel )
	local rightWheelCoord = GetEntityBonePosition_2( flatbedEntity, rearRightWheel )

	local isClosestLeftWheel = #(leftWheelCoord - coords) <= 1.5
	local isClosestRightWheel = #(rightWheelCoord - coords) <= 1.5

	local isMoving = Entity( flatbedEntity ).state["flatbed:moving"] or false
	if isMoving then return false end

	if isClosestLeftWheel then return true end
	if isClosestRightWheel then return true end

	return false
end

-- # Ox Locales # --

lib.locale()

-- ## Ox Target ## --

local flatbedModels = {}
BedTargets = { registered = {} }

for modelHash in pairs( Shared.Models ) do
	flatbedModels[#flatbedModels + 1] = modelHash
	BedTargets.registered[modelHash] = true
end

local function RequestFixedAction( flatbedEntity, action, value, duration, labelKey )
	if not DoesEntityExist( flatbedEntity ) then
		return
	end

	local flatbedNetId = NetworkGetNetworkIdFromEntity( flatbedEntity )

	CreateThread( function ()
		if not Feedback.Progress( duration, locale( labelKey ), { disable = { car = true, combat = true } } ) then
			return
		end

		if not DoesEntityExist( flatbedEntity ) then
			return
		end

		if value == nil then
			TriggerServerEvent( "flatbed:server:" .. action, flatbedNetId )
		else
			TriggerServerEvent( "flatbed:server:" .. action, flatbedNetId, value )
		end
	end )
end

BedTargets.options = {
	-- * Lowered & Raises * --
	{
		icon = "fa-solid fa-car-side",
		label = locale( "lower_bed" ),
		canInteract = function ( entity, distance, coords )
			return
				Function:IsAutoMode( entity ) and
				Function:CanInteractWithWheels( entity, coords ) and
				not Entity( entity ).state["flatbed:lowered"]
		end,
		onSelect = function ( data )
			local flatbedEntity = data.entity
			local flatbedNetId = NetworkGetNetworkIdFromEntity( flatbedEntity )

			local flatbedExist = DoesEntityExist( flatbedEntity )
			if not flatbedExist then
				return
			end

			local duration = Feedback.GetBedDuration( flatbedEntity, true, true )

			TriggerServerEvent( "flatbed:server:setBedStatus", flatbedNetId, true )

			CreateThread( function () Feedback.BedProgress( duration, "progress_lower" ) end )
		end
	},
	{
		icon = "fa-solid fa-car-side",
		label = locale( "raise_bed" ),
		canInteract = function ( entity, distance, coords )
			return
				Function:IsAutoMode( entity ) and
				Function:CanInteractWithWheels( entity, coords ) and
				Entity( entity ).state["flatbed:lowered"]
		end,
		onSelect = function ( data )
			local flatbedEntity = data.entity
			local flatbedNetId = NetworkGetNetworkIdFromEntity( flatbedEntity )

			local flatbedExist = DoesEntityExist( flatbedEntity )
			if not flatbedExist then
				return
			end

			local duration = Feedback.GetBedDuration( flatbedEntity, false, true )

			TriggerServerEvent( "flatbed:server:setBedStatus", flatbedNetId, false )

			CreateThread( function () Feedback.BedProgress( duration, "progress_raise" ) end )
		end
	},

	-- * Attach & Detach * --
	{
		icon = "fa-solid fa-car-side",
		label = locale( "attach_vehicle" ), -- Traduit
		canInteract = function ( entity, distance, coords )
			return
				( not Function:IsFixed( entity ) and Entity( entity ).state["flatbed:lowered"] ) and
				not Entity( entity ).state["flatbed:moving"] and
				not Function:IsVehicleAttached( entity )
		end,
		onSelect = function ( data )
			local flatbedEntity = data.entity
			local flatbedNetId = NetworkGetNetworkIdFromEntity( flatbedEntity )

			local flatbedExist = DoesEntityExist( flatbedEntity )
			if not flatbedExist then
				return
			end

			CreateThread( function ()
				local durations = Shared.Feedback.progress.durations
				if not Feedback.Progress( durations.attach, locale( "progress_attach" ), { disable = { car = true, combat = true } } ) then
					return
				end

				if not DoesEntityExist( flatbedEntity ) then
					return
				end

				TriggerServerEvent( "flatbed:server:attach", flatbedNetId )
			end )
		end
	},
	{
		icon = "fa-solid fa-car-side",
		label = locale( "detach_vehicle" ), -- Traduit
		canInteract = function ( entity, distance, coords )
			return
				( not Function:IsFixed( entity ) and Entity( entity ).state["flatbed:lowered"] ) and
				not Entity( entity ).state["flatbed:moving"] and
				Function:IsVehicleAttached( entity )
		end,
		onSelect = function ( data )
			local flatbedEntity = data.entity
			local flatbedNetId = NetworkGetNetworkIdFromEntity( flatbedEntity )

			local flatbedExist = DoesEntityExist( flatbedEntity )
			if not flatbedExist then
				return
			end

			CreateThread( function ()
				local durations = Shared.Feedback.progress.durations
				if not Feedback.Progress( durations.detach, locale( "progress_detach" ), { disable = { car = true, combat = true } } ) then
					return
				end

				if not DoesEntityExist( flatbedEntity ) then
					return
				end

				TriggerServerEvent( "flatbed:server:detach", flatbedNetId )
			end )
		end
	},

	-- * Fixed Ramp * --
	{
		icon = "fa-solid fa-truck-ramp-box",
		label = locale( "ramp_place" ),
		distance = 3.0,
		canInteract = function ( entity )
			return Function:IsFixed( entity ) and Shared.Models[GetEntityModel( entity )].ramp ~= nil and not Entity( entity ).state["flatbed:ramp"]
		end,
		onSelect = function ( data )
			RequestFixedAction( data.entity, "setRamp", true, Shared.Feedback.progress.durations.ramp, "progress_ramp_place" )
		end
	},
	{
		icon = "fa-solid fa-truck-ramp-box",
		label = locale( "ramp_stow" ),
		distance = 3.0,
		canInteract = function ( entity )
			return Function:IsFixed( entity ) and Shared.Models[GetEntityModel( entity )].ramp ~= nil and Entity( entity ).state["flatbed:ramp"] == true
		end,
		onSelect = function ( data )
			RequestFixedAction( data.entity, "setRamp", false, Shared.Feedback.progress.durations.ramp, "progress_ramp_stow" )
		end
	},
	{
		icon = "fa-solid fa-car-side",
		label = locale( "attach_vehicle" ),
		distance = 3.0,
		canInteract = function ( entity )
			return Function:IsFixed( entity ) and Shared.Models[GetEntityModel( entity )].attach ~= false and Shared.Models[GetEntityModel( entity )].offsets ~= nil and not Function:IsVehicleAttached( entity )
		end,
		onSelect = function ( data )
			RequestFixedAction( data.entity, "attach", nil, Shared.Feedback.progress.durations.attach, "progress_attach" )
		end
	},
	{
		icon = "fa-solid fa-car-side",
		label = locale( "detach_vehicle" ),
		distance = 3.0,
		canInteract = function ( entity )
			return
				Function:IsFixed( entity ) and
				Shared.Models[GetEntityModel( entity )].attach ~= false and
				Function:IsVehicleAttached( entity )
		end,
		onSelect = function ( data )
			RequestFixedAction( data.entity, "detach", nil, Shared.Feedback.progress.durations.detach, "progress_detach" )
		end
	},
}

exports.ox_target:addModel( flatbedModels, BedTargets.options )
