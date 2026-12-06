Shared = {}

Shared.Framework = "standalone"

Shared.MovementSpeed = 0.0025
Shared.AnimationDelay = 70

-- Segurança server-side
Shared.MaxInteractDistance = 15.0 -- distância máxima jogador <-> flatbed
Shared.ActionCooldown = 500 -- ms entre ações por jogador

-- Bone usado quando o modelo não tem `bone` definido no config
Shared.DefaultBone = "misc_a"

-- Editor: comando registado com lib.addCommand (restricted = 'group.admin', ver server/editor.lua).
-- Quem pode usar o comando (ACE command.<nome>) também pode "guardar no servidor".
Shared.EditorCommand = "flatbededitor"
Shared.EditorStep = { fine = 0.0005, normal = 0.002, fast = 0.01 }
Shared.EditorDefaults = {
	closed = 0.04,
	opened = 0.26,
	size = { width = 1.5, length = 3.5, height = 2.0 },
	offsets = { x = 0.0, y = 1.35, z = 0.12 }
}

-- Sequência de passos (opcional por modelo MÓVEL), na ordem em que corre ao BAIXAR a rampa; ao subir corre ao contrário:
--   mode = "auto"  -> o target da rampa corre a sequência completa
--   mode = "menu"  -> o target abre um menu (ações individuais + "executar sequência completa")
--   sequence = {
--       { type = "door",  index = 5, time = 1200 },
--       { type = "extra", index = 2, show = true, time = 300 }, -- show = estado ao baixar (true mostra, false esconde)
--       { type = "ramp" },                                      -- se faltar, a rampa corre no fim
--   }
Shared.DefaultDoorTime = 1200 -- ms de espera depois de uma porta
Shared.DefaultExtraTime = 300 -- ms de espera depois de um extra

-- Guincho (winch): ponto no flatbed (`winch` no modelo) -> pegar gancho -> prender a outro veículo -> puxar
Shared.Winch = {
	hookDistance = 1.6,        -- distância ao ponto do winch para o ox_target aparecer
	maxRopeDistance = 25.0,    -- distância máxima enquanto se carrega o gancho / ao prender
	controlDistance = 15.0,    -- distância máxima para controlar o winch
	detachDistance = 35.0,     -- acima disto o winch solta-se sozinho
	minLength = 2.2,           -- deixa de puxar quando o gancho chega a esta distância do ponto
	force = 1.5,
	tick = 85,
	maxVehicleSpeed = 2.0,     -- só aplica força abaixo desta velocidade (m/s)
	ropeType = 3,
	ropeLength = 25.0,         -- comprimento visual da corda (igual ao rtv: fixo)
	keys = { pull = 38, release = 44, stop = 73, remove = 177 }, -- E, Q, X, BACKSPACE
}

Shared.Ramp = { model = "imp_prop_flatbed_ramp", renderDistance = 100.0 }
Shared.EditorRampStep = {
	pos = { fine = 0.002, normal = 0.01, fast = 0.05 },
	rot = { fine = 0.1, normal = 0.5, fast = 2.0 }
}

Shared.EditorPersist = true
Shared.EditorFile = "data/models.json"

Shared.Feedback = {
	progress = {
		enabled = true,
		type = "bar",
		position = "bottom",
		canCancel = true,
		bed = true,
		durations = { attach = 3000, detach = 2500, hook = 2500, winchAttach = 2500, ramp = 2000 }
	},
	sounds = {
		enabled = true,
		distance = 25.0,
		beepInterval = 700,
		bedStart = { name = "SELECT", set = "HUD_FRONTEND_DEFAULT_SOUNDSET" },
		bedBeep = { name = "NAV_UP_DOWN", set = "HUD_FRONTEND_DEFAULT_SOUNDSET" },
		bedEnd = { name = "CONFIRM_BEEP", set = "HUD_MINI_GAME_SOUNDSET" },
		attach = { name = "CONFIRM_BEEP", set = "HUD_MINI_GAME_SOUNDSET" },
		detach = { name = "BACK", set = "HUD_FRONTEND_DEFAULT_SOUNDSET" },
		winchHook = { name = "SELECT", set = "HUD_FRONTEND_DEFAULT_SOUNDSET" },
		winchAttach = { name = "CONFIRM_BEEP", set = "HUD_MINI_GAME_SOUNDSET" },
		winchRelease = { name = "BACK", set = "HUD_FRONTEND_DEFAULT_SOUNDSET" }
	}
}

