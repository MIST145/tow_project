-- # Winch (guincho) # --
-- Fluxo: ox_target no ponto do winch (segue o bone) -> pegar gancho (animação + props) ->
-- ox_target noutro veículo -> prender -> controlar (E puxar, Q soltar, X parar, BACKSPACE remover).
-- O veículo é puxado por força aplicada pelo cliente do dono do winch (como o rtv-towing).

lib.locale()

local cfg = Shared.Winch
local myServerId = GetPlayerServerId( PlayerId() )

local ANIM_PICK = { dict = "anim@amb@clubhouse@tutorial@bkr_tut_ig3@", clip = "machinic_loop_mechandplayer" }
local ANIM_CARRY = { dict = "move_p_m_zero_rucksack", clip = "idle" }
local HOOK_MODEL = `prop_rope_hook_01`

Winch = { carry = nil, active = {}, targeted = {} }

local function PlayAnim( ped, anim, flag )
	lib.requestAnimDict( anim.dict )
	TaskPlayAnim( ped, anim.dict, anim.clip, 2.0, 2.0, -1, flag, 1.0, false, false, false )
end

local function LoadRopeTextures()
	RopeLoadTextures()

	local deadline = GetGameTimer() + 1500
	while not RopeAreTexturesLoaded() and GetGameTimer() < deadline do
		Wait( 10 )
	end
end

-- Ponto do winch no mundo; acompanha o bone (e por isso a rampa)
---@param flatbed number
---@return vector3?
function Winch:GetAnchor( flatbed )
	local model = GetEntityModel( flatbed )
	local config = Shared.Models[model]
	if not config or not config.winch then return nil end

	local boneIndex
	if config.type == "fixed" then
		boneIndex = config.bone and GetEntityBoneIndexByName( flatbed, config.bone ) or -1
	else
		boneIndex = GetEntityBoneIndexByName( flatbed, Shared.GetBoneName( model ) )
	end
	if boneIndex == -1 then
		if config.type ~= "fixed" or config.bone then return nil end
		return GetOffsetFromEntityInWorldCoords( flatbed, config.winch.x, config.winch.y, config.winch.z )
	end

	local x, y, z = Shared.BoneToWorld( flatbed, boneIndex, config.winch )
	return vector3( x, y, z )
end

-- # Carregar o gancho # --

function Winch:StopCarry()
	local carry = self.carry
	if not carry then return end
	self.carry = nil

	ClearPedTasks( PlayerPedId() )

	if carry.prop and DoesEntityExist( carry.prop ) then DeleteEntity( carry.prop ) end
	if carry.rope then DeleteRope( carry.rope ) end

	lib.hideTextUI()
end

---@param flatbed number
function Winch:StartCarry( flatbed )
	if self.carry then return end

	local anchor = self:GetAnchor( flatbed )
	if not anchor then return end

	local ped = PlayerPedId()
	local flatbedNet = NetworkGetNetworkIdFromEntity( flatbed )

	-- 1) apanha o gancho
	PlayAnim( ped, ANIM_PICK, 1 )
	local hooked = Feedback.Progress( Shared.Feedback.progress.durations.hook, locale( "progress_hook" ), { wait = true, disable = { move = true, car = true, combat = true } } )
	ClearPedTasks( ped )

	if not hooked then return end

	Feedback.Sound( flatbed, "winchHook" )

	-- 2) anda com o gancho na mão
	PlayAnim( ped, ANIM_CARRY, 35 )
	lib.requestModel( HOOK_MODEL, 10000 )

	local prop = CreateObject( HOOK_MODEL, 0.0, 0.0, 0.0, true, true, false )
	SetModelAsNoLongerNeeded( HOOK_MODEL )
	AttachEntityToEntity( prop, ped, GetPedBoneIndex( ped, 6286 ), 0.05, 0.02, -0.02, 84.0, -191.0, 29.0, true, true, false, true, 1, true )

	LoadRopeTextures()
	local boneCoords = GetWorldPositionOfEntityBone( ped, GetPedBoneIndex( ped, 40269 ) )
	local rope = AddRope( anchor.x, anchor.y, anchor.z, 0.0, 0.0, 0.0, 0.5, 4, 0.5, 0.1, 1.0, false, false, true, 5.0, false, 0 )
	AttachEntitiesToRope( rope, ped, flatbed, boneCoords.x, boneCoords.y, boneCoords.z, anchor.x, anchor.y, anchor.z, cfg.maxRopeDistance, false, false, 0, 0 )

	self.carry = { flatbed = flatbed, flatbedNet = flatbedNet, prop = prop, rope = rope }

	lib.showTextUI( locale( "winch_help_carry" ) )

	CreateThread( function ()
		while self.carry and self.carry.flatbed == flatbed do
			Wait( 0 ) -- DisableControlAction precisa de todo frame; só corre enquanto se carrega o gancho

			DisableControlAction( 0, 23, true ) -- não entrar em veículos

			local ped = PlayerPedId()
			local currentAnchor = DoesEntityExist( flatbed ) and self:GetAnchor( flatbed )

			if
				not currentAnchor or
				IsControlJustPressed( 0, cfg.keys.remove ) or
				IsPedInAnyVehicle( ped, true ) or
				IsPedRagdoll( ped ) or
				IsEntityDead( ped ) or
				#( GetEntityCoords( ped ) - currentAnchor ) > cfg.maxRopeDistance
			then
				self:StopCarry()
				break
			end
		end
	end )
