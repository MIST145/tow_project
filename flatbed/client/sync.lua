local function Apply( name, entry )
	local hash = Shared.ApplyModel( name, entry )
	local config = Shared.Models[hash]

	if not BedTargets.registered[hash] then
		BedTargets.registered[hash] = true
		exports.ox_target:addModel( { hash }, BedTargets.options )
	end

	MenuTargets.Register( hash )

	if config.winch and not Winch.targeted[hash] then
		Winch.targeted[hash] = true
		exports.ox_target:addModel( { hash }, Winch.targetOptions )
	elseif not config.winch and Winch.targeted[hash] then
		Winch.targeted[hash] = nil
		exports.ox_target:removeModel( { hash }, Winch.targetOptions )
	end
end

RegisterNetEvent( "flatbed:client:syncModel", function ( name, entry )
	if type( name ) ~= "string" or type( entry ) ~= "table" then return end

	Apply( name, entry )
end )

CreateThread( function ()
	local models = lib.callback.await( "flatbed:getModels", false )
	if type( models ) ~= "table" then return end

	for name, entry in pairs( models ) do
		Apply( name, entry )
	end
end )
