# Motion & Code — Flutter

One mobile gallery containing every Flutter animation study in this repository.
The gallery is ordered newest first; selecting a poster launches a fresh copy of
that animation.

## Run

```sh
flutter pub get
flutter run
```

The app targets iOS and Android in portrait orientation.

## Regenerate gallery posters

```sh
flutter test tool/generate_previews_test.dart --update-goldens
```
