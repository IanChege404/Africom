---
name: flutter-build-errors
description: >
  Diagnose and fix Flutter build failures — especially Android/Gradle/Kotlin
  compilation errors, dependency conflicts, SDK version mismatches, and APK/AAB
  release build failures. Use this skill whenever the user shares a Flutter build
  log, mentions a Gradle task failure, sees "Unresolved reference" or
  "assembleRelease failed", has issues with `flutter build apk`, `flutter build
  appbundle`, `flutter run`, or `flutter pub get`, or asks why their Flutter
  project won't compile. Also trigger for errors from Kotlin, ProGuard/R8,
  multidex, signing configs, or package version conflicts.
---

# Flutter Build Error Diagnosis & Fix

## 1. Triage — Identify the Error Category

Read the full log and locate the first `> What went wrong:` block plus any `e:` or
`w:` prefixed lines. Classify the error into one of these categories:

| Category | Signature |
|---|---|
| **Gradle/Kotlin toolchain mismatch** | `Unresolved reference` in `FlutterPlugin.kt` or other Gradle internals |
| **Dependency conflict** | `Duplicate class`, `Could not resolve`, `version conflict` |
| **SDK / AGP version mismatch** | `compileSdkVersion`, `minSdkVersion`, AGP requires Gradle ≥ X |
| **Kotlin version incompatibility** | `Kotlin stdlib` errors, `ext.kotlin_version` |
| **Signing / keystore** | `keystore`, `signing config`, `jks` not found |
| **ProGuard / R8** | `Missing class`, `R8` in stacktrace |
| **Multidex** | `Cannot fit requested classes`, `65536 method` |
| **Flutter SDK outdated** | Errors inside `flutter/packages/flutter_tools/` |
| **pub/dependency** | `pubspec.yaml`, `flutter pub get` failed |

---

## 2. Category Playbooks

### 🔧 Gradle/Kotlin Toolchain Mismatch
**Symptoms:** `Unresolved reference: filePermissions`, `read`, `write`, `user`
inside `FlutterPlugin.kt` — errors are in Flutter's own tooling, not your code.

**Root cause:** Flutter SDK is too old (or too new) relative to the Gradle/AGP
version being used.

**Fix sequence:**
```bash
# Step 1 — upgrade Flutter first (resolves 90% of cases)
flutter upgrade
flutter clean
flutter build apk --release

# Step 2 — if upgrade unavailable, pin Gradle
# android/gradle/wrapper/gradle-wrapper.properties
distributionUrl=https\://services.gradle.org/distributions/gradle-8.3-all.zip
```
In `android/build.gradle`:
```groovy
classpath 'com.android.tools.build:gradle:8.1.0'
```

**Verify:**
```bash
flutter --version        # Flutter ≥ 3.19 for Gradle 8.3 compat
java -version            # Java 17 recommended for AGP 8+
```

---

### 🔧 Dependency / Version Conflicts
**Symptoms:** `Duplicate class kotlin.collections.jdk8.*`, `Could not resolve
com.example:lib:x.y.z`, `version conflict`.

**Fix sequence:**
```bash
flutter pub outdated          # See what's stale
flutter pub upgrade --major-versions   # Upgrade where possible
flutter pub deps              # Inspect full dependency tree
```

For duplicate Kotlin stdlib:
In `android/build.gradle`:
```groovy
configurations.all {
  resolutionStrategy {
    force "org.jetbrains.kotlin:kotlin-stdlib:1.9.0"
  }
}
```

---

### 🔧 SDK / AGP Version Mismatch
**Symptoms:** `Minimum supported Gradle version is X`, `compileSdkVersion must
be at least X`, `Android Gradle Plugin requires Java 17`.

**Key compatibility table:**

| AGP | Gradle | Java | compileSdk |
|-----|--------|------|------------|
| 8.0 | 8.0+ | 17+ | 33+ |
| 8.1 | 8.1+ | 17+ | 34+ |
| 8.3 | 8.4+ | 17+ | 34+ |

Edit `android/app/build.gradle`:
```groovy
android {
  compileSdkVersion 34
  defaultConfig {
    minSdkVersion 21
    targetSdkVersion 34
  }
}
```

---

### 🔧 Signing / Keystore Errors
**Symptoms:** `keystore file not found`, `signing config`, release build only.

Create `android/key.properties`:
```properties
storePassword=<password>
keyPassword=<password>
keyAlias=<alias>
storeFile=<path-to.jks>
```

Reference in `android/app/build.gradle`:
```groovy
def keystoreProperties = new Properties()
keystoreProperties.load(new FileInputStream(rootProject.file('key.properties')))

android {
  signingConfigs {
    release {
      keyAlias keystoreProperties['keyAlias']
      keyPassword keystoreProperties['keyPassword']
      storeFile file(keystoreProperties['storeFile'])
      storePassword keystoreProperties['storePassword']
    }
  }
  buildTypes {
    release { signingConfig signingConfigs.release }
  }
}
```

---

### 🔧 ProGuard / R8 Missing Classes
**Symptoms:** `Missing class`, `R8: ...`, only in `--release` builds.

Add rules to `android/app/proguard-rules.pro`:
```
-keep class com.example.yourpackage.** { *; }
-dontwarn com.some.library.**
```

Quick disable for testing (not for production):
```groovy
buildTypes {
  release {
    minifyEnabled false
    shrinkResources false
  }
}
```

---

### 🔧 Multidex
**Symptoms:** `Cannot fit requested classes in a single dex file`.

In `android/app/build.gradle`:
```groovy
android {
  defaultConfig {
    multiDexEnabled true
  }
}
dependencies {
  implementation 'androidx.multidex:multidex:2.0.1'
}
```

---

## 3. Universal First-Aid — Run Before Anything Else

When uncertain, run this full reset sequence:
```bash
flutter clean
rm -rf build android/.gradle android/app/build ~/.gradle/caches
flutter pub get
flutter build apk --release
```

If still failing, get more signal:
```bash
flutter build apk --release --verbose 2>&1 | tee build_log.txt
# Then search:
grep -E "^e:|FAILURE|> What went wrong" build_log.txt
```

---

## 4. Diagnosis Checklist

Before suggesting a fix, confirm:

- [ ] Paste of the **full error block** (`> What went wrong:` + any `e:` lines)
- [ ] Output of `flutter --version`
- [ ] Output of `java -version`
- [ ] Whether the error is **release-only** or also in debug
- [ ] Whether the error is in **Flutter internals** vs **project code**

If errors are inside `flutter/packages/flutter_tools/`, the fix is almost always
a Flutter SDK upgrade — not a project code change.

---

## 5. Response Format

When diagnosing a build error:
1. **State the category** clearly (e.g. "This is a Gradle/Kotlin toolchain mismatch")
2. **Explain root cause** in one sentence
3. **Give the fix** as runnable commands or copy-pasteable config blocks
4. **Give a verification step** so the user knows it worked
5. If multiple fixes are possible, order them from least invasive to most

Keep explanations concise — developers want to unblock themselves fast.