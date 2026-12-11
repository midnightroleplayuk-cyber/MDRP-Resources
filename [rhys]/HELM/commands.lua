-- Sends every slash command a player types in chat to Helm's activity log.
-- Add one line to your chat resource's fxmanifest.lua (resources/[cfx]/chat or your custom chat):
--     client_script '@helm/commands.lua'
if HelmCommands then return end
HelmCommands = true

local native = ExecuteCommand
ExecuteCommand = function(command, ...)
    if type(command) == 'string' and command ~= '' then
        TriggerServerEvent('helm:log:command', command:sub(1, 400))
    end
    return native(command, ...)
end
