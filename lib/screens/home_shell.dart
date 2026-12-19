import 'package:flutter/material.dart';

import '../models/notice_entry.dart';
import '../models/ocr_language.dart';
import '../services/export_service.dart';
import '../services/history_service.dart';
import '../services/image_preprocessor.dart';
import '../services/ocr_service.dart';
import '../services/translation/nllb_phase2_engine.dart';
import '../services/translation/offline_translation_engine.dart';
import 'history_tab.dart';
import 'models_screen.dart';
import 'scan_ocr_tab.dart';
import 'text_tab.dart';

/// Main navigation shell with `Scan OCR`, `Text`, `History`, and `Models`.
class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  final OcrService _ocrService = const OcrService();
  final ImagePreprocessor _preprocessor = const ImagePreprocessor();
  final HistoryService _historyService = const HistoryService();
  final ExportService _exportService = const ExportService();
  final NllbPhase2Engine _nllbEngine = NllbPhase2Engine();

  late final OfflineTranslationEngine _translationEngine = _nllbEngine;

  int _selectedIndex = 0;
  String _sharedSourceText = '';
  OcrLanguage _lastOcrLanguage = OcrLanguage.amhEng;
  List<NoticeEntry> _history = const <NoticeEntry>[];
  bool _loadingHistory = true;

  @override
  void initState() {
    super.initState();
    _reloadHistory();
  }

  Future<void> _reloadHistory() async {
    final items = await _historyService.loadAll();
    if (!mounted) return;
    setState(() {
      _history = items;
      _loadingHistory = false;
    });
  }

  Future<void> _saveNotice(NoticeEntry entry) async {
    await _historyService.saveEntry(entry);
    await _reloadHistory();
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Saved to local History.')),
    );
  }

  Future<void> _deleteNotice(String id) async {
    await _historyService.deleteById(id);
    await _reloadHistory();
  }

  Future<void> _clearHistory() async {
    await _historyService.clearAll();
    await _reloadHistory();
  }

  void _sendToTextTab(String text, OcrLanguage language) {
    setState(() {
      _sharedSourceText = text;
      _lastOcrLanguage = language;
      _selectedIndex = 1;
    });
  }

  void _openEntryInTextTab(NoticeEntry entry) {
    final matchedLang = OcrLanguage.values.firstWhere(
      (lang) => lang.code == entry.ocrLanguageCode,
      orElse: () => OcrLanguage.amhEng,
    );
    _sendToTextTab(entry.sourceText, matchedLang);
  }

  void _openModelsScreen() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => ModelsScreen(
          ocrService: _ocrService,
          nllbEngine: _nllbEngine,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final titles = <String>['Scan OCR', 'Text', 'History'];

    return Scaffold(
      appBar: AppBar(
        title: Text('DTU Notice Offline · ${titles[_selectedIndex]}'),
        actions: <Widget>[
          IconButton(
            tooltip: 'Models status',
            onPressed: _openModelsScreen,
            icon: const Icon(Icons.memory_outlined),
          ),
        ],
      ),
      body: IndexedStack(
        index: _selectedIndex,
        children: <Widget>[
          ScanOcrTab(
            ocrService: _ocrService,
            preprocessor: _preprocessor,
            onSendToText: _sendToTextTab,
          ),
          TextTab(
            incomingText: _sharedSourceText,
            ocrLanguage: _lastOcrLanguage,
            translationEngine: _translationEngine,
            exportService: _exportService,
            onSaveNotice: _saveNotice,
          ),
          HistoryTab(
            entries: _history,
            loading: _loadingHistory,
            exportService: _exportService,
            onOpenInText: _openEntryInTextTab,
            onDelete: _deleteNotice,
            onClearAll: _clearHistory,
          ),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: (index) {
          setState(() => _selectedIndex = index);
          if (index == 2) _reloadHistory();
        },
        destinations: const <NavigationDestination>[
          NavigationDestination(
            icon: Icon(Icons.document_scanner_outlined),
            selectedIcon: Icon(Icons.document_scanner),
            label: 'Scan OCR',
          ),
          NavigationDestination(
            icon: Icon(Icons.translate_outlined),
            selectedIcon: Icon(Icons.translate),
            label: 'Text',
          ),
          NavigationDestination(
            icon: Icon(Icons.history_outlined),
            selectedIcon: Icon(Icons.history),
            label: 'History',
          ),
        ],
      ),
    );
  }
}
