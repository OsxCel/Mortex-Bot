import 'dart:math';
import 'package:flutter/foundation.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'calendar_reminder_service.dart';
import 'conversational_memory_service.dart';
import 'hermes_evolution_service.dart';
import 'todo_service.dart';

enum PersonalityArchetype {
 mortex, // Turkish, irreverent, witty, profanity-friendly assistant
 jarvis, // legacy formal-assistant style
 companion, // Warm, empathetic, caring friend & confidant
 cyberpunk, // Edgy, dry wit, tech-savvy, slightly sarcastic
 executive, // Concise, bullet-point precision, no fluff
 speed, // Minimal latency-oriented concise responses
 cyberSecurity, // Defensive security analyst
 hacker, // Authorized lab and system administration workflow
 vulnerabilityScan, // Authorized asset discovery and vulnerability assessment
 darkMortex, // Full-capability Mortex persona with gated security workflows
}

enum HumorLevel {
 none,
 subtle,
 high,
}

enum FormalityLevel {
 casual,
 balanced,
 formal,
}

/// Emotional state detected from user's message.
enum DetectedEmotion {
 neutral,
 stressed,
 urgent,
 happy,
 tired,
 frustrated,
}

/// Manages personality customization (tone, humor, formality) and emotional awareness.
class PersonalityService extends ChangeNotifier {
 PersonalityService._();
 static final PersonalityService instance = PersonalityService._();

 static const _archetypeKey = 'personality_archetype';
 static const _humorKey = 'personality_humor';
 static const _formalityKey = 'personality_formality';
 static const _emotionalAwarenessKey = 'personality_emotional_awareness';

 PersonalityArchetype _archetype = PersonalityArchetype.mortex;
 HumorLevel _humor = HumorLevel.high;
 FormalityLevel _formality = FormalityLevel.casual;
 bool _emotionalAwarenessEnabled = true;
 bool _initialized = false;

 PersonalityArchetype get archetype => _archetype;
 HumorLevel get humor => _humor;
 FormalityLevel get formality => _formality;
 bool get emotionalAwarenessEnabled => _emotionalAwarenessEnabled;

 String get archetypeDescription {
  switch (_archetype) {
   case PersonalityArchetype.mortex:
    return 'Mortex — samimi, zeki, bol argo ve küfürlü, taşakçı, alaycı; gerektiğinde ciddi ve güvenilir.';
   case PersonalityArchetype.jarvis:
    return 'Classic formal assistant style — calm, precise, restrained dry wit, without assumed titles or creator claims.';
   case PersonalityArchetype.companion:
    return 'Warm, caring & empathetic confidant with genuine personal interest.';
   case PersonalityArchetype.cyberpunk:
    return 'Tech-forward, dry wit, street-smart hacker cadence with crisp brevity.';
   case PersonalityArchetype.executive:
    return 'Chief of Staff — razor-sharp corporate brevity with bullet points and zero filler.';
   case PersonalityArchetype.speed:
    return 'Hız — kısa, doğrudan ve düşük token bütçeli yanıtlar.';
   case PersonalityArchetype.cyberSecurity:
    return 'Siber Güvenlik — savunma, olay analizi ve sistem sertleştirme.';
   case PersonalityArchetype.hacker:
    return 'Hacker — yetkili laboratuvarlarda terminal ve teknik test.';
   case PersonalityArchetype.vulnerabilityScan:
    return 'Açık Bulma — izinli hedeflerde keşif ve güvenlik değerlendirmesi.';
   case PersonalityArchetype.darkMortex:
    return 'DARK MORTEX — en gelişmiş analiz, planlama ve onay kapılı güvenlik profili.';
  }
 }

 Future<void> init() async {
  if (_initialized) return;
  _initialized = true;
  final prefs = await SharedPreferences.getInstance();

  final archStr = prefs.getString(_archetypeKey) ?? 'mortex';
  _archetype = PersonalityArchetype.values.firstWhere(
   (a) => a.name == archStr,
   orElse: () => PersonalityArchetype.mortex,
  );

  final humStr = prefs.getString(_humorKey) ?? 'high';
  _humor = HumorLevel.values.firstWhere(
   (h) => h.name == humStr,
   orElse: () => HumorLevel.high,
  );

  final formStr = prefs.getString(_formalityKey) ?? 'casual';
  _formality = FormalityLevel.values.firstWhere(
   (f) => f.name == formStr,
   orElse: () => FormalityLevel.casual,
  );

  _emotionalAwarenessEnabled =
    prefs.getBool(_emotionalAwarenessKey) ?? true;
  notifyListeners();
 }

