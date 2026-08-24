# Performance & Quality — Tempo Live (Eagle)

This document highlights areas that typically affect performance and code quality in a Flutter app like this repository. It provides prioritized, actionable improvements and concrete measurement and verification steps.

## Summary (one-liner)

Focus on: 1) reducing memory/cpu and jank on lists and video playback, 2) improving network efficiency, 3) tightening asset sizes and caching, and 4) enforcing static analysis, tests and CI to prevent regressions.

## How to measure and baseline

- Profile with Flutter DevTools (CPU, Memory, Rendering). Use `flutter run --profile` and connect DevTools.
- Analyze release size: `flutter build appbundle --analyze-size`
- Use `flutter analyze` for static analysis errors.
- Run `flutter test` and collect coverage where appropriate.

Commands

```bash
# Run analyzer
flutter analyze

# Run unit & widget tests
flutter test

# Run in profile mode (connect DevTools)
flutter run --profile

# Build and analyze APK/AAB size
flutter build appbundle --analyze-size
flutter build apk --release
```

## Top performance & quality points (with fixes)

1) Video & media playback (High priority, medium effort)
- Symptoms: Jank when playing reels, high memory usage, long buffering times.
- Why: Large media, redundant decoding on the UI thread, aggressive preloading without eviction.
- Fixes:
  - Use lower-resolution thumbnails for lists and only load full video when necessary.
  - Move heavy decoding to background isolates (use compute/isolate) for pre-processing tasks.
  - Ensure `video_player` or custom players use buffering/quality controls. For Zego, follow SDK best-practices for buffer sizes and preloading.
  - Implement an LRU cache with size limits for video segments. Inspect `lib/src/core/cache/video_cache_manager.dart` and tune the eviction policy.
  - Consider hardware-accelerated decoders and native players (ExoPlayer on Android) or configure Zego to leverage them.

Files to inspect: `lib/reels_viewer/`, `lib/src/core/cache/`, `lib/zego/`

2) Image & SVGA/VAP asset size and caching (High priority, low-medium effort)
- Symptoms: Large APK size and slow list scrolling due to image decoding.
- Fixes:
  - Compress and resize images used in lists. Use WebP or optimized formats for thumbnails.
  - Use `const` where possible and avoid rebuilding image widgets unnecessarily.
  - Verify `image_cache_manager.dart` and `svg_cache_manager.dart` to ensure cache limits, in-memory vs disk, and eviction policy are appropriate.
  - Move very large assets to CDN and load via URLs instead of bundling in the app.

Files to inspect: `lib/src/core/cache/image_cache_manager.dart`, `assets/` folders, `pubspec.yaml` asset lists

3) Excessive widget rebuilds (High priority, low effort)
- Symptoms: Jank during fast UI changes, many setState calls for large subtrees.
- Fixes:
  - Mark widgets `const` where possible.
  - Replace heavy `setState` usage with BLoC/ValueNotifier/Provider for small granular updates.
  - Use `RepaintBoundary` around expensive widgets.
  - Profile rebuilds in DevTools (Widget rebuild stats) to find hotspots.

Files to inspect: `lib/reels_viewer/src/components/`, `lib/src/core/widgets/`

4) Network inefficiencies and repeated calls (High priority, medium effort)
- Symptoms: Redundant API calls, slow feed loading, battery/network usage.
- Fixes:
  - Implement request deduplication and caching on the Dio level (HTTP cache) using interceptors.
  - Paginate endpoints and lazy-load items (infinite scroll) instead of fetching everything.
  - Add retry policies with exponential backoff and circuit-breaker patterns for unstable endpoints.

Files to inspect: `lib/src/core/network/dio_factory.dart`, API calls in feature `repositories`

5) Memory leaks and missing dispose calls (High priority, low effort)
- Symptoms: Memory grows over time, crashes on long sessions.
- Fixes:
  - Ensure all Streams, controllers, and listeners are disposed of in BLoC and Widgets (`dispose()` implementations).
  - Use `WidgetsBindingObserver` carefully and remove listeners when not needed.

