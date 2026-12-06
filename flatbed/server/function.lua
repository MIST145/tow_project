Function = {}

---@param flatbedEntity number
---@param key string
---@param applied boolean
function Function:SetPart( flatbedEntity, key, applied )
	local current = Entity( flatbedEntity ).state["flatbed:parts"] or {}

	local parts = {}
	for k, v in pairs( current ) do parts[k] = v end
	parts[key] = applied

	-- aplicado pelo cliente com controlo do veículo (handler em client/events.lua)
	Entity( flatbedEntity ).state:set( "flatbed:parts", parts, true )
end

-- Move a rampa até ao alvo (bloqueia; correr dentro de uma thread)
---@param flatbedEntity number
---@param modelConfig table
---@param lowered boolean
function Function:MoveRamp( flatbedEntity, modelConfig, lowered )
	local currentBedPosition = Entity( flatbedEntity ).state["flatbed:initCoords"] or modelConfig.closedCoords
	local targetBedPosition = lowered and modelConfig.openedCoords or modelConfig.closedCoords

	Entity( flatbedEntity ).state:set( "flatbed:initCoords", currentBedPosition, true )

	if not lowered then
		FreezeEntityPosition( flatbedEntity, false )
	end

	while currentBedPosition ~= targetBedPosition do
		currentBedPosition = Shared.StepToward( currentBedPosition, targetBedPosition )
		Entity( flatbedEntity ).state:set( "flatbed:initCoords", currentBedPosition, true )

		Wait( Shared.AnimationDelay )
	end

	if lowered then
		FreezeEntityPosition( flatbedEntity, true )
	end
end

-- Corre a sequência (ou só a rampa). Baixar = ordem da lista; subir = ordem inversa.
-- Cada porta/extra só executa se ainda não estiver no estado final (e só espera se executou).
---@param flatbedEntity number
---@param lowered boolean
---@param full boolean
function Function:Run( flatbedEntity, lowered, full )
	local state = Entity( flatbedEntity ).state
	if state["flatbed:moving"] then return end

	local modelConfig = Shared.Models[GetEntityModel( flatbedEntity )]
	if not modelConfig then return end

	local fixed = modelConfig.type == "fixed"
	state:set( "flatbed:moving", true, true )
	state:set( "flatbed:lowered", lowered, true )

	CreateThread( function ()
		local steps = full and Shared.GetSequence( modelConfig ) or ( fixed and {} or { { type = "ramp" } } )
		local ordered = lowered and steps or Shared.Reversed( steps )

		for _, step in ipairs( ordered ) do
			if not DoesEntityExist( flatbedEntity ) then return end

			if step.type == "ramp" then
				if not fixed then self:MoveRamp( flatbedEntity, modelConfig, lowered ) end
			else
				local key = Shared.StepKey( step )
				local parts = state["flatbed:parts"] or {}

				if ( parts[key] or false ) ~= lowered then
					self:SetPart( flatbedEntity, key, lowered )
					Wait( step.time or ( step.type == "door" and Shared.DefaultDoorTime or Shared.DefaultExtraTime ) )
				end
			end
		end

		state:set( "flatbed:moving", false, true )
	end )
end

-- Evento da rampa: em modo "auto" corre a sequência completa, em "menu" só a rampa
---@param flatbedEntity number
---@param lowered boolean
function Function:SetBedStatus( flatbedEntity, lowered )
	local modelConfig = Shared.Models[GetEntityModel( flatbedEntity )]
	if not modelConfig then return end

	if modelConfig.type == "fixed" then
		return self:Run( flatbedEntity, lowered, true )
	end

	self:Run( flatbedEntity, lowered, Shared.GetMode( modelConfig ) == "auto" )
end
