import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:private_agent/services/personality_service.dart';
import 'package:private_agent/services/settings_service.dart';

void main() {
 setUp(() { SharedPreferences.setMockInitialValues({}); });
 group('Mortex profiles', () {
  test('Dark Mortex prompt requires scoped, per-action approval', () async {
   await PersonalityService.instance.setArchetype(PersonalityArchetype.darkMortex);
   final prompt = PersonalityService.instance.buildPersonaPrompt();
   expect(prompt, contains('her ayrı işlem için kullanıcıdan'));
   expect(prompt, contains('yalnızca sahip olunan'));
   expect(prompt, contains('hizmet engelleme yok'));
  });

  test('Speed profile limits output token budget', () async {
   await SettingsService.instance.init();
   await PersonalityService.instance.setArchetype(PersonalityArchetype.speed);
   expect(SettingsService.instance.effectiveMaxTokens, lessThanOrEqualTo(256));
  });
 });
}
