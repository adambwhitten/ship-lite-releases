# Ship Lite releases

Finished copies of Ship Lite for Mac, and the files it checks to update itself. The code isn't
here.

## Install it

You'll need a Mac with an Apple chip (M1 or newer) on macOS 14.4 or later.

**With an agent.** Give Claude this link and say "Replace the Ship Lite on this Mac with this
one." It follows [AGENTS.md](AGENTS.md). Your projects and chats stay.

**In Terminal.** The same thing yourself. No admin password needed:

```bash
curl -fsSL https://raw.githubusercontent.com/adambwhitten/ship-lite-releases/main/install.sh | bash
```

**By hand.**

1. Download **Ship-Lite.zip** from the
   [latest release](https://github.com/adambwhitten/ship-lite-releases/releases/latest) and
   double-click it.
2. Move Ship Lite to an Applications folder. The one inside your home folder works too. If you
   don't have one there, make a folder called `Applications`.
3. Open it. The first time, macOS says it can't check the app, because it isn't registered with
   Apple. Click **Done**.
4. Go to System Settings > Privacy & Security, scroll down, and click **Open Anyway** next to
   Ship Lite.

You only do that once. Move it before you open it, or it won't be able to update itself.

## Updates

When there's a new version, a small button appears above Settings in the bottom left. Click it to
see what changed, then press **Update and restart**. You can also look any time under Settings >
About.

## Thanks

Ship Lite is built on [Handy](https://github.com/cjpais/Handy) by CJ Pais and on Ship Studio by
Julian Galluzzo and its contributors. Their licenses are in [NOTICE](NOTICE).
