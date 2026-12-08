# 🕵️ RPX Robberies  
### By **RPX – RolePlay Xclusive**

A lightweight, optimized petty crime system for FiveM servers running **QB-Core or Qbox**.  
Built for performance, immersion, and easy configuration.

---

## 🌐 About RPX

**RPX (RolePlay Xclusive)** creates high-quality, optimized FiveM resources focused on immersive roleplay experiences.

- 🌍 Store: https://rpx.tebex.io/  
- 💬 Discord: https://discord.gg/tkbsscA7bP  

---

# 📦 Features

## 💰 Petty Crime Activities
- Parking Meter Theft
- Payphone Coin Theft
- Vending Machine Shake
- Pickpocketing (with NPC reactions)
- Smash & Grab (vehicle break-ins with bag system)
- Shoplifting Zones
- Parcel Theft (tip-based system)
- Grave Digging (with shovel requirement)

---

## 🎯 Target Support
- ox_target
- qb-target  
Auto-detects your installed target system.

---

## 🧰 Framework Support
- QB-Core
- Qbox  
Auto-detects framework on server start.

---

## 📊 XP & Level System
- Earn XP per activity
- Level-based payout multiplier
- Alert chance reduction per level
- Stored in player metadata (`petty_xp`)

---

## 🚓 Police Alerts
- Configurable alert chances
- Optional dispatch support
- Minimum police requirement
- Automatic blips (configurable duration)

---

## 🧍 NPC Contacts
- Parcel tip NPC
- Grave digging NPC
- Optional shovel purchase
- Can be integrated with ox_lib menu for clean interaction

---

# ⚙️ Requirements

- ox_lib (required)
- ox_target OR qb-target
- QB-Core OR Qbox
- ox_inventory / qb inventory (auto-detect)

---

# 📁 Installation

1. Drag the resource into your `resources` folder.
2. Add to `server.cfg`:

```cfg
ensure rpxrobberies

Make sure dependencies are started before this resource.
Configure config.lua to your liking.
Restart your server.

🔧 Configuration

All configuration is located inside:
config.lua

You can control:
Activity toggles
Cooldowns
Loot tables
Alert chances
XP rewards
NPC locations
Sell prices
Target models
Shoplifting zones
Everything is fully customizable.

💸 Loot System

Each activity supports:
Cash rewards (min/max + optional chance)
Item pools (weighted chance)
Multiple rolls per action

Example:
ParkingMeter = {
    cash = { min = 10, max = 60 },
}


🛠 Support

If you experience issues:

Check console for errors.
Make sure dependencies are started.
Confirm your framework detection is correct.

Join our Discord for help:

👉 https://discord.gg/tkbsscA7bP

📜 License
This resource is property of RPX – RolePlay Xclusive.
Do not redistribute, leak, or resell without permission.

❤️ Thank You

Thank you for supporting RPX.