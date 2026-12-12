# Sky Base — Installation

Install this library before products whose guide requires it.

1. Copy the complete `sky_base` folder containing `fxmanifest.lua` into `resources/`. Keep its name.
2. In `config/config.lua`, select the framework, SQL, inventory and integrations actually installed on the server. Automatic detection still requires those providers to exist and start first.
3. Connect SQL to the correct database. Start the framework/providers, then `ensure sky_base`.
4. Put `add_ace resource.sky_base command.add_ace allow` before `ensure sky_base` in `server.cfg`. Add the product-specific filesystem permissions listed in the shared guide where required.
5. Fully restart after permission changes. Resolve provider/database errors in the console before starting dependent products. Whitelist installed Sky resources in your anticheat's resource protection.

Use the Cfx.re Portal account that owns the escrowed products/dependencies. Before updates, back up SQL/configuration and merge settings into the new files. Job products also require Jobs Base; standalone products list their own dependencies.

- [Shared installation, permissions and integrations](https://www.sky-systems.net/docs/installation)
- [Support](https://discord.gg/sky-systems) — include versions, framework, inventory and the exact error.
