# Step 8: Keep Obsidian running

Inside the streamed desktop, Obsidian is just a window. Clicking its **✕** closes the app and leaves you looking at an empty desktop and the Selkies menu. Two fixes.

## 8.1 Hide the title bar
In the web Obsidian: Settings → **Appearance** → **Window frame style** → **Hidden frame** (sometimes under an Advanced section). Relaunch when asked. The title bar and its ✕ button go away.

## 8.2 Watchdog that relaunches Obsidian
`stack/custom-services.d/keepalive` is already mounted in the compose file. linuxserver images run every script in `/custom-services.d` as a background service. This one checks every 5 seconds and relaunches Obsidian with the image's own startup script (`/defaults/autostart`).

Requirements, done in step 1:
```bash
sudo chown root:root /opt/stacks/obsidian/custom-services.d/keepalive
sudo chmod 755      /opt/stacks/obsidian/custom-services.d/keepalive
```

Confirm the image's startup script exists:
```bash
docker exec obsidian cat /defaults/autostart
# should end with:  obsidian
```

Test it:
```bash
docker exec obsidian pkill -x obsidian
# Obsidian should come back within ~5–25 s
docker logs obsidian 2>&1 | grep keepalive
```

## 8.3 Manual recovery
- **Selkies panel covering the screen:** click **☰** at the top right of the panel to collapse it. Leave the monitor icon (video stream) on.
- **Right-click the empty desktop** for a menu that can relaunch apps.
- Last resort: `docker compose restart obsidian`. Everything in `/config` survives.

Next: [Step 9: Streaming performance](09-streaming-performance.md)
