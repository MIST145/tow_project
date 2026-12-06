local lastAction = {}

AddEventHandler( "playerDropped", function ()
	lastAction[source] = nil
end )

---@param src number
---@param flatbedNetId any
---@return number? flatbedEntity
---@return number? ownerId
local function ValidateRequest( src, flatbedNetId )
	if type( flatbedNetId ) ~= "number" then return end

	local now = GetGameTimer()
	if lastAction[src] and now - lastAction[src] < Shared.ActionCooldown then return end
	lastAction[src] = now

	local flatbedEntity = NetworkGetEntityFromNetworkId( flatbedNetId )
	if not DoesEntityExist( flatbedEntity ) then return end
	if not Shared.Models[GetEntityModel( flatbedEntity )] then return end

	local ped = GetPlayerPed( src )
	if ped == 0 then return end
	if #( GetEntityCoords( ped ) - GetEntityCoords( flatbedEntity ) ) > Shared.MaxInteractDistance then return end

	local ownerId = NetworkGetEntityOwner( flatbedEntity )
	if not ownerId or not DoesPlayerExist( ownerId ) then return end

	return flatbedEntity, ownerId
end

RegisterNetEvent( "flatbed:server:setBedStatus", function ( flatbedNetId, lowered )
	local src = source
	if type( lowered ) ~= "boolean" then return end

	local flatbedEntity = ValidateRequest( src, flatbedNetId )
	if not flatbedEntity then return end

	Function:SetBedStatus( flatbedEntity, lowered )
end )

RegisterNetEvent( "flatbed:server:attach", function ( flatbedNetId )
	local src = source

	local flatbedEntity, ownerId = ValidateRequest( src, flatbedNetId )
	if not flatbedEntity then return end

	if Winch then Winch.Clear( flatbedEntity ) end

	TriggerClientEvent( "flatbed:client:attach", ownerId, flatbedNetId )
end )

RegisterNetEvent( "flatbed:server:detach", function ( flatbedNetId )
	local src = source

	local flatbedEntity, ownerId = ValidateRequest( src, flatbedNetId )
	if not flatbedEntity then return end

	TriggerClientEvent( "flatbed:client:detach", ownerId, flatbedNetId )
end )

RegisterNetEvent( "flatbed:server:setRamp", function ( flatbedNetId, placed )
	local src = source
	if type( placed ) ~= "boolean" then return end

	local flatbedEntity = ValidateRequest( src, flatbedNetId )
	if not flatbedEntity then return end

	local config = Shared.Models[GetEntityModel( flatbedEntity )]
	if not config or config.type ~= "fixed" then return end

	Entity( flatbedEntity ).state:set( "flatbed:ramp", placed, true )
	FreezeEntityPosition( flatbedEntity, placed )
end )

RegisterNetEvent( "flatbed:server:runSequence", function ( flatbedNetId, lowered )
	local src = source
	if type( lowered ) ~= "boolean" then return end

	local flatbedEntity = ValidateRequest( src, flatbedNetId )
	if not flatbedEntity then return end

	local modelConfig = Shared.Models[GetEntityModel( flatbedEntity )]
	if Shared.GetMode( modelConfig ) ~= "menu" then return end

	Function:Run( flatbedEntity, lowered, true )
end )

RegisterNetEvent( "flatbed:server:setPart", function ( flatbedNetId, key, applied )
	local src = source
	if type( key ) ~= "string" or type( applied ) ~= "boolean" then return end

	local flatbedEntity = ValidateRequest( src, flatbedNetId )
	if not flatbedEntity then return end

	local modelConfig = Shared.Models[GetEntityModel( flatbedEntity )]
	if Shared.GetMode( modelConfig ) ~= "menu" then return end
	if Entity( flatbedEntity ).state["flatbed:moving"] then return end

	for _, step in ipairs( Shared.GetSequence( modelConfig ) ) do
		if step.type ~= "ramp" and Shared.StepKey( step ) == key then
			Function:SetPart( flatbedEntity, key, applied )
			return
		end
	end
end )
