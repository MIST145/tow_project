lib.locale()

lib.addCommand( Shared.EditorCommand, {
	help = 'Activate or deactivate the editor menu',
	params = {},
	restricted = 'group.admin'
}, function ( source, args, raw )
	TriggerClientEvent( 'flatbed:client:openEditor', source )
end )

-- Quem pode usar o comando (ACE command.<nome>, dado ao 'group.admin' pelo lib.addCommand) pode guardar.
---@param src number
---@return boolean
local function CanEdit( src )
	return IsPlayerAceAllowed( src, "command." .. Shared.EditorCommand ) or IsPlayerAceAllowed( src, "group.admin" ) or IsPlayerAceAllowed( src, "flatbed.editor" )
end

local saved = {}
local lastSave = {}

local function IsNumber( value )
	return type( value ) == "number" and value == value and value ~= math.huge and value ~= -math.huge
end

local function InRange( value, min, max )
	return IsNumber( value ) and value >= min and value <= max
end

local function IsVector( value, limit )
	return
		type( value ) == "table" and
		InRange( value.x, -limit, limit ) and InRange( value.y, -limit, limit ) and InRange( value.z, -limit, limit )
end

local function IsName( value, maxLength )
	return type( value ) == "string" and #value <= maxLength and value:match( "^[%w_]+$" ) ~= nil
end

---@param sequence any
---@return table?
local function SanitizeSequence( sequence )
	if type( sequence ) ~= "table" or #sequence > 12 then return end

	local clean, used, hasRamp = {}, {}, false

	for i, step in ipairs( sequence ) do
		if type( step ) ~= "table" then return end

		if step.type == "ramp" then
			if hasRamp then return end
			hasRamp = true
			clean[i] = { type = "ramp" }
		elseif step.type == "door" or step.type == "extra" then
			local max = step.type == "door" and 7 or 20

			if not InRange( step.index, 0, max ) or step.index ~= math.floor( step.index ) then return end
			if not InRange( step.time, 0, 10000 ) then return end

			local key = step.type .. ":" .. step.index
			if used[key] then return end
			used[key] = true

			local item = { type = step.type, index = math.floor( step.index ), time = math.floor( step.time ) }

			if step.type == "extra" then
				if type( step.show ) ~= "boolean" then return end
				item.show = step.show
			end

			clean[i] = item
		else
			return
		end
	end

	return clean
end

---@param name any
---@param entry any
---@return table?
local function Sanitize( name, entry )
	if not IsName( name, 48 ) or type( entry ) ~= "table" then return end
	if entry.type ~= nil and entry.type ~= "fixed" and entry.type ~= "movable" then return end

	local fixed = entry.type == "fixed"

	local size = entry.size
	if
		type( size ) ~= "table" or
		not InRange( size.width, 0.1, 20.0 ) or not InRange( size.length, 0.1, 20.0 ) or not InRange( size.height, 0.1, 20.0 )
	then
		return
	end

	local attachEnabled = entry.attach ~= false
	if fixed then
		if attachEnabled and not IsVector( entry.offsets, 10.0 ) then return end
	else
		if not IsVector( entry.offsets, 10.0 ) then return end
	end

	local clean = {
		type = fixed and "fixed" or "movable",
		size = { width = size.width, length = size.length, height = size.height },
		attach = attachEnabled
	}
	if entry.offsets ~= nil then
		if not IsVector( entry.offsets, 10.0 ) then return end
		clean.offsets = { x = entry.offsets.x, y = entry.offsets.y, z = entry.offsets.z }
	end

	if fixed then
		if entry.bone ~= nil and entry.bone ~= false then
			if not IsName( entry.bone, 32 ) then return end
			clean.bone = entry.bone
		else
			clean.bone = false
		end

		-- Rampa é opcional nos modelos fixos. Se existir, validar e guardar integralmente.
		if entry.ramp ~= nil then
			local ramp = entry.ramp
			if
				not IsName( entry.rampModel, 48 ) or
				not IsVector( ramp, 20.0 ) or
				not InRange( ramp.pitch, -360.0, 360.0 ) or not InRange( ramp.roll, -360.0, 360.0 ) or not InRange( ramp.yaw, -360.0, 360.0 )
			then return end
			clean.rampModel = entry.rampModel
			clean.ramp = { x = ramp.x, y = ramp.y, z = ramp.z, pitch = ramp.pitch, roll = ramp.roll, yaw = ramp.yaw }
		elseif entry.rampModel ~= nil then
			return
		end
	else
		if not IsName( entry.bone, 32 ) then return end
		if not InRange( entry.closedCoords, 0.0, 1.0 ) or not InRange( entry.openedCoords, 0.0, 1.0 ) then return end

		clean.bone = entry.bone
		clean.closedCoords = entry.closedCoords
		clean.openedCoords = entry.openedCoords
	end

	-- O guincho e a sequência são suportados nos dois tipos de plataforma.
	if entry.winch ~= nil then
		if not IsVector( entry.winch, 10.0 ) then return end
		clean.winch = { x = entry.winch.x, y = entry.winch.y, z = entry.winch.z }
	end

	if entry.mode ~= nil then
		if entry.mode ~= "auto" and entry.mode ~= "menu" then return end
		clean.mode = entry.mode
	end

	if entry.sequence ~= nil then
		clean.sequence = SanitizeSequence( entry.sequence )
		if not clean.sequence then return end
		if fixed then
			for _, step in ipairs( clean.sequence ) do
				if step.type == "ramp" and not clean.ramp then return end
			end
		end
	end

	return clean
