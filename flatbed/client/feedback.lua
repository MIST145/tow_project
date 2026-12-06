lib.locale()

Feedback = {}

local beeping = {}

---@param duration number
---@param label string
---@param options? { canCancel?: boolean, disable?: table, wait?: boolean }
---@return boolean
function Feedback.Progress( duration, label, options )
	options = options or {}

	local cfg = Shared.Feedback.progress
	if not duration or duration <= 0 then
		return true
	end

	if not cfg.enabled then
		if options.wait then Wait( duration ) end
		return true
	end

	local canCancel = cfg.canCancel
	if options.canCancel ~= nil then
		canCancel = options.canCancel
	end

	local data = {
		duration = duration,
		label = label,
		position = cfg.position,
		useWhileDead = false,
		canCancel = canCancel,
		disable = options.disable
	}

	local completed
	if cfg.type == "circle" then
		completed = lib.progressCircle( data )
	else
		completed = lib.progressBar( data )
	end

	return completed == true
end

-- Duração da rampa; com `full` soma o tempo dos passos (portas/extras) que ainda vão executar
---@param flatbed number
---@param lowered boolean
---@param full? boolean
---@return number
function Feedback.GetBedDuration( flatbed, lowered, full )
	local config = Shared.Models[GetEntityModel( flatbed )]
	if not config then return 0 end

	local current = Entity( flatbed ).state["flatbed:initCoords"] or config.closedCoords
	local target = lowered and config.openedCoords or config.closedCoords

	local duration = math.ceil( math.abs( target - current ) / Shared.MovementSpeed ) * Shared.AnimationDelay

	if full then
		local parts = Entity( flatbed ).state["flatbed:parts"] or {}

		for _, step in ipairs( Shared.GetSequence( config ) ) do
			if step.type ~= "ramp" and ( parts[Shared.StepKey( step )] or false ) ~= lowered then
				duration = duration + ( step.time or ( step.type == "door" and Shared.DefaultDoorTime or Shared.DefaultExtraTime ) )
			end
		end
	end

	return duration
end

---@param duration number
---@param labelKey string
function Feedback.BedProgress( duration, labelKey )
	if not Shared.Feedback.progress.bed or duration < 300 then return end

	Feedback.Progress( duration, locale( labelKey ), { canCancel = false } )
end

---@param entity number
---@param key string
function Feedback.Sound( entity, key )
	local cfg = Shared.Feedback.sounds
	if not cfg.enabled then return end

	local sound = cfg[key]
	if not sound then return end

	if not entity or not DoesEntityExist( entity ) then return end
	if #( GetEntityCoords( PlayerPedId() ) - GetEntityCoords( entity ) ) > cfg.distance then return end

	PlaySoundFrontend( -1, sound.name, sound.set, true )
end

---@param flatbed number
function Feedback.StartBeep( flatbed )
	if beeping[flatbed] or not Shared.Feedback.sounds.enabled then return end
	beeping[flatbed] = true

	CreateThread( function ()
		while DoesEntityExist( flatbed ) and Entity( flatbed ).state["flatbed:moving"] do
			Feedback.Sound( flatbed, "bedBeep" )
			Wait( Shared.Feedback.sounds.beepInterval )
		end

		beeping[flatbed] = nil
	end )
end

AddStateBagChangeHandler( "flatbed:moving", nil, function ( bagName, _, moving )
	local flatbed = GetEntityFromStateBagName( bagName )
	if flatbed == 0 or not DoesEntityExist( flatbed ) then return end

	if moving then
		Feedback.Sound( flatbed, "bedStart" )
		Feedback.StartBeep( flatbed )
	else
		Feedback.Sound( flatbed, "bedEnd" )
	end
end )

AddStateBagChangeHandler( "flatbed:attached", nil, function ( bagName, _, attached )
	local flatbed = GetEntityFromStateBagName( bagName )
	if flatbed == 0 or not DoesEntityExist( flatbed ) then return end

	if attached == true then
		Feedback.Sound( flatbed, "attach" )
	elseif attached == false then
		Feedback.Sound( flatbed, "detach" )
	end
end )

AddStateBagChangeHandler( "flatbed:winch", nil, function ( bagName, _, value )
	local flatbed = GetEntityFromStateBagName( bagName )
	if flatbed == 0 or not DoesEntityExist( flatbed ) then return end

	Feedback.Sound( flatbed, value and "winchAttach" or "winchRelease" )
end )

AddStateBagChangeHandler( "flatbed:ramp", nil, function ( bagName, _, value )
	local flatbed = GetEntityFromStateBagName( bagName )
	if flatbed == 0 or not DoesEntityExist( flatbed ) or value == nil then return end

	Feedback.Sound( flatbed, "bedEnd" )
end )
