import 'package:flutter/material.dart';

import 'dart:convert';

import 'money.dart';
import 'brand.dart';
import 'privacy.dart';
import 'record_dialog.dart';

import 'package:shared_preferences/shared_preferences.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:speech_to_text/speech_to_text.dart' as stt;

void main() {
  runApp(const FinanceApp());
}

class FinanceApp extends StatelessWidget {
  const FinanceApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Cüzdanım',
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: const Color(0xFFF5F7FB),
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF0D766E)),
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFF0D766E),
          foregroundColor: Colors.white,
          centerTitle: false,
          elevation: 0,
        ),
        cardTheme: CardThemeData(
          color: Colors.white,
          elevation: 0,
          margin: const EdgeInsets.symmetric(vertical: 6),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
        ),
      ),
      home: const BrandSplash(child: HomePage()),
    );
  }
}

double _validStoredAmount(Object? raw) {
  if (raw is! num || !raw.isFinite || raw <= 0) {
    throw const FormatException('Geçersiz tutar');
  }
  return raw.toDouble();
}

class Expense {
  final double amount;
  final String category;
  final String description;
  final DateTime date;

  Expense({
    required this.amount,
    required this.category,
    required this.description,
    required this.date,
  });

  Map<String, dynamic> toJson() {
    return {
      'amount': amount,
      'category': category,
      'description': description,
      'date': date.toIso8601String(),
    };
  }

  factory Expense.fromJson(Map<String, dynamic> json) {
    return Expense(
      amount: _validStoredAmount(json['amount']),
      category: json['category'] as String,
      description: json['description'] as String,
      date: DateTime.parse(json['date'] as String),
    );
  }
}

class Income {
  final double amount;
  final String category;
  final String description;
  final DateTime date;

  Income({
    required this.amount,
    required this.category,
    required this.description,
    required this.date,
  });

  Map<String, dynamic> toJson() {
    return {
      'amount': amount,
      'category': category,
      'description': description,
      'date': date.toIso8601String(),
    };
  }

