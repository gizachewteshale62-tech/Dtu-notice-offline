import 'package:flutter/material.dart';

import '../models/notice_entry.dart';
import '../services/export_service.dart';

/// Tab 3: Saved local history backed by `shared_preferences`.
class HistoryTab extends StatelessWidget {
  const HistoryTab({
    super.key,
    required this.entries,
    required this.loading,
    required this.exportService,
    required this.onOpenInText,
    required this.onDelete,
    required this.onClearAll,
  });

  final List<NoticeEntry> entries;
  final bool loading;
  final ExportService exportService;
  final void Function(NoticeEntry entry) onOpenInText;
  final Future<void> Function(String id) onDelete;
  final Future<void> Function() onClearAll;

  Future<void> _confirmClearAll(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Clear all saved history?'),
        content: const Text('This removes all local notice entries on this device.'),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Clear'),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await onClearAll();
    }
  }

  @override
  Widget build(BuildContext context) {
    if (loading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (entries.isEmpty) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(24),
          child: Text(
            'No saved notices yet.\nSave an entry from the Text tab to keep it offline.',
            textAlign: TextAlign.center,
          ),
        ),
      );
    }

    return Column(
      children: <Widget>[
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
          child: Row(
            children: <Widget>[
              Text('${entries.length} saved notice(s)'),
              const Spacer(),
              TextButton.icon(
                onPressed: () => _confirmClearAll(context),
                icon: const Icon(Icons.delete_sweep_outlined),
                label: const Text('Clear all'),
              ),
            ],
          ),
        ),
        Expanded(
          child: ListView.separated(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
            itemCount: entries.length,
            separatorBuilder: (_, __) => const SizedBox(height: 8),
            itemBuilder: (context, index) {
              final entry = entries[index];
              final timestamp = entry.createdAtIso.split('T').first;
              return Card(
                child: ListTile(
                  title: Text(
                    entry.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  subtitle: Text(
                    '$timestamp · ${entry.directionLabel} · OCR: ${entry.ocrLanguageCode}\n'
                    '${entry.translatedText.isNotEmpty ? entry.translatedText : entry.sourceText}',
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  isThreeLine: true,
                  onTap: () => onOpenInText(entry),
                  trailing: PopupMenuButton<String>(
                    onSelected: (action) async {
                      if (action == 'open') {
                        onOpenInText(entry);
                      } else if (action == 'txt') {
                        await exportService.exportAndShareTxt(
                          fileStem: entry.title,
                          content:
                              '${entry.title}\n\n${entry.sourceText}\n\n---\n${entry.translatedText}',
                          subject: entry.title,
                        );
                      } else if (action == 'ics') {
                        await exportService.exportAndShareIcs(
                          summary: entry.title,
                          description: entry.translatedText.isNotEmpty
                              ? entry.translatedText
                              : entry.sourceText,
                          startLocal: entry.createdAt,
                        );
                      } else if (action == 'delete') {
                        await onDelete(entry.id);
                      }
                    },
                    itemBuilder: (_) => const <PopupMenuEntry<String>>[
                      PopupMenuItem<String>(
                        value: 'open',
                        child: Text('Open in Text'),
                      ),
                      PopupMenuItem<String>(
                        value: 'txt',
                        child: Text('Share .txt'),
                      ),
                      PopupMenuItem<String>(
                        value: 'ics',
                        child: Text('Export .ics'),
                      ),
                      PopupMenuDivider(),
                      PopupMenuItem<String>(
                        value: 'delete',
                        child: Text('Delete'),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}
