import 'package:flutter/material.dart';

import 'money.dart';

class RecordValue {
  const RecordValue(this.amount, this.category, this.description);
  final double amount;
  final String category;
  final String description;
}

/// Owns its controllers for the whole route lifecycle, including dismissal.
class RecordDialog extends StatefulWidget {
  const RecordDialog({
    super.key,
    required this.title,
    required this.categories,
    this.amount,
    this.category,
    this.description = '',
    this.allowZero = false,
    this.budgetOnly = false,
  });

  final String title;
  final List<String> categories;
  final double? amount;
  final String? category;
  final String description;
  final bool allowZero;
  final bool budgetOnly;

  @override
  State<RecordDialog> createState() => _RecordDialogState();
}

class _RecordDialogState extends State<RecordDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _amount;
  late final TextEditingController _description;
  late String _category;
  late List<String> _categories;

  @override
  void initState() {
    super.initState();
    _amount = TextEditingController(
      text: widget.amount?.toStringAsFixed(2).replaceAll('.', ',') ?? '',
    );
    _description = TextEditingController(text: widget.description);
    _categories = {
      ...widget.categories,
      if (widget.category != null) widget.category!,
    }.toList();
    _category =
        widget.category ?? (_categories.isEmpty ? '' : _categories.first);
  }

  @override
  void dispose() {
    _amount.dispose();
    _description.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    Navigator.of(context).pop(
      RecordValue(
        parseMoney(_amount.text, allowZero: widget.allowZero)!,
        _category,
        _description.text.trim(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: Text(widget.title),
    content: SingleChildScrollView(
      child: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextFormField(
              controller: _amount,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              decoration: InputDecoration(
                labelText: widget.budgetOnly ? 'Yeni bütçe (TL)' : 'Tutar (TL)',
                border: const OutlineInputBorder(),
              ),
              validator: (value) =>
                  parseMoney(value ?? '', allowZero: widget.allowZero) == null
                  ? 'Geçerli bir tutar giriniz.'
                  : null,
            ),
            if (!widget.budgetOnly) ...[
              const SizedBox(height: 15),
              DropdownButtonFormField<String>(
                initialValue: _category,
                isExpanded: true,
                decoration: const InputDecoration(
                  labelText: 'Kategori',
                  border: OutlineInputBorder(),
                ),
                items: _categories
                    .map(
                      (category) => DropdownMenuItem(
                        value: category,
                        child: Text(category, overflow: TextOverflow.ellipsis),
                      ),
                    )
                    .toList(),
                onChanged: (value) {
                  if (value != null) setState(() => _category = value);
                },
              ),
              const SizedBox(height: 15),
              TextField(
                controller: _description,
                maxLines: 2,
                decoration: const InputDecoration(
                  labelText: 'Açıklama',
                  border: OutlineInputBorder(),
                ),
              ),
            ],
          ],
        ),
      ),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.of(context).pop(),
        child: const Text('İptal'),
      ),
      FilledButton(onPressed: _submit, child: const Text('Kaydet')),
    ],
  );
}