-- Todos os modelos aqui listados ganham automaticamente o ox_target.
-- `bone` é opcional (ex: bone = "misc_z"); sem ele usa Shared.DefaultBone.
-- `winch` é opcional ({ x, y, z } no espaço do bone, definido no editor); nos modelos fixos sem bone usa o espaço local da raiz do veículo.
-- `mode` e `sequence` são opcionais (ver acima).
Shared.Models = {
	[`flatbed3`] = {
		closedCoords = 0.04,
		openedCoords = 0.26,

		size = { width = 1.5, length = 3.5, height = 2.0 },
		offsets = { x = 0.0, y = 1.35, z = 0.12 }
	},
	[`flatbedm2`] = {
		closedCoords = 0.04,
		openedCoords = 0.26,

		size = { width = 1.5, length = 3.5, height = 2.0 },
		offsets = { x = 0.0, y = 1.35, z = 0.12 }
	},
	[`112towmfd3`] = {
		bone = "misc_z",
		closedCoords = 0.032,
		openedCoords = 0.235,

		size = { width = 1.5, length = 3.5, height = 2.0 },
		offsets = { x = 0.0, y = 0.21, z = -0.03 }
	},
	[`ct660tow`] = {
		closedCoords = 0.04,
		openedCoords = 0.225,

		size = { width = 1.5, length = 3.5, height = 2.0 },
		offsets = { x = 0.0, y = 1.35, z = 0.12 }
	},
	[`20ramrbc`] = {
		bone = "misc_z",
		closedCoords = 0.016,
		openedCoords = 0.334,

		size = { width = 1.5, length = 3.5, height = 2.0 },
		offsets = { x = 0.0, y = 0.73, z = 0.10 }
	},
	[`f550rbc`] = {
		bone = "misc_z",
		closedCoords = 0.006,
		openedCoords = 0.346,

		size = { width = 1.5, length = 3.5, height = 2.0 },
		offsets = { x = 0.0, y = 0.46, z = 0.09 }
	},
	[`337flatbed`] = {
		closedCoords = 0.022,
		openedCoords = 0.230,

		size = { width = 1.5, length = 3.5, height = 2.0 },
		offsets = { x = 0.0, y = 0.92, z = 0.24 }
	},
	[`gtow`] = {
		closedCoords = 0.018,
		openedCoords = 0.224,

		size = { width = 1.5, length = 3.5, height = 2.0 },
		offsets = { x = -0.0, y = 0.14, z = 0.13 }
	},
	[`scaniatow`] = {
		closedCoords = 0.028,
		openedCoords = 0.263,

		size = { width = 1.5, length = 3.5, height = 2.0 },
		offsets = { x = 0.0, y = 1.28, z = 0.13 }
	},
	[`muler`] = {
		closedCoords = 0.040,
		openedCoords = 0.226,

		size = { width = 1.5, length = 3.5, height = 2.0 },
		offsets = { x = -0.0, y = 1.82, z = 0.13 }
	},
	[`ram_flatbed`] = {
		type = "fixed",
		bone = "bodyshell",
		rampModel = "imp_prop_flatbed_ramp",
		ramp = { x = 0.000, y = -7.958, z = -1.196, pitch = 4.70, roll = 0.30, yaw = 180.00 },

		size = { width = 1.5, length = 3.5, height = 2.0 },
		offsets = { x = -0.01, y = -1.79, z = 0.34 }
	},
	[`f550roll`] = {
		winch = { x = 0.03, y = 3.45, z = 0.27 },
		closedCoords = 0.031,
		openedCoords = 0.209,

		size = { width = 1.5, length = 3.5, height = 2.0 },
		offsets = { x = 0.01, y = 1.07, z = 0.13 }
	},
	-- [`flatbed3`] = {
	-- 	closedCoords = 0.04,
	-- 	openedCoords = 0.26,

	-- 	size = { width = 1.5, length = 3.5, height = 2.0 },
	-- 	offsets = { x = 0.0, y = 1.35, z = 0.12 }
	-- },
	-- [`flatbedm2`] = {
	-- 	closedCoords = 0.04,
	-- 	openedCoords = 0.26,

	-- 	size = { width = 1.5, length = 3.5, height = 2.0 },
	-- 	offsets = { x = 0.0, y = 1.35, z = 0.12 }
	-- },
	-- [`112towmfd3`] = {
	-- 	closedCoords = 0.04,
	-- 	openedCoords = 0.225,

	-- 	size = { width = 1.5, length = 3.5, height = 2.0 },
	-- 	offsets = { x = 0.0, y = 1.35, z = 0.12 }
	-- },
	-- [`ct660tow`] = {
	-- 	closedCoords = 0.04,
	-- 	openedCoords = 0.225,

	-- 	size = { width = 1.5, length = 3.5, height = 2.0 },
	-- 	offsets = { x = 0.0, y = 1.35, z = 0.12 }
	-- },
}