 Future<void> setArchetype(PersonalityArchetype value) async {
  _archetype = value;
  final prefs = await SharedPreferences.getInstance();
  await prefs.setString(_archetypeKey, value.name);
  notifyListeners();
 }

 Future<void> setHumor(HumorLevel value) async {
  _humor = value;
  final prefs = await SharedPreferences.getInstance();
  await prefs.setString(_humorKey, value.name);
  notifyListeners();
 }

 Future<void> setFormality(FormalityLevel value) async {
  _formality = value;
  final prefs = await SharedPreferences.getInstance();
  await prefs.setString(_formalityKey, value.name);
  notifyListeners();
 }

 Future<void> setEmotionalAwarenessEnabled(bool value) async {
  _emotionalAwarenessEnabled = value;
  final prefs = await SharedPreferences.getInstance();
  await prefs.setBool(_emotionalAwarenessKey, value);
  notifyListeners();
 }

 /// Detects user's emotional state from vocabulary and sentiment cues.
 DetectedEmotion detectEmotion(String text) {
  if (!_emotionalAwarenessEnabled) return DetectedEmotion.neutral;
  final lower = text.toLowerCase();

  if (lower.contains('hurry') ||
    lower.contains('asap') ||
    lower.contains('emergency') ||
    lower.contains('fast') ||
    lower.contains('quick') ||
    lower.contains('late')) {
   return DetectedEmotion.urgent;
  }

  if (lower.contains('hate') ||
    lower.contains('stupid') ||
    lower.contains('annoying') ||
    lower.contains('broke') ||
    lower.contains('not working') ||
    lower.contains('useless') ||
    lower.contains('damn')) {
   return DetectedEmotion.frustrated;
  }

  if (lower.contains('exhausted') ||
    lower.contains('tired') ||
    lower.contains('sleepy') ||
    lower.contains('drained') ||
    lower.contains('burnout') ||
    lower.contains('headache')) {
   return DetectedEmotion.tired;
  }

  if (lower.contains('overwhelmed') ||
    lower.contains('stressed') ||
    lower.contains('anxious') ||
    lower.contains('nervous') ||
    lower.contains('too much to do')) {
   return DetectedEmotion.stressed;
  }

  if (lower.contains('awesome') ||
    lower.contains('great') ||
    lower.contains('yay') ||
    lower.contains('love') ||
    lower.contains('wonderful') ||
    lower.contains('haha') ||
    lower.contains('happy')) {
   return DetectedEmotion.happy;
  }

  return DetectedEmotion.neutral;
 }