end

local function WriteSaved()
	local ok, encoded = pcall( json.encode, saved, { indent = true } )
	if not ok or type( encoded ) ~= "string" then
		ok, encoded = pcall( json.encode, saved )
	end
	if not ok or type( encoded ) ~= "string" then
		print( "^1[flatbed]^7 JSON encoding failed for " .. Shared.EditorFile .. ": " .. tostring( encoded ) )
		return false
	end

	-- Não depender apenas do retorno nativo: confirma que o conteúdo chegou ao ficheiro.
	SaveResourceFile( GetCurrentResourceName(), Shared.EditorFile, encoded, -1 )
	local written = LoadResourceFile( GetCurrentResourceName(), Shared.EditorFile )

	return written == encoded
end

local function LoadSaved()
	if not Shared.EditorPersist then return end

	local raw = LoadResourceFile( GetCurrentResourceName(), Shared.EditorFile )
	if not raw or raw == "" then return end

	local ok, data = pcall( json.decode, raw )
	if not ok or type( data ) ~= "table" then
		print( "^1[flatbed]^7 could not read " .. Shared.EditorFile )
		return
	end

	for name, entry in pairs( data ) do
		local clean = Sanitize( name, entry )
		if clean then
			saved[name] = clean
			Shared.ApplyModel( name, clean )
		else
			print( "^3[flatbed]^7 invalid saved model ignored: " .. tostring( name ) )
		end
	end
end

LoadSaved()

lib.callback.register( "flatbed:getModels", function ()
	return saved
end )

RegisterNetEvent( "flatbed:server:saveModel", function ( name, entry )
	local src = source

	if not CanEdit( src ) then
		print( ( "^3[flatbed]^7 %s tried to save a model without permission (ace command.%s)" ):format( GetPlayerName( src ) or src, Shared.EditorCommand ) )
		return lib.notify( src, { type = "error", description = locale( "editor_no_permission" ) } )
	end

	local now = GetGameTimer()
	if lastSave[src] and now - lastSave[src] < 1000 then return lib.notify( src, { type = "error", description = locale( "editor_save_failed" ) } ) end
	lastSave[src] = now

	if not Shared.EditorPersist then
		return lib.notify( src, { type = "error", description = locale( "editor_persist_disabled" ) } )
	end

	name = type( name ) == "string" and name:lower() or nil

	local clean = Sanitize( name, entry )
	if not clean then
		print( ( "^3[flatbed]^7 invalid model data from %s for '%s'" ):format( GetPlayerName( src ) or src, tostring( name ) ) )
		return lib.notify( src, { type = "error", description = locale( "editor_save_invalid" ) } )
	end

	local previous = saved[name]
	saved[name] = clean

	local written = WriteSaved()
	if not written then
		print( ( "^1[flatbed]^7 could not write %s (SaveResourceFile returned %s)" ):format( Shared.EditorFile, tostring( written ) ) )
		saved[name] = previous
		return lib.notify( src, { type = "error", description = locale( "editor_save_failed" ) } )
	end

	Shared.ApplyModel( name, clean )
	TriggerClientEvent( "flatbed:client:syncModel", -1, name, clean )

	print( ( "^2[flatbed]^7 saved '%s' to %s" ):format( name, Shared.EditorFile ) )

	lib.notify( src, { type = "success", description = locale( "editor_saved_server", name ) } )
end )

AddEventHandler( "playerDropped", function ()
	lastSave[source] = nil
end )
