# Mortex — Android AI Assistant

Mortex is a Flutter/Android assistant with configurable OpenAI-compatible AI providers, Turkish-first personality, persistent conversation memory, voice input/output, and optional Android UI automation through the Accessibility Service.

## Current core

- **Mortex personality:** Turkish by default; playful, sarcastic, slang-friendly, and profanity-friendly in casual conversation. Serious topics automatically use a calmer tone.
- **AI providers:** OpenAI-compatible endpoints, including NVIDIA NIM and local Ollama, configured in Settings.
- **Chat:** Streaming responses with a bounded conversation history persisted between launches.
- **Memory:** Explicit facts/preferences and recent conversation turns; in-app delete and wipe controls remain available.
- **Agent:** Observe → plan one action → execute → observe again, with step limits and recovery handling.
- **Voice:** Android speech recognition and TTS, dependent on device support and microphone permission. Primary wake phrase: **Hey Mortex**; legacy Jarvis wake phrases remain accepted for migration.
- **Remote control:** Optional Telegram bridge. It is disabled unless one or more trusted Chat IDs are explicitly allow-listed.
- **Security:** High-impact actions require a foreground confirmation dialog. If the app cannot display the dialog, the action is denied. AI API keys and Telegram tokens are encrypted with AES-256/GCM using a key held by Android Keystore.

## Android setup

1. Install Flutter/Dart compatible with the SDK constraint in `pubspec.yaml`.
2. Open this folder in Android Studio or run `flutter pub get`.
3. Ensure Android SDK and platform tools are installed.
4. Run `flutter run` on a physical Android device for Accessibility, speech, camera, sensors, overlay, and notification-listener testing.
5. Configure the AI provider, endpoint, model, and API key in Mortex Settings. Do not hard-code API keys into source files or APK assets.
6. Enable only the Android permissions and special-access settings required by the features you intend to use.

The archive contains the Android app source. If Android Studio reports missing Gradle wrapper files, regenerate the Android platform wrapper with the matching Flutter SDK (`flutter create --platforms=android .`) and review the generated changes before building.

## Important safety notes

- Accessibility automation is powerful. Review the visible action plan and keep the app's confirmation gate enabled.
- Telegram remote control is **deny-by-default**; an unknown chat can never pair itself automatically.
- Sentry mode is motion-sensor-only. It does not silently activate the camera or microphone.
- Code Black is a Mortex-only visual deterrence simulation. It does not lock Android, encrypt data, or protect files from access.
- Cloud AI providers receive the prompts and context sent to them. Use local Ollama if you require offline inference.
- Secret storage is Android Keystore-backed. The encrypted preference blobs are excluded from Android backup because the device-bound Keystore key cannot be restored to another device. Test upgrade migration and secret read/write on a physical device before distribution.

## Verification status

Source-level changes and test cases are included. This working environment does not have Flutter, Dart, Android SDK, or Gradle installed, so `flutter analyze`, `flutter test`, and APK builds have **not** been executed here. Run the commands below on the development machine before installing the app:

```bash
flutter pub get
flutter analyze
flutter test
flutter build apk --debug
```

See [`docs/IMPLEMENTATION_STATUS.md`](docs/IMPLEMENTATION_STATUS.md) for what was repaired and what still needs device-level verification.

## APK from GitHub Actions

Pushing a commit to `main` starts the **Build Android APK** workflow. You can also start it manually from the repository's **Actions** tab. When the run finishes successfully, open the run, download the `mortex-apk` artifact, extract it, and install `app-release.apk` on your Android phone. Android may ask you to allow installs from the app used to open the APK.

The APK is built with the project's current debug signing configuration, which is suitable for personal testing but not for publishing to Google Play. Review the requested Android permissions and enable sensitive features, such as Accessibility and notification access, only if you intend to use them.

## PC Ollama bağlantısı

Android Mortex, aynı yerel ağdaki PC Ollama sunucusuna bağlanabilir. Kurulum ve güvenlik adımları için [`docs/PC_OLLAMA_CONNECTION.md`](docs/PC_OLLAMA_CONNECTION.md) dosyasına bakın.
