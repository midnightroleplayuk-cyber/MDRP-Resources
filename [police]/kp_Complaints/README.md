# KP Complaints

A configurable FiveM resource for separate Police, Ambulance and Fire service complaint forms. It uses ox_lib callbacks, ox_target interaction points and oxmysql storage. Department permissions are checked on the server for every records request; records are queried using the authorised department.

## Requirements

- One supported framework: QB-Core, Qbox or ESX
- ox_lib
- ox_target
- oxmysql

## Installation

1. Copy this resource folder into your server's resources directory.
2. Import [`sql/install.sql`](sql/install.sql) once into the server database. It creates the complaints and staff-note tables; no other SQL files are needed for a fresh installation.
3. Configure `Config.Framework`, department job names/minimum grades, forms, and tablet styles in `config.lua`.
4. Add at least one `vector3(x, y, z)` entry under `Config.Target.zones` for each department desk you want to enable. A department without a configured desk cannot be opened.
5. Ensure the dependencies start before this resource:

   ```cfg
   ensure oxmysql
   ensure ox_lib
   ensure ox_target
   ensure kp_complaints
   ```

Players open a form only by using ox_target at a configured department desk; there is no `/complaints` command or public catalogue. Each desk opens only its own department's form. With `publicSubmissions = true`, anyone can use that desk and submit there; with `publicSubmissions = false`, only players whose job is configured for that department can interact and submit. The server verifies desk proximity for opening and submission. Public access never grants access to records: viewing and managing complaints still requires the department's configured job and `reviewGrades` range, checked server-side for every request.

The tablet is a local NUI overlay: it starts hidden, opens only for the player using the target desk, and closes with the close button or Escape. It is not broadcast to nearby players. Tablet appearance is controlled by the server owner in `config.lua`; players cannot change it in the UI. To preview the layout outside FiveM, open `web/index.html?preview=1`; preview mode simulates a submission and does not contact the server. Add `role=staff&tab=review` to preview the Staff Review tab. For example, `web/index.html?preview=1&role=staff&tab=review&department=fire` shows Fire staff review using Fire's configured preview style.

## Configuration

- `Config.Framework`: `auto`, `qb`, `qbox` or `esx`. `auto` detects a running supported framework.
- `Config.Departments`: department labels, icons, review job names and minimum grades, `publicSubmissions`, form copy and field definitions.
- Each department's `image` path: a local logo shown only in that department's tablet view. The resource includes Police, Ambulance and Fire PNGs under `web/images/`; replace those files or point `image` to another resource-relative path such as `web/images/police.png`. Leave it `nil` to use the built-in emblem; a missing or invalid image also falls back to the emblem.
- Field types: `text`, `textarea`, `date`, `number`, and `select`. Select fields require an `options` array. Use `maxLength` to limit text fields.
- `Config.Target.zones`: separate arrays of target coordinates for Police, Ambulance and Fire. Configure a desk for every department that should be available. Desks are public when `publicSubmissions = true`; otherwise, only matching department jobs can interact. The server also verifies desk proximity when opening and submitting.
- `Config.TabletStyle`, each department's `tabletStyle`, and `Config.AllowedTabletStyles`: the rugged tablet is the only supported presentation. Each department uses its own `tabletStyle` when that value is allowed; otherwise it falls back to `Config.TabletStyle`, then the first allowed style. Players cannot change the device style in the UI. Edit these values in `config.lua` and restart the resource.
- The selected department controls the accessible colour theme: Police blue, Ambulance green, Fire red.
- Department images are loaded from this resource's `web/` folder only. Each target desk opens only its department's form and image.
- Each department's `reviewGrades = { min = ..., max = ... }`: inclusive grade range allowed to view and manage department complaints. The player's framework job must also be listed under that department's `jobs`. The default minimum is grade 4; adjust it to the senior rank threshold used by your server.
- `Config.MaxVisibleComplaints`: maximum recent records loaded in a department's staff inbox.
- The guided form groups configured fields into `incident`, `details` and `outcome` steps. Each field must set a valid `section`; required fields are checked in the UI and validated again by the server.

## Staff review

Staff who pass both the department's `jobs` minimum and inclusive `reviewGrades` range can use Staff Review to view recent complaints, update status, assign records to currently authorised department staff, and add staff-only internal notes. This combined job-and-grade check is the sole gate for viewing and managing complaints, and is rechecked server-side for every request. Notes and complaint data are always queried with the selected department filter.

There is no Admin tab or in-game system-configuration API. Configure forms, images, jobs, review-grade ranges, public submissions, tablet styles and desk locations in `config.lua`, then restart the resource. Department settings previously saved in `kp_complaints_department_settings` are no longer read; the Lua configuration is authoritative. Any legacy settings table can be left unused; to remove it, first copy any values you need into `config.lua`, then run `DROP TABLE IF EXISTS kp_complaints_department_settings;` once.

The browser UI is presentation only. It does not choose the submitting player's identity or grant department access. Do not remove the server checks in `server/main.lua`.

## Data and privacy

All records are stored in the `kp_complaints` table. Each listing query is constrained by a department authorised for the current player's job; users cannot read another department's records. Submission permissions are configured per department. Keep database credentials and database access restricted using your normal server practices.
