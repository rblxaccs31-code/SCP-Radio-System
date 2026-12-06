# SCP Radio System

A mobile-friendly SCP-inspired radio announcement control panel and Roblox in-game announcement overlay for roleplay communities.

## Browser dashboard
Open `index.html` in a modern browser or deploy it as a static site. The current web preview composes and previews announcements locally; it is not yet connected to a live Roblox server.

## Roblox in-game integration

### Install
1. Open your Roblox experience in Roblox Studio.
2. In **ServerScriptService**, create a Script named `SCPRadioServer` and paste `roblox/ServerScriptService/SCPRadioServer.server.lua`.
3. In **StarterPlayer > StarterPlayerScripts**, create a LocalScript named `SCPRadioClient` and paste `roblox/StarterPlayer/StarterPlayerScripts/SCPRadioClient.client.lua`.
4. In the server script, add your Roblox numeric UserId to `ADMIN_USER_IDS`, for example:
   ```lua
   local ADMIN_USER_IDS = {
       [123456789] = true,
   }
   ```
5. Publish the experience and test with **Start Server** and multiple test players.

### Broadcast commands
Only UserIds in `ADMIN_USER_IDS` can broadcast:
- `!announce The facility is now open.` (routine)
- `!announce CAUTION Report to your department.`
- `!announce WARNING Site lockdown is in effect.`
- `!announce CRITICAL Containment breach reported. Follow security instructions.`

The server checks permissions, applies a cooldown, filters the message with Roblox TextService, then sends the approved announcement to every connected player. The LocalScript creates the animated announcement overlay. Optional audio can be configured with a permitted Roblox audio asset ID in the client script.

## Connecting the web dashboard
The browser dashboard is currently a local preview only. A live web-to-game connection needs a trusted backend and an authenticated Roblox server polling/messaging design (for example, Open Cloud MessagingService integration where supported). Do not put API secrets in `index.html`, browser JavaScript, or a LocalScript. Add dashboard authentication, server-side authorization, message validation, and rate limits before enabling remote broadcasts.

## Safety and ownership
- Replace the example UserId with your own numeric Roblox UserId.
- Keep the admin allowlist server-side.
- Never trust a client to authorize its own broadcasts.
- Ensure audio assets are permitted for your experience.
- This is an unofficial fan-made roleplay utility and is not affiliated with any SCP organization.
