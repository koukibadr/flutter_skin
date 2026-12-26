# flutter_skin

<p align="center">
  <img src="https://github.com/koukibadr/flutter_skin/blob/main/fskin_trans.png?raw=true" alt="FSkin Logo" width="120" />
</p>

<p align="center">
  <strong>Change what your users see.</strong>
</p>

<p align="center">
  <a href="https://pub.dev/packages/flutter_skin"><img src="https://img.shields.io/pub/v/flutter_skin.svg" alt="pub version"></a>
  <a href="https://pub.dev/packages/flutter_skin"><img src="https://img.shields.io/pub/likes/flutter_skin" alt="pub likes"></a>
  <a href="https://fskin.dev/docs"><img src="https://img.shields.io/badge/docs-fskin.dev-6C63FF" alt="documentation"></a>
  <a href="https://opensource.org/licenses/MIT"><img src="https://img.shields.io/badge/license-MIT-blue.svg" alt="MIT License"></a>
</p>

---

`flutter_skin` is a runtime skin engine for Flutter. It lets you define your app's theme (currently color scheme) remotely — in production, on real user devices, without shipping any updates.

You push a new skin from the [FSkin dashboard](https://app.fskin.dev). Every user running your app sees the change instantly — no rebuild, no review cycle, no restart required.

---

## Why flutter_skin ?

Theming system in mobile apps is super powerful but static. Once your app ships, its colors are locked in the binary. Changing a single button color means a full release cycle:

```
Code change → Build → Review → App Store approval → User update
```

`flutter_skin` cycle:
```
Dashboard publish → CDN update → Users see new colors  (~2 seconds)
```
You update the settings, your users see the change instantly.

Fully compliant with App Store and Google Play policies, since the app itself isn't changing, same codebase but different configuration. Perfect for:
- **White-label apps with multiple brands**
- **Seasonal themes (holidays, events)**
- **Emergency fixes**

---

## Getting Started

### 1. Create a project on FSkin

Sign up at [app.fskin.dev](https://app.fskin.dev), create a project, and copy your API key.

### 2. Add the package

```yaml
dependencies:
  flutter_skin: ^0.0.7
```

```bash
flutter pub get
```

### 3. Initialize before `runApp`

```dart
import 'package:flutter_skin/flutter_skin.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await FlutterSkin.init(
    apiKey: 'fsk_your_api_key_here',
  );

  runApp(const MyApp());
}
```

### 4. Wrap your app with `SkinProvider`

```dart
class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
        title: 'My App',
        theme: FlutterSkin.toThemeData(),
        home: const HomeScreen(),
      );
  }
}
```
That's it your app is FlutterSkin now.

**No wrapper needed nor additional setup, perfect for quick integration on built projects.**

---

## What FlutterSkin does

### Available Color Tokens

The current skin model supports a full Material-compatible color scheme:

| Token | Description |
|---|---|
| `skin.colors.primary` | Main brand color |
| `skin.colors.secondary` | Accent / secondary color |
| `skin.colors.background` | Page background |
| `skin.colors.surface` | Card / container background |
| `skin.colors.error` | Error states |
| `skin.colors.onPrimary` | Text/icon on primary color |
| `skin.colors.onSecondary` | Text/icon on secondary color |
| `skin.colors.onBackground` | Text/icon on background |
| `skin.colors.onSurface` | Text/icon on surface |
| `skin.colors.onError` | Text/icon on error color |
| `skin.colors.brightness` | `Brightness.light` or `Brightness.dark` |

These map directly to Flutter's `ColorScheme` — `FlutterSkin.toThemeData()` converts them automatically.

**Upcoming versions: more tokens and more customization**

### Dark Theme Support

The package now supports dark theme tokens and can automatically switch between light and dark themes based on the system settings. You can define a dark theme for your skin in the FSkin dashboard and publish it. The package will automatically switch between light and dark themes based on the system settings.

You can also read the active colors directly. `FlutterSkin.colorScheme(context)` returns the light or dark color scheme of your skin based on the app's current brightness:

```dart
final colors = FlutterSkin.colorScheme(context);

Container(
  color: colors.primary,
  child: Text('Hello', style: TextStyle(color: colors.onPrimary)),
);
```

If no skin is available, it falls back to Flutter's default light or dark color scheme.

### Fonts and Typography

The current skin model supports dynamic fonts and typography styles. You can setup a font or google font for your skin and the package will automatically update the font and typography styles based on SSE updates.

#### Custom Fonts
You can define a custom font for your skin and the package will automatically update the font and typography
- Setup your font file in your project and define it in your `pubspec.yaml` file.

```yaml
flutter:
  fonts:
    - family: CustomFont
      fonts:
        - asset: fonts/CustomFont-Regular.ttf
```

- Add your custom font to your skin in the FSkin dashboard and publish it.

#### Google Fonts
You can also define a google font for your skin and the package will automatically update the font and typography styles based on SSE updates.

- Add your google font to your skin in the FSkin dashboard and publish it.
- No other setup is required, the package will automatically fetch the google font and update the typography styles.

### Caching and Offline Support
The package caches the last fetched skin on the device, so your app will still have a consistent appearance even if the user is offline or the server is unreachable. The cache TTL is set to 3 days by default. In the future, you can customize it in the `FlutterSkin.init()` method.

### SSE (Server-Sent Events) Updates
The package uses SSE to listen for skin updates from the FSkin server. When a new skin is published, the package will automatically fetch the new skin and update the app's appearance in real-time, without requiring a restart or rebuild. This ensures that your users always see the latest skin without any manual intervention.

For fonts and typography updates, the package will automatically fetch the new font and update the typography styles based on SSE updates but the app will need to be restarted for the new font to take effect. This is because fonts are loaded at app startup and cannot be changed dynamically at runtime.

### Offline Fallback
You can also define a fallback skin that the package will use if fetching the remote skin fails (e.g., no internet, server error). This ensures your app always has a consistent appearance, even without connectivity:

```dart
return MaterialApp(
        title: 'My App',
        theme: FlutterSkin.toThemeData(
          fallbackTheme: ThemeData(
            colorScheme: ColorScheme.light(
              primary: Colors.blue,
              secondary: Colors.green,
              background: Colors.white,
              surface: Colors.grey[200]!,
              error: Colors.red,
              onPrimary: Colors.white,
              onSecondary: Colors.black,
              onBackground: Colors.black87,
              onSurface: Colors.black54,
              onError: Colors.white,
            ),
          ),
        ),
        home: const HomeScreen(),
      );

```

### Analytics

The package now collects lightweight usage analytics for your skins:

- **Device registration:** on first launch, the package generates a random device ID, caches it locally and registers it with FSkin. The ID isn't tied to the device hardware or to the user, only the platform (`android`, `ios`, `web` or `desktop`) is sent with it.
- **Skin fetch logging:** every skin fetch includes the device ID, so each fetch is logged for analytics.

Device registration is not a blocker. If it fails (no internet, server error, timeout), the skin is still fetched and applied as usual. No additional setup is required.

---

## Managing Skins

Skins are created and published from the [FSkin dashboard](https://app.fskin.dev):

- Create multiple skins per project (currently just 2 since we're actively developing the dashboard, but more will come)
- Edit theme typography with custom fonts or Google Fonts
- Publish a skin with one click — all connected apps update within seconds
- Clone an existing skin as a starting point
---

## Requirements

- Flutter `>=3.0.0`
- Dart `>=3.0.0`

---

## Additional Information

- 📖 **Documentation:** [docs.fskin.dev](https://docs.fskin.dev)
- 🎛️ **Dashboard:** [app.fskin.dev](https://app.fskin.dev)
- 🐛 **Issues:** [github.com/badrkouki/flutter_skin/issues](https://github.com/koukibadr/flutter_skin/issues)

---

## Our Heroes (contributors)

<a href="https://github.com/koukibadr/flutter_skin/graphs/contributors">
  <img src="https://contrib.rocks/image?repo=koukibadr/flutter_skin" />
</a>
