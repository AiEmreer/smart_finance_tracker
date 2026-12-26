/// Categories are stored as strings. Old 'Faturalar' records retain their
/// original value; editing them can assign a specific new category.
const expenseCategories = [
  'Yemek',
  'Ulaşım',
  'Alışveriş',
  'Eğlence',
  'Kira',
  'Elektrik Faturası',
  'Su Faturası',
  'Telefon Faturası',
  'Doğalgaz Faturası',
  'İnternet Faturası',
  'Diğer Faturalar',
  'Diğer',
];

String categoryFromSpeech(String text) {
  final lower = text.replaceAll('İ', 'i').replaceAll('I', 'ı').toLowerCase();
  // Match specific bills before a general 'fatura' or shopping keyword.
  if (RegExp(r'\bkira').hasMatch(lower)) return 'Kira';
  if (RegExp(r'elektrik').hasMatch(lower)) return 'Elektrik Faturası';
  if (RegExp(r'\bsu\s+fatur|\bfatur[^.!?]*\bsu\b').hasMatch(lower)) {
    return 'Su Faturası';
  }
  if (RegExp(r'doğal\s*gaz|dogal\s*gaz').hasMatch(lower)) {
    return 'Doğalgaz Faturası';
  }
  if (RegExp(r'internet').hasMatch(lower)) return 'İnternet Faturası';
  if (RegExp(
    r'telefon[^.!?]*fatur|fatur[^.!?]*telefon|telefon hatt|mobil hat|gsm fatur',
  ).hasMatch(lower)) {
    return 'Telefon Faturası';
  }
  if (RegExp(r'fatura').hasMatch(lower)) return 'Diğer Faturalar';
  if (RegExp(r'market|alışveriş|mağaza|kıyafet|ayakkabı|bakkal')
      .hasMatch(lower)) {
    return 'Alışveriş';
  }
  if (RegExp(r'otobüs|metro|taksi|benzin|ulaşım|dolmuş|tramvay')
      .hasMatch(lower)) {
    return 'Ulaşım';
  }
  if (RegExp(r'sinema|oyun|konser|eğlence').hasMatch(lower)) return 'Eğlence';
  if (RegExp(r'yemek|kahve|restoran|kafe|burger|pizza|çay').hasMatch(lower)) {
    return 'Yemek';
  }
  return 'Diğer';
}
