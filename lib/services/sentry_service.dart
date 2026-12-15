import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';

import 'personality_service.dart';
import 'settings_service.dart';
import 'telegram_service.dart';
import 'voice_service.dart';

/// Tactical Sentry Mode Anti-Theft Watchdog:
/// Uses device motion sensors to detect unexpected phone movement and sends
/// a transparent movement alert. It never activates the camera or records people.
class SentryService extends ChangeNotifier {
 SentryService._();
 static final SentryService instance = SentryService._();

 static const MethodChannel _channel = MethodChannel('com.privateagent/accessibility');

 bool _isArmed = false;
 bool get isArmed => _isArmed;

 bool _breachDetected = false;
 bool get breachDetected => _breachDetected;

 DateTime? _lastBreachTime;
 DateTime? get lastBreachTime => _lastBreachTime;

 /// Handles incoming native sentry call dispatched by [NativeBridgeService].
 Future<void> handleNativeCall(MethodCall call) async {
  if (call.method == 'onSentryMovementDetected') {
   await _handleBreach();
  }
 }

 Future<bool> armSentry() async {
  try {
   final success = await _channel.invokeMethod<bool>('startSentryMode') ?? false;
   _isArmed = success;
   _breachDetected = false;
   notifyListeners();

   if (success) {
    final msg = PersonalityService.instance.getSentryAck(arm: true);
    await VoiceService.instance.speak(msg);
   }
   return success;
  } catch (e) {
   debugPrint('[SentryService] Arm failed: $e');
   _isArmed = false;
   notifyListeners();
   return false;
  }
 }

 Future<bool> disarmSentry() async {
  try {
   await _channel.invokeMethod('stopSentryMode');
  } catch (e) {
   debugPrint('[SentryService] stopSentryMode channel warning: $e');
  }
  _isArmed = false;
  _breachDetected = false;
  notifyListeners();

  final msg = PersonalityService.instance.getSentryAck(arm: false);
  await VoiceService.instance.speak(msg);
  return true;
 }

 Future<void> toggleSentry() async {
  if (_isArmed) {
   await disarmSentry();
  } else {
   await armSentry();
  }
 }

 Future<void> _handleBreach() async {
  if (!_isArmed) return;
  _breachDetected = true;
  _lastBreachTime = DateTime.now();
  notifyListeners();

  HapticFeedback.heavyImpact();

  // 1. Imposing vocal deterrence
  const alertSpeech = 'Mortex güvenlik uyarısı: Telefonda beklenmeyen hareket algılandı. Kamera kullanılmadı.';
  unawaited(VoiceService.instance.speak(alertSpeech));

  // 2. Send a movement-only alert to the explicitly configured Telegram owner
  final settings = SettingsService.instance;
  final ownerChat = settings.telegramOwnerChatId;
  if (ownerChat.isNotEmpty) {
   final timeFormatted = DateFormat('yyyy-MM-dd HH:mm:ss').format(DateTime.now());
   final caption = '🚨 *MORTEX SENTRY ALERT*\n'
     '⚠️ *Beklenmeyen telefon hareketi algılandı.*\n'
     '⏱ *Zaman*: $timeFormatted\n'
     '🛡 *Durum*: Yalnızca hareket sensörü kullanıldı; kamera veya mikrofon kaydı alınmadı.';
   await TelegramService.instance.sendMessage(ownerChat, caption);
  }
 }
}

