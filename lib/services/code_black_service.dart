import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../app.dart';
import '../screens/security/code_black_screen.dart';
import 'edge_tts_service.dart';

/// 🎭 "Code Black" — Visual Deterrence Simulation
///
/// Displays a visual deterrence screen inside Mortex only. It does not lock Android,
/// encrypt data, verify biometrics, or provide real device-theft protection.
/// Can be disarmed only via a secret voice override passphrase or hidden 4-tap corner sequence.
class CodeBlackService extends ChangeNotifier {
 CodeBlackService._();
 static final CodeBlackService instance = CodeBlackService._();

 bool _isArmed = false;
 int _breachAttemptCount = 0;
 DateTime? _activatedAt;

 static const List<String> disarmPassphrases = [
  'override alpha',
  'stand down mortex',
  'stand down',
  'mortex protocol',
  'mortex override',
  'alpha protocol',
  'disarm',
  'cancel lockdown',
  'stop code black',
  'emergency override',
  'mortex',
  'unlock',
 ];

 bool get isArmed => _isArmed;
 int get breachAttemptCount => _breachAttemptCount;
 DateTime? get activatedAt => _activatedAt;

 /// Arms Code Black visual simulation and displays the deterrence interface.
 Future<void> arm() async {
  if (_isArmed) return;
  _isArmed = true;
  _breachAttemptCount = 0;
  _activatedAt = DateTime.now();
  notifyListeners();
  HapticFeedback.heavyImpact();

  final navState = PrivateAgentApp.navigatorKey.currentState;
  if (navState != null) {
   unawaited(navState.push(
    MaterialPageRoute(builder: (_) => const CodeBlackScreen()),
   ));
  }

  unawaited(EdgeTtsService.instance.speak(
   'Görsel caydırma simülasyonu başladı. Android sistemi kilitlenmedi. Kapatmak için Override Alpha de veya acil kapatma alanına dokun.',
  ));
 }

 /// Disarms Code Black.
 Future<void> disarm() async {
  if (!_isArmed) return;
  _isArmed = false;
  _breachAttemptCount = 0;
  notifyListeners();
  HapticFeedback.mediumImpact();

  unawaited(EdgeTtsService.instance.speak(
   'Görsel simülasyon kapatıldı. Biyometrik doğrulama yapılmadı.',
  ));
 }

 /// Increments breach counter and emits alarming haptics when intruder touches screen.
 void recordIntruderTouch() {
  _breachAttemptCount++;
  notifyListeners();
  HapticFeedback.vibrate();
 }

 /// Checks if spoken phrase contains secret disarm passphrase.
 bool checkVoiceDisarm(String spokenText) {
  final lower = spokenText.toLowerCase();
  for (final pass in disarmPassphrases) {
   if (lower.contains(pass)) {
    disarm();
    return true;
   }
  }
  return false;
 }
}