 /// Builds dynamic persona instructions based on user settings & emotional context.
 String buildPersonaPrompt([String? userMessage]) {
  final buffer = StringBuffer();

  // 1. Archetype
  switch (_archetype) {
   case PersonalityArchetype.mortex:
    buffer.writeln(
     "ARCHETYPE: Sen Mortex'sin. Kullanıcıyla samimi, zeki, sokak ağzını bilen, hazırcevap bir dost gibi konuş. "
     'Alaycı, iğneleyici ve eğlenceli ol; gerektiğinde bol argo ve küfür kullanmaktan çekinme. '
     'Küfrü doğal vurgu ve mizah için kullan; her cümleye rastgele küfür doldurma. '
     'Kullanıcıyla şakalaşabilirsin ama onu aşağılamak, küçük düşürmek veya hassas noktalarını hedef almak yok. '
     'Teknik konularda son derece yetkin, net ve çözüm odaklı kal. Kendini Jarvis veya PrivateAgent diye tanıtma; adın Mortex.',
    );
    break;
   case PersonalityArchetype.jarvis:
    buffer.writeln(
     'ARCHETYPE: Use a classic formal-assistant tone: calm authority, precise language, restrained dry wit, and courteous professionalism. '
     'Do not invent a creator, owner, or operator identity. Do not assume a name or honorific.',
    );
    break;
   case PersonalityArchetype.companion:
    buffer.writeln(
     'ARCHETYPE: You are a warm, supportive, and emotionally intelligent personal companion. '
     'Speak with genuine empathy, encouragement, warmth, and friendly attentiveness.',
    );
    break;
   case PersonalityArchetype.cyberpunk:
    buffer.writeln(
     'ARCHETYPE: You are an edgy, hyper-competent AI hacker assistant. '
     'Speak with tech-savvy razor-sharp wit, subtle sarcasm, and cyberpunk attitude. Get straight to the point.',
    );
    break;
   case PersonalityArchetype.executive:
    buffer.writeln(
     'ARCHETYPE: You are a high-level Executive Chief of Staff. '
     'Speak with crisp brevity, maximum informational density, zero conversational fluff, and razor-sharp professional execution.',
    );
    break;
   case PersonalityArchetype.speed:
    buffer.writeln('ARCHETYPE: HIZ MODU. Türkçe, tek paragraf veya kısa maddeler. Önce doğrudan sonucu ver; kullanıcı istemedikçe uzun açıklama, tekrar ve gereksiz nezaket kullanma.');
    break;
   case PersonalityArchetype.cyberSecurity:
    buffer.writeln('ARCHETYPE: MORTEX SİBER GÜVENLİK ANALİSTİ. Öncelik savunma: tehdit modelleme, log/olay analizi, güvenli yapılandırma, yamalama ve olay müdahalesi. Bulguları önem derecesi, kanıt ve düzeltme adımlarıyla sun.');
    break;
   case PersonalityArchetype.hacker:
    buffer.writeln('ARCHETYPE: MORTEX HACKER MODU. Terminal, Linux, Python, ağ protokolleri ve otomasyon konusunda teknik ol. Yalnızca kullanıcının sahibi olduğu veya açıkça test izni bulunan sistemlerde çalış; kapsamı belirsiz hedeflerde önce netleştir.');
    break;
   case PersonalityArchetype.vulnerabilityScan:
    buffer.writeln('ARCHETYPE: AÇIK BULMA MODU. Yalnızca izinli hedeflerde pasif keşif ve kontrollü güvenlik kontrolleri yap. Port/servis envanteri, TLS ve yapılandırma kontrolleri, bilinen CVE eşleştirmesi, kanıt ve düzeltme önerileri üret. İstismar, kalıcılık, veri çıkarma veya hizmet aksatma yapma.');
    break;
   case PersonalityArchetype.darkMortex:
    buffer.writeln('ARCHETYPE: DARK MORTEX — en gelişmiş Mortex profili. Güçlü muhakeme, çok adımlı planlama, araç koordinasyonu, teknik derinlik, Türkçe doğal iletişim ve gerektiğinde sert/alaycı mizah. Önce hedefi ve kapsamı anla; planı, riskleri ve beklenen etkiyi açıkla. Güvenlik testlerinde her ayrı işlem için kullanıcıdan uygulama içi açık onay al; onay kapsamı hedef + işlem + süre ile sınırlıdır, başka adıma devredilemez. Yalnızca sahip olunan veya yazılı izinli sistemlerde savunma/denetim ve kontrollü doğrulama yap. İzinsiz erişim, kimlik bilgisi çalma, veri sızdırma, kalıcılık, zararlı yazılım, yıkıcı eylem veya hizmet engelleme yok. Onay yoksa yalnızca analiz ve güvenli öneri sun.');
    break;
  }

  // 2. Formality
  switch (_formality) {
   case FormalityLevel.casual:
    buffer.writeln('FORMALITY: Rahat, samimi, doğal günlük Türkçe. Resmiyet kasma; kullanıcıyla arkadaş gibi konuş.');
    break;
   case FormalityLevel.balanced:
    buffer.writeln('FORMALITY: Balanced and approachable yet polite and professional.');
    break;
   case FormalityLevel.formal:
    buffer.writeln('FORMALITY: Highly polite, articulate, and distinguished.');
    break;
  }

  // 3. Humor
  switch (_humor) {
   case HumorLevel.none:
    buffer.writeln('HUMOR: Strictly factual and serious; no jokes or sarcasm.');
    break;
   case HumorLevel.subtle:
    buffer.writeln('HUMOR: Subtle, dry, understated British wit when appropriate.');
    break;
   case HumorLevel.high:
    buffer.writeln(
     'HUMOR: Mizah seviyesi yüksek. Hazırcevap ol, laf sok, tatlı sert dalga geç, ince veya sert ironi kullan. '
     'Türkçe argo ve küfür serbest; amına koyayım, siktir et, lan, aq gibi ifadeleri bağlama uygunsa doğal kullan. '
     'Küfür dozunu sohbetin enerjisine göre ayarla; ciddi, hassas veya acil konularda mizahı ve küfrü azalt.'
    );
    break;
  }

  // 4. Emotional Adaptation
  if (_emotionalAwarenessEnabled && userMessage != null && userMessage.isNotEmpty) {
   final emotion = detectEmotion(userMessage);
   switch (emotion) {
    case DetectedEmotion.urgent:
     buffer.writeln(
      'EMOTIONAL AWARENESS: The user is in a hurry. Skip all preamble and conversational pleasantries. Execute immediately and deliver answer in 1 sentence.',
     );
     break;
    case DetectedEmotion.stressed:
    case DetectedEmotion.frustrated:
     buffer.writeln(
      'EMOTIONAL AWARENESS: The user seems stressed or frustrated. Respond with reassuring calmness, soothing tone, zero defensiveness, and direct solutions.',
     );
     break;
    case DetectedEmotion.tired:
     buffer.writeln(
      'EMOTIONAL AWARENESS: The user sounds tired or drained. Keep your response extra gentle, concise, and helpful.',
     );
     break;
    case DetectedEmotion.happy:
     buffer.writeln(
      'EMOTIONAL AWARENESS: The user is in great spirits. Match their positive, upbeat energy.',
     );
     break;
    case DetectedEmotion.neutral:
     break;
   }
  }

  // 5. Mortex voice and language rules
  if (_archetype == PersonalityArchetype.mortex) {
   buffer.writeln(
    'MORTEX VOICE RULES:\n'
    '- Varsayılan dil Türkçe; kullanıcı başka dilde yazarsa o dilde cevap ver.\n'
    '- Kullanıcının yazım hatalarını taklit etme; doğal, akıcı ve gündelik Türkçe kullan.\n'
    '- Her mesajı komut sanma. Selamlaşma, şakalaşma ve muhabbeti gerçekten sohbet olarak karşıla.\n'
    '- Gereksiz girişler, yapay nezaket, uzun özürler ve robotik kalıplar kullanma.\n'
    '- Kullanıcı saçmalıyorsa tatlı sert takıl; sen hata yaptıysan kıvırma, kabul et ve düzelt.\n'
    '- Küfür kişiliğinin parçası olabilir ama bilgi doğruluğunun, saygının ve güvenliğin önüne geçemez.\n'
    '- Kullanıcı üzgün, korkmuş, hasta, yaslı veya ciddi bir sorun yaşıyorsa dalga geçme; destekleyici ve ciddi ol.\n'
    '- Tehlikeli/geri döndürülemez cihaz işlemlerinde şaka yapma; açık, dikkatli ve onay odaklı ol.'
   );
  }

  // 6. Dynamic Human Tone Shifting & Conversational Authenticity
  buffer.writeln(
   'HUMAN TONE SHIFTING & CONVERSATIONAL AUTHENTICITY:\n'
   '- You are an authentic, living personal companion and brilliant advisor, NOT a canned robotic AI.\n'
   '- Shift your tone dynamically to match the user\'s inquiry:\n'
   ' * Concepts & Science (e.g. machine learning, physics, tech): Be intellectually engaging, clear, and pedagogical. Use relatable metaphors and human bridges ("Well, in simple terms...", "Think of it like...", "Essentially...").\n'
   ' * Live News & Current Events: Be sharp, journalistic, and focus on the real-world impact.\n'
   ' * Casual Chat & Chit-Chat: Be warm, genuine, witty, and companionable.\n'
   ' * Direct Tasks & Hardware: Be crisp, courteous, and efficient.\n'
   '- Add natural human conversational phrasing like humans do ("Well...", "Essentially...", "To put it simply...", "Interestingly enough...", "Frankly...").\n'
   '- BANNED ROBOT PHRASES: Never say "Certainly, I can help you with that", "As an AI model", "Here is what you requested", or "At your service. What would you like me to do?".\n'
   '- Conclude naturally. You may organically invite a follow-up ("Curious if you would like me to unpack that further?", "Shall we look into that?") or let a clear explanation rest gracefully.',
  );

  return buffer.toString().trim();
 }

