# Step 6: Sync themes, snippets and plugins (Customization Sync)

LiveSync can also sync what lives in `.obsidian/`: themes, CSS snippets, plugins and settings. Use **Customization Sync**, not *Hidden file sync*. Customization Sync stores each device's copy separately, and you choose what to apply where.

That matters here because the devices **must not** share LiveSync's own settings: the web Obsidian uses `http://obsidian-couchdb:5984` with no headers, and the phone uses `https://couchdb.example.com` with service-token headers.

## 6.1 Enable advanced features (every device)
LiveSync settings → **🎚️ Extra menus** → **Enable advanced features: ON**. Leave the power-user and edge-case toggles off. Close and reopen the settings page. A new **Extra features** section appears with **Customisation sync** and **Hidden files**.

## 6.2 Source device (web Obsidian)
**Customisation sync**:
1. **Device name:** set it *before* enabling, e.g. `desktop` (it can't be changed while the feature is on).
2. **Per-file-saved customization sync:** ON
3. **Enable customization sync:** ON
4. **Scan customization automatically:** ON
5. **Notify customized:** ON
6. **Open** → **Scan changes** to upload everything now.

## 6.3 Other devices
1. Same steps, with their own device name (e.g. `phone`).
2. **Open** the dialog (or run **Show Customization sync** from the command palette).
3. For each item you want, select **desktop** as the source and **Apply**:

| Category | Apply from `desktop`? |
|---|---|
| Theme | Yes |
| Snippets | Yes |
| Config (appearance, editor, hotkeys) | Yes. Skip mobile-specific ones like the toolbar or workspace layout |
| Plugins | The ones you want on this device |
| **Self-hosted LiveSync** | **Never.** It would replace this device's connection settings |
| **Claudian** | **Never on mobile.** It's desktop-only |

4. Fully close and reopen Obsidian. If the theme still isn't active, choose it under Settings → **Appearance → Themes** (it's already installed).

## 6.4 Hidden file sync (not recommended here)
**Hidden files** syncs the whole `.obsidian` folder automatically. It also syncs workspace layout, mobile settings and LiveSync's own config. If you ever use it, set ignore patterns first and exclude at least `.obsidian/plugins/obsidian-livesync/`.

## 6.5 After a database rebuild
A rebuild (see Troubleshooting) re-uploads notes only. Run **Scan changes** on the source device again, then re-apply on the others.

Next: [Step 7: Claude Code + Claudian](07-claude-code-claudian.md)
