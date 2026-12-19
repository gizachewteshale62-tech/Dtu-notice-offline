import 'package:flutter/material.dart';

import '../models/notice_entry.dart';
import '../models/ocr_language.dart';
import '../services/ethiopian_calendar.dart';
import '../services/export_service.dart';
import '../services/translation/offline_translation_engine.dart';

/// Tab 2: Translation fallback, bidirectional glossary toggle, Ethiopian
/// calendar & local time converter, `.txt` share, UTF-8 `.ics` export, save.
class TextTab extends StatefulWidget {
  const TextTab({
    super.key,
    required this.incomingText,
    required this.ocrLanguage,
    required this.translationEngine,
    required this.exportService,
    required this.onSaveNotice,
  });

  final String incomingText;
  final OcrLanguage ocrLanguage;
  final OfflineTranslationEngine translationEngine;
  final ExportService exportService;
  final Future<void> Function(NoticeEntry entry) onSaveNotice;

  @override
  State<TextTab> createState() => _TextTabState();
}

class _TextTabState extends State<TextTab> {
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _sourceController = TextEditingController();
  final TextEditingController _outputController = TextEditingController();

  TranslationDirection _direction = TranslationDirection.amhToEng;
  bool _applyGlossary = true;
  bool _translating = false;
  TranslationResult? _lastResult;

