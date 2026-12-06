Ramp = { props = {} }

local building = {}

---@param truck number
---@param config table
---@return number
function Ramp.BoneIndex( truck, config )
	if config.bone then
		local index = GetEntityBoneIndexByName( truck, config.bone )
		if index ~= -1 then return index end
	end

	return 0
end

---@param obj number
---@param truck number
---@param boneIndex number
---@param ramp table
function Ramp.Attach( obj, truck, boneIndex, ramp )
	AttachEntityToEntity( obj, truck, boneIndex, ramp.x, ramp.y, ramp.z, ramp.pitch, ramp.roll, ramp.yaw, false, false, false, false, 2, true )
end

---@param obj number
---@param truck number
---@param boneIndex number
---@param ramp table
function Ramp.Bake( obj, truck, boneIndex, ramp )
	Ramp.Attach( obj, truck, boneIndex, ramp )
	ProcessEntityAttachments( truck )
	DetachEntity( obj, false, true )
	SetEntityCollision( obj, true, true )
	SetEntityLoadCollisionFlag( obj, true )
	FreezeEntityPosition( obj, true )
end

---@param obj number
---@param truck number
---@param boneIndex number
---@param ramp table
function Ramp.Unbake( obj, truck, boneIndex, ramp )
	FreezeEntityPosition( obj, false )
	SetEntityCollision( obj, false, false )
	Ramp.Attach( obj, truck, boneIndex, ramp )
end

---@param truck number
---@param config table
---@return number?
function Ramp.Create( truck, config )
	local model = joaat( config.rampModel )
	if not IsModelInCdimage( model ) then return end
	if not pcall( lib.requestModel, model, 5000 ) then return end

	local pos = GetEntityCoords( truck )
	local obj = CreateObjectNoOffset( model, pos.x, pos.y, pos.z, false, false, false )
	SetModelAsNoLongerNeeded( model )
	if obj == 0 then return end

	SetEntityAsMissionEntity( obj, true, true )
	Ramp.Bake( obj, truck, Ramp.BoneIndex( truck, config ), config.ramp )

	return obj
end

local function Remove( truck )
	local prop = Ramp.props[truck]
	if not prop then return end

	if DoesEntityExist( prop.obj ) then
		DeleteEntity( prop.obj )
	end

	Ramp.props[truck] = nil
end

---@param truck number
---@param wanted? boolean
function Ramp.Sync( truck, wanted )
	local config = Shared.Models[GetEntityModel( truck )]
	if not config or config.type ~= "fixed" or not config.ramp or not config.rampModel then return end

	if wanted == nil then
		wanted = Entity( truck ).state["flatbed:ramp"] == true
	end

	local prop = Ramp.props[truck]
	if prop and ( not wanted or not DoesEntityExist( prop.obj ) ) then
		Remove( truck )
	end

	if wanted and not Ramp.props[truck] and not building[truck] then
		building[truck] = true
		local obj = Ramp.Create( truck, config )
		building[truck] = nil

		if obj then
			Ramp.props[truck] = { obj = obj }
		end
	end
end

AddStateBagChangeHandler( "flatbed:ramp", nil, function ( bagName, _, value )
	local truck = GetEntityFromStateBagName( bagName )
	if truck == 0 or not DoesEntityExist( truck ) then return end

	Ramp.Sync( truck, value == true )
end )

CreateThread( function ()
	while true do
		Wait( 1500 )

		local pos = GetEntityCoords( PlayerPedId() )
		local seen = {}

		for _, vehicle in ipairs( GetGamePool( "CVehicle" ) ) do
			local config = Shared.Models[GetEntityModel( vehicle )]
			if config and config.type == "fixed" and #( GetEntityCoords( vehicle ) - pos ) < Shared.Ramp.renderDistance then
				seen[vehicle] = true
				Ramp.Sync( vehicle )
			end
		end

		for truck in pairs( Ramp.props ) do
			if not seen[truck] or not DoesEntityExist( truck ) then
				Remove( truck )
			end
		end
	end
end )

AddEventHandler( "onResourceStop", function ( resource )
	if resource ~= GetCurrentResourceName() then return end

	for truck in pairs( Ramp.props ) do
		Remove( truck )
	end
end )
