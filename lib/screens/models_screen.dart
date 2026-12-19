import 'package:flutter/material.dart';

import '../models/model_status.dart';
import '../services/dtu_glossary.dart';
import '../services/ocr_service.dart';
import '../services/translation/nllb_phase2_engine.dart';

/// Displays offline readiness for OCR tessdata, glossary, and Phase 2 NLLB-200.
class ModelsScreen extends StatefulWidget {
  const ModelsScreen({
    super.key,
    required this.ocrService,
    required this.nllbEngine,
  });

  final OcrService ocrService;
  final NllbPhase2Engine nllbEngine;

  @override
  State<ModelsScreen> createState() => _ModelsScreenState();
}

class _ModelsScreenState extends State<ModelsScreen> {
  late Future<({List<ModelStatus> items, String nllbPath})> _statusFuture;

  @override
  void initState() {
    super.initState();
    _statusFuture = _inspectAll();
  }

  Future<({List<ModelStatus> items, String nllbPath})> _inspectAll() async {
    final tessStatuses = await widget.ocrService.inspectTessdataAssets();
    final nllbDir = await widget.nllbEngine.resolveModelDirectory();
    final missingNllb = await widget.nllbEngine.missingArtifacts();

    final glossaryStatus = ModelStatus(
      name: 'DTU Academic Glossary (Amharic ↔ English)',
      category: 'Phase 1 Translation',
      location: 'Built into app binary',
      isReady: true,
      detail: '${DtuGlossary.terms.length} bidirectional terms available offline.',
    );

    final nllbStatus = ModelStatus(
      name: widget.nllbEngine.displayName,
      category: 'Phase 2 Neural Translation',
      location: nllbDir.path,
      isReady: missingNllb.isEmpty,
      detail: missingNllb.isEmpty
          ? 'All quantized model artifacts detected. Ready to wire native runtime.'
          : 'Missing: ${missingNllb.join(', ')}. Glossary fallback remains active.',
    );

    return (
      items: <ModelStatus>[...tessStatuses, glossaryStatus, nllbStatus],
      nllbPath: nllbDir.path,
    );
  }

  void _refresh() {
    setState(() {
      _statusFuture = _inspectAll();
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Models Status'),
        actions: <Widget>[
          IconButton(
            tooltip: 'Refresh',
            onPressed: _refresh,
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: FutureBuilder<({List<ModelStatus> items, String nllbPath})>(
        future: _statusFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Text('Unable to inspect local models: ${snapshot.error}'),
              ),
            );
          }

          final data = snapshot.data!;
          return ListView(
            padding: const EdgeInsets.all(16),
            children: <Widget>[
              Card(
                color: theme.colorScheme.secondaryContainer,
                child: const Padding(
                  padding: EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        'Offline-first architecture',
                        style: TextStyle(fontWeight: FontWeight.w600),
                      ),
                      SizedBox(height: 6),
                      Text(
                        'All OCR, glossary replacement, Ethiopian calendar conversion, '
                        '.ics export, and saved history run locally with zero internet required. '
                        'Drop amh.traineddata and eng.traineddata into assets/tessdata/ before building.',
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),
              for (final item in data.items) ...<Widget>[
                Card(
                  child: ListTile(
                    leading: Icon(
                      item.isReady
                          ? Icons.check_circle_outline
                          : Icons.pending_outlined,
                      color: item.isReady
                          ? theme.colorScheme.primary
                          : theme.colorScheme.error,
                    ),
                    title: Text(item.name),
                    subtitle: Padding(
                      padding: const EdgeInsets.only(top: 4),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text('${item.category} · ${item.formattedSize}'),
                          const SizedBox(height: 2),
                          Text(
                            item.location,
                            style: theme.textTheme.bodySmall,
                          ),
                          const SizedBox(height: 4),
                          Text(item.detail),
                        ],
                      ),
                    ),
                    isThreeLine: true,
                  ),
                ),
                const SizedBox(height: 8),
              ],
              const SizedBox(height: 8),
              Text(
                'Phase 2 drop-in path (quantized NLLB-200):',
                style: theme.textTheme.labelLarge,
              ),
              const SizedBox(height: 4),
              SelectableText(
                data.nllbPath,
                style: theme.textTheme.bodySmall,
              ),
            ],
          );
        },
      ),
    );
  }
}