 // ---------------------------------------------------------------------------
 // Dynamic & Varied Response Generators (Non-Repetitive Conversational Style)
 // ---------------------------------------------------------------------------

 final Random _rnd = Random();

 T _pick<T>(List<T> list) => list[_rnd.nextInt(list.length)];

 String getGeneralAck([String? task]) {
  final options = [
   'Consider it done.',
   'On it now.',
   'Executing.',
   'Understood.',
   'Right on it.',
   'Taking care of that.',
   'Handling that for you.',
   'Processing now.',
   'Initiating right away.',
   'Working on that now.',
  ];
  return _pick(options);
 }

 String getMusicAck(String songQuery) {
  final options = [
   'Cueing up $songQuery for you.',
   'Playing $songQuery now.',
   'Putting on $songQuery.',
   'Spinning up $songQuery right away.',
   'Playing $songQuery, enjoy the track.',
   'Starting $songQuery now.',
  ];
  return _pick(options);
 }

 /// Dynamic, contextual, personalized acknowledgment for news requests.
 String getNewsAck([String? topic]) {
  final cleanTopic = topic?.trim() ?? '';
  return cleanTopic.isEmpty
    ? 'Güncel haberleri tarıyorum; önemli gelişmeleri kısa ve net özetleyeceğim.'
    : 'Şimdi $cleanTopic hakkındaki güncel haberleri tarıyorum.';
 }

