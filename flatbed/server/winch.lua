lib.locale()

Winch = {}

local active = {} -- [src] = flatbedNetId
local lastAction = {}

local function IsNumber( value )
	return type( value ) == "number" and value == value
end

local function IsOffset( offset )
	return
		type( offset ) == "table" and
		IsNumber( offset.x ) and IsNumber( offset.y ) and IsNumber( offset.z ) and
		math.abs( offset.x ) <= 10.0 and math.abs( offset.y ) <= 10.0 and math.abs( offset.z ) <= 10.0
end

---@param flatbedEntity number
function Winch.Clear( flatbedEntity )
	local state = Entity( flatbedEntity ).state["flatbed:winch"]
	if not state then return end

	if state.owner then active[state.owner] = nil end
	Entity( flatbedEntity ).state:set( "flatbed:winch", nil, true )
end

local function ClearBySource( src )
	local flatbedNetId = active[src]
	active[src] = nil
	if not flatbedNetId then return end

	local flatbedEntity = NetworkGetEntityFromNetworkId( flatbedNetId )
	if not DoesEntityExist( flatbedEntity ) then return end

	local state = Entity( flatbedEntity ).state["flatbed:winch"]
	if state and state.owner == src then
		Entity( flatbedEntity ).state:set( "flatbed:winch", nil, true )
	end
end

AddEventHandler( "playerDropped", function ()
	local src = source
	lastAction[src] = nil
	ClearBySource( src )
end )

RegisterNetEvent( "flatbed:server:winchAttach", function ( flatbedNetId, targetNetId, offset )
	local src = source

	if type( flatbedNetId ) ~= "number" or type( targetNetId ) ~= "number" or flatbedNetId == targetNetId then return end
	if not IsOffset( offset ) then return end

	local now = GetGameTimer()
	if lastAction[src] and now - lastAction[src] < Shared.ActionCooldown then return end
	lastAction[src] = now

	local flatbedEntity = NetworkGetEntityFromNetworkId( flatbedNetId )
	if not DoesEntityExist( flatbedEntity ) then return end

	local modelConfig = Shared.Models[GetEntityModel( flatbedEntity )]
	if not modelConfig or not modelConfig.winch then return end

	local targetEntity = NetworkGetEntityFromNetworkId( targetNetId )
	if not DoesEntityExist( targetEntity ) or GetEntityType( targetEntity ) ~= 2 then return end

	local ped = GetPlayerPed( src )
	if ped == 0 then return end

	local pedCoords = GetEntityCoords( ped )
	if #( pedCoords - GetEntityCoords( flatbedEntity ) ) > Shared.Winch.maxRopeDistance + 5.0 then return end
	if #( pedCoords - GetEntityCoords( targetEntity ) ) > 10.0 then return end

	if Entity( flatbedEntity ).state["flatbed:winch"] then
		return lib.notify( src, { type = "error", description = locale( "winch_busy" ) } )
	end

	ClearBySource( src ) -- um winch por jogador

	active[src] = flatbedNetId
	Entity( flatbedEntity ).state:set( "flatbed:winch", { target = targetNetId, offset = offset, owner = src }, true )
end )

RegisterNetEvent( "flatbed:server:winchRemove", function ( flatbedNetId )
	local src = source
	if type( flatbedNetId ) ~= "number" then return end

	local flatbedEntity = NetworkGetEntityFromNetworkId( flatbedNetId )
	if not DoesEntityExist( flatbedEntity ) then return end

	local state = Entity( flatbedEntity ).state["flatbed:winch"]
	if not state or state.owner ~= src then return end

	Winch.Clear( flatbedEntity )
end )