  // Date & local time converter state
  late DateTime _gregorianDate;
  late TimeOfDay _standardTime;
  late EthiopianDate _ethiopianDate;
  late EthiopianTime _ethiopianTime;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _gregorianDate = DateTime(now.year, now.month, now.day);
    _standardTime = TimeOfDay(hour: now.hour, minute: now.minute);
    _ethiopianDate = EthiopianCalendar.fromGregorian(_gregorianDate);
    _ethiopianTime = EthiopianCalendar.toEthiopianTime(
      _standardTime.hour,
      _standardTime.minute,
    );
    if (widget.incomingText.isNotEmpty) {
      _sourceController.text = widget.incomingText;
    }
  }

  @override
  void didUpdateWidget(covariant TextTab oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.incomingText != oldWidget.incomingText &&
        widget.incomingText.isNotEmpty) {
      _sourceController.text = widget.incomingText;
      _runTranslation();
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _sourceController.dispose();
    _outputController.dispose();
    super.dispose();
  }

  Future<void> _runTranslation() async {
    setState(() => _translating = true);
    try {
      final result = await widget.translationEngine.translate(
        _sourceController.text,
        direction: _direction,
        applyGlossary: _applyGlossary,
      );
      if (!mounted) return;
      setState(() {
        _lastResult = result;
        _outputController.text = result.text;
      });
    } finally {
      if (mounted) {
        setState(() => _translating = false);
      }
    }
  }

  Future<void> _pickGregorianDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _gregorianDate,
      firstDate: DateTime(1950),
      lastDate: DateTime(2100),
    );
    if (picked == null || !mounted) return;
    setState(() {
      _gregorianDate = DateTime(picked.year, picked.month, picked.day);
      _ethiopianDate = EthiopianCalendar.fromGregorian(_gregorianDate);
    });
  }

  Future<void> _pickStandardTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _standardTime,
    );
    if (picked == null || !mounted) return;
    setState(() {
      _standardTime = picked;
      _ethiopianTime = EthiopianCalendar.toEthiopianTime(
        picked.hour,
        picked.minute,
      );
    });
  }

  Future<void> _editEthiopianDateDialog() async {
    var year = _ethiopianDate.year;
    var month = _ethiopianDate.month;
    var day = _ethiopianDate.day;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            final maxDay = EthiopianCalendar.daysInEthiopianMonth(year, month);
            if (day > maxDay) day = maxDay;

            return AlertDialog(
              title: const Text('Set Ethiopian Date'),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  TextFormField(
                    initialValue: year.toString(),
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(labelText: 'Year (E.C.)'),
                    onChanged: (value) {
                      final parsed = int.tryParse(value);
                      if (parsed != null && parsed >= 1900 && parsed <= 2200) {
                        setDialogState(() => year = parsed);
                      }
                    },
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<int>(
                    value: month,
                    decoration: const InputDecoration(labelText: 'Month'),
                    items: List<DropdownMenuItem<int>>.generate(
                      13,
                      (index) => DropdownMenuItem<int>(
                        value: index + 1,
                        child: Text(
                          '${index + 1}. ${EthiopianCalendar.englishMonths[index]} '
                          '(${EthiopianCalendar.amharicMonths[index]})',
                        ),
                      ),
                    ),
                    onChanged: (value) {
                      if (value != null) {
                        setDialogState(() => month = value);
                      }
                    },
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<int>(
                    value: day,
                    decoration: const InputDecoration(labelText: 'Day'),
                    items: List<DropdownMenuItem<int>>.generate(
                      maxDay,
                      (index) => DropdownMenuItem<int>(
                        value: index + 1,
                        child: Text('${index + 1}'),
                      ),
                    ),
                    onChanged: (value) {
                      if (value != null) {
                        setDialogState(() => day = value);
                      }
                    },
                  ),
                ],
              ),
              actions: <Widget>[
                TextButton(
                  onPressed: () => Navigator.of(dialogContext).pop(false),
                  child: const Text('Cancel'),
                ),
                FilledButton(
                  onPressed: () => Navigator.of(dialogContext).pop(true),
                  child: const Text('Convert'),
                ),
              ],
            );
          },
        );
      },
    );

    if (confirmed != true || !mounted) return;
    final ec = EthiopianDate(year, month, day);
    setState(() {
      _ethiopianDate = ec;
      _gregorianDate = EthiopianCalendar.toGregorian(ec);
    });
  }

  Future<void> _editEthiopianTimeDialog() async {
    var hour12 = _ethiopianTime.hour12;
    var minute = _ethiopianTime.minute;
    var period = _ethiopianTime.period;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: const Text('Set Ethiopian Local Time'),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  DropdownButtonFormField<int>(
                    value: hour12,
                    decoration: const InputDecoration(labelText: 'Hour (1–12)'),
                    items: List<DropdownMenuItem<int>>.generate(
                      12,
                      (index) => DropdownMenuItem<int>(
                        value: index + 1,
                        child: Text('${index + 1}'),
                      ),
                    ),
                    onChanged: (v) {
                      if (v != null) setDialogState(() => hour12 = v);
                    },
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<int>(
                    value: minute,
                    decoration: const InputDecoration(labelText: 'Minute'),
                    items: List<DropdownMenuItem<int>>.generate(
                      60,
                      (index) => DropdownMenuItem<int>(
                        value: index,
                        child: Text(index.toString().padLeft(2, '0')),
                      ),
                    ),
                    onChanged: (v) {
                      if (v != null) setDialogState(() => minute = v);
                    },
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<EthiopianDayPeriod>(
                    value: period,
                    decoration: const InputDecoration(labelText: 'Period'),
                    items: EthiopianDayPeriod.values
                        .map(
                          (p) => DropdownMenuItem<EthiopianDayPeriod>(
                            value: p,
                            child: Text('${p.amharicLabel} · ${p.englishLabel}'),
                          ),
                        )
                        .toList(),
                    onChanged: (v) {
                      if (v != null) setDialogState(() => period = v);
                    },
                  ),
                ],
              ),
              actions: <Widget>[
                TextButton(
                  onPressed: () => Navigator.of(dialogContext).pop(false),
                  child: const Text('Cancel'),
                ),
                FilledButton(
                  onPressed: () => Navigator.of(dialogContext).pop(true),
                  child: const Text('Convert'),
                ),
              ],
            );
          },
        );
      },
    );

    if (confirmed != true || !mounted) return;
    final ecTime = EthiopianTime(hour12: hour12, minute: minute, period: period);
    final std = EthiopianCalendar.toStandardTime24(ecTime);
    setState(() {
      _ethiopianTime = ecTime;
      _standardTime = TimeOfDay(hour: std.hour24, minute: std.minute);
    });
  }

  DateTime _selectedStartDateTime() => DateTime(
        _gregorianDate.year,
        _gregorianDate.month,
        _gregorianDate.day,
        _standardTime.hour,
        _standardTime.minute,
      );

  String _effectiveTitle() {
    final typed = _titleController.text.trim();
    if (typed.isNotEmpty) return typed;
    final firstLine = _sourceController.text
        .trim()
        .split('\n')
        .firstWhere((line) => line.trim().isNotEmpty, orElse: () => '');
    if (firstLine.isEmpty) return 'DTU Notice';
    return firstLine.length > 48 ? firstLine.substring(0, 48) : firstLine;
  }

  Future<void> _saveCurrentNotice() async {
    final source = _sourceController.text.trim();
    if (source.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Enter notice text before saving.')),
      );
      return;
    }

    final entry = NoticeEntry(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      title: _effectiveTitle(),
      sourceText: source,
      translatedText: _outputController.text.trim(),
      directionLabel: _direction.label,
      ocrLanguageCode: widget.ocrLanguage.code,
      engineName: _lastResult?.engineName ?? widget.translationEngine.displayName,
      createdAtIso: DateTime.now().toIso8601String(),
    );
    await widget.onSaveNotice(entry);
  }

  Future<void> _shareTxt() async {
    final title = _effectiveTitle();
    final content = StringBuffer()
      ..writeln(title)
      ..writeln('Direction: ${_direction.label}')
      ..writeln(
        'Date: ${_gregorianDate.toIso8601String().split('T').first} '
        '(${_ethiopianDate.formatEnglish()} / ${_ethiopianDate.formatAmharic()})',
      )
      ..writeln('Time: ${_standardTime.format(context)} EAT (${_ethiopianTime.format()})')
      ..writeln()
      ..writeln('--- SOURCE ---')
      ..writeln(_sourceController.text.trim())
      ..writeln()
      ..writeln('--- OUTPUT ---')
      ..writeln(_outputController.text.trim());

    await widget.exportService.exportAndShareTxt(
      fileStem: title,
      content: content.toString(),
      subject: title,
    );
  }

  Future<void> _exportIcs() async {
    final title = _effectiveTitle();
    final start = _selectedStartDateTime();
    final description = <String>[
      if (_outputController.text.trim().isNotEmpty) _outputController.text.trim(),
      if (_sourceController.text.trim().isNotEmpty &&
          _sourceController.text.trim() != _outputController.text.trim())
        'Original: ${_sourceController.text.trim()}',
      'Ethiopian Date: ${_ethiopianDate.formatAmharic()} (${_ethiopianTime.format()})',
    ].join('\n\n');

    await widget.exportService.exportAndShareIcs(
      summary: title,
      description: description.isEmpty ? title : description,
      startLocal: start,
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final gcLabel =
        '${_gregorianDate.year}-${_gregorianDate.month.toString().padLeft(2, '0')}-${_gregorianDate.day.toString().padLeft(2, '0')}';

    return ListView(
      padding: const EdgeInsets.all(16),
      children: <Widget>[
        TextField(
          controller: _titleController,
          decoration: const InputDecoration(
            labelText: 'Notice title (optional)',
          ),
        ),
        const SizedBox(height: 12),
        SegmentedButton<TranslationDirection>(
          segments: TranslationDirection.values
              .map(
                (dir) => ButtonSegment<TranslationDirection>(
                  value: dir,
                  label: Text(dir.label),
                ),
              )
              .toList(),
          selected: <TranslationDirection>{_direction},
          onSelectionChanged: (selection) {
            setState(() => _direction = selection.first);
          },
        ),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: const Text('DTU Academic Glossary'),
          subtitle: const Text('Bidirectional Amharic ↔ English term replacement'),
          value: _applyGlossary,
          onChanged: (value) => setState(() => _applyGlossary = value),
        ),
        TextField(
          controller: _sourceController,
          minLines: 4,
          maxLines: 8,
          decoration: const InputDecoration(
            labelText: 'Source notice text',
            alignLabelWithHint: true,
          ),
        ),
        const SizedBox(height: 12),
        FilledButton.icon(
          onPressed: _translating ? null : _runTranslation,
          icon: const Icon(Icons.translate),
          label: Text(_translating ? 'Processing...' : 'Run Offline Translation'),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: _outputController,
          minLines: 4,
          maxLines: 8,
          decoration: const InputDecoration(
            labelText: 'Translated / glossary-assisted output',
            alignLabelWithHint: true,
          ),
        ),
        if (_lastResult != null) ...<Widget>[
          const SizedBox(height: 8),
          Text(
            '${_lastResult!.engineName}: ${_lastResult!.notes ?? ''}',
            style: theme.textTheme.bodySmall,
          ),
          if (_lastResult!.matchedTerms.isNotEmpty) ...<Widget>[
            const SizedBox(height: 6),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: _lastResult!.matchedTerms
                  .take(10)
                  .map((pair) => Chip(label: Text(pair)))
                  .toList(),
            ),
          ],
        ],
        const SizedBox(height: 16),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  'Ethiopian ↔ Gregorian Date & Local Time',
                  style: theme.textTheme.titleSmall,
                ),
                const SizedBox(height: 10),
                Row(
                  children: <Widget>[
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text('Gregorian: $gcLabel'),
                          Text(
                            'Ethiopian: ${_ethiopianDate.formatEnglish()}',
                            style: theme.textTheme.bodyMedium,
                          ),
                          Text(
                            _ethiopianDate.formatAmharic(),
                            style: theme.textTheme.bodySmall,
                          ),
                        ],
                      ),
                    ),
                    Wrap(
                      spacing: 6,
                      children: <Widget>[
                        OutlinedButton(
                          onPressed: _pickGregorianDate,
                          child: const Text('GC'),
                        ),
                        OutlinedButton(
                          onPressed: _editEthiopianDateDialog,
                          child: const Text('EC'),
                        ),
                      ],
                    ),
                  ],
                ),
                const Divider(height: 20),
                Row(
                  children: <Widget>[
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text('EAT 24h/12h: ${_standardTime.format(context)}'),
                          Text(
                            'Ethiopian clock: ${_ethiopianTime.format()}',
                            style: theme.textTheme.bodySmall,
                          ),
                        ],
                      ),
                    ),
                    Wrap(
                      spacing: 6,
                      children: <Widget>[
                        OutlinedButton(
                          onPressed: _pickStandardTime,
                          child: const Text('EAT'),
                        ),
                        OutlinedButton(
                          onPressed: _editEthiopianTimeDialog,
                          child: const Text('EC'),
                        ),
                      ],
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: <Widget>[
            FilledButton.tonalIcon(
              onPressed: _saveCurrentNotice,
              icon: const Icon(Icons.bookmark_add_outlined),
              label: const Text('Save History'),
            ),
            OutlinedButton.icon(
              onPressed: _exportIcs,
              icon: const Icon(Icons.event_available_outlined),
              label: const Text('Export .ics'),
            ),
            OutlinedButton.icon(
              onPressed: _shareTxt,
              icon: const Icon(Icons.ios_share_outlined),
              label: const Text('Share .txt'),
            ),
          ],
        ),
      ],
    );
  }
}
