# Kafalati mobile app

Flutter app for Android and iOS. Needs Flutter 3.50.2 or later.

```sh
flutter pub get
flutter run --dart-define=API_BASE_URL=http://10.0.2.2:4000
```

`10.0.2.2` is your computer as seen from the Android emulator, and is the default in debug builds.
Use `http://localhost:4000` on the iOS simulator. Release builds require an `https` address
and the signing key. See [deployment](../../docs/deployment.md#2-apk).

After changing a model: `dart run build_runner build`. After changing a text in `lib/l10n/*.arb`:
`flutter gen-l10n`. Commit the generated files.

On Windows, keep the repository in a short path such as `C:\dev\kafalati`. Flutter's tools fail
when a path is longer than 260 characters.
