import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../models/ocr_language.dart';
import '../services/image_preprocessor.dart';
import '../services/ocr_service.dart';

/// Tab 1: Offline camera/gallery capture, rotation/contrast preprocessing, OCR.
class ScanOcrTab extends StatefulWidget {
  const ScanOcrTab({
    super.key,
    required this.ocrService,
    required this.preprocessor,
    required this.onSendToText,
  });

  final OcrService ocrService;
  final ImagePreprocessor preprocessor;
  final void Function(String text, OcrLanguage language) onSendToText;

  @override
  State<ScanOcrTab> createState() => _ScanOcrTabState();
}

class _ScanOcrTabState extends State<ScanOcrTab> {
  final ImagePicker _picker = ImagePicker();
  final TextEditingController _ocrResultController = TextEditingController();

  Uint8List? _originalBytes;
  Uint8List? _processedBytes;
  int _rotationDegrees = 0;
  double _contrast = 1.0;
  bool _grayscale = true;
  OcrLanguage _language = OcrLanguage.amhEng;
  bool _busy = false;
  String? _statusMessage;

  @override
  void dispose() {
    _ocrResultController.dispose();
    super.dispose();
  }

  Future<void> _pickImage(ImageSource source) async {
    try {
      final picked = await _picker.pickImage(source: source, imageQuality: 95);
      if (picked == null) return;
      final bytes = await picked.readAsBytes();
      if (!mounted) return;
      setState(() {
        _originalBytes = bytes;
        _rotationDegrees = 0;
        _contrast = 1.0;
        _statusMessage = 'Image loaded. Adjust rotation/contrast, then run OCR.';
      });
      _applyPreprocessing();
    } catch (e) {
      if (!mounted) return;
      setState(() => _statusMessage = 'Failed to pick image: $e');
    }
  }

  void _applyPreprocessing() {
    final source = _originalBytes;
    if (source == null) return;
    try {
      final out = widget.preprocessor.processBytes(
        source,
        rotationDegrees: _rotationDegrees,
        contrast: _contrast,
        grayscale: _grayscale,
      );
      setState(() => _processedBytes = out);
    } catch (e) {
      setState(() => _statusMessage = 'Image preprocessing error: $e');
    }
  }

  Future<void> _runOcr() async {
    final imageBytes = _processedBytes ?? _originalBytes;
    if (imageBytes == null) {
      setState(() => _statusMessage = 'Select or capture a notice photo first.');
      return;
    }

    setState(() {
      _busy = true;
      _statusMessage = 'Running offline OCR (${_language.code})...';
    });

    try {
      final tempFile = await widget.preprocessor.writeTempPng(
        imageBytes,
        tag: _language.code.replaceAll('+', '_'),
      );
      final text = await widget.ocrService.extractText(
        imagePath: tempFile.path,
        language: _language,
      );
      if (!mounted) return;
      setState(() {
        _ocrResultController.text = text;
        _statusMessage = text.isEmpty
            ? 'No text detected. Try rotating or increasing contrast.'
            : 'OCR complete (${text.length} chars).';
      });
    } catch (e) {
      if (!mounted) return;
      setState(
        () => _statusMessage =
            'OCR failed: $e. Confirm traineddata files in Models screen.',
      );
    } finally {
      if (mounted) {
        setState(() => _busy = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final previewBytes = _processedBytes ?? _originalBytes;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: <Widget>[
        Row(
          children: <Widget>[
            Expanded(
              child: FilledButton.icon(
                onPressed: _busy ? null : () => _pickImage(ImageSource.camera),
                icon: const Icon(Icons.photo_camera_outlined),
                label: const Text('Camera'),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: OutlinedButton.icon(
                onPressed: _busy ? null : () => _pickImage(ImageSource.gallery),
                icon: const Icon(Icons.photo_library_outlined),
                label: const Text('Gallery'),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Card(
          clipBehavior: Clip.antiAlias,
          child: SizedBox(
            height: 220,
            child: previewBytes == null
                ? Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        Icon(
                          Icons.document_scanner_outlined,
                          size: 48,
                          color: theme.colorScheme.outline,
                        ),
                        const SizedBox(height: 8),
                        const Text('Capture or pick a DTU notice photo'),
                      ],
                    ),
                  )
                : InteractiveViewer(
                    child: Image.memory(
                      previewBytes,
                      fit: BoxFit.contain,
                      width: double.infinity,
                    ),
                  ),
          ),
        ),
        const SizedBox(height: 16),
        Text('Rotate image', style: theme.textTheme.labelLarge),
        const SizedBox(height: 8),
        SegmentedButton<int>(
          segments: ImagePreprocessor.supportedRotations
              .map(
                (deg) => ButtonSegment<int>(
                  value: deg,
                  label: Text('$deg°'),
                ),
              )
              .toList(),
          selected: <int>{_rotationDegrees},
          onSelectionChanged: (selection) {
            setState(() => _rotationDegrees = selection.first);
            _applyPreprocessing();
          },
        ),
        const SizedBox(height: 12),
        Row(
          children: <Widget>[
            Text(
              'Contrast: ${_contrast.toStringAsFixed(2)}x',
              style: theme.textTheme.labelLarge,
            ),
            Expanded(
              child: Slider(
                value: _contrast,
                min: 0.6,
                max: 2.0,
                divisions: 14,
                label: '${_contrast.toStringAsFixed(2)}x',
                onChanged: (value) => setState(() => _contrast = value),
                onChangeEnd: (_) => _applyPreprocessing(),
              ),
            ),
          ],
        ),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: const Text('Grayscale preprocessing'),
          subtitle: const Text('Often improves Amharic Fidel edge clarity'),
          value: _grayscale,
          onChanged: (value) {
            setState(() => _grayscale = value);
            _applyPreprocessing();
          },
        ),
        const SizedBox(height: 8),
        Text('OCR language', style: theme.textTheme.labelLarge),
        const SizedBox(height: 8),
        SegmentedButton<OcrLanguage>(
          segments: OcrLanguage.values
              .map(
                (lang) => ButtonSegment<OcrLanguage>(
                  value: lang,
                  label: Text(lang.code),
                ),
              )
              .toList(),
          selected: <OcrLanguage>{_language},
          onSelectionChanged: (selection) {
            setState(() => _language = selection.first);
          },
        ),
        const SizedBox(height: 16),
        FilledButton.icon(
          onPressed: _busy ? null : _runOcr,
          icon: _busy
              ? const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Icon(Icons.text_snippet_outlined),
          label: Text(_busy ? 'Extracting...' : 'Extract Text (${_language.code})'),
        ),
        if (_statusMessage != null) ...<Widget>[
          const SizedBox(height: 8),
          Text(
            _statusMessage!,
            style: theme.textTheme.bodySmall,
          ),
        ],
        const SizedBox(height: 16),
        TextField(
          controller: _ocrResultController,
          minLines: 4,
          maxLines: 8,
          decoration: const InputDecoration(
            labelText: 'Extracted notice text (editable)',
            alignLabelWithHint: true,
          ),
        ),
        const SizedBox(height: 12),
        FilledButton.tonalIcon(
          onPressed: () {
            final text = _ocrResultController.text.trim();
            if (text.isEmpty) {
              setState(
                () => _statusMessage = 'Extract or type text before sending to Text tab.',
              );
              return;
            }
            widget.onSendToText(text, _language);
          },
          icon: const Icon(Icons.arrow_forward),
          label: const Text('Open in Text & Utilities'),
        ),
      ],
    );
  }
}
