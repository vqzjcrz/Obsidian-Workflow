# Step 7: Claude Code inside Obsidian (Claudian)

The web Obsidian is full desktop Obsidian running on Linux, so it can run plugins that start a local CLI. **Claudian** embeds Claude Code as a chat sidebar. Claude reads and writes notes directly in the vault, and LiveSync carries the changes to your phone.

- **Desktop only.** Use it through the web Obsidian (from any browser, including your phone's). Its results sync to the mobile app.
- **One login, done once.** Claude Code's credentials live in `/config/.claude` and survive container updates.
- **Uses your Claude subscription.** Usage is shared with claude.ai and the Claude apps (same 5-hour session and weekly limits).

## 7.1 Install Claude Code inside the container
Install it as the container's user (`abc`), with `HOME=/config` so it lands on the saved volume:
```bash
docker exec -it -u abc -e HOME=/config obsidian bash -c 'curl -fsSL https://claude.ai/install.sh | bash'
docker exec -u abc obsidian ls /config/.local/bin    # should list: claude
```
If it prints nothing at all, the download failed silently (`curl -s` hides errors). Rerun it without `-s` to see why.

## 7.2 Log in once
```bash
docker exec -it -u abc -e HOME=/config obsidian /config/.local/bin/claude
```
Type `/login`, open the printed link on any device, approve, paste the code back, then `/exit`. The header should show your plan (e.g. "Claude Pro").

## 7.3 Give Claude its rules
Install the template as Claude Code's **user-level** rules file. It loads in every session, wherever the vault lives:
```bash
sudo mkdir -p /opt/stacks/obsidian/obsidian/config/.claude
sudo cp /opt/stacks/obsidian/claude/CLAUDE.md /opt/stacks/obsidian/obsidian/config/.claude/CLAUDE.md
sudo chown -R 1000:1000 /opt/stacks/obsidian/obsidian/config/.claude
```
Edit it to match your folder structure. Don't put `CLAUDE.md` *inside* the vault, or it syncs to every device as a note.

## 7.4 Install Claudian
In the web Obsidian: Settings → **Community plugins** → **Browse** → **Claudian** → **Install** → **Enable**.

In Claudian's settings:
- **Claude CLI path:** `/config/.local/bin/claude`, if it isn't detected automatically.
- **Model:** Sonnet is a good default for note work. Switch to Opus for big reorganizations (`/model opus`), and back afterward.
- **Permission mode:** default or Auto. **Avoid any "skip all permissions" / YOLO mode.** This container has passwordless sudo.

Command palette entries:
| Command | Use |
|---|---|
| Claudian: Toggle chat view | Open or close the chat sidebar |
| Claudian: New | Fresh conversation (one per task) |
| Claudian: Inline edit | Edit selected text with a diff preview. Bind a hotkey in Settings → Hotkeys |
| Claudian: Copy startup diagnostics | Troubleshooting |

## 7.5 Using it
- Ask directly: *"Make a note in Inbox/ summarizing X with action items."*
- Reference notes and folders with `@`: *"Turn @Courses/Networking into spaced-repetition flashcards."*
- `/usage` shows your session and weekly limits.
- The percentage meter in the chat is **context usage** for that conversation, not your plan usage. Near 100%, Claude Code auto-compacts (summarizes older turns and drops detail). Start a new chat per task, use `/compact` deliberately, and keep standing rules in `CLAUDE.md`.

## 7.6 Keep it off mobile
In Customization Sync on the phone, don't apply the Claudian plugin.

Next: [Step 8: Keep Obsidian running](08-keepalive.md)
