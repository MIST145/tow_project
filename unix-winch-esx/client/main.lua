--[[
    Unix-Winch — client/main.lua
    Versão ESX-Legacy (sem unix_lib)
    Notificações: lib.notify (ox_lib)
    Item check:   ESX.HasItem via callback ESX
    Inicialização: aguarda esx:playerLoaded em vez de pooling sobre UnixLib
--]]

local UnixWinch = {}
UnixWinch.__index = UnixWinch

local Winch, Physics, UI

-- ─── ESX shared object ────────────────────────────────────────────────────────
local ESX = exports['es_extended']:getSharedObject()

-- ─── helpers de notificação (substitutos de UnixLib.Notifications) ───────────
local function notifyError(msg)
    lib.notify({ description = msg, type = 'error', duration = 4000 })
end

local function notifySuccess(msg)
    lib.notify({ description = msg, type = 'success', duration = 4000 })
end

local function notifyWarning(msg)
    lib.notify({ description = msg, type = 'warning', duration = 4000 })
end

local function notifyInfo(msg)
    lib.notify({ description = msg, type = 'inform', duration = 4000 })
end

-- ─── verificação de item via ESX ──────────────────────────────────────────────
-- Usa HasItem server-side para evitar exploits (o cliente nunca decide sozinho)
local function hasRequiredItem(cb)
    if not Config.Item.Required then
        return cb(true)
    end
    ESX.TriggerServerCallback('unix_winch:hasItem', function(hasIt)
        cb(hasIt)
    end, Config.Item.Required)
end

-- ─── init ─────────────────────────────────────────────────────────────────────
function UnixWinch:Init()
    self.deployed     = false
    self.hookedVehicle = nil
    self.winchEntity  = nil
    self.ropeEntity   = nil
    self.isLifting    = false
    self.liftHeight   = 0.0

    Winch   = require('client.winch')
    Physics = require('client.physics')
    UI      = require('client.ui')

    Winch:Init(self)
    Physics:Init(self)
    Physics:SetWinchModule(Winch)
    UI:Init(self)

    self:RegisterExports()
    self:RegisterEvents()

    if Config.Debug then
        print('[Unix-Winch] Initialized (ESX-Legacy mode, ox_lib notifications)')
    end
end

-- ─── exports ──────────────────────────────────────────────────────────────────
function UnixWinch:RegisterExports()
    exports('HasWinch',        function()         return self.deployed end)
    exports('IsVehicleHooked', function(vehicle)  return self.hookedVehicle == vehicle end)
    exports('GetHookedVehicle',function()         return self.hookedVehicle end)
    exports('DeployWinch',     function()         self:Deploy() end)
    exports('UnhookVehicle',   function()         self:Release() end)
end

-- ─── events ───────────────────────────────────────────────────────────────────
function UnixWinch:RegisterEvents()
    RegisterNetEvent('unix_winch:deploy',  function() self:Deploy() end)
    RegisterNetEvent('unix_winch:retract', function() self:Retract() end)

    RegisterNetEvent('unix_winch:hook', function(vehicleNetId)
        if type(vehicleNetId) ~= 'number' then return end
        local vehicle = NetworkGetEntityFromNetworkId(vehicleNetId)
        if vehicle and DoesEntityExist(vehicle) then
            self:HookVehicle(vehicle)
        end
    end)

    RegisterNetEvent('unix_winch:release', function() self:Release() end)
end

-- ─── deploy ───────────────────────────────────────────────────────────────────
function UnixWinch:Deploy()
    if self.deployed then return end

    -- verificação de item é assíncrona; a execução continua via callback
    hasRequiredItem(function(hasIt)
        if not hasIt then
            notifyError(lib.locale('missing_winch_kit'))
            return
        end

        self.deployed    = true
        self.winchEntity = Winch:Create()

        if Config.UI.ShowRangeIndicator then
            UI:ShowRangeIndicator(true)
        end

        TriggerEvent('unix_winch:deployed')
        notifySuccess(lib.locale('winch_deployed'))

        if Config.Debug then print('[Unix-Winch] Deployed') end
    end)