Files to inspect: BLoC files (e.g. `lib/reels_viewer/bloc/*`), custom controllers in features

6) Large dependency footprint & unused packages (Medium priority, low effort)
- Symptoms: App binary larger than necessary, more transitive deps.
- Fixes:
  - Run `flutter pub outdated` and `flutter pub deps --no-dev` to inspect dependencies.
  - Remove unused packages and prefer smaller alternatives.

Commands
```bash
flutter pub outdated
flutter pub deps --no-dev
```

7) Release build optimizations (High priority for production, low effort)
- Actions:
  - Enable R8/proguard and resource shrinking in `android/app/build.gradle` (release buildTypes): `minifyEnabled true` and `shrinkResources true`.
  - Provide proguard rules for native SDKs (Zego) to avoid stripping required classes.
  - Obfuscate and symbol-map for crash reporting if desired.

8) Logging & debug prints (Low priority, low effort)
- Symptoms: Excessive logs slow I/O and leak sensitive data.
- Fixes: Remove or gate debug logs behind a logger that is disabled in release builds.

9) Testing coverage & CI (Quality, high value)
- Why: Prevent regressions and improve code quality.
- Suggestions:
  - Add unit tests for use-cases and repository logic.
  - Add widget tests for key UI components like the reels list and player overlay.
  - Add an integration test for a simplified flow (open room, join, leave).
  - Build a GitHub Actions workflow to run `flutter analyze`, `flutter test`, and a release smoke build on PRs.

Example GitHub Actions steps
```yaml
# (high level) - Run on PR
- name: Analyze
  run: flutter analyze

- name: Test
  run: flutter test --coverage

- name: Build debug apk
  run: flutter build apk --debug
```

10) Static analysis & linting rules (Quality, low effort)
- Actions:
  - Tighten `analysis_options.yaml` with recommended lints (flutter_lints) and enable warnings-as-errors in CI.
  - Keep formatting consistent with `dart format .` in pre-commit hooks.

## Prioritized action plan (3 sprints)

Sprint 1 (high impact, 1–2 weeks):
- Profile app in DevTools, identify hotspots
- Fix obvious missing disposes and remove debug prints
- Add pagination and deduplication for feed/API
- Compress/replace large images used in lists

Sprint 2 (medium impact, 2–3 weeks):
- Implement better video preloading & caching strategy
- Tune cache managers, add disk-backed LRU for videos
- Add analyzer + tests in CI pipeline

Sprint 3 (lower priority but important):
- Remove unused dependencies and shrink release builds (R8, resource shrinking)
- Add integration tests for a critical user flow

## Where to look in this repo (specific paths)

- Video & reels: `lib/reels_viewer/` and `lib/reels_viewer/src/components/`
- Caching implementations: `lib/src/core/cache/` (image/video/svga/vap)
- Network: `lib/src/core/network/dio_factory.dart`
- DI & initialization: `lib/src/core/services/dependency_injection_service.dart`
- Native SDK wrappers: `lib/zego/` and native `android/`, `ios/` folders

## Measurement & verification checklist

- Baseline metrics (before changes):
  - Average frame time and jank counts from DevTools
  - Memory usage during long sessions
  - Release APK/AAB size (MB)

- After each change, re-run the same profiling steps and collect numbers. Keep changes small and revert if they regress metrics.

## Quick references and commands

- Profile & DevTools: `flutter run --profile` -> open DevTools
- Analyze release size: `flutter build appbundle --analyze-size` and open the generated size analysis
- Lint & analyze: `flutter analyze`
- Tests: `flutter test`
- Dependencies: `flutter pub outdated`

## Final notes

Start with profiling and then apply the high-impact fixes listed above. If you want, I can open a follow-up PR to:
- add a CI workflow (GitHub Actions) with `analyze` and `test` steps,
- add basic instrumentation to collect baseline metrics,
- or create a small change (e.g., make a heavy widget const) and show the measured improvement.
