Config = Config or {}

Config.Webhook = {
  enabled        = false,                       -- turn all webhook logs on/off
  url            = "https://discordapp.com/api/webhooks/PLACE_WEBHOOK_HERE",
  username       = "RPX Store Robbery",
  avatar         = "",                         -- optional: image url for bot avatar
  color          = 16753920,                   -- default embed color (orange); decimal RGB
  mentionRoleId  = nil,                        -- e.g. "123456789012345678" to ping @role on critical events, or nil
  logSafeCodes   = false,                      -- if true, webhook will include the actual safe password
  logWrongCodes  = true,                       -- log wrong/failed safe code attempts
}