end

-- ─── retract ──────────────────────────────────────────────────────────────────
function UnixWinch:Retract()
    if not self.deployed then return end

    if self.hookedVehicle then
        self:Release()
    end

    if self.winchEntity then
        Winch:Delete(self.winchEntity)
        self.winchEntity = nil
    end

    self.deployed = false

    if Config.UI.ShowRangeIndicator then
        UI:ShowRangeIndicator(false)
    end

    TriggerEvent('unix_winch:retracted')
    notifyInfo(lib.locale('winch_retracted'))

    if Config.Debug then print('[Unix-Winch] Retracted') end
end

-- ─── hook vehicle ─────────────────────────────────────────────────────────────
function UnixWinch:HookVehicle(vehicle)
    if not self.deployed then return end

    if not vehicle or not DoesEntityExist(vehicle) then
        notifyError(lib.locale('no_vehicle_found'))
        return
    end

    if self.hookedVehicle then
        notifyWarning(lib.locale('already_hooked'))
        return
    end

    local playerPos  = GetEntityCoords(cache.ped)
    local vehiclePos = GetEntityCoords(vehicle)
    local distance   = #(playerPos - vehiclePos)

    if distance > Config.Winch.MaxReach then
        notifyWarning(lib.locale('vehicle_too_far'))
        return
    end

    local modelName = GetDisplayNameFromVehicleModel(GetEntityModel(vehicle))

    if Config.Vehicle.AllowedVehicles and not Config.Vehicle.AllowedVehicles[modelName] then
        notifyError(lib.locale('cannot_hook_vehicle'))
        return
    end

    for _, blacklisted in ipairs(Config.Vehicle.BlacklistedVehicles) do
        if modelName == blacklisted then
            notifyError(lib.locale('cannot_hook_vehicle'))
            return
        end
    end

    if Winch:StartHookSequence(vehicle) then
        self.hookedVehicle = vehicle
        self.isLifting     = true
        self.liftHeight    = 0.0
        self.ropeEntity    = Winch:CreateRope(self.winchEntity, vehicle)

        Physics:AttachVehicle(vehicle)
        TriggerEvent('unix_winch:hooked', vehicle)
        notifySuccess(lib.locale('vehicle_hooked'))

        if Config.Debug then print('[Unix-Winch] Vehicle hooked') end
    end
end

-- ─── release ──────────────────────────────────────────────────────────────────
function UnixWinch:Release()
    if not self.hookedVehicle then return end

    local vehicle = self.hookedVehicle

    Physics:DetachVehicle(vehicle)

    if self.ropeEntity then
        Winch:DeleteRope(self.ropeEntity)
        self.ropeEntity = nil
    end

    self.hookedVehicle = nil
    self.isLifting     = false
    self.liftHeight    = 0.0

    TriggerEvent('unix_winch:released', vehicle)
    notifyInfo(lib.locale('vehicle_released'))

    if Config.Debug then print('[Unix-Winch] Vehicle released') end
end

-- ─── tick ─────────────────────────────────────────────────────────────────────
function UnixWinch:Tick()
    if not self.deployed then return end

    Winch:Tick()
    UI:Tick()

    if self.hookedVehicle then
        Physics:Tick()
    end
end

-- ─── bootstrap: aguarda esx:playerLoaded em vez de pooling sobre UnixLib ──────
local isReady = false

AddEventHandler('esx:playerLoaded', function()
    if isReady then return end
    isReady = true

    UnixWinch:Init()

    CreateThread(function()
        while true do
            Wait(Config.Winch.TickInterval)
            UnixWinch:Tick()
        end
    end)
end)

-- Caso o resource seja iniciado depois do jogador já estar carregado
CreateThread(function()
    Wait(1000) -- dá tempo ao ESX de injetar o shared object
    if not isReady then
        local playerData = ESX.GetPlayerData()
        if playerData and playerData.loaded then
            TriggerEvent('esx:playerLoaded', playerData)
        end
    end
end)

return UnixWinch