---@param model number
---@return string
function Shared.GetBoneName( model )
	local config = Shared.Models[model]
	return config and config.bone or Shared.DefaultBone
end

---@param name string
---@param entry table
---@return number hash
---@return boolean existed
function Shared.ApplyModel( name, entry )
	local hash = joaat( name )
	local base = Shared.Models[hash]
	local merged = {}

	if base then
		for key, value in pairs( base ) do
			merged[key] = value
		end
	end

	for key, value in pairs( entry ) do
		merged[key] = value
	end

	Shared.Models[hash] = merged

	return hash, base ~= nil
end

-- Avança um passo em direção ao alvo sem nunca ultrapassar (evita loop infinito com valores arbitrários)
---@param current number
---@param target number
---@return number
function Shared.StepToward( current, target )
	if current < target then
		return math.min( current + Shared.MovementSpeed, target )
	end

	return math.max( current - Shared.MovementSpeed, target )
end

-- Conversão entre o mundo e o espaço do bone (o mesmo espaço do AttachEntityToEntity).
-- Rotação do GTA = ordem ZXY (R = Rz·Rx·Ry). Só devem ser chamadas no cliente.
---@param entity number
---@param boneIndex number
---@param worldPos { x: number, y: number, z: number }
---@return number x, number y, number z
function Shared.WorldToBone( entity, boneIndex, worldPos )
	local bonePos = GetWorldPositionOfEntityBone( entity, boneIndex )
	local rot = GetEntityBoneRotation( entity, boneIndex )
	local x, y, z = worldPos.x - bonePos.x, worldPos.y - bonePos.y, worldPos.z - bonePos.z

	local a = -math.rad( rot.z )
	x, y = x * math.cos( a ) - y * math.sin( a ), x * math.sin( a ) + y * math.cos( a )

	a = -math.rad( rot.x )
	y, z = y * math.cos( a ) - z * math.sin( a ), y * math.sin( a ) + z * math.cos( a )

	a = -math.rad( rot.y )
	x, z = x * math.cos( a ) + z * math.sin( a ), -x * math.sin( a ) + z * math.cos( a )

	return x, y, z
end

---@param entity number
---@param boneIndex number
---@param offset { x: number, y: number, z: number }
---@return number x, number y, number z
function Shared.BoneToWorld( entity, boneIndex, offset )
	local bonePos = GetWorldPositionOfEntityBone( entity, boneIndex )
	local rot = GetEntityBoneRotation( entity, boneIndex )
	local x, y, z = offset.x, offset.y, offset.z

	local a = math.rad( rot.y )
	x, z = x * math.cos( a ) + z * math.sin( a ), -x * math.sin( a ) + z * math.cos( a )

	a = math.rad( rot.x )
	y, z = y * math.cos( a ) - z * math.sin( a ), y * math.sin( a ) + z * math.cos( a )

	a = math.rad( rot.z )
	x, y = x * math.cos( a ) - y * math.sin( a ), x * math.sin( a ) + y * math.cos( a )

	return bonePos.x + x, bonePos.y + y, bonePos.z + z
end

---@param step { type: string, index?: number }
---@return string
function Shared.StepKey( step )
	return step.type .. ":" .. tostring( step.index )
end

---@param list table
---@return table
function Shared.Reversed( list )
	local result = {}
	for i = #list, 1, -1 do
		result[#result + 1] = list[i]
	end
	return result
end

-- Sequência normalizada: contém sempre um passo `ramp` (no fim se não estiver definido)
---@param config table
---@return table[]
function Shared.GetSequence( config )
	local sequence = config.sequence

	-- Modelos fixos podem ser totalmente modulares e não precisam de rampa.
	if config.type == "fixed" then
		return sequence or {}
	end

	if not sequence then
		return { { type = "ramp" } }
	end

	for _, step in ipairs( sequence ) do
		if step.type == "ramp" then
			return sequence
		end
	end

	local result = {}
	for i, step in ipairs( sequence ) do result[i] = step end
	result[#result + 1] = { type = "ramp" }
	return result
end

---@param config table
---@return "auto"|"menu"
function Shared.GetMode( config )
	if config.mode == "menu" or config.type == "fixed" then
		return "menu"
	end

	return "auto"
end
