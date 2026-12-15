# Mortex implementation status

## Changes made in this completion pass

1. Restored the missing `android/app/src` tree from the supplied original `Mortex.zip`. The personality-updated archive had omitted the Android manifests, Kotlin bridge, accessibility service, notification listener, and Android resources.
2. Rebranded the visible app title, launcher label, main header, onboarding title, and key HUD/settings labels to Mortex. Internal Dart/Kotlin class and package names remain legacy-compatible to avoid a risky package-wide migration.
3. Made **Hey Mortex** the primary wake phrase and retained legacy Jarvis wake phrases as aliases so existing users do not lose voice activation.
4. Made Turkish the default Android speech-recognition locale and default neural/system TTS voice; legacy English JARVIS defaults migrate to Turkish. Added Turkish neural voice choices.
5. Added `SensitiveActionGuard`. Message sending, calls, publication/submission, payments, purchases, transfers, and deletion/similar destructive intents require an app-controlled foreground confirmation. Missing UI context or a denied dialog fails closed. Sensitive button labels are also checked during skill replay and coordinate taps when the target is available in the accessibility tree.
6. Changed Telegram authorization to deny-by-default. Empty allow-list disables remote control; the first unknown sender can no longer claim device ownership. The settings screen now makes the user explicitly configure trusted Chat IDs.
7. Removed silent front-camera capture from Sentry mode. Sentry now reports accelerometer movement only and states that no camera or microphone recording occurred.
8. Corrected Code Black: it is explicitly described as a visual simulation, not a real Android lock screen or security boundary. Fake logs no longer claim encryption, biometric verification, or data transmission.
9. Corrected Hermes default/evolved identity prompts. Removed the fictional JARVIS/Abuzar creator claims and the false assumption that the operator must be called “sir”. Added a final Mortex identity and safety override to the assembled system context.
10. Connected Chat-mode turns to the existing persistent conversation memory so recent chat context is restored after app restarts.
11. Added tests for sensitive-action classification, Telegram allow-list behavior, Mortex wake phrases, and updated the existing onboarding/voice assertions.
12. Moved the AI provider key and Telegram bot token to an Android Keystore-backed AES-256/GCM store. Legacy plaintext values are migrated on startup and removed from SharedPreferences after a successful encrypted write. Secret writes fail closed if the native secure-storage bridge is unavailable.
13. Disabled Android app backup so encrypted secret blobs cannot be restored to a different device without their original Keystore key.
14. Removed the unwanted formal address from user-facing Mortex responses and aligned the affected test expectations. Kept internal legacy class names and Jarvis wake aliases for compatibility.

## Still incomplete or requiring real-device integration

- Secure storage is now Android Keystore-backed, but it still requires physical-device testing (fresh install, upgrade migration, app restore disabled, key invalidation, and token read/write). Do not treat source implementation alone as a security audit.
- Agent verification: the loop observes the screen after each step, but not every operation has a deterministic postcondition. Add per-tool success criteria and stronger state verification.
- Coordinate-only UI actions can be ambiguous if Android does not expose an accessible label/bounds for the target. Keep confirmations enabled and prefer text-target actions.
- Wake-word listening is speech-recognition based, not a dedicated low-power on-device wake-word model. Background behavior depends on Android battery and microphone policies.
- Camera-based vision, Shizuku, overlay, notification listener, contacts/SMS, sensors, and device controls require physical-device testing and explicit permissions. Their presence in source does not mean they work on every device.
- Telegram remote tasks that require sensitive confirmation will fail closed while Mortex is backgrounded and cannot display the confirmation dialog.
- The Android Gradle wrapper scripts/JAR are absent from the supplied archive. Android Studio/Flutter may regenerate them; the README includes the regeneration command.
- Flutter/Dart/Android SDK/Gradle were not installed in this environment. No static analysis, unit test, or APK build result is claimed.

## Required verification on the development PC

```bash
flutter pub get
flutter analyze
flutter test
flutter build apk --debug
```

Then test on a physical device: normal chat, memory restore/wipe, wake phrase, Accessibility service enable/disable, harmless UI navigation, a denied sensitive action, an approved sensitive action, Telegram with an allow-listed ID, Telegram with an unknown ID, Sentry motion alert with camera permission denied, and Code Black simulation/disarm.

## PC Ollama bağlantısı (Android)

- Android istemcisine PC LAN adresi ayarı eklendi; Android `localhost` adresinin PC değil telefon olduğunu dikkate alır.
- Ollama `GET /api/tags` ile PC'deki kurulu modelleri listeler ve ayarlardan model seçtirir.
- Sohbet istekleri PC Ollama'nın OpenAI uyumlu `/v1/chat/completions` uç noktasına gider; API anahtarı gerekmez.
- Bağlantı adımları ve LAN güvenlik notları `docs/PC_OLLAMA_CONNECTION.md` dosyasında.
- Gerçek cihaz bağlantı testi ve Flutter build/test bu çalışma ortamında çalıştırılamadı.
