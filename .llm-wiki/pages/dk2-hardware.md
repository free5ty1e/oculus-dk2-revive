---
updated: 2026-12-14
tags: [dk2, hardware, connectors, control-box, camera, panel]
---
# DK2 hardware — verified connector inventory & facts

**Ground truth sources:** the owner's physical inspection (2026-12-14, headset
in hand), `lsusb` on the BC-250, the OpenHMD driver source (the protocol
documentation), and Wikipedia's DK2 article. A prior claim in this wiki —
"the DK2 control box has an HDMI pass-through output" — was **WRONG** and is
corrected here. Do not re-assert it.

## Verified connector inventory (owner-verified 2026-12-14)

| Component | Ports/Connectors | Notes |
|---|---|---|
| **Control box** (inline on the cable assembly) | 2 circular ports: **DC power barrel** + **3.5 mm sync jack**; the cable assembly passes through molded (no connectors) | The PC-side HDMI + USB and the headset-side cable are ONE molded run through the box. Sync jack links to the camera for hardware sync. |
| **Headset** (removable panel) | **3.5 mm circular sync port** + **USB port** | Under a removable faceplate panel. Accessory/sync bay. |
| **Tracking camera** | **3.5 mm circular sync port** (→ box sync jack, owner-connected ✓) + **USB mini-B** (→ PC) | Camera = custom sensor, ID `2833:0021`; HMD control = `2833:2021`. |
| **PC-side connectors** | HDMI (video) + USB (control/IMU) at the end of the molded cable | HDMI → panel via the box; USB → control + IMU + display-info HID. |

**NO HDMI pass-through output exists on the DK2.** (The DK1's breakout box had
one; the DK2 dropped it. Verified by owner inspection + Wikipedia's note that
CV1 "omitted the need for the external control box".)

## Verified USB IDs (BC-250 lsusb)
- `2833:2021` — Rift DK2 HMD (control/IMU HID)
- `2833:0021` — Rift DK2 tracking camera
- udev: xr-hardware `70-xrhardware.rules` TAG+=uaccess covers both (owner-installed ✓)

## Display chain facts (OpenHMD source, rift.c)
- The DK2's **display info is delivered over USB HID feature reports**
  (`RIFT_CMD_DISPLAY_INFO` → `pkt_sensor_display_info`: resolution, distortion
  type/coefficients) — NOT via the HDMI EDID. The SDK used these for rendering
  math; the panel's HDMI path is separate.
- **Panel-enable is an open question**: the owner's test (box powered incl.
  AC adapter, HDMI connected via DP→HDMI adapter) did not light the panel.
  Historical DK2 extended-mode behavior suggests the panel can show a plain
  HDMI signal, but the enable may require a USB-side command (Windows runtime
  behavior). **Open**: needs a live test reading
  `/sys/class/drm/card1-DP-1/status` with the chain connected (`connected` =
  EDID negotiated; `disconnected` = adapter/box negotiation failure).
- The tracking camera: OpenHMD opens it for 6DoF; needs `positional tracking:
  yes` (capability confirmed in the example output ✓) + the headset LEDs in
  the camera's view. Position vec stayed 0 until the camera/aiming is verified.

## Panel & optics (Wikipedia + teardown references)
- Panel: **modified Samsung Galaxy Note 3 display** (5.84", 1920×1080 OLED,
  75 Hz, low persistence) — a teardown confirmed it includes the Note 3's
  front panel itself. Portrait-oriented panel; rotation is a driver concern.
- Lenses: pincushion-correct the barrel-distorted per-eye image.
- ~175 g headset + control box + camera + cables.

## Sync chain (owner-verified wiring)
Box sync jack → camera sync port (3.5 mm, connected ✓). Hardware sync aligns
the camera exposure with the headset's LED blink pattern. The headset's own
sync port (under the faceplate) is for daisy-chaining additional devices.

## Sources
- Owner physical inspection (2026-12-14) — connector inventory
- OpenHMD `src/drv_oculus_rift/` — USB protocol, display-info feature reports
- Wikipedia (Oculus Rift DK2 section) — Note 3 panel, external camera tracking
- BC-250 `lsusb` — USB IDs

## The kwin disabled-output trap (2026-12-16, verified)

The DK2 panel negotiates fine at the DRM level (connector `connected`, modes
`1080x1920` — its native portrait EDID through the DP→HDMI adapter + control
box), **but the desktop compositor (kwin) held the output DISABLED**:
kwin's `~/.config/kwinoutputconfig.json` had a saved config for
`connectorName: DP-1` bound to the MONITOR's EDID (LEN 25291); when the DK2
(a different EDID hash) appeared on the same connector, kwin generated a new
output entry **disabled** — `Enabled: 0` in kwin supportInformation,
kernel `enabled=disabled`, DPMS `Off`, panel dark.

**Symptoms triad:** DRM connector `connected` + modes present + kwin
`Enabled: 0` → compositor config issue, not a signal issue. SteamVR reports
error 496 ("cannot connect to headset") because its compositor cannot drive
a kwin-disabled display.

**Fix:** back up + delete `kwinoutputconfig.json`, then hotplug the display
(unplug/replug the DP adapter) → kwin regenerates with all outputs enabled.
kwin rewrites this file on every output change — never hand-edit it while
kwin runs.

## plasmalogin autologin facts (2026-12-16)
- Fedora 45's display manager is **plasmalogin** (plasma-login-manager package),
  NOT SDDM — SDDM-format configs in /etc/sddm.conf.d are IGNORED.
- The real config: /etc/plasmalogin.conf ([Autologin] User/Session — existed
  since Dec 1). Boot-time autologin works; **logout does not re-login without
  `Relogin=true`** (key verified present in the binary's strings).
- Owner added Relogin=true 2026-12-16 — logout now self-recovers into a fresh
  session (which also re-applies the kwin output config on session start).
