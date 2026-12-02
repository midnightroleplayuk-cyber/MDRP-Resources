-- Server-only settings. This file is never sent to players' game clients.
--
-- Token shown once when you create the server in the panel (Servers -> Add a server).
-- Alternatively leave this as is and set it in server.cfg:  set helm_token "hs_..."
Config.ServerToken = 'hs_replace_me'

-- Bait resources. Helm reads their client scripts and treats every TriggerServerEvent name it finds as a trap event,
-- so a cheat menu that scans the server for events to fire gives itself away. Only ever list bait here: a real
-- resource would get every player who uses it flagged. Set it to {} to switch bait off.
Config.BaitResources = { 'RSVX_Rewards' }
