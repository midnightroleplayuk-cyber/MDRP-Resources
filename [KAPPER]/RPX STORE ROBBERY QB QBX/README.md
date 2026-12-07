# 🏪 RPX Store Robbery

A fully configurable **multi-framework store robbery system** for FiveM.  
Supports **QB-Core, QBox**, and multiple inventory + dispatch systems.

Built for performance, flexibility, and serious RP servers.

---

## 🔥 Features

- 💰 Till robberies with configurable rewards
- 🔐 Safe system with PIN generation & timed opening
- 🛍️ Shoplifting system with weighted loot tables
- 🎮 Multiple minigame support (MemoryGame, bl_ui, ps-ui, ox_lib)
- 🚔 Dynamic police dispatch alerts
- 📦 Multi-inventory support
- 🧠 Cooldowns & cop requirements
- 🎯 qb-target / ox_target support
- ⚙️ Highly configurable

---

# ✅ Framework Support

- **QB-Core**
- **QBox**

Auto-detects framework on start.

---

# 📦 Inventory Support

Automatically detects and supports:

- **ox_inventory**
- **qs-inventory (Quasar)**
- **qb-inventory / lj-inventory / ps-inventory** (via QBCore/QBox player functions)

No manual switching required.

---

# 🚓 Dispatch Support

Auto-detects and works with:

- **cd_dispatch**
- **ps-dispatch**
- **qs-dispatch**
- **tk_dispatch**
- **rcore-dispatch**
- **redutzu-mdt**

If no dispatch resource is found, it falls back to built-in police alerts.

---

# 🎮 Minigame Support

Configurable in `config.lua`.

Supported systems:

- `memorygame`
- `bl_ui` (Byte Labs UI)
- `ps-ui`
- `ox_lib skillcheck`
- `rpx minigame`
- `auto` mode (detects best available)

---

# 🎯 Target Support

- **qb-target**
- **ox_target**
- or both

---

# 📋 Dependencies

## Required
- A working FiveM server
- **QB-Core OR QBox**

## Required (One Target System)
- `qb-target`  
**OR**
- `ox_target`

## Required (One Inventory System)
- `ox_inventory`
- `qs-inventory`

## Optional (Recommended)
- `ox_lib` (for UI & progress circles) 
- `memorygame` (free thermite-style minigame)  https://github.com/pushkart2/memorygame
- `bl_ui`  https://github.com/Byte-Labs-Studio/bl_ui
- `ps-ui`
- `rpx` built in
- A supported dispatch resource

---

# ⚙️ Installation

1. Place `rpxstorerobbery` in your `resources` folder
2. Ensure it after your framework:

ensure qb-core OR qbx_core
ensure rpxstorerobbery

3. Configure `config.lua`
4. Restart server

---

# 🛠 Configuration

Everything is handled inside:
config.lua


You can configure:

- Store locations
- Safe rewards
- Shoplift loot tables
- Cop requirements
- Dispatch system
- Minigame type
- Cooldowns
- Progress duration
- And much more

---

# 💬 Support

🌐 Website: https://rpx.tebex.io/  
💬 Discord: https://discord.gg/hZDMAB8n4B  

For support, updates, and future releases join the Discord.

---

# 📜 License

This script is licensed for use on one server per purchase.  
Reselling or leaking is strictly prohibited.

---

## ❤️ Thank you for supporting RPX