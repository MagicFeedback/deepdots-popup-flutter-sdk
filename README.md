# deepdots_popups

Deepdots popups and surveys for Flutter apps. The plugin wraps the native Deepdots SDK for Android
and iOS: targeting, triggers, sessions, analytics and the survey UI all run in the native SDK. The
plugin exposes them to Dart and connects them to Flutter's navigation and app lifecycle.

| | |
|---|---|
| Native SDK | `0.8.2` (Android: Maven Central; iOS: Swift Package Manager or CocoaPods) |
| Flutter | 3.24 or later (Dart 3.5) |
| Android | minSdk 24, compileSdk 36 (apps from Flutter 3.24–3.32 need a newer Android toolchain, see [INSTALL.md](INSTALL.md)) |
| iOS | 13.0 or later (Swift Package Manager from Flutter 3.41; CocoaPods on all) |

## Install

From git, pinned to a release tag:

```yaml
dependencies:
  deepdots_popups:
    git:
      url: https://github.com/MagicFeedback/deepdots-popup-flutter-sdk.git
      ref: v1.3.2
```

On iOS, exclude the Intel simulator architecture (one line in two xcconfig files, or a few lines
in the Podfile). [INSTALL.md](INSTALL.md) explains this step and the rest of the setup.

## Quick start

```dart
import 'package:deepdots_popups/deepdots_popups.dart';
import 'package:flutter/material.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await DeepdotsPopups.init(key: '<your app key>'); // Integrations › Analytics
  runApp(MaterialApp(
    // Reports named routes to the SDK: page targeting, time on page and exit triggers.
    navigatorObservers: [DeepdotsNavigatorObserver()],
    routes: {...},
  ));
}

// Popups configured on an event or a click:
DeepdotsPopups.triggerEvent('purchase_completed');
DeepdotsPopups.triggerClick('help-button');

// What happens with them:
DeepdotsPopups.events.listen((e) => print(e.type)); // popup_shown, popup_clicked, survey_completed
```

The app lifecycle (foreground and background) and uncaught Dart errors are handled by the plugin.
Scroll triggers need the scrollable body wrapped in `DeepdotsScrollListener`.

## Automatic tracking

After `init()` the plugin picks up these signals with no extra code. Each one can be turned off:

```dart
await DeepdotsPopups.init(
  key: '<your app key>',
  autoTrack: const DeepdotsAutoTrack(errors: false), // the others stay on
);
```

| Flag | What the plugin does | With `false` |
|---|---|---|
| `lifecycle` | Session start and end from `AppLifecycleListener`. | Nothing; call the native lifecycle yourself. |
| `screens` | `DeepdotsNavigatorObserver` reports named routes. | The observer sends nothing; use `setPath()`. |
| `scroll` | `DeepdotsScrollListener` reports scroll depth. | The listener sends nothing; use `onScroll()`. |
| `errors` | Reports uncaught Dart errors (`FlutterError.onError` and `PlatformDispatcher.instance.onError`). | No error handler is installed. |
| `clicks` | Same name as in the other Deepdots SDKs. Flutter has no automatic clicks: use `triggerClick()`. | No change. |

Errors: the plugin installs its handlers once, in the first `init()`, and always calls the handlers
that were set before (Sentry, Crashlytics, your own), so they keep receiving every error. Call
`init()` after those tools are set up. If your handlers already call `DeepdotsPopups.reportError`,
the same error is sent only once. `reportError` stays for errors you catch yourself.

If your app runs inside `runZonedGuarded` (the older Sentry and Crashlytics setup), uncaught async
errors go to that zone's handler and never reach `PlatformDispatcher.onError`, so the plugin does
not see them. Call
`DeepdotsPopups.reportError(error, stackTrace: stack, severity: 'fatal', handled: false)` from the
zone handler, or move to `PlatformDispatcher.instance.onError`, which both tools now recommend.

## API

| Call | What it does |
|---|---|
| `init(key:, userId:, language:, environment:, trackingEnabled:, …)` | Starts the SDK and loads the popups of the account. `key` is the app key of your Analytics: one key for analytics, popups and contacts. The old `publicKey`, `analyticsPublicKey` and `analyticsIntegration` still work and win when passed. |
| `setPath(path)` | Reports the current screen when you do not use named routes. |
| `triggerEvent(name)` / `triggerClick(id)` | Shows the popup configured on that event or click, if the user is eligible. |
| `triggerSurvey(surveyId)` | Shows a survey's popup, respecting targeting and cooldown. |
| `show(surveyId, productId)` / `showByPopupId(id)` | Shows a popup right away, without triggers or targeting. |
| `close()` | Closes the popup on screen. |
| `reportError(error, stackTrace:)` | Reports an error you caught. Uncaught errors are reported on their own. |
| `setUserId(id)` / `setLanguage(code)` / `setTrackingEnabled(on)` | Identity, language of the next popup and consent. |
| `track(name, params)`, `setMetric`, `trackFunnelStep`, `trackSearch`, … | Product analytics events, sent with the user's session. |
| `events` | Stream of `DeepdotsEvent` (`popup_shown`, `popup_clicked`, `survey_completed`). |

## Known limitations

- A dialog or bottom sheet drawn by Flutter (`showDialog`, `showModalBottomSheet`) does not hold a
  popup back: the native SDK waits only for native dialogs, so a popup on a timer (for example 5 s
  after launch) can open over your own consent dialog. If your app asks for consent at start, call
  `DeepdotsPopups.init()` after the user answers it.
- `setLanguage` changes the texts from the next popup on. The language of analytics is set in
  `init()`.

## Example

[`example/`](example) is a small shop app that uses every feature of the plugin against a Deepdots
test account. [example/README.md](example/README.md) explains how to run it.

## Documentation

Full guide: [docs.deepdots.com/popup-flutter](https://docs.deepdots.com/popup-flutter/). Issues:
[GitHub](https://github.com/MagicFeedback/deepdots-popup-flutter-sdk/issues).

## License

Apache License 2.0, see [LICENSE](LICENSE).
