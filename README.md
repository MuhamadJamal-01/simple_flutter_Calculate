# Titanium Calc Pro (simple_flutter_test)

A polished-looking Flutter calculator demo app with scientific functions, history, and a Material 3 themed UI.

This repository is a small demo project used for experimenting with UI, theming, and a simple expression parser.

## Features
- Basic and scientific calculator buttons (sin, cos, tan, log, sqrt, π, e)
- Expression entry and lightweight parser/evaluator
- Result history with a bottom sheet
- Dark / Light theme toggle (Material 3)
- Simple, single-file implementation for quick iteration

## Getting started
Prerequisites:
- Flutter SDK (stable) installed and on your PATH
- macOS / Windows / Linux developer tooling as needed for your target platform

Install dependencies:

```bash
flutter pub get
```

Run the app (debug):

```bash
flutter run
```

Run static analysis:

```bash
flutter analyze
```

Run tests:

```bash
flutter test
```

## Project layout
- `lib/main.dart` — main app UI and a small `ExpressionParser` evaluator
- `test/widget_test.dart` — basic widget test updated to launch the app
- `pubspec.yaml` — dependencies and project metadata

## Notes & limitations
- The expression parser is intentionally small and limited; it handles simple single-operator or single-function expressions and is not production-ready. Use a proper math expression library for complex needs.
- Some UI color adjustments use Material 3 color roles; adjust `ThemeData` in `lib/main.dart` to change the look.

## Contributing
Feel free to open issues or PRs. For substantial changes, please include tests and keep changes focused.

## License
This project has no license specified. Add a `LICENSE` file if you want to make the project open-source.

