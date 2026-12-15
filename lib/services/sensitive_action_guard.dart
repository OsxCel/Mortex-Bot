/// Conservative confirmation policy for actions with external or destructive
/// consequences. This is intentionally separate from the LLM: model output
/// cannot waive a confirmation requirement.
class SensitiveActionRisk {
 final String category;
 final String explanation;

 const SensitiveActionRisk(this.category, this.explanation);
}

class SensitiveActionGuard {
 SensitiveActionGuard._();

 static final List<(RegExp, String, String)> _rules = [
  (RegExp(r'\b(port scan|scan ports|network scan|wifi scan|vulnerability scan|scan my network|ağ tara|port tara|açık tara|zafiyet tara|servis keşfi)\b', caseSensitive: false), 'Güvenlik keşfi', 'Ağ/servis keşfi hedef sistemleri sorgulayabilir. Yalnızca sahip olduğun veya açıkça izinli hedeflerde devam et.'),
  (RegExp(r'\b(send| gönder|gönder|yolla)\b.*\b(message|sms|text|email|e-mail|mail|mesaj|sms|e-posta|posta)\b|\b(message|mesaj|sms|e-posta|mail)\b.*\b(send|gönder|yolla)\b', caseSensitive: false), 'İleti gönderme', 'Bir ileti başka bir kişiye veya hesaba gönderilecek.'),
  (RegExp(r'\b(pay|öd(e|em)|öde|payment|purchase|buy|order|checkout|satın al|sipariş ver|transfer|havale|eft|para gönder|money transfer)\b', caseSensitive: false), 'Finansal işlem', 'Ödeme, satın alma veya para transferi başlatılabilir.'),
  (RegExp(r'\b(delete|remove|erase|clear|sil|kaldır|temizle|format|reset|sıfırla)\b.*\b(file|folder|account|contact|message|photo|video|dosya|klasör|hesap|kişi|mesaj|fotoğraf|video|data|veri)\b|\b(delete|remove|erase|clear|sil|kaldır|temizle|format|reset|sıfırla)\b', caseSensitive: false), 'Silme veya sıfırlama', 'Dosya, kayıt, hesap veya veri kalıcı olarak silinebilir ya da sıfırlanabilir.'),
  (RegExp(r'\b(post|publish|share|submit|send|paylaş|yayınla|gönder|yükle)\b.*\b(public|social|feed|story|tweet|post|form|application|başvuru|hikâye|gönderi|photo|fotoğraf|video)\b|\b(post|publish|share|submit|yayınla|paylaş|başvuru yap)\b', caseSensitive: false), 'Dışarıya yayınlama veya gönderme', 'İçerik ya da form dış bir hizmete gönderilebilir veya yayımlanabilir.'),
  (RegExp(r'\b(call|phone|dial|ara|telefon et|arama yap)\b.*\b(contact|number|person|kişi|numara|rehber)\b|\b(call|phone|dial|ara|telefon et|arama yap)\b', caseSensitive: false), 'Arama başlatma', 'Bir kişi veya telefon numarası aranabilir.'),
 ];

 static SensitiveActionRisk? classifyGoal(String goal) {
  final normalized = goal.trim();
  if (normalized.isEmpty) return null;
  for (final (pattern, category, explanation) in _rules) {
   if (pattern.hasMatch(normalized)) {
    return SensitiveActionRisk(category, explanation);
   }
  }
  return null;
 }

 /// Detects dangerous targets even when the overall task description did not
 /// clearly reveal the consequence (for example, a memorized skill replay).
 static SensitiveActionRisk? classifyTarget(String target) {
  final normalized = target.trim();
  if (normalized.isEmpty) return null;
  final label = normalized.toLowerCase().replaceAll(RegExp(r'[^a-zğüşöçıİ0-9 ]'), '').trim();
  const dangerousLabels = {
   'send', 'send now', 'submit', 'publish', 'post', 'share', 'pay',
   'purchase', 'buy', 'place order', 'complete purchase', 'checkout',
   'send payment', 'transfer now', 'delete account', 'delete', 'remove', 'erase', 'clear', 'transfer',
   'call', 'dial', 'gönder', 'şimdi gönder', 'paylaş', 'yayınla',
   'sil', 'silinsin', 'öde', 'satın al', 'havale yap', 'ara', 'ara şimdi',
   'onayla ve gönder', 'siparişi ver', 'ödemeyi yap', 'ödemeyi onayla',
   'hesabı sil', 'fotoğrafı paylaş', 'gönderiyi yayınla',
  };
  if (dangerousLabels.contains(label)) {
   return const SensitiveActionRisk(
    'Hassas düğme',
    'Bu düğme dışarıya gönderim, ödeme, arama veya silme işlemi başlatabilir.',
   );
  }
  for (final (pattern, category, explanation) in _rules) {
   if (pattern.hasMatch(normalized)) {
    return SensitiveActionRisk(category, explanation);
   }
  }
  return null;
 }
}
