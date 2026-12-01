# Windows local setup

This guide applies to a local checkout of God's Eye View on Windows. The repository is a browser-based Vue/Cesium application with a Vite development server and optional provider integrations.

## Requirements

- Windows 10 or 11 with PowerShell
- Node.js 24.14.x or later within 24.x, or Node.js 26.x (see `package.json`)
- A current browser with WebGL2 support
- Internet access for remote map tiles and any external feeds you enable

## Install

```powershell
Set-Location "$env:USERPROFILE\Projects"
git clone https://github.com/Aykhan277/gods-eye-view.git
Set-Location .\gods-eye-view
npm.cmd ci
npm.cmd run doctor
```



## Run locally

Use the Windows scripts:

```powershell
powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\start.ps1
powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\status.ps1
powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\stop.ps1
```

The start script binds to `127.0.0.1:4173`, waits for an HTTP response, and opens the app in the default browser. It does not create a Windows service or an automatic startup task. The scripts identify this project's Vite process by its exact path, loopback bind, and port. They will not stop an unrelated Node process.

Alternatively, run Vite directly:

```powershell
npm.cmd run dev -- --host 127.0.0.1 --port 4173 --strictPort
```

Keep the server on loopback. Do not use `--host 0.0.0.0`, port forwarding, or a public tunnel.

## Environment and API keys

Basic local use does not require credentials. `.env.example` documents optional environment variables; create a local `.env` only for the providers you choose. Git ignores `.env` and `.env.*` while tracking the example template. Use `npm.cmd run doctor` to see which providers are configured.

Some secrets are server-only. Google Maps, Cesium ion, and Mapillary tokens may be used in browser code and are visible to visitors; restrict them at the provider. Never put credentials into tracked files. See [SECURITY.md](SECURITY.md) and [DATA_SOURCES.md](DATA_SOURCES.md) for details, terms, and attribution.

## Verify and test

```powershell
npm.cmd run doctor
npm.cmd test
npm.cmd run build
npm.cmd run format:check
npm.cmd run check:boundaries
```

The current audit and test snapshot is in [FEATURE_STATUS.md](FEATURE_STATUS.md). The full test suite passed; two Windows symlink tests were skipped because the account lacked the required symlink privilege. The production dependency audit reported zero advisories; remaining advisories are confined to development/test tooling.

## Limitations

The app runs on the Vite development/preview server, not a production-hardened service. External providers can be unavailable, rate-limited, or require credentials. Features marked `NOT_TESTED` or `REQUIRES_API` in the feature ledger should not be presented as working live integrations.