  factory Income.fromJson(Map<String, dynamic> json) {
    return Income(
      amount: _validStoredAmount(json['amount']),
      category: json['category'] as String,
      description: json['description'] as String,
      date: DateTime.parse(json['date'] as String),
    );
  }
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> with WidgetsBindingObserver {
  final stt.SpeechToText _speech = stt.SpeechToText();
  bool _isListening = false;
  bool _startingVoice = false;
  bool _voiceConsent = false;
  bool _loading = true;
  bool _loadFailed = false;
  bool _saving = false;
  bool _finishingVoice = false;
  String _recognizedText = '';
  double? _voiceAmount;

  String categoryFromSpeech(String text) {
    final lower = text.toLowerCase();
    if (RegExp(r'market|alışveriş|mağaza|kıyafet|ayakkabı|bakkal')
        .hasMatch(lower)) {
      return 'Alışveriş';
    }
    if (RegExp(r'otobüs|metro|taksi|benzin|ulaşım|dolmuş|tramvay')
        .hasMatch(lower)) {
      return 'Ulaşım';
    }
    if (RegExp(r'kira|fatura|elektrik|su faturası|internet faturası|doğalgaz')
        .hasMatch(lower)) {
      return 'Faturalar';
    }
    if (RegExp(r'sinema|oyun|konser|eğlence').hasMatch(lower)) {
      return 'Eğlence';
    }
    if (RegExp(r'yemek|kahve|restoran|kafe|burger|pizza|çay').hasMatch(lower)) {
      return 'Yemek';
    }
    return 'Diğer';
  }

  Future<void> startListening() async {
    if (_isListening || _finishingVoice || _startingVoice || _saving) return;
    setState(() => _startingVoice = true);
    if (!_voiceConsent) {
      final approved = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Sesli harcama girişi'),
          content: const Text(
            'Mikrofon sadece sesli harcama girişi sırasında kullanılır. '
            'Cihazın konuşma tanıma hizmeti sesi ağ üzerinden işleyebilir. '
            'Kaydetmeden önce metni ve tutarı kontrol edebilirsin. '
            'İzin vermeden elle harcama girebilirsin.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Vazgeç'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Devam et'),
            ),
          ],
        ),
      );
      if (approved != true || !mounted) {
        if (mounted) setState(() => _startingVoice = false);
        return;
      }
      _voiceConsent = true;
    }
    _recognizedText = '';
    _voiceAmount = null;
    try {
      final available = await _speech.initialize(
        onStatus: (status) {
          if (!mounted || !_isListening) return;
          if (status == 'done' || status == 'notListening') {
            // Some devices stop listening automatically after a pause.
            Future<void>.delayed(const Duration(milliseconds: 350), () {
              if (mounted && _isListening) {
                stopListening();
              }
            });
          }
        },
        onError: (error) {
          if (!mounted) return;
          setState(() => _isListening = false);
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Ses tanıma hatası: ${error.errorMsg}')),
          );
        },
      );
      if (!mounted) return;
      if (!available) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Konuşma tanıma kullanılamıyor.')),
        );
        return;
      }
      setState(() => _isListening = true);
      await _speech.listen(
        listenOptions: stt.SpeechListenOptions(localeId: 'tr_TR'),
        onResult: (result) {
          if (!mounted) return;
          setState(() {
            _recognizedText = result.recognizedWords;
            _voiceAmount = extractVoiceAmount(_recognizedText);
          });
        },
      );
    } catch (_) {
      if (!mounted) return;
      setState(() => _isListening = false);
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Mikrofon başlatılamadı.')));
    } finally {
      if (mounted) setState(() => _startingVoice = false);
    }
  }

  Future<void> stopListening() async {
    if (_finishingVoice) return;
    _finishingVoice = true;
    if (mounted) setState(() => _isListening = false);
    try {
      await _speech.stop();
      if (!mounted) return;
      if (_recognizedText.trim().isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Konuşma algılanamadı. Tekrar deneyin.'),
          ),
        );
      } else {
        await addExpense(fromVoice: true);
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Sesli giriş tamamlanamadı. Elle girebilirsin.'),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _finishingVoice = false);
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused && _isListening) {
      setState(() {
        _isListening = false;
        _recognizedText = '';
        _voiceAmount = null;
      });
      _speech.cancel();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _speech.cancel();
    super.dispose();
  }

  double monthlyBudget = 0;
  final List<Expense> expenses = [];
  final List<Income> incomes = [];
  static const expenseCategories = [
    'Yemek',
    'Ulaşım',
    'Alışveriş',
    'Eğlence',
    'Faturalar',
    'Diğer',
  ];
  static const incomeCategories = [
    'Burs',
    'Maaş',
    'Harçlık',
    'Ek Gelir',
    'Diğer',
  ];
  bool get _busy =>
      _saving || _startingVoice || _finishingVoice || _isListening;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _loadData();
  }

  Future<void> _loadData() async {
    if (mounted) {
      setState(() {
        _loading = true;
        _loadFailed = false;
      });
    }
    try {
      final prefs = await SharedPreferences.getInstance();
      final budget = prefs.getDouble('monthlyBudget') ?? 0;
      if (!budget.isFinite || budget < 0) {
        throw const FormatException('Geçersiz bütçe');
      }
      final expenseData =
          jsonDecode(prefs.getString('expenses') ?? '[]') as List;
      final incomeData = jsonDecode(prefs.getString('incomes') ?? '[]') as List;
      final loadedExpenses = expenseData
          .map(
            (item) => Expense.fromJson(Map<String, dynamic>.from(item as Map)),
          )
          .toList();
      final loadedIncomes = incomeData
          .map(
            (item) => Income.fromJson(Map<String, dynamic>.from(item as Map)),
          )
          .toList();
      if (!mounted) return;
      setState(() {
        monthlyBudget = budget;
        expenses
          ..clear()
          ..addAll(loadedExpenses);
        incomes
          ..clear()
          ..addAll(loadedIncomes);
      });
    } catch (_) {
      if (mounted) setState(() => _loadFailed = true);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _persist(
    Future<bool> Function(SharedPreferences) write,
    VoidCallback apply,
  ) async {
    if (_saving || !mounted) return;
    setState(() => _saving = true);
    try {
      final prefs = await SharedPreferences.getInstance();
      if (!await write(prefs)) throw StateError('Kayıt başarısız');
      if (mounted) setState(apply);
    } catch (_) {
      try {
        final prefs = await SharedPreferences.getInstance();
        await prefs.reload();
        if (mounted) await _loadData();
      } catch (_) {
        if (mounted) setState(() => _loadFailed = true);
      }
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Kayıt yapılamadı. Tekrar deneyin.')),
        );
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> editBudget() async {
    if (_busy) return;
    final result = await showDialog<RecordValue>(
      context: context,
      builder: (_) => RecordDialog(
        title: 'Aylık Bütçeyi Değiştir',
        categories: const [],
        amount: monthlyBudget,
        allowZero: true,
        budgetOnly: true,
      ),
    );
    if (!mounted || result == null) return;
    await _persist(
      (prefs) => prefs.setDouble('monthlyBudget', result.amount),
      () => monthlyBudget = result.amount,
    );
  }

  Future<void> saveExpenses(List<Expense> updated) => _persist(
    (prefs) => prefs.setString(
      'expenses',
      jsonEncode(updated.map((e) => e.toJson()).toList()),
    ),
    () {
      expenses
        ..clear()
        ..addAll(updated);
    },
  );

  Future<void> saveIncomes(List<Income> updated) => _persist(
    (prefs) => prefs.setString(
      'incomes',
      jsonEncode(updated.map((e) => e.toJson()).toList()),
    ),
    () {
      incomes
        ..clear()
        ..addAll(updated);
    },
  );

  bool _sameMonth(DateTime date) {
    final now = DateTime.now();
    return date.year == now.year && date.month == now.month;
  }

  double get monthlyIncome => incomes
      .where((i) => _sameMonth(i.date))
      .fold(0.0, (sum, i) => sum + i.amount);
  double get monthlyTotal => expenses
      .where((e) => _sameMonth(e.date))
      .fold(0.0, (sum, e) => sum + e.amount);
  double get remainingBudget => monthlyBudget - monthlyTotal;
  double get monthlyNetBalance => monthlyIncome - monthlyTotal;
  Map<String, double> get categoryTotals {
    final result = <String, double>{};
    for (final e in expenses.where((e) => _sameMonth(e.date))) {
      result[e.category] = (result[e.category] ?? 0) + e.amount;
    }
    return result;
  }

  String formatMoney(double amount) =>
      '${amount.toStringAsFixed(2).replaceAll('.', ',')} TL';
  String dateLabel(DateTime date) => '${date.day}.${date.month}.${date.year}';

  Future<void> addExpense({bool fromVoice = false, Expense? original}) async {
    if (_saving || (_busy && !fromVoice)) return;
    final result = await showDialog<RecordValue>(
      context: context,
      builder: (_) => RecordDialog(
        title: original == null ? 'Yeni Harcama' : 'Harcamayı Düzenle',
        categories: expenseCategories,
        amount: original?.amount ?? (fromVoice ? _voiceAmount : null),
        category:
            original?.category ??
            (fromVoice ? categoryFromSpeech(_recognizedText) : null),
        description:
            original?.description ?? (fromVoice ? _recognizedText : ''),
      ),
    );
    if (fromVoice) {
      _recognizedText = '';
      _voiceAmount = null;
    }
    if (!mounted || result == null) return;
    final updated = List<Expense>.of(expenses);
    final expense = Expense(
      amount: result.amount,
      category: result.category,
      description: result.description,
      date: original?.date ?? DateTime.now(),
    );
    if (original == null) {
      updated.add(expense);
    } else {
      final index = updated.indexOf(original);
      if (index == -1) return;
      updated[index] = expense;
    }
    await saveExpenses(updated);
  }

  Future<void> addIncome({Income? original}) async {
    if (_busy) return;
    final result = await showDialog<RecordValue>(
      context: context,
      builder: (_) => RecordDialog(
        title: original == null ? 'Yeni Gelir' : 'Geliri Düzenle',
        categories: incomeCategories,
        amount: original?.amount,
        category: original?.category,
        description: original?.description ?? '',
      ),
    );
    if (!mounted || result == null) return;
    final updated = List<Income>.of(incomes);
    final income = Income(
      amount: result.amount,
      category: result.category,
      description: result.description,
      date: original?.date ?? DateTime.now(),
    );
    if (original == null) {
      updated.add(income);
    } else {
      final index = updated.indexOf(original);
      if (index == -1) return;
      updated[index] = income;
    }
    await saveIncomes(updated);
  }

  Future<bool> _confirmDelete(String title, String body) async =>
      await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: Text(title),
          content: Text(body),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('İptal'),
            ),
            TextButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Sil', style: TextStyle(color: Colors.red)),
            ),
          ],
        ),
      ) ??
      false;

  PopupMenuButton<String> _recordMenu(
    String label,
    Future<void> Function() onEdit,
    Future<void> Function() onDelete,
  ) => PopupMenuButton<String>(
    tooltip: label,
    enabled: !_busy,
    onSelected: (action) async {
      if (_busy) return;
      if (action == 'edit') {
        await onEdit();
      } else if (action == 'delete') {
        await onDelete();
      }
    },
    itemBuilder: (_) => const [
      PopupMenuItem(value: 'edit', child: Text('Düzenle')),
      PopupMenuItem(value: 'delete', child: Text('Sil')),
    ],
  );

  Widget _summaryCard(String label, double amount, Color color) => Card(
    margin: EdgeInsets.zero,
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontSize: 12),
          ),
          const SizedBox(height: 8),
          SizedBox(
            width: double.infinity,
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Text(
                formatMoney(amount),
                maxLines: 1,
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: color,
                ),
              ),
            ),
          ),
        ],
      ),
    ),
  );

  Widget _budgetCard() => Card(
    child: Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Kalan Bütçem'),
              IconButton(
                onPressed: _busy ? null : editBudget,
                icon: const Icon(Icons.edit),
                tooltip: 'Bütçeyi Değiştir',
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            formatMoney(remainingBudget),
            key: const Key('remainingBudget'),
            style: TextStyle(
              fontSize: 26,
              fontWeight: FontWeight.bold,
              color: remainingBudget < 0 ? Colors.red : Colors.green,
            ),
          ),
        ],
      ),
    ),
  );

  Widget _categoryChart() {
    final totals = categoryTotals;
    final colors = [
      Colors.teal,
      Colors.orange,
      Colors.blue,
      Colors.purple,
      Colors.red,
      Colors.indigo,
    ];
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            const Text(
              'Kategori Bazlı Harcamalar',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 20),
            LayoutBuilder(
              builder: (context, constraints) {
                final radius = ((constraints.maxWidth - 70) / 2)
                    .clamp(24.0, 70.0)
                    .toDouble();
                return SizedBox(
                  height: 230,
                  child: PieChart(
                    PieChartData(
                      sections: totals.entries.indexed.map((indexed) {
                        final (index, entry) = indexed;
                        return PieChartSectionData(
                          value: entry.value,
                          color: colors[index % colors.length],
                          title:
                              '${(entry.value / monthlyTotal * 100).toStringAsFixed(1)}%',
                          radius: radius,
                          titleStyle: const TextStyle(
                            color: Colors.white,
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                          ),
                        );
                      }).toList(),
                      sectionsSpace: 2,
                      centerSpaceRadius: 30,
                    ),
                  ),
                );
              },
            ),
            const SizedBox(height: 15),
            ...totals.entries.indexed.map((indexed) {
              final (index, entry) = indexed;
              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Row(
                  children: [
                    Icon(
                      Icons.circle,
                      size: 10,
                      color: colors[index % colors.length],
                    ),
                    const SizedBox(width: 8),
                    Expanded(child: Text(entry.key)),
                    Flexible(
                      child: Text(
                        formatMoney(entry.value),
                        textAlign: TextAlign.end,
                      ),
                    ),
                  ],
                ),
              );
            }),
          ],
        ),
      ),
    );
  }

  Widget _body() {
    if (_loading) return const Center(child: CircularProgressIndicator());
    if (_loadFailed) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('Kayıtlar okunamadı. Veriler silinmedi.'),
              const SizedBox(height: 12),
              FilledButton(
                onPressed: _loadData,
                child: const Text('Tekrar dene'),
              ),
            ],
          ),
        ),
      );
    }
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        const Text(
          'Finans Takibim',
          style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 20),
        Row(
          children: [
            Expanded(
              child: _summaryCard(
                'Gider',
                monthlyTotal,
                const Color(0xFF1F2937),
              ),
            ),
            const SizedBox(width: 6),
            Expanded(child: _summaryCard('Gelir', monthlyIncome, Colors.green)),
            const SizedBox(width: 6),
            Expanded(
              child: _summaryCard(
                'Net Bakiye',
                monthlyNetBalance,
                monthlyNetBalance >= 0 ? Colors.green : Colors.red,
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        _budgetCard(),
        if (categoryTotals.isNotEmpty) ...[
          const SizedBox(height: 16),
          _categoryChart(),
        ],
        const SizedBox(height: 20),
        const Text(
          'Gelir Geçmişim',
          style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 10),
        if (incomes.isEmpty) const Text('Henüz gelir eklenmedi.'),
        ...incomes.reversed.map(
          (income) => Card(
            child: ListTile(
              leading: const Icon(Icons.attach_money, color: Colors.green),
              title: Text(formatMoney(income.amount)),
              subtitle: Text(
                '${income.category} • ${dateLabel(income.date)}'
                '${income.description.isEmpty ? '' : '\n${income.description}'}',
              ),
              trailing: _recordMenu(
                'Gelir işlemleri',
                () => addIncome(original: income),
                () async {
                  if (await _confirmDelete(
                        'Geliri Sil',
                        'Bu gelir kaydını silmek istediğine emin misin?',
                      ) &&
                      mounted) {
                    await saveIncomes(List<Income>.of(incomes)..remove(income));
                  }
                },
              ),
            ),
          ),
        ),
        const SizedBox(height: 20),
        const Text(
          'Harcama Geçmişim',
          style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 10),
        if (expenses.isEmpty) const Text('Henüz harcama eklenmedi.'),
        ...expenses.reversed.map(
          (expense) => Card(
            child: ListTile(
              leading: const CircleAvatar(child: Icon(Icons.shopping_bag)),
              title: Text(
                '${expense.category} • ${formatMoney(expense.amount)}',
              ),
              subtitle: Text(
                '${dateLabel(expense.date)}'
                '${expense.description.isEmpty ? '' : '\n${expense.description}'}',
              ),
              trailing: _recordMenu(
                'Harcama işlemleri',
                () => addExpense(original: expense),
                () async {
                  if (await _confirmDelete(
                        'Harcamayı Sil',
                        'Bu harcama kaydını silmek istediğine emin misin?',
                      ) &&
                      mounted) {
                    await saveExpenses(
                      List<Expense>.of(expenses)..remove(expense),
                    );
                  }
                },
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _action(
    String label,
    IconData icon,
    Color color,
    VoidCallback? onPressed, {
    String? tooltip,
  }) => Expanded(
    child: Tooltip(
      message: tooltip ?? label,
      child: FilledButton(
        onPressed: onPressed,
        style: FilledButton.styleFrom(
          backgroundColor: color,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 4),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 22),
            const SizedBox(height: 3),
            Text(
              label,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 12),
            ),
          ],
        ),
      ),
    ),
  );

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: const Text('Cüzdanım'),
      backgroundColor: const Color(0xFF0D766E),
      foregroundColor: Colors.white,
      actions: [
        IconButton(
          tooltip: 'Gizlilik Politikası',
          onPressed: _busy
              ? null
              : () => Navigator.of(context).push(
                  MaterialPageRoute<void>(builder: (_) => const PrivacyPage()),
                ),
          icon: const Icon(Icons.privacy_tip_outlined),
        ),
      ],
    ),
    body: _body(),
    bottomNavigationBar: _loading || _loadFailed
        ? null
        : SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(10, 8, 10, 10),
              child: Row(
                children: [
                  _action(
                    _isListening ? 'Durdur' : 'Sesli',
                    _isListening ? Icons.mic_off : Icons.mic,
                    _isListening ? Colors.red : const Color(0xFF0D766E),
                    _saving || _startingVoice || _finishingVoice
                        ? null
                        : (_isListening ? stopListening : startListening),
                    tooltip: 'Sesli Harcama',
                  ),
                  const SizedBox(width: 8),
                  _action(
                    'Gelir Ekle',
                    Icons.add,
                    const Color(0xFF16803A),
                    _busy ? null : addIncome,
                  ),
                  const SizedBox(width: 8),
                  _action(
                    'Harcama Ekle',
                    Icons.remove,
                    const Color(0xFF1E40AF),
                    _busy ? null : addExpense,
                  ),
                ],
              ),
            ),
          ),
  );
}
