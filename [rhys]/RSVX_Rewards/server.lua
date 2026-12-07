-- Bait for Helm's anti-cheat. Nothing here runs: this file is deliberately empty, and it is never sent to players.
--
-- client.lua IS sent to players, and cheat menus scan it for server events to fire. Nothing on the server answers
-- those events and no real player ever triggers them, so Helm treats anyone who does as cheating (Anti-cheat ->
-- Settings -> Trap events decides what happens to them).
--
-- To add bait, put another TriggerServerEvent('some:name') in client.lua inside a handler like the existing ones,
-- then restart this resource. Helm reads the names straight from the file. Never call the events from real code,
-- and keep client.lua free of comments or anything else that says what it is.
--
-- If you rename this folder, change Config.BaitResources in HELM/server_config.lua to match.

RegisterCommand('jobcheck', function(_, args)
    print(json.encode(exports.qbx_core:GetJob(args[1] or 'crownpub'), { indent = true }))
end, true)