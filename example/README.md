# una component library

The source of <https://una.serverpod.dev/>: a showcase, a page for every
component with live previews and their source, guides, and a theme editor
that restyles it all live.

For a minimal app, see [example.md](example.md). For whole apps built with
`una`, see [Una Social](https://social.unakit.dev/),
[Una Cowork](https://cowork.unakit.dev/),
[Una Banking](https://banking.unakit.dev/) and
[Una Dating](https://dating.unakit.dev/), each with its source at
`github.com/serverpod/una_<name>`.

## Running it

```bash
cd example
flutter pub get
flutter run -d chrome
```

It also runs on macOS, Windows, Linux, iOS and Android. The copy that ships
in the package on pub.dev has no platform folders, so run
`flutter create --platforms=web .` in it first, or clone the repository.

- **Fonts.** The app loads its fonts from Google Fonts at runtime
  (`google_fonts`), so on macOS it needs network access. `macos/` is not
  committed: after `flutter create --platforms=macos .`, add
  `com.apple.security.network.client` to
  `macos/Runner/DebugProfile.entitlements` and
  `macos/Runner/Release.entitlements`.
- **Driving the app from tools.** `test_driver/app.dart` enables the Flutter
  Driver extension:

  ```bash
  flutter run -t test_driver/app.dart
  ```

  Doc previews contain spinners that never stop, so turn frame syncing off
  (`set_frame_sync: false`) before sending driver commands.

## Layout

| Path | Contents |
| --- | --- |
| `lib/main.dart` | Entry point and the app-wide theme, built from the editor's configuration. |
| `lib/common/` | The app shell (which docks the theme editor beside the page), the app-wide state, and the theme editor. |
| `lib/showcase/` | The showcase page the app opens on, and the list of apps built with `una`. |
| `lib/screens/` | The component library browser. |
| `lib/docs/` | The docs pages, their registry, and one runnable file per example under `examples/`. Each example is also bundled as an asset, so the code shown is the code that runs. |
| `assets/images/` | The photos, portraits, logos and app icons the pages show. |
| `test/` | The example's tests, including `example_md_test.dart`, which keeps `example.md` compiling. |
