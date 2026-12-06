--[[
    Unix-Winch — server/main.lua
    Versão ESX-Legacy (sem unix_lib)
    Framework: ESX-Legacy via exports['es_extended']:getSharedObject()
    Removido: UnixLib.Core.GetFramework() e toda lógica multi-framework
    Adicionado: ESX.RegisterServerCallback para verificação segura de item
--]]

local ESX = exports['es_extended']:getSharedObject()

-- ─── callback: verificação de item (lado seguro — servidor decide) ─────────────
--  O cliente nunca decide se tem o item; pede ao servidor e aguarda resposta.
ESX.RegisterServerCallback('unix_winch:hasItem', function(source, cb, itemName)
    if not itemName or type(itemName) ~= 'string' then
        return cb(false)
    end

    local xPlayer = ESX.GetPlayerFromId(source)
    if not xPlayer then
        return cb(false)
    end

    local item = xPlayer.getInventoryItem(itemName)
    cb(item ~= nil and item.count > 0)
end)

-- ─── evento: veículo rebocado ──────────────────────────────────────────────────
RegisterNetEvent('unix_winch:vehicleTowed', function(plate)
    local source = source -- capturar source da closure antes de qualquer yield

    -- validação de input
    if type(plate) ~= 'string' or #plate == 0 or #plate > 8 then return end
    if not source or type(source) ~= 'number' or source == 0 then return end

    local xPlayer = ESX.GetPlayerFromId(source)
    local name    = xPlayer and xPlayer.getName() or 'unknown'

    if Config.Debug then
        print(('[Unix-Winch] Towed: %s by %s (name: %s)'):format(plate, source, name))
    end

    -- event hook para outros resources (ex.: logs, economia, missões)
    TriggerEvent('unix_winch:vehicleTowed:complete', source, name, plate)
end)

-- ─── export utilitário ────────────────────────────────────────────────────────
exports('IsVehicleOwned', function() return false end)

if Config.Debug then print('[Unix-Winch] Server initialized (ESX-Legacy mode)') end