end

---@param target number
---@param coords vector3
function Winch:AttachToVehicle( target, coords )
	local carry = self.carry
	if not carry then return end

	if not NetworkGetEntityIsNetworked( target ) then
		return lib.notify( { type = "error", description = locale( "winch_not_networked" ) } )
	end

	local offset = GetOffsetFromEntityGivenWorldCoords( target, coords.x, coords.y, coords.z )
	local flatbedNet = carry.flatbedNet
	local targetNet = NetworkGetNetworkIdFromEntity( target )

	PlayAnim( PlayerPedId(), ANIM_PICK, 49 )
	local attached = Feedback.Progress( Shared.Feedback.progress.durations.winchAttach, locale( "progress_winch_attach" ), { wait = true, disable = { move = true, car = true, combat = true } } )

	if not self.carry then return end -- cancelado durante a animação

	if not attached then
		PlayAnim( PlayerPedId(), ANIM_CARRY, 35 )
		return
	end
	self:StopCarry()

	TriggerServerEvent( "flatbed:server:winchAttach", flatbedNet, targetNet, { x = offset.x, y = offset.y, z = offset.z } )
end

-- # Winch ativo (corda + controlo + força) # --

local function BuildRope( w )
	if w.rope then
		DeleteRope( w.rope )
		w.rope = nil
	end

	local anchor = Winch:GetAnchor( w.flatbed )
	if not anchor or not DoesEntityExist( w.target ) then return end

	local hook = GetOffsetFromEntityInWorldCoords( w.target, w.offset.x, w.offset.y, w.offset.z )

	LoadRopeTextures()
	w.rope = AddRope( anchor.x, anchor.y, anchor.z, 0.0, 0.0, 0.0, cfg.ropeLength, cfg.ropeType, cfg.ropeLength, 0.4, 1.0, false, true, true, 1.0, false, 0 )
	AttachEntitiesToRope( w.rope, w.flatbed, w.target, anchor.x, anchor.y, anchor.z, hook.x, hook.y, hook.z, cfg.ropeLength, false, false, 0, 0 )
	w.anchor = anchor
end

function Winch:Remove( flatbed )
	TriggerServerEvent( "flatbed:server:winchRemove", NetworkGetNetworkIdFromEntity( flatbed ) )
end

function Winch:Clear( flatbed )
	local w = self.active[flatbed]
	if not w then return end
	self.active[flatbed] = nil

	if w.rope then DeleteRope( w.rope ) end
	if w.owner == myServerId then lib.hideTextUI() end
end

local function OwnerControls( w )
	lib.showTextUI( locale( "winch_help_control" ) )

	CreateThread( function ()
		while Winch.active[w.flatbed] == w do
			Wait( 0 ) -- leitura de teclas por frame; só corre com o winch do próprio jogador ativo

			local pressedPull = IsControlJustPressed( 0, cfg.keys.pull )
			local pressedRelease = IsControlJustPressed( 0, cfg.keys.release )
			local pressedStop = IsControlJustPressed( 0, cfg.keys.stop )
			local pressedRemove = IsControlJustPressed( 0, cfg.keys.remove )

			local coords = GetEntityCoords( PlayerPedId() )
			local near =
				#( coords - GetEntityCoords( w.flatbed ) ) <= cfg.controlDistance or
				#( coords - GetEntityCoords( w.target ) ) <= cfg.controlDistance

			if not near then
				w.mode = "stop"

				if pressedPull or pressedRelease or pressedStop or pressedRemove then
					lib.notify( { type = "error", description = locale( "winch_too_far" ) } )
				end
			else
				if pressedPull then w.mode = "pull" end
				if pressedRelease then w.mode = "release" end
				if pressedStop then w.mode = "stop" end
				if pressedRemove then Winch:Remove( w.flatbed ) end
			end
		end
	end )
