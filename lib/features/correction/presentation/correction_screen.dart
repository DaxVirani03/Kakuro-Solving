import 'dart:math' as math;
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../puzzle/application/providers.dart';
import '../../puzzle/presentation/puzzle_screen.dart';
import '../application/providers.dart';
import '../data/services/correction_import_service.dart';
import '../domain/models/cv_models.dart';
import 'services/image_input_service.dart';

enum _CorrectionMenuAction { upload, clear }

class CorrectionScreen extends ConsumerStatefulWidget {
  const CorrectionScreen({super.key});

  static const String routeName = '/correction';

  @override
  ConsumerState<CorrectionScreen> createState() => _CorrectionScreenState();
}

class _CorrectionScreenState extends ConsumerState<CorrectionScreen> {
  final ImageInputService _imageInputService = createImageInputService();
  Uint8List? _selectedImageBytes;
  String? _selectedImageName;
  CorrectionImportResult? _importResult;
  bool _isProcessing = false;

  Future<void> _pickImage() async {
    try {
      final PickedImage? pickedImage = await _imageInputService.pickImage();
      if (!mounted || pickedImage == null) {
        return;
      }

      setState(() {
        _selectedImageBytes = pickedImage.bytes;
        _selectedImageName = pickedImage.name;
        _importResult = null;
        _isProcessing = true;
      });

      final CorrectionImportResult result = await ref
          .read(correctionImportServiceProvider)
          .importImage(pickedImage.bytes);

      if (!mounted) {
        return;
      }

      setState(() {
        _importResult = result;
        _isProcessing = false;
      });
    } on UnsupportedError catch (error) {
      if (!mounted) {
        return;
      }
      setState(() {
        _isProcessing = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(error.message ?? 'Image upload is not supported on this platform.')),
      );
    } catch (_) {
      if (!mounted) {
        return;
      }
      setState(() {
        _isProcessing = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Unable to process the selected image. Please try again.')),
      );
    }
  }

  void _clearImage() {
    ref.read(activePuzzleProvider.notifier).state = null;
    setState(() {
      _selectedImageBytes = null;
      _selectedImageName = null;
      _importResult = null;
      _isProcessing = false;
    });
  }

  void _startSolving() {
    final importedPuzzle = _importResult?.puzzle;
    if (importedPuzzle == null) {
      return;
    }

    ref.read(activePuzzleProvider.notifier).state = importedPuzzle;
    Navigator.pushNamed(context, PuzzleScreen.routeName);
  }

  @override
  Widget build(BuildContext context) {
    final Uint8List? previewBytes = _importResult?.pipelineOutput.processedImage ?? _selectedImageBytes;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Hybrid Correction'),
        actions: <Widget>[
          PopupMenuButton<_CorrectionMenuAction>(
            onSelected: (_CorrectionMenuAction action) {
              switch (action) {
                case _CorrectionMenuAction.upload:
                  _pickImage();
                  break;
                case _CorrectionMenuAction.clear:
                  _clearImage();
                  break;
              }
            },
            itemBuilder: (BuildContext context) => <PopupMenuEntry<_CorrectionMenuAction>>[
              const PopupMenuItem<_CorrectionMenuAction>(
                value: _CorrectionMenuAction.upload,
                child: Text('Upload Image'),
              ),
              const PopupMenuItem<_CorrectionMenuAction>(
                value: _CorrectionMenuAction.clear,
                child: Text('Clear Image'),
              ),
            ],
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Expanded(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Theme.of(context).colorScheme.outline),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: _CorrectionPreview(
                    previewBytes: previewBytes,
                    importResult: _importResult,
                    isProcessing: _isProcessing,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 12),
            OutlinedButton.icon(
              onPressed: _isProcessing ? null : _pickImage,
              icon: const Icon(Icons.upload_file),
              label: Text(_selectedImageBytes == null ? 'Upload Image' : 'Replace Image'),
            ),
            const SizedBox(height: 8),
            Text(
              _statusText(),
              style: Theme.of(context).textTheme.bodySmall,
              textAlign: TextAlign.center,
            ),
            if (_selectedImageName != null) ...<Widget>[
              const SizedBox(height: 6),
              Text(
                _selectedImageName!,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.bodySmall,
                textAlign: TextAlign.center,
              ),
            ],
            const SizedBox(height: 12),
            FilledButton(
              onPressed: _importResult?.canStartSolving == true && !_isProcessing ? _startSolving : null,
              child: const Text('Confirm and Start Solving'),
            ),
          ],
        ),
      ),
    );
  }

  String _statusText() {
    if (_isProcessing) {
      return 'Processing image and matching puzzle grid...';
    }

    if (_importResult == null) {
      return 'Upload a puzzle image to detect the grid, clue cells, and correction overlay.';
    }

    final CvPipelineOutput output = _importResult!.pipelineOutput;
    final String summary =
        'Detected ${output.gridLines.length} grid lines and ${output.clues.length} clue cells at ${(output.confidence * 100).round()}% confidence.';

    if (_importResult!.canStartSolving) {
      return '$summary Imported puzzle is ready to solve.';
    }

    return '$summary ${_importResult!.warning ?? 'This image is not mapped to an importable puzzle yet.'}';
  }
}

