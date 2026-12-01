# Feature status

Portfolio audit snapshot: 2026-12-01. A feature being present in source code or covered by unit tests does not establish that its external provider is currently reachable. No API credentials were configured and no optional data layers were activated during the browser checks.

**Status key:** `VERIFIED` means directly exercised in this checkout; `PARTIAL` means some behavior was checked but an external feed or workflow was not; `REQUIRES_API` means credentials or provider account access are needed; `EXPERIMENTAL` means the capability is present but not validated for routine use; `NOT_TESTED` means it was not exercised here; `PLANNED` means a proposed portfolio follow-up, not an upstream commitment.

## Verified

| Feature | Evidence |
| --- | --- |
| 3D globe rendering | Clean local restart returned HTTP 200; Chrome created a WebGL2 context and rendered the globe. |
| Basic camera navigation | Wheel zoom and drag changed the geographic readout and altitude. Search, bookmarks, and share-link round trips were not manually checked. |
| Local Windows lifecycle | Start, status, and stop scripts were checked on a loopback listener. Recovery from a missing generated PID file did not create a duplicate process and did not stop unrelated Node processes. |
| Automated quality checks | `npm test` passed; the build, formatter, boundary, layer-token, data-library, and changelog checks completed successfully. Two Windows symlink tests were skipped (details below). |

## Implemented, partially verified, or untested

| Feature area | Status | Evidence and limits |
| --- | --- | --- |
| Esri base map | PARTIAL | The local globe showed the map and Esri attribution. Provider availability depends on the network. |
| Keyless terrain | PARTIAL | The setup doctor identified keyless terrain; terrain heights were not independently checked against a live reference. |
| Search, coordinates, bookmarks, and shareable views | NOT_TESTED | Source modules and unit tests exist; UI round trips were not performed during this review. |
| Aircraft / OpenSky | PARTIAL | Doctor reports anonymous, rate-limited access. No flight layer was enabled and no live position or freshness was verified. |
| Satellite and launch data | NOT_TESTED | Source and orbital code exist; no live position or ephemeris comparison was made. |
| Weather and earthquake layers | PARTIAL | Implementations and tests exist; live layers, timestamps, and playback were not exercised. |
| Air quality | PARTIAL | Proxy, cache, budget, cancellation, and UI logic have tests; no live provider request was made. |
| NASA FIRMS active fires | REQUIRES_API | Doctor reports the layer off until a FIRMS key is configured. |
| Live vessels | REQUIRES_API | AISStream key is required; the feed remained off. |
| Live traffic | REQUIRES_API | TomTom credentials are needed; the built-in simulation is separate and was not enabled in the browser. |
| Public camera catalogs and playback | NOT_TESTED | Provider-specific tests exist, but no feed or stream was opened; current availability and offline indicators remain unknown. |
| ALPR camera locations | NOT_TESTED | An implementation exists, but the layer remained off and was not inspected in the browser. |
| World radio | NOT_TESTED | Station and playback modules have tests; no station lookup or audio playback was performed. |
| Google 3D tiles / Cesium ion | REQUIRES_API | No Google Maps or Cesium ion credential was configured. Provider terms and quotas apply. |
| Mapillary and other street-level imagery | REQUIRES_API / NOT_TESTED | Mapillary and Google paths need tokens; open-provider paths were not verified live. Browser-facing tokens must be restricted. |
| Voice and AI summaries | REQUIRES_API | No OpenAI key or ChatGPT/Codex sign-in was connected. |
| MCP server | EXPERIMENTAL | Server and tool code exist; no MCP client was connected. |
| Local SDR / receiver input | NOT_TESTED | No compatible receiver was attached. |
| Infrastructure, submarine cables, scenes, and import tools | NOT_TESTED | Bundled data and related logic have automated tests; no interactive end-to-end workflow was performed. |

## Security and dependency review

- The setup doctor found no configured provider credentials. The only environment template in the tree is `.env.example`; no `.env` file was present. `.gitignore` excludes `.env`, `.env.*` (except `.env.example`), local cache, and logs.

- A content and history scan found credential-shaped test fixtures and redaction examples, including Google- and AWS-shaped dummy values. Their values were redacted during inspection; no usable credentials were identified. No GitHub token, OpenAI key, private-key block, or non-example environment file was found.
- The running Vite process was verified on `127.0.0.1:4173`. No router, firewall, tunnel, service, or startup configuration was changed.
- `npm audit` reports 7 development/test advisories (5 moderate, 2 high) after applying the compatible `ws` patch; `npm audit --omit=dev` reports zero. Remaining fixes require major-version changes to test tooling, so no forced upgrade was applied.
- The build transformed 1,739 modules and warned about chunks larger than 1,500 kB. The main bundle was about 5.9 MB (1.97 MB gzip); this is a startup/download-size concern, not a GPU-memory measurement.
- Allocation/performance probes passed as part of the test suite. Sustained browser frame rate and GPU memory use were not measured.
- The default HUD contains decorative/generated identifiers. GSD and NIIRS are calculations from camera height, not measurements from a sensor or imagery.

## Skipped tests

Two Windows-specific symlink tests were skipped because the account lacked Developer Mode or symlink privilege:

- Atomic directory switching in `server/providers/airQualityFieldRunSwitch.test.mjs`.
- Symlink fixture creation in `src/tooling/fixtureRoot.test.mjs`.

No Windows system setting was changed to enable them.

## Proposed portfolio follow-ups

These are suggestions for this portfolio copy, not upstream roadmap commitments:

- Capture a fresh demo of features verified without credentials.
- Add browser-level checks for search, share links, and selected environmental layers.
- Add per-layer provider health and timestamp observations from a test account or fixtures.
- Measure bundle-splitting changes before modifying the runtime architecture.