end

---@param flatbed number
---@param value { target: number, offset: { x: number, y: number, z: number }, owner: number }
function Winch:Start( flatbed, value )
	CreateThread( function ()
		-- o alvo pode ainda não estar em stream neste cliente
		local deadline = GetGameTimer() + 3000
		while not NetworkDoesEntityExistWithNetworkId( value.target ) do
			if GetGameTimer() > deadline then return end
			Wait( 100 )
		end

		local target = NetworkGetEntityFromNetworkId( value.target )
		if not DoesEntityExist( target ) then return end

		local w = { flatbed = flatbed, target = target, offset = value.offset, owner = value.owner, mode = "stop" }
		self.active[flatbed] = w

		BuildRope( w )

		local isOwner = w.owner == myServerId
		if isOwner then OwnerControls( w ) end

		while self.active[flatbed] == w do
			if not DoesEntityExist( flatbed ) or not DoesEntityExist( target ) then
				if isOwner then self:Remove( flatbed ) end
				break
			end

			-- a corda segue o ponto do winch quando a rampa se mexe
			local anchor = self:GetAnchor( flatbed )
			if anchor and ( not w.anchor or #( anchor - w.anchor ) > 0.1 ) then
				BuildRope( w )
			end

			if isOwner and anchor then
				local hook = GetOffsetFromEntityInWorldCoords( target, w.offset.x, w.offset.y, w.offset.z )
				local dist = #( anchor - hook )

				if dist > cfg.detachDistance then
					self:Remove( flatbed )
					break
				end

				if w.mode == "pull" and dist > cfg.minLength then
					if GetEntitySpeed( target ) < cfg.maxVehicleSpeed and Function:RequestControl( target, 500 ) then
						local dir = ( anchor - hook ) / dist
						SetVehicleHandbrake( target, false )
						ApplyForceToEntity( target, 1, dir.x * cfg.force, dir.y * cfg.force, math.max( dir.z * cfg.force, 0.03 ), w.offset.x, w.offset.y, w.offset.z, 0, false, true, true, false, true )
					end
				elseif w.mode == "release" then
					if Function:RequestControl( target, 250 ) then
						SetVehicleHandbrake( target, false )
					end
				end
			end

			Wait( cfg.tick )
		end
	end )
end

AddStateBagChangeHandler( "flatbed:winch", nil, function ( bagName, _, value )
	local flatbed = GetEntityFromStateBagName( bagName )
	if flatbed == 0 or not DoesEntityExist( flatbed ) then return end

	Winch:Clear( flatbed )

	if value then
		Winch:Start( flatbed, value )
	end
end )

-- # ox_target # --

Winch.targetOptions = {
	{
		icon = "fa-solid fa-link",
		label = locale( "winch_take" ),
		canInteract = function ( entity, distance, coords )
			if Winch.carry or IsPedInAnyVehicle( PlayerPedId(), false ) then return false end
			if Entity( entity ).state["flatbed:winch"] or Entity( entity ).state["flatbed:moving"] then return false end

			local anchor = Winch:GetAnchor( entity )
			return anchor ~= nil and #( anchor - coords ) <= cfg.hookDistance
		end,
		onSelect = function ( data )
			local flatbed = data.entity
			if not DoesEntityExist( flatbed ) then return end

			CreateThread( function () Winch:StartCarry( flatbed ) end )
		end
	},
}

local winchModels = {}
for modelHash, config in pairs( Shared.Models ) do
	if config.winch then
		winchModels[#winchModels + 1] = modelHash
		Winch.targeted[modelHash] = true
	end
end

if #winchModels > 0 then
	exports.ox_target:addModel( winchModels, Winch.targetOptions )
end

exports.ox_target:addGlobalVehicle( {
	{
		icon = "fa-solid fa-anchor",
		label = locale( "winch_attach" ),
		canInteract = function ( entity )
			return Winch.carry ~= nil and entity ~= Winch.carry.flatbed
		end,
		onSelect = function ( data )
			CreateThread( function () Winch:AttachToVehicle( data.entity, data.coords ) end )
		end
	},
} )

AddEventHandler( "onResourceStop", function ( resourceName )
	if resourceName ~= GetCurrentResourceName() then return end

	Winch:StopCarry()

	for flatbed in pairs( Winch.active ) do
		Winch:Clear( flatbed )
	end
end )
