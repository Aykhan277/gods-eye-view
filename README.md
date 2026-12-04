# God's Eye View

> An experimental geospatial dashboard with an interactive 3D globe and modular public-data layers. External feed availability depends on provider access and configuration.

![Weather and Earth visualization in God's Eye View](docs/media/site/weather.webp)

*Existing project screenshot from `docs/media/site/weather.webp`. It illustrates the interface; it does not certify that a live provider is currently available.*

This portfolio project is based on [Bilawal Sidhu's upstream repository](https://github.com/bilawalsidhu/gods-eye-view). The existing project history and MIT license are retained; see [LICENSE](LICENSE) and [DATA_SOURCES.md](DATA_SOURCES.md).

## Project overview

God's Eye View is a browser-based geospatial visualization project. Its Vue interface combines a Cesium globe with independently managed layer, map-source, search, and rendering modules. A Vite development/preview server also mounts same-origin provider routes for integrations that need server-side caching, request limits, or credentials.

The project contains many data-source integrations, but source code and automated tests do not guarantee that a third-party service is live or configured. See [Feature status](FEATURE_STATUS.md) for what was directly tested in this checkout and what remains unverified.

## Verified in this checkout

- The local app returned HTTP 200 and rendered a WebGL2 globe in Chrome.
- Mouse-wheel zoom and drag changed the displayed camera position and altitude.
- The local Vite server and Windows start/status/stop scripts were tested with a loopback-only listener (`127.0.0.1`).
- The full unit suite, production build, formatter, and selected static checks completed successfully. Current results are in [Feature status](FEATURE_STATUS.md).

## Feature status at a glance

| Area | Status in this checkout |
| --- | --- |
| Globe rendering and basic mouse navigation | **Verified** |
| Esri base imagery and attribution | **Partially verified**; provider availability is network-dependent |
| Terrain, weather, earthquakes, and environmental layers | Implemented and covered by tests; live feeds were not enabled for this review |
| Aircraft and satellite data | Implemented; live positions and freshness were not verified |
| Vessels, active fires, live traffic, 3D tiles, and some street-level imagery | **Requires provider credentials** |
| Public camera feeds and radio playback | Implementations exist; live availability and playback were not verified |
| Voice, AI summaries, MCP, and local SDR | **Experimental or untested**; see the detailed status table |

No provider keys were added, and optional data layers were left off during the browser checks. The interface includes decorative/generated HUD identifiers; GSD and NIIRS readouts are camera-height estimates, not sensor measurements. Do not interpret them as operational data.

## Screenshots and demo

The image above is an existing screenshot asset shipped with the project. It is included as a visual example, not as evidence that its depicted external data feed is currently reachable. A fresh browser smoke check verified the globe and basic camera navigation; no live data layers were activated.

## Architecture

```mermaid
flowchart LR
  Browser[Vue 3 browser interface] --> Globe[CesiumJS globe and renderer]
  Browser --> Layers[Layer and source modules]
  Layers --> Direct[Public map or data endpoints where supported]
  Layers --> Local[Same-origin Vite provider routes]
  Local --> Adapters[Bounded provider adapters and caches]
  Adapters --> Providers[External data providers]
  Env[Optional local environment values] --> Adapters
```

The standalone Vite configuration registers local provider plugins; those routes are part of the development/preview server rather than a separate production service. Some map tiles and data sources are requested directly by the browser. Review [SECURITY.md](SECURITY.md) before configuring keys or exposing any service.

## Technology

- Vue 3 and Pinia for the browser interface and state
- CesiumJS and WebGL2 for the 3D globe
- Vite 6 for development, provider middleware, and production builds
- Node.js 24.14.x or 26.x, as declared in `package.json`
- ES modules, provider/source modules, and Node's built-in test runner

## Windows installation and local development

Use Node.js 24.14 or later within the 24.x line, or Node.js 26.x. Node.js 25 is outside the supported engine range.

```powershell
# Clone after the portfolio repository has been created
Set-Location "$env:USERPROFILE\Projects"
git clone https://github.com/Aykhan277/gods-eye-view.git
Set-Location .\gods-eye-view

npm.cmd ci
npm.cmd run doctor
npm.cmd run dev -- --host 127.0.0.1 --port 4173 --strictPort
```

Open `http://localhost:4173`. Keep the server on loopback; do not bind it to `0.0.0.0`, forward the port, or expose it through a public tunnel.

For the convenience scripts on Windows, run `start.ps1`, `status.ps1`, and `stop.ps1` from this folder. If PowerShell blocks script execution, use a process-scoped invocation such as `powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\start.ps1`; this does not change the machine-wide execution policy. The scripts do not configure automatic startup.

## Configuration

Basic local use does not require API keys. `.env.example` lists supported environment variable names without credentials. Copy only the variables needed for a provider into a local `.env` file; `.env` and `.env.*` are ignored by Git, while `.env.example` remains tracked. Run `npm.cmd run doctor` to see which providers are configured.

Some keys are server-only. Other tokens, including selected map and street-level tokens, are intentionally used in browser code and are visible to visitors. Restrict browser keys at the provider. See [SECURITY.md](SECURITY.md), [DATA_SOURCES.md](DATA_SOURCES.md), and `.env.example` before adding credentials. Never commit real keys.

## Testing and validation

```powershell
npm.cmd run doctor
npm.cmd test
npm.cmd run build
npm.cmd run format:check
npm.cmd run check:boundaries
```

Latest recorded verification (2026-12-01): **the full test suite passed with zero failures**, including the allocation-budget checks. Two Windows symlink tests were skipped because the account lacked the required symlink privilege. The build completed and transformed 1,739 modules; Vite reported large chunks, including a main application bundle of about 5.9 MB before gzip. The production dependency audit reported zero advisories; remaining advisories are confined to development/test tooling. See [Feature status](FEATURE_STATUS.md) for the full check list and limitations.

## Security and privacy

This is a local-first development/preview application, not a hardened public production service. It can contact external map and data providers; provider terms, request limits, and privacy policies apply. Avoid sending sensitive locations or other private information to third-party services. Use only public, authorized feeds and respect provider terms. Keep the server on loopback and keep credentials out of tracked files.

## Known limitations

- Third-party feeds may be rate-limited, changed, unavailable, or require keys. A passing unit test does not prove a live feed works.
- Several prominent layers and integrations were not enabled or tested live in this review; see [Feature status](FEATURE_STATUS.md).
- The default HUD includes stylized/generated values, and some visual-quality figures are calculated estimates rather than measurements from an imaging sensor.
- The production build reports oversized JavaScript chunks. No risky bundler restructuring was made during this documentation-focused preparation.
- The Vite server is intended for local development and preview; this review did not turn it into a public production deployment.

## Proposed portfolio roadmap

These are follow-up ideas for this portfolio copy, not commitments from the upstream maintainers:

1. Add a short, freshly captured demo showing only features verified in the local environment.
2. Add fixture-backed browser checks for search, settings, and selected non-sensitive environmental layers.
3. Record provider status, timestamps, and credential requirements alongside each layer.
4. Evaluate code-splitting options for the large build output and measure their effect before changing the architecture.

## License and attribution

The repository's existing [MIT License](LICENSE) is preserved. Original upstream notices and third-party attributions remain in the repository; consult [THIRD_PARTY_NOTICES.md](THIRD_PARTY_NOTICES.md) and [DATA_SOURCES.md](DATA_SOURCES.md).

## Portfolio verification (December 2026)

This repository is an upstream-based contribution; see the project history and upstream attribution above. In this audit environment, the complete test suite passed on retry (18,441 passed, 22 skipped); one concurrency assertion failed in the first run and passed in the focused rerun and full retry. Formatting and boundary checks passed, and the production build completed. The build reports large JavaScript and geospatial data chunks.
