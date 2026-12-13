# Step 9: Streaming performance (Selkies)

The web Obsidian is a desktop app streamed to your browser as video by Selkies. Expect it to feel close to local on the LAN or over Tailscale, and noticeably laggier through Cloudflare. For everyday note-taking on the phone, use the native app. Use the web Obsidian for Claude and desktop-only plugins.

## 9.1 Recommended settings
Open the Selkies side panel (the **☰** handle) → **Video Settings**:

| Setting | Value | Why |
|---|---|---|
| Encoder | **H.264** (`h264enc` / `x264enc`, never a *striped* variant, avoid `jpeg`) | JPEG and striped modes update the screen in horizontal bands, which looks like screen tearing |
| Frames per second | **30** | Obsidian doesn't need 60. Halves encoding work and bandwidth |
| 10-bit Color | Off | Many browser hardware decoders can't decode 10-bit H.264, which forces slow software decoding and skipped frames |
| Turbo | **On** (if you see tearing or hitches) | Encodes every frame steadily, like normal video, instead of only on changes. Cheap: ~3% CPU idle, ~15% while switching files on an 8-core VM |
| Use Paint-Overs | Your choice | Re-sends a still screen at higher quality. Can look like a redraw "flash" |
| Encoder Rate Control | CRF on LAN; **CBR ~6–8 Mbps** for remote use | CRF frame sizes spike when scrolling and stall over slow links |

The compose file already sets defaults for new browsers:
```yaml
      - SELKIES_ENCODER=h264enc          # or x264enc, use the name your panel shows
      - SELKIES_FRAMERATE=30
      - SELKIES_VIDEO_STREAMING_MODE=true  # Turbo
```

## 9.2 Reading the Stats panel
**Stats** in the same panel shows what's going on:

| Stat | Healthy | If not |
|---|---|---|
| FPS client / server | Both at your setting | Server low → CPU-bound; client low → network or decoder |
| Latency | < 50 ms LAN | Spikes → network path (VPN, Cloudflare) |
| Lost frames | 0 | Network loss |
| Frames not shown | ~0 | Browser can't keep up decoding. Check 10-bit, lower the resolution |
| CPU | Low | Sustained > 50–60% → lower the resolution or FPS, or add cores |
| Encoder line | `H.264 4:2:0 8-bit` | If it says 10-bit with the toggle off, toggle it on and off again |

## 9.3 Resolution
The stream matches your browser window × screen pixel density (e.g. 2512×1284 on a HiDPI laptop). Under **Screen Settings**, turn off HiDPI/scaling or pick a lower resolution to cut bandwidth and peaks a lot, especially remotely.

## 9.4 Other tips
- **Close the tab when you're done**, especially on cellular. An open tab keeps the stream running.
- If your Docker host sends its outbound traffic through a VPN, the tunnel's traffic goes through it too and adds latency.
- Cloudflare's terms restrict serving large amounts of video on the free plan. Occasional use is fine, but don't run this as an all-day remote desktop.

Next: [Step 10: Automatic updates](10-watchtower.md)
