# Vinewood MDT Mobile 2.1.1: the full MDT in any web browser

Officers can use the **real Vinewood MDT** (every page the tablet has) from any browser on a PC,
tablet or phone. It's handy on a second monitor or while streaming.

It uses the same permissions, audit trail and webhooks as the in-game tablet. The page comes from
your server, so when you update the MDT, browsers update too.

Needs **vinewood-mdt 2.21.0 or newer**.

## Install

1. Drop `vinewood_mdt_mobile` into your resources.
2. In `server.cfg`, put `ensure vinewood_mdt_mobile` **after** `ensure vinewood-mdt`.
3. Restart. The table it needs is created automatically.

## Opening it

Officers open:

```
https://<your-cfx-address>/vinewood_mdt_mobile/
```

- `<your-cfx-address>` is your `something-abc123.users.cfx.re` address. Open
  `https://cfx.re/join/<your join code>` in a browser and it redirects there.
- To test on your own network, `http://<server-ip>:30120/vinewood_mdt_mobile/` works too.
- Turn it off with `Config.Website = false`.

**On a phone:** open the address in Chrome or Safari and use *Add to Home screen*. It then opens
full screen like an app.

**For streaming:** in Chrome or Edge use the ⋮ menu, then *Cast, save and share*, then *Install page as app*.
The MDT opens in its own window with no address bar, so your server address isn't on screen, and you
can capture it in OBS with a Window Capture. The ⚙/× button in the MDT has a **Streamer mode** that
hides the server address in the settings panel.

## Signing in (safe on stream)

1. Open the page. It shows a command like **`/mdtlink 482913`**.
2. In the city, on duty, type that command in chat.
3. The page signs in by itself within a couple of seconds.

The code is useless to anyone watching: it only signs in the browser that showed it, and only when
typed in game by a character with MDT access. Codes last 3 minutes and work once.

| Command | What it does |
|---|---|
| `/mdtlink 123456` | Signs in the browser showing that code |
| `/mdtunlink` | Signs out every phone and browser on your character |
| `mdtmobile_revoke <citizenid>` | Console: sign out a character's devices |

Up to 3 devices per character (`Config.Pairing.maxDevices`); signing in a 4th signs out the oldest.

## What works where

Everything in the MDT works in the browser. Things that need the officer's game (vehicle model names,
street names, "use my location", waypoints, attaching to dispatch calls) go through their game, so
they must be in the city.

**In game only:** taking custody photos and opening evidence bags, because they need the officer at the scene.
Viewing photos and evidence works normally.

The layout adapts to the screen: full layout on a PC, a slimmer side menu on tablets and landscape
phones, and a slide-out menu (☰) on phones and narrow windows.

## Notes

- Use the HTTPS `users.cfx.re` address on live servers so sign-ins aren't sent in plain text.
- A force crest set as a `nui://vinewood-mdt/...` path is shown in the browser automatically.
- The first visit downloads the MDT interface (about 300 KB); after that it's cached until the MDT version changes.
