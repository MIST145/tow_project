-- Original file: server/update_check.lua
if FBConfigValid == false or not Config.UpdateCheck or Config.UpdateCheck.Enabled == false then
    return
end

CreateThread(function()
    local ok, result = pcall(function()
        return exports.ts_bridge:CheckForUpdates(Config.UpdateCheck)
    end)

    if not ok or not result then
        print('[ts_flatbed] Version check could not start. Check the CheckForUpdates export and ts_bridge configuration.')
    end
end)
