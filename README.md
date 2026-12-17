# Postura

[Português](README.pt-BR.md) · [Privacy](PRIVACY.md) · [Security](SECURITY.md) · [Contributing](CONTRIBUTING.md)

A macOS menu bar app that compares your face and shoulder positions with a reference you choose. Apple Vision runs locally. There are no accounts, cloud services or third-party dependencies. The interface is in Brazilian Portuguese.

## Build and run

Requires macOS 15 or later and Swift 6.1 or later from Xcode or Command Line Tools. `./build.sh` produces a universal binary (Apple Silicon and Intel). From the project directory run

```sh
./test.sh
./build.sh
open .build/Postura.app
```

The build is signed locally. Downloaded binaries are not notarized and Gatekeeper blocks the first launch. The disk image includes Como abrir.txt: open the app once, then click Open Anyway under System Settings → Privacy & Security. You can build from the included source. With [create-dmg](https://github.com/create-dmg/create-dmg) installed (`brew install create-dmg`), run `./release.sh` to test and produce a ZIP (app + matching source) and a DMG (drag the app to Applications). A push of a new version to `main` publishes that ZIP and DMG on the GitHub release.

## First session

1. On open, the app tries to start the camera. If permission is needed, use **Permitir câmera** on the preview. Frame one face and both shoulders.
2. Choose **Calibrar** and hold a comfortable position for five seconds. Recalibrate if you move the screen.
3. Under **Configurações**, adjust sensitivity and alert delay if needed. Use **Pausar câmera** next to Calibrar (or in the menu bar) to stop capture. Closing the window leaves the menu bar app running.

Green (75–100) means near the reference. Yellow (65–74) is an intermediate range. Red (0–64) triggers an alert after the selected delay. A return to green clears the alert after two seconds. A face-only estimate loses shoulder information after a short grace period. Camera angle, occlusion and lighting affect results. The score measures similarity, not spinal alignment. This is not a medical device.

## License

Copyright © 2026 Postura Contributors. GNU GPL version 3 only (SPDX `GPL-3.0-only`). Distributed without warranty. See [LICENSE](LICENSE).

External contributors must accept the [individual CLA](CLA.md) before merge. It grants additional commercial and proprietary sublicensing rights to the maintainer.

## Next steps

Three plans, not built yet. The write-ups are in Portuguese.

- [Tracking](docs/tracking.md). Richer face and upper-body signals, per-component scores and clearer feedback (head / shoulders / distance) — still similarity-based and not a medical device.
- [Multiplatform](docs/multiplataforma.md). The native Mac app stays. A separate app starts on Windows, after a Vision versus MediaPipe test on this Mac.
- [Battery](docs/bateria.md). Measure this version first. Then a local diagnostic panel and capture modes, with adaptive as the preferred mode. Initial goal: under 2 extra percentage points of battery per hour, if the measurement shows that is realistic.
