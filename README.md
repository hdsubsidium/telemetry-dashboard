# telemetry-dashboard

A responsive ground-station style dashboard for a **simulated** multirotor flight, built with
Flutter. It shows battery, altitude, ground speed, GNSS position and radio-link health, and plots
any of the three numeric channels over a rolling two-minute history. The stream can be paused,
resumed and reset without losing determinism: the same seed always replays the same flight.

All telemetry values are produced locally by a seeded in-app flight simulator —
no aircraft, radio link, or live network data is involved.

## What it does

| Panel | Behaviour |
| --- | --- |
| Battery | Percent, monotonic drain of roughly 0.13 %/s, clamped at 0 |
| Altitude | Orbiting climb/descent profile, ~83–153 m, clamped to 0–400 m |
| Ground speed | 6–20 m/s, integrated into the position so the ground track matches the reported speed |
| Position | WGS-84 latitude/longitude readout, five decimals with hemisphere |
| Link | `connected` / `degraded` / `lost`, one-way latency, explicit red banner on loss |
| History | Hand-painted line + gradient chart, metric switcher, min–max of the visible window |
| Controls | Pause/resume, reset, keyboard `Space` and `R` |

The UI is responsive: below 900 px the readouts stack above the chart, at 900 px and above the
chart sits beside a 2×2 instrument grid. No layout overflow is asserted away — tests check for
exceptions at 360, 400, 899, 900 and 1280 px widths.

## Getting started

Verified with Flutter 3.50.2 / Dart 3.14.2. This version of Flutter ships Material as the
`material_ui` package, so the app imports `package:material_ui/material_ui.dart`; use Flutter 3.50
or newer.

```bash
flutter pub get
flutter run -d chrome        # or: flutter run -d macos
```

Web release build and a local static server:

```bash
flutter build web --release
python3 -m http.server 8000 --directory build/web
# open http://localhost:8000
```

Checks:

```bash
flutter analyze              # no issues
flutter test                 # 63 tests
flutter test --coverage      # writes coverage/lcov.info
```

## How the simulation works

`TelemetrySimulator` is a pure function of its seed and the number of frames produced. It keeps
local east/north metres, a heading, a battery level and a link countdown; each `next()` call
advances simulated time by a fixed interval (500 ms by default) and integrates:

- a sinusoidal ground speed (12.5 ± 4.4 m/s) around an orbit that turns at 1.5 °/s, giving a
  nominal radius near 480 m;
- an altitude profile of two sine terms plus sub-metre noise;
- battery drain with a slowly varying load term, clamped at zero;
- a weighted link state machine with dwell times of 10–28 s (connected), 2.5–6.5 s (degraded) and
  1.5–4 s (lost), where a lost link reports no latency (`null`) instead of a fake number.

Randomness comes from a seeded `Random`, not from wall-clock time, so a session replays exactly.
`TelemetryController` owns the rolling history (240 frames = 2 minutes), pause/resume state and a
`Timer.periodic` that drives the simulator only in the running app. Tests call `advance()` directly,
which is why they never depend on timing.

## Architecture

```text
lib/
  main.dart                     bootstrap widget, starts the ticker
  app.dart                      MaterialApp + theme
  models/
    geo_point.dart              haversine distance, bearing
    telemetry_sample.dart       immutable frame + LinkState
    telemetry_metric.dart       channel enum (label, unit, value, format)
    metric_series.dart          min/max/average/current summary
  simulation/
    telemetry_simulator.dart    seeded flight + link model
  state/
    telemetry_controller.dart   history, pause/resume/reset, ticker
  ui/
    dashboard_page.dart         responsive layout, header, controls, banner
    formatters.dart             clock, coordinates, latency, link labels
    theme.dart                  palette and Material theme
    widgets/
      metric_card.dart          instrument readout
      history_chart.dart        CustomPainter chart
      history_chart_card.dart   chart panel + metric chips
      status_cards.dart         position and link cards
      link_badge.dart           link pill
```

No third-party runtime dependencies beyond Flutter and Material: the chart, link model and all
formatting are written here.

## Testing

63 unit, widget, and painter tests covering the simulator, models, state
controller, and responsive UI:

- **Simulator (10)** — replay determinism per seed, tick interval and validation, battery monotonicity and clamping,
  altitude/speed envelope, ground-track distance consistent with reported speed, all three link
  states reachable within five minutes, `null` latency while lost.
- **Models (20)** — haversine distance (including longitude convergence and antipodal points),
  cardinal bearings, value equality, metric metadata and formatting, series statistics, never-zero
  chart range, trend sign, display formatters.
- **Controller (10)** — history cap, pause freezing, resume continuing the same clock, reset replaying
  the seed, pause semantics during reset, argument validation, idempotent disposal.
- **Widget (17)** — empty state, live values, link-loss banner, responsive breakpoints and overflow
  checks at five widths, metric switching and repaint, chart placeholder, wall-clock ticker, button
  and keyboard controls.
- **Painter (6)** — empty, single-point, flat and realistic series render without throwing;
  repaint only when inputs or colours change.

## Limitations

- **Simulated data only.** There is no MAVLink, WebSocket or sensor input, and the app never touches
  a real vehicle. The footer says so in the UI.
- No persistence: history and pause state live in memory and reset on reload.
- One fixed frame cadence (500 ms simulated, 500 ms wall clock). A hidden browser tab throttles
  timers, so the clock can lag if the tab is backgrounded.
- Link loss is simulated: the badge, banner and `—` latency change, but the seeded
  simulator keeps producing frames, so the numeric readouts keep moving. The
  banner says the readouts are simulated rather than received; nothing is held
  as a “last packet”.
- The web build uses Flutter's default CanvasKit CDN unless you pass
  `--no-web-resources-cdn`; the app itself still has no runtime network use.
- Seed and history length are constructor parameters with no in-app settings screen.
- No localisation, theming switch or accessibility audit beyond Material semantics on chips and
  buttons.
- Target platforms built here are web and macOS. Android/iOS runners are not included.

## License

MIT — see [LICENSE](LICENSE). Copyright (c) 2026 Cem C.
