# Sky Jobs Base — Installation

Required: current `sky_base`, your configured framework, SQL/inventory and selected integrations. Copy the complete `sky_jobs_base` folder containing `fxmanifest.lua` into `resources/`; keep its name and supplied UI.

Before the Sky starts in `server.cfg`:

```cfg
add_ace resource.sky_base command.add_ace allow
add_filesystem_permission sky_base write sky_jobs_base

ensure sky_base
ensure sky_jobs_base
```

1. Start the framework/providers before Base. Fully restart after permission changes and reconnect.
2. Leave `Config.AutoExecuteQuery = true` for automatic schema setup/upgrades. Apply the current included `import.sql` manually only if you disable it.
3. Register shared items for enabled features and copy `config/inventory` icons. Document workflows need individual item metadata.
4. Assign your administrator group, open `/jobconfig`, and review shared duty, billing, media and payroll. Grant each real leadership grade with `/setboss <job> <topGrade>`. Keep one payroll owner to avoid duplicate salaries.
5. Install/configure each job resource using its own INSTALL.md. Check normal employee access separately from administrator access.

Back up SQL/configuration before updates. Keep saved job settings, permissions and player data. Whitelist installed Sky resources in your anticheat's resource protection.

## Supply shop payments

If a parts order stays at **Being checked**, run `sky_supply_order <order-reference>` in the server console to see its payment method, amount and status. Check the transaction history in the banking system used for that order.

- For `paying`, run `sky_supply_order <order-reference> not_charged` once you confirm there was no debit. If you confirm that the debit was refunded, use `refunded` instead.
- For `refund_pending`, use `sky_supply_order <order-reference> refunded` once the refund appears in the transaction history.
- For `paid`, contact support with the order reference and server log so the parts purchase can be checked.

Closing an order records it as failed and releases the buyer's checkout. Any refund must already be recorded by the banking system.

- [Jobs Base setup](https://www.sky-systems.net/docs/base/jobs-base/introduction)
- [Shared installation](https://www.sky-systems.net/docs/installation)
- [Inventory items](https://www.sky-systems.net/docs/base/jobs-base/inventory-items)
- [Media providers](https://www.sky-systems.net/docs/base/jobs-base/media-providers)
- [Support](https://discord.gg/sky-systems)
