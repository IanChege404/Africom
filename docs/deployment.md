# Deployment

## Prerequisites

| Tool | Version | Purpose |
|------|---------|---------|
| Flutter | 3.2.0+ | Framework |
| Dart | 3.0.0+ | Language |
| Xcode | 14.0+ | iOS builds |
| Android Studio | 2022.1+ | Android builds |
| Java | 17+ | Gradle (AGP 8+) |
| CocoaPods | 1.14+ | iOS dependencies |

## Environment Setup

```bash
# Clone
git clone <repo-url>
cd Africom

# Install dependencies
flutter pub get

# Generate localization files
flutter gen-l10n

# Copy environment variables
cp .env.example .env
# Edit .env with your values

# Run
flutter run
```

## Build Commands

### Android

```bash
# Debug APK
flutter build apk --debug

# Release APK
flutter build apk --release

# Release AAB (Google Play)
flutter build appbundle --release

# Obfuscated release (recommended)
flutter build apk --release --obfuscate --split-debug-info=build/debug-info
```

### iOS

```bash
# Debug
flutter build ios --debug

# Release
flutter build ios --release

# Obfuscated release
flutter build ios --release --obfuscate --split-debug-info=build/debug-info
```

### Web

```bash
flutter build web --release
```

## App Configuration

### Android

**File:** `android/app/build.gradle`

| Config | Value | Notes |
|--------|-------|-------|
| compileSdkVersion | 34 | Android 14 |
| minSdkVersion | 21 | Android 5.0 |
| targetSdkVersion | 34 | Android 14 |
| applicationId | `com.africommerce.app` | Change to your package |
| versionCode | 1 | Increment per release |
| versionName | 1.0.0 | Semantic versioning |

### iOS

**File:** `ios/Runner/Info.plist`

| Key | Value | Notes |
|-----|-------|-------|
| CFBundleDisplayName | Afri Commerce | App name on home screen |
|MinimumOSVersion | 12.0 | iOS 12+ |
| CFBundleShortVersionString | 1.0.0 | Match pubspec.yaml |

## App Signing

### Android

1. Generate keystore:
   ```bash
   keytool -genkey -v -keystore android/app/upload-keystore.jks \
     -keyalg RSA -keysize 2048 -validity 10000 -alias upload
   ```

2. Create `android/key.properties`:
   ```properties
   storePassword=<password>
   keyPassword=<password>
   keyAlias=upload
   storeFile=upload-keystore.jks
   ```

3. Update `android/app/build.gradle` to reference key.properties.

4. **Never commit `key.properties` or `.jks` files.**

### iOS

1. Open `ios/Runner.xcworkspace` in Xcode
2. Set signing team and provisioning profile
3. For App Store: Use distribution certificate and provisioning profile

## Release Process

### Pre-Release Checklist

- [ ] All tests pass (`flutter test`)
- [ ] No analysis errors (`flutter analyze`)
- [ ] Code formatted (`dart format lib/ --line-length 80`)
- [ ] Version bumped in `pubspec.yaml`
- [ ] CHANGELOG.md updated
- [ ] Debug banners removed (`debugShowCheckedModeBanner: false`)
- [ ] Logging disabled (`debugPrint` only in debug mode)
- [ ] Environment variables set for production
- [ ] API endpoints pointing to production
- [ ] App icons updated for both platforms
- [ ] Splash screen configured
- [ ] Obfuscation enabled for release builds

### Version Bumping

**File:** `pubspec.yaml`

```yaml
version: 1.2.0+45
#              ^   ^
#              |   └── Build number (increment per release)
#              └────── Semantic version (major.minor.patch)
```

- **Major:** Breaking changes, new payment flows, database migrations
- **Minor:** New features, new screens, new providers
- **Patch:** Bug fixes, UI polish, performance improvements

### Store Submission

#### Google Play Store
1. Build AAB: `flutter build appbundle --release --obfuscate --split-debug-info=build/debug-info`
2. Upload to Google Play Console
3. Complete store listing (description, screenshots, feature graphic)
4. Set content rating and target audience
5. Review and publish

#### Apple App Store
1. Build iOS: `flutter build ios --release --obfuscate --split-debug-info=build/debug-info`
2. Archive in Xcode (Product → Archive)
3. Upload to App Store Connect
4. Complete store listing
5. Submit for review

## CI/CD (Recommended Setup)

### GitHub Actions

```yaml
# .github/workflows/ci.yml
name: CI
on: [push, pull_request]
jobs:
  test:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4
      - uses: subosito/flutter-action@v2
        with:
          flutter-version: '3.2.0'
      - run: flutter pub get
      - run: flutter analyze
      - run: flutter test --coverage
```

### Fastlane (Optional)

```ruby
# android/fastlane/Fastfile
default_platform(:android)
platform :android do
  lane :deploy do
    gradle(task: "bundle", build_type: "Release")
    upload_to_play_store(track: "internal")
  end
end
```

## Performance Benchmarks

Tested on Pixel 4a (mid-range Android):

| Metric | Target | Actual |
|--------|--------|--------|
| Home Screen Load | <2s | 1.2s |
| Product Grid Scroll | 60fps | 60fps |
| Cart Calculation | <100ms | 45ms |
| Image Load (5G) | <1.5s | 0.8s |
| APK Size | <100MB | ~85MB |

## Troubleshooting

### Build Fails on Android
See `.github/build-fix-skill.md` for comprehensive Flutter build error diagnosis.

### iOS Build Fails
```bash
cd ios && pod install && cd ..
flutter clean
flutter pub get
flutter build ios
```

### Hot Reload Not Working
```bash
flutter run --hot --verbose
```
