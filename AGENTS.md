# For agents: installing Ship Lite

Someone gave you this repo to install Ship Lite on their Mac, or to replace the older Ship Lite
they have. `install.sh` does all of it. Don't delete or move anything by hand.

1. Download it and read it:

   ```bash
   curl -fsSL https://raw.githubusercontent.com/adambwhitten/ship-lite-releases/main/install.sh -o /tmp/ship-lite-install.sh
   ```

2. See what it would do. This changes nothing:

   ```bash
   bash /tmp/ship-lite-install.sh --check
   ```

3. Tell the person which app it will replace, and that Ship Lite will close and the new version
   will open by itself. **If you're running in a terminal inside Ship Lite, this ends your
   session**, so say everything that matters first. If other agents are working in there, ask
   before going on.

4. Run it. It returns right away and finishes on its own about 10 seconds later:

   ```bash
   bash /tmp/ship-lite-install.sh
   ```

5. If you're still running after a minute, read `~/Library/Logs/ship-lite-install.log`. The last
   line says `DONE`, or `FAILED` and why.

## Good to know

- It installs in `~/Applications`, so it needs no admin password. Don't use `sudo`, and don't
  put it in `/Applications` instead.
- Projects, workspaces and chats are kept. Don't delete `~/.ship-lite`, `~/.ship-lite-serverless`
  or anything called ShipLite in `~/Library/Application Support`.
- Coming from the edition without a server, each workspace needs signing in to again.
- If macOS or the company's security tools block it, stop and tell the person. Don't look for a
  way around it.
- After this, updates come from inside the app: a small button above Settings, bottom left.
