# Handheld Cam for Assetto Corsa

Use your phone as a handheld camera for a live session or replay. Aim by moving the phone, zoom from 0.5× to 15×, and hold the shutter to walk or fly the camera around the car.

![Illustration of a phone used as a viewfinder at a sim racing rig](docs/images/banner.webp)

[Download the latest release](https://github.com/hsassman/AC-handheld-cam/releases/latest) · [Report an issue](https://github.com/hsassman/AC-handheld-cam/issues)

## Install and pair

1. On your Windows PC, install [Content Manager](https://assettocorsa.club/content-manager.html) and [Custom Shaders Patch](https://acstuff.club/patch/) for Assetto Corsa.
2. Download the release ZIP and drag it into Content Manager. In game, open **Handheld Cam** from the app bar to start the phone link.
3. Put the phone and PC on the same network. Scan the QR code in the **Connect** tab or open the address shown there. The phone may ask you to accept the PC's local certificate the first time.
4. Tap **Connect** and allow motion access if prompted. The viewfinder shows **LIVE** once it can talk to the game.

[Phone pairing screen](docs/images/start-screen.webp)

**From source.** Clone the repository and run `Install.bat` with Node.js LTS on your PATH. Open the in-game app as above. You can also drop the Assetto Corsa installation folder onto the installer.

**Android over USB.** Install [Android Platform Tools](https://developer.android.com/tools/releases/platform-tools) on the PC and enable USB debugging on the phone. With the in-game app open, run `bridge\usb-android.bat` from the checkout or the installed Handheld Cam folder. Open `https://localhost:8787` on the phone and accept the certificate if prompted.

## Viewfinder controls

![Handheld Cam viewfinder in landscape with lens readout, zoom presets and the shutter](docs/images/viewfinder.webp)

| Control | Action |
| --- | --- |
| **Shutter** | In Video or Slo-Mo, tap to take over or hand back the in-game camera. Slo-Mo adds camera smoothing. |
| **Hold and drag** | Use the shutter as a thumbstick. **Walk** stays level and **Fly** moves where the lens points. Tap the distance chip to return home. |
| **Photo** | With the camera engaged, tap to save a game screenshot and lock the framing. Tap again to release the hold. |
| **Zoom** | Tap a preset or drag across the presets to open the wheel. 1× matches the game camera's framing. |
| **Recenter** | Set the current phone pose as straight ahead and bring the camera home. |
| **Feed · Download · Grid · Looks** | Show the game picture, save a frame to the phone, display a rule-of-thirds grid, or choose a camera look. |

The monitor shows the lens equivalent and the phone's pitch, roll and yaw. **CAM** means the in-game camera is engaged. **REC** means the phone is saving video. **FEED OFF** identifies the sample image when desktop capture is disabled.

The phone's **Settings** panel includes sensitivity, smoothing, deadzone, walk speed and axis inversion. Supported Android browsers can use WebXR for positional movement. Either orientation works, and adding the app to your home screen gives you a full-screen viewfinder.

[Hold-to-move controls](docs/images/hold-to-walk.webp)

### Photos and video

![Examples of the camera looks](docs/images/looks.jpg)

On a compatible browser, **Save video to this phone** records the live feed with the selected look and viewfinder crop. Recordings use MP4 or WebM according to browser support. If the share sheet needs another tap, use **VIDEO READY · SAVE**. The download button saves the current feed frame to the phone.

Photo mode uses CSP to save a game screenshot in `Documents\Assetto Corsa\screens`. For full-resolution footage, record the game on the PC while operating the camera from your phone.

## In-game controls and troubleshooting

| Tab | What you can do |
| --- | --- |
| **Connect** | Pair a phone, pick the Wi-Fi address and configure Windows Firewall. |
| **Camera** | Engage or release the camera, recenter and return a moved camera home. |
| **Tuning** | Choose the car, tripod or game-camera mount. Adjust trim, smoothing and hotkeys. |
| **Status** | Inspect the connection and read the phone link log. |

- **Phone link won't start.** Install release 0.4.2 or newer and check **Status → Phone link log**.
- **Phone can't connect.** Check the address in **Connect** and use **Phone can't connect? → Allow through Windows Firewall** if needed.
- **NO GAME.** Open the Handheld Cam window in Assetto Corsa.
- **STANDBY.** Another phone has control. Tap **Take over** to switch.
- **Duplicate in-game icons.** Use **Connect → Move old copies out**, then restart the game.
- **Desktop capture affects game performance.** Turn off **Feed** between captures.

## Development

The phone web app reads motion and streams it over WebSocket. The Node.js bridge serves the app over HTTPS, captures the live feed, and relays motion over loopback UDP. The CSP Lua app controls the in-game camera. See the [connection diagram](docs/images/how-it-works.svg).

| Path | Purpose |
| --- | --- |
| `phone-app/` | Viewfinder, motion tracking and recording renderer |
| `bridge/` | HTTPS and WebSocket server, pairing QR and desktop capture |
| `lua-app/HandheldCam/` | CSP camera controls and bridge lifecycle |
| `tools/build-release.ps1` | Build the Content Manager ZIP in `dist/` |
| `tools/csp-harness/` | Run the Lua app against a mock CSP installation using Wasmoon |

```powershell
npm.cmd --prefix bridge ci
powershell -ExecutionPolicy Bypass -File tools\build-release.ps1
```

The build also accepts `-ReuseInstalledDependencies` for an offline build with local dependencies matching the lockfile and an already-cached Node runtime. To run the phone link outside the game, use `Start Handheld Cam.bat`. The repository's [Releases page](https://github.com/hsassman/AC-handheld-cam/releases) contains published versions and release notes.

[MIT license](LICENSE)