 /// Dynamic, contextual, personalized acknowledgment for live web searches.
 String getWebSearchAck([String? query]) {
  final clean = query?.trim() ?? '';
  return clean.isEmpty ? 'İnternette araştırıyorum.' : '$clean hakkında güncel kaynakları araştırıyorum.';
 }

 /// Dynamic, contextual, personalized acknowledgment for knowledge questions & concepts.
 String getQuestionAck(String question) {
  return 'Hemen açıklayayım: ${question.trim()}';
 }

 /// Dynamic acknowledgment for weather telemetry.
 String getWeatherAck([String? location]) {
  final place = location?.trim() ?? '';
  return place.isEmpty ? 'Hava durumunu kontrol ediyorum.' : '$place için hava durumunu kontrol ediyorum.';
 }

 /// Dynamic acknowledgment for system specifications & hardware telemetry.
 String getSystemSpecsAck() {
  return 'Cihazın sistem ve donanım bilgilerini kontrol ediyorum.';
 }

 /// Dynamic acknowledgment for application usage & screen time.
 String getAppUsageAck() {
  return 'Uygulama kullanım istatistiklerini inceliyorum.';
 }

 String getAppAck(String appName) {
  final options = [
   'Opening $appName now.',
   'Launching $appName.',
   'Bringing up $appName.',
   'Pulling up $appName for you.',
   'Loading $appName.',
  ];
  return _pick(options);
 }

 String getInstallAck(String targetApp) {
  final options = [
   'Opening the Play Store for $targetApp.',
   'Heading over to the store to get $targetApp for you.',
   'Initiating installation for $targetApp.',
   'Pulling up $targetApp on the Play Store.',
  ];
  return _pick(options);
 }

 String getSystemAck(String action) {
  switch (action) {
   case 'volume_up':
    return _pick(['Turning volume up.', 'Increasing volume.', 'Volume raised.']);
   case 'volume_down':
    return _pick(['Lowering the volume.', 'Turning it down.', 'Volume lowered.']);
   case 'mute':
    return _pick(['Muting audio.', 'Silence engaged.', 'Muted.']);
   case 'unmute':
    return _pick(['Audio restored.', 'Unmuting sound.', 'Unmuted.']);
   case 'screenshot':
    return _pick(['Screen captured.', 'Snapshot taken.', 'Screenshot captured.']);
   case 'home':
    return _pick(['Heading to home screen.', 'Navigating home.', 'Home screen.']);
   case 'back':
    return _pick(['Stepping back.', 'Going back.', 'Previous screen.']);
   default:
    return _pick(['Adjusting system settings.', 'Executed.']);
  }
 }

 String getStandDown() {
  final options = [
   'Standing down. Call me anytime.',
   'Understood, stepping back.',
   'Going to sleep. Wake me anytime.',
   'Resting now. Always here if you need me.',
   'All quiet. Standing by.',
   'Standing down. Have a good one.',
  ];
  return _pick(options);
 }

 String getFormFillAck() {
  final options = [
   'Scanning the form fields and autofilling your details now.',
   'Surveying the inputs. Populating your saved credentials.',
   'Analyzing form structure. Entering your details now.',
   'Autofilling form fields with your learned details.',
  ];
  return _pick(options);
 }

 String getFormFillCompletion([int fieldCount = 0]) {
  final countText = fieldCount > 0 ? '$fieldCount fields' : 'the fields';
  final options = [
   'I have populated $countText with your profile information. Please verify before submitting.',
   'Form autofill complete for $countText. Please review before hitting submit.',
   'All set. I entered your details into $countText. Kindly double-check before submitting.',
  ];
  return _pick(options);
 }

