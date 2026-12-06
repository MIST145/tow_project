RegisterNetEvent( "flatbed:client:attach", function ( flatbedNetId )
	local flatbedEntity = NetworkGetEntityFromNetworkId( flatbedNetId )
	if not DoesEntityExist( flatbedEntity ) then return end

	Function:AttachVehicleToBed( flatbedEntity )
end )

RegisterNetEvent( "flatbed:client:detach", function ( flatbedNetId )
	local flatbedEntity = NetworkGetEntityFromNetworkId( flatbedNetId )
	if not DoesEntityExist( flatbedEntity ) then return end

	Function:DetachVehicleToBed( flatbedEntity )
end )

AddStateBagChangeHandler( "flatbed:initCoords", nil, function ( bagName, _, initPos )
	local vehicleEntity = GetEntityFromStateBagName( bagName )
	if not DoesEntityExist( vehicleEntity ) then
		return
	end

	SetVehicleBulldozerArmPosition( vehicleEntity, initPos, false )
	ActivatePhysics( vehicleEntity )
end )

-- Só o cliente com controlo do veículo aplica portas/extras (o resto sincroniza pela rede)
AddStateBagChangeHandler( "flatbed:parts", nil, function ( bagName, _, parts )
	local flatbedEntity = GetEntityFromStateBagName( bagName )
	if type( parts ) ~= "table" or not DoesEntityExist( flatbedEntity ) or not NetworkHasControlOfEntity( flatbedEntity ) then
		return
	end

	local modelConfig = Shared.Models[GetEntityModel( flatbedEntity )]
	if not modelConfig then return end

	for _, step in ipairs( Shared.GetSequence( modelConfig ) ) do
		if step.type ~= "ramp" then
			local applied = parts[Shared.StepKey( step )]
			if applied ~= nil then
				Function:ApplyStep( flatbedEntity, step, applied )
			end
		end
	end
end )
