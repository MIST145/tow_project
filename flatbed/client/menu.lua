-- # Menu do target (modo "menu") # --
-- Usa o submenu nativo do ox_target (openMenu/menuName): o target mostra uma entrada que abre
-- "executar sequência completa", a rampa e cada porta/extra individualmente.
-- Só para modelos móveis com `mode = "menu"`; regista-se no arranque e quando o servidor sincroniza um modelo.

lib.locale()

MenuTargets = { names = {} }

local MENU = "flatbed_menu"

local function IsIdle( entity )
	return not Entity( entity ).state["flatbed:moving"]
end

local function IsApplied( entity, key )
	local parts = Entity( entity ).state["flatbed:parts"]
	return parts ~= nil and parts[key] == true
end

local function NetId( entity )
	return NetworkGetNetworkIdFromEntity( entity )
end

---@return string apply, string undo
local function StepLabels( step )
	if step.type == "door" then
		local name = locale( "door_" .. step.index )
		return locale( "menu_open_door", name ), locale( "menu_close_door", name )
	end

	if step.show then
		return locale( "menu_show_extra", step.index ), locale( "menu_hide_extra", step.index )
	end

	return locale( "menu_hide_extra", step.index ), locale( "menu_show_extra", step.index )
end

---@param entity number
---@param lowered boolean
---@param full boolean
---@param labelKey string
local function Request( entity, lowered, full, labelKey )
	if not DoesEntityExist( entity ) then return end

	local netId = NetId( entity )
	local fixed = Function:IsFixed( entity )
	full = full or fixed
	local duration = fixed and 0 or Feedback.GetBedDuration( entity, lowered, full )

	TriggerServerEvent( full and "flatbed:server:runSequence" or "flatbed:server:setBedStatus", netId, lowered )

	CreateThread( function () Feedback.BedProgress( duration, labelKey ) end )
end

---@param hash number
function MenuTargets.Register( hash )
	-- remove as opções anteriores (o modo ou os passos podem ter mudado por sync)
	local previous = MenuTargets.names[hash]
	if previous then
		exports.ox_target:removeModel( { hash }, previous )
		MenuTargets.names[hash] = nil
	end

	local config = Shared.Models[hash]
	if not config or Shared.GetMode( config ) ~= "menu" then return end
	if config.type == "fixed" and #Shared.GetSequence( config ) == 0 then return end

	local names = {}
	local function Name( suffix )
		local name = "flatbed_menu_" .. suffix
		names[#names + 1] = name
		return name
	end

	local options = {
		{
			name = Name( "open" ),
			icon = "fa-solid fa-sliders",
			label = locale( "menu_title" ),
			openMenu = MENU,
			canInteract = function ( entity )
				return IsIdle( entity )
			end
		},
		{
			name = Name( "run_lower" ),
			menuName = MENU,
			icon = "fa-solid fa-forward",
			label = locale( "menu_run_lower" ),
			canInteract = function ( entity )
				return IsIdle( entity ) and not Entity( entity ).state["flatbed:lowered"]
			end,
			onSelect = function ( data ) Request( data.entity, true, true, "progress_lower" ) end
		},
		{
			name = Name( "run_raise" ),
			menuName = MENU,
			icon = "fa-solid fa-backward",
			label = locale( "menu_run_raise" ),
			canInteract = function ( entity )
				return IsIdle( entity ) and Entity( entity ).state["flatbed:lowered"]
			end,
			onSelect = function ( data ) Request( data.entity, false, true, "progress_raise" ) end
		},
		{
			name = Name( "ramp_lower" ),
			menuName = MENU,
			icon = "fa-solid fa-car-side",
			label = locale( "lower_bed" ),
			canInteract = function ( entity )
				return IsIdle( entity ) and not Entity( entity ).state["flatbed:lowered"]
			end,
			onSelect = function ( data ) Request( data.entity, true, false, "progress_lower" ) end
		},
		{
			name = Name( "ramp_raise" ),
			menuName = MENU,
			icon = "fa-solid fa-car-side",
			label = locale( "raise_bed" ),
			canInteract = function ( entity )
				return IsIdle( entity ) and Entity( entity ).state["flatbed:lowered"]
			end,
			onSelect = function ( data ) Request( data.entity, false, false, "progress_raise" ) end
		},
	}

	-- Em plataformas fixas não há braço animado: mantêm-se apenas os botões
	-- de sequência (portas/extras); colocar/recolher a rampa fica no target próprio.
	if config.type == "fixed" then
		table.remove( options, 5 )
		table.remove( options, 4 )
	end

	for _, step in ipairs( Shared.GetSequence( config ) ) do
		if step.type ~= "ramp" then
			local key = Shared.StepKey( step )
			local applyLabel, undoLabel = StepLabels( step )
			local icon = step.type == "door" and "fa-solid fa-door-open" or "fa-solid fa-puzzle-piece"

			options[#options + 1] = {
				name = Name( key .. "_apply" ),
				menuName = MENU,
				icon = icon,
				label = applyLabel,
				canInteract = function ( entity )
					return IsIdle( entity ) and not IsApplied( entity, key )
				end,
				onSelect = function ( data )
					TriggerServerEvent( "flatbed:server:setPart", NetId( data.entity ), key, true )
				end
			}

			options[#options + 1] = {
				name = Name( key .. "_undo" ),
				menuName = MENU,
				icon = icon,
				label = undoLabel,
				canInteract = function ( entity )
					return IsIdle( entity ) and IsApplied( entity, key )
				end,
				onSelect = function ( data )
					TriggerServerEvent( "flatbed:server:setPart", NetId( data.entity ), key, false )
				end
			}
		end
	end

	MenuTargets.names[hash] = names
	exports.ox_target:addModel( { hash }, options )
end

for modelHash in pairs( Shared.Models ) do
	MenuTargets.Register( modelHash )
end
