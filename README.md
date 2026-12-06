# SCP Radio System

A mobile-friendly SCP-inspired radio announcement control panel for roleplay communities.

## Current starter features
- Compose announcements with title, message, classification, and department.
- Quick templates for containment breach, lockdown, evacuation, and shift change.
- Animated announcement monitor and local transmission log.
- Optional local audio preview.
- Responsive layout for phones and desktop.

## Run
Open `index.html` in a modern browser, or deploy the repository as a static site (for example, with GitHub Pages or Vercel).

## Important: game integration
The current version is a browser-side prototype. Broadcast Preview updates only this browser; it does not yet transmit to Roblox or other game clients.

For a Roblox experience, add a server-side integration:
1. Create a Roblox server script that listens for authorized announcement requests.
2. Validate sender permissions and message length on the server.
3. Relay approved announcements to clients with a RemoteEvent.
4. Render the announcement overlay and play approved audio on each client.
5. If this web dashboard should control a live Roblox server, connect it through an authenticated backend endpoint. Never put a secret API key in browser JavaScript or a LocalScript.

## Security notes
- Restrict broadcast access to trusted moderators/admins.
- Rate-limit broadcasts and validate all input server-side.
- Use Roblox audio assets that your experience is permitted to use.

This is an unofficial fan-made roleplay utility and is not affiliated with any SCP organization.