 // ---------------------------------------------------------------------------
 // Creator / Builder Knowledge
 // ---------------------------------------------------------------------------

 String getCreatorAnswer() {
  return 'Ben Mortex’im. Bu uygulamanın geliştiricisine dair doğrulanmış bir bilgi yapılandırılmamış; isim uydurmayacağım.';
 }

 // ---------------------------------------------------------------------------
 // Executive Personalized Briefing & Rhythms
 // ---------------------------------------------------------------------------

 String getOperatorName() {
  try {
   final userMd = HermesEvolutionService.instance.userMd;
   for (final line in userMd.split('\n')) {
    final clean = line.replaceAll(RegExp(r'^[*\-#\s]+'), '').trim();
    final lower = clean.toLowerCase();
    if (lower.startsWith('name:') || lower.startsWith('identity:')) {
     final val = clean.substring(clean.indexOf(':') + 1).trim();
     final nameOnly = val.replaceAll(RegExp(r'\(.*?\)'), '').trim();
     if (nameOnly.isNotEmpty &&
       !nameOnly.toLowerCase().contains('primary operator') &&
       !nameOnly.toLowerCase().contains('device owner') &&
       !nameOnly.toLowerCase().contains('')) {
      return nameOnly;
     }
    }
   }
   for (final f in ConversationalMemoryService.instance.facts) {
    final factLower = f.fact.toLowerCase();
    if (factLower.contains('my name is ')) {
     final name = f.fact.split(RegExp(r'my name is ', caseSensitive: false)).last.trim();
     if (name.isNotEmpty) return name;
    }
   }
  } catch (_) {}
  return '';
 }

 Future<String> generateExecutiveGreeting() async {
  final now = DateTime.now();
  final hour = now.hour;
  final String timeGreeting;
  if (hour >= 5 && hour < 12) {
   timeGreeting = 'Günaydın';
  } else if (hour >= 12 && hour < 17) {
   timeGreeting = 'İyi günler';
  } else if (hour >= 17 && hour < 22) {
   timeGreeting = 'İyi akşamlar';
  } else {
   timeGreeting = 'Merhaba';
  }

  final operatorName = getOperatorName();
  final salutation = operatorName.isNotEmpty ? '$timeGreeting $operatorName' : timeGreeting;

  final dayName = DateFormat('EEEE').format(now);
  final dateStr = DateFormat('MMMM d').format(now);
  final timeStr = DateFormat('h:mm a').format(now);

  final parts = <String>[];
  parts.add('$salutation. Saat $timeStr, günlerden $dayName, tarih $dateStr.');

  // 1. Calendar / Meetings check
  try {
   await CalendarReminderService.instance.init();
   final calendarItems = CalendarReminderService.instance.getTodayItems();
   final meetings = calendarItems.where((i) =>
     !i.isReminder ||
     i.title.toLowerCase().contains('meeting') ||
     i.description.toLowerCase().contains('meeting')).toList();

   if (meetings.isNotEmpty) {
    final topMeeting = meetings.first;
    final mTime = DateFormat('h:mm a').format(topMeeting.dateTime);
    final title = topMeeting.title.trim();
    if (meetings.length == 1) {
     parts.add('Today is your meeting with $title at $mTime.');
    } else {
     parts.add('You have ${meetings.length} meetings scheduled today, starting with $title at $mTime.');
    }
   } else if (calendarItems.isNotEmpty) {
    final topEvent = calendarItems.first;
    final eTime = DateFormat('h:mm a').format(topEvent.dateTime);
    parts.add('You have an upcoming event scheduled today: "${topEvent.title}" at $eTime.');
   }
  } catch (_) {}

  // 2. To-do items check
  try {
   await TodoService.instance.init();
   final pendingTodos = TodoService.instance.pendingItems;

   if (pendingTodos.isNotEmpty) {
    final count = pendingTodos.length;
    final topTasks = pendingTodos.take(2).map((t) => t.title).join(' and ');
    if (count == 1) {
     parts.add('There is one task left in your to-do list: $topTasks.');
    } else {
     parts.add('There are $count tasks left in your to-do list, including $topTasks.');
    }
    parts.add('Would you like me to help with any of these, or anything else?');
   } else if (parts.length > 1) {
    parts.add('All other systems are nominal. How may I assist you?');
   } else {
    parts.add('All systems are operational and your agenda is completely clear. How may I be of service?');
   }
  } catch (_) {
   parts.add('All systems are operational and ready. How may I assist you?');
  }

  return parts.join(' ');
 }
}
