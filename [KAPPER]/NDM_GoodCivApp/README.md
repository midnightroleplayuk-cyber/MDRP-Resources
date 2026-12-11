# NDM_GoodCivApp

A GoodCiv app for Apex Phone. It doesn't run calls itself: GoodCiv still owns every incident, and the app reads and acts on calls through GoodCiv's exports.

## What it does

- **Respond tab:** a duty toggle (same rules as `/goodciv`, so players must be certified), nearby emergencies with Accept, Decline and Waypoint, and the player's current call showing the next step (Assess, Treat, Transport, Handover) plus a Stand down button. While a call is active, a live activity shows in the Dynamic Island.
- **Notifications:** players get a phone notification when they're alerted to an emergency, and another when a patient they helped pulls through. Each player can turn either off in the app's Settings.
- **Impact tab:** lives saved, server rank, hospital handovers, assists, calls answered, alerts received, CPR given, tourniquets, defib shocks and defib saves. It also registers a "Lives saved" home-screen widget.
- **Leaderboard tab:** most lives saved this month and all time.
- **Defibs tab:** the nearest NDM_PublicDefib cabinets, whether each is available, in use or needs restocking, and a waypoint to each.

### What counts as a save

| Outcome | Counts as |
|---|---|
| Patient handed over at hospital | save + handover |
| Responder's own CPR or rousing brought the patient round | save |
| Successful public defib shock | save + defib save (`Config.Stats.AedCountsAsSave`) |
| Responder treated the patient, then someone else revived them | assist |

A responder only gets credit if they actually treated the patient, and never if they were the person who downed them. The same responder and patient pair can only score once every `Config.Stats.PairCooldown` seconds (30 minutes by default).

## Install

1. Make sure `oxmysql`, `apex_phone`, `NDM_GoodCiv` and (optionally) `NDM_PublicDefib` are started.
2. Add `ensure NDM_GoodCivApp` to `server.cfg` **after** `apex_phone` and `NDM_GoodCiv`.
3. Start the server. The stats tables `ndm_goodciv_stats` and `ndm_goodciv_log` are created automatically.

The app needs the hooks that were added to NDM_GoodCiv (`server/api.lua` and the `ndm_goodciv:server:*` events) and to NDM_PublicDefib (the `NDM_PublicDefib:server:shock` event). Restart those resources too after updating.

## Config

Everything is in `config.lua`: app name and icon, phone category, notification defaults, the anti-farm cooldown, leaderboard size and name style (`short` / `full` / `hidden`), and the defibs tab.

## Notes

- The page doesn't use `ApexPhone.call` / `RegisterAppRPC`: apex_phone only accepts real Lua functions there, and a function sent from another resource always arrives as a function reference, so every handler gets refused ("third argument must be a function"). Instead the page POSTs to this resource's NUI callback (`client/main.lua`), which relays to the server with `ndm_goodcivapp:server:call` (rate limited per player). Pushes, badges, notifications and storage still go through apex_phone.
- Widgets can only be registered from the app page (Apex Phone has no Lua export for them), so the home-screen widget updates when the player opens the app.
- The on-screen GoodCiv alert card (Page Up / Page Down) still works as before. The phone is an extra way to respond.
