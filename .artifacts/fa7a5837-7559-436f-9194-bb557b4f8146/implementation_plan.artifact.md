# Implementation Plan - Fix Build Failure (Java 25 Compatibility)

The build is failing with `java.lang.IllegalArgumentException: 25.0.2` because the current Kotlin DSL engine in Gradle is unable to parse the Java version "25.0.2" which is being used by the environment. This usually happens when using bleeding-edge or preview versions of Gradle, AGP, or Java.

## Proposed Changes

### [Android Build Configuration]

#### [MODIFY] [settings.gradle.kts](file:///E:/Aayush/flutter/BTCPL_tms-git/android/settings.gradle.kts)
- Revert AGP and Kotlin versions to more stable releases that are known to work with modern Java/Flutter setups.
- Suggested versions:
    - AGP: `8.5.1` (or latest stable `8.6.0`)
    - Kotlin: `1.9.24` (or `2.0.20` if using Kotlin 2.x)
- *Note: Using `8.11.1` and `2.2.20` is likely causing the incompatibility with the Kotlin DSL parser.*

#### [MODIFY] [gradle-wrapper.properties](file:///E:/Aayush/flutter/BTCPL_tms-git/android/gradle/wrapper/gradle-wrapper.properties)
- Downgrade Gradle to a stable version like `8.7` or `8.8`.
- *Note: `8.14` is an unreleased/preview version which may have bugs in its internal Kotlin engine.*

## User Review Required

> [!WARNING]
> These changes will downgrade your build tools to stable versions. If you intentionally upgraded to these preview versions for specific features (like future Android SDK support), please let me know. However, stable versions are highly recommended for release builds.

## Verification Plan

### Manual Verification
1. Apply the version downgrades.
2. Run `flutter clean`.
3. Run `flutter build apk --release`.
4. Verify that the "25.0.2" parsing error no longer occurs.