class _CorrectionPreview extends StatelessWidget {
  const _CorrectionPreview({
    required this.previewBytes,
    required this.importResult,
    required this.isProcessing,
  });

  final Uint8List? previewBytes;
  final CorrectionImportResult? importResult;
  final bool isProcessing;

  @override
  Widget build(BuildContext context) {
    if (previewBytes == null) {
      return const Center(
        child: Text(
          'Boundary + Grid Correction Canvas\n\n'
          '- Upload an image\n- Review detected grid\n- Review clue cells\n- Start solving imported puzzle',
          textAlign: TextAlign.center,
        ),
      );
    }

    if (importResult == null) {
      return Center(child: Image.memory(previewBytes!, fit: BoxFit.contain));
    }

    final CvPipelineOutput output = importResult!.pipelineOutput;

    return Center(
      child: AspectRatio(
        aspectRatio: output.imageWidth / math.max(output.imageHeight, 1),
        child: Stack(
          fit: StackFit.expand,
          children: <Widget>[
            Image.memory(previewBytes!, fit: BoxFit.fill),
            CustomPaint(
              painter: _CorrectionOverlayPainter(
                gridLines: output.gridLines,
                clues: output.clues,
              ),
            ),
            if (isProcessing)
              const ColoredBox(
                color: Color(0x88000000),
                child: Center(child: CircularProgressIndicator.adaptive()),
              ),
          ],
        ),
      ),
    );
  }
}

class _CorrectionOverlayPainter extends CustomPainter {
  const _CorrectionOverlayPainter({required this.gridLines, required this.clues});

  final List<CvGridLine> gridLines;
  final List<OcrClue> clues;

  @override
  void paint(Canvas canvas, Size size) {
    final Paint linePaint = Paint()
      ..color = const Color(0xFF00A86B)
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke;
    final Paint cluePaint = Paint()..color = const Color(0x66FFB300);

    final List<double> verticals = gridLines
        .where((CvGridLine line) => (line.x1 - line.x2).abs() < 0.0001)
        .map((CvGridLine line) => line.x1)
        .toSet()
        .toList()
      ..sort();
    final List<double> horizontals = gridLines
        .where((CvGridLine line) => (line.y1 - line.y2).abs() < 0.0001)
        .map((CvGridLine line) => line.y1)
        .toSet()
        .toList()
      ..sort();

    for (final CvGridLine line in gridLines) {
      canvas.drawLine(
        Offset(line.x1 * size.width, line.y1 * size.height),
        Offset(line.x2 * size.width, line.y2 * size.height),
        linePaint,
      );
    }

    if (verticals.length < 2 || horizontals.length < 2) {
      return;
    }

    for (final OcrClue clue in clues) {
      if (clue.column + 1 >= verticals.length || clue.row + 1 >= horizontals.length) {
        continue;
      }

      final Rect rect = Rect.fromLTRB(
        verticals[clue.column] * size.width,
        horizontals[clue.row] * size.height,
        verticals[clue.column + 1] * size.width,
        horizontals[clue.row + 1] * size.height,
      );
      canvas.drawRect(rect, cluePaint);

      final TextPainter textPainter = TextPainter(
        text: TextSpan(
          text: _labelFor(clue),
          style: const TextStyle(
            color: Color(0xFF6D4C00),
            fontSize: 12,
            fontWeight: FontWeight.w700,
          ),
        ),
        textDirection: TextDirection.ltr,
        maxLines: 2,
      )..layout(maxWidth: math.max(rect.width - 8, 16));
      textPainter.paint(canvas, Offset(rect.left + 4, rect.top + 4));
    }
  }

  String _labelFor(OcrClue clue) {
    final List<String> lines = <String>[];
    if (clue.across != null) {
      lines.add('A ${clue.across}');
    }
    if (clue.down != null) {
      lines.add('D ${clue.down}');
    }
    return lines.join('\n');
  }

  @override
  bool shouldRepaint(covariant _CorrectionOverlayPainter oldDelegate) {
    return oldDelegate.gridLines != gridLines || oldDelegate.clues != clues;
  }
}
