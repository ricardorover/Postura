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

The build is signed locally. Downloaded binaries are not notarized and Gatekeeper may block them. You can build from the included source. With [create-dmg](https://github.com/create-dmg/create-dmg) installed (`brew install create-dmg`), run `./release.sh` to test and produce a ZIP (app + matching source) and a DMG (drag the app to Applications).

## First session

1. On open, the app tries to start the camera. If permission is needed, use **Permitir câmera** on the preview. Frame one face and both shoulders.
2. Choose **Calibrar** and hold a comfortable position for five seconds. Recalibrate if you move the screen.
3. Under **Configurações**, adjust sensitivity and alert delay if needed. Use **Pausar câmera** next to Calibrar (or in the menu bar) to stop capture. Closing the window leaves the menu bar app running.

Green (75–100) means near the reference. Yellow (65–74) is an intermediate range. Red (0–64) triggers an alert after the selected delay. A return to green clears the alert after two seconds. A face-only estimate loses shoulder information after a short grace period. Camera angle, occlusion and lighting affect results. The score measures similarity, not spinal alignment. This is not a medical device.

## License

Copyright © 2026 Postura Contributors. GNU GPL version 3 only (SPDX `GPL-3.0-only`). Distributed without warranty. See [LICENSE](LICENSE).

External contributors must accept the [individual CLA](CLA.md) before merge. It grants additional commercial and proprietary sublicensing rights to the maintainer.
