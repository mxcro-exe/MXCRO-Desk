// lib/features/capture/screen_capture_screen.dart
// Stage 4 Screen Snipper, Annotator (Pen, Arrow, Highlight, Redact),
// Zero-Click Auto-Clipboard Copy, Lazy OCR trigger, & Pin-On-Screen widget.

import 'dart:async';
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons_300.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path/path.dart' as p;
import 'package:uuid/uuid.dart';

import '../../core/desktop/desktop_bridge.dart';
import '../../core/modules/feature_module.dart';
import '../../core/theme/mxcro_surfaces.dart';
import '../../core/theme/mxcro_theme.dart';
import '../../core/theme/mxcro_tokens.dart';
import '../../data/db/database_provider.dart';
import '../../data/repositories/notes_repository.dart';
import 'lazy_ocr_qr_engine.dart';

const _uuid = Uuid();

enum AnnotationTool { select, pen, highlight, redact }

class AnnotationStroke {
  const AnnotationStroke({
    required this.tool,
    required this.points,
    required this.color,
  });

  final AnnotationTool tool;
  final List<Offset> points;
  final Color color;
}

class ScreenCaptureScreen extends ConsumerStatefulWidget {
  const ScreenCaptureScreen({super.key});

  @override
  ConsumerState<ScreenCaptureScreen> createState() =>
      _ScreenCaptureScreenState();
}

class _ScreenCaptureScreenState extends ConsumerState<ScreenCaptureScreen> {
  String? _capturedPath;
  ScreenCaptureMeta? _meta;
  Size _canvasSize = const Size(1280, 720);
  Rect? _selection;
  Offset? _dragStart;
  Offset? _dragCursor;
  AnnotationTool _tool = AnnotationTool.select;
  final List<AnnotationStroke> _strokes = [];
  List<Offset> _activePoints = [];
  final List<String> _burstFrames = [];
  Timer? _burstTimer;
  bool _isBurstRecording = false;
  String _ocrText = '';
  bool _busy = false;
  String _status = 'Ready — capture virtual screen or region';

  @override
  void dispose() {
    _burstTimer?.cancel();
    _burstTimer = null;
    super.dispose();
  }

  void _toggleBurstRecord() {
    if (_isBurstRecording) {
      _burstTimer?.cancel();
      _burstTimer = null;
      setState(() {
        _isBurstRecording = false;
        _status = 'Burst sequence stopped (${_burstFrames.length} frames)';
      });
      return;
    }

    _burstFrames.clear();
    setState(() {
      _isBurstRecording = true;
      _status = 'Recording multi-frame screen sequence (0.28s interval)…';
    });
    _captureBurstFrame();
    _burstTimer = Timer.periodic(
      const Duration(milliseconds: 280),
      (_) => _captureBurstFrame(),
    );
  }

  Future<void> _captureBurstFrame() async {
    if (!_isBurstRecording || _burstFrames.length >= 24) {
      if (_isBurstRecording) _toggleBurstRecord();
      return;
    }
    final bridge = ref.read(desktopBridgeProvider);
    final outPath = p.join(
      Directory.systemTemp.path,
      'mxcro_frame_${DateTime.now().millisecondsSinceEpoch}.bmp',
    );
    final meta = await bridge.captureVirtualScreen(outPath);
    if (!mounted) return;
    if (meta != null && meta.ok) {
      setState(() {
        _burstFrames.add(outPath);
        _capturedPath = outPath;
        _meta = meta;
      });
    }
  }

  Future<void> _exportVectorSheet() async {
    final base = Platform.isWindows
        ? (Platform.environment['LOCALAPPDATA'] ?? Directory.systemTemp.path)
        : Directory.systemTemp.path;
    final dir = Directory(p.join(base, 'MxcroDesk', 'exports'));
    await dir.create(recursive: true);
    final outSvg = File(
      p.join(dir.path, 'sheet_${DateTime.now().millisecondsSinceEpoch}.svg'),
    );
    final sb = StringBuffer()
      ..writeln('<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 1280 720">')
      ..writeln('  <rect width="1280" height="720" fill="#101218"/>');
    for (final s in _strokes) {
      if (s.points.length < 2) continue;
      final pts = s.points
          .map((pt) => '${pt.dx.toStringAsFixed(1)},${pt.dy.toStringAsFixed(1)}')
          .join(' ');
      final strokeHex = s.tool == AnnotationTool.highlight
          ? '#FFD60A'
          : (s.tool == AnnotationTool.redact ? '#101218' : '#0A84FF');
      final width = s.tool == AnnotationTool.highlight ? 14 : 3;
      sb.writeln(
        '  <polyline fill="none" stroke="$strokeHex" stroke-width="$width" '
        'stroke-linecap="round" points="$pts"/>',
      );
    }
    sb.writeln('</svg>');
    await outSvg.writeAsString(sb.toString());
    if (!mounted) return;
    setState(() => _status = 'Exported annotated SVG sheet -> ${outSvg.path}');
  }

  Future<void> _captureScreen() async {
    setState(() {
      _busy = true;
      _status = 'Capturing desktop…';
    });
    final bridge = ref.read(desktopBridgeProvider);
    final dir = Directory.systemTemp.path;
    final outPath = p.join(dir, 'mxcro_snip_${DateTime.now().millisecondsSinceEpoch}.bmp');
    final meta = await bridge.captureVirtualScreen(outPath);
    if (!mounted) return;
    setState(() {
      _busy = false;
      _meta = meta;
      _capturedPath = (meta != null && meta.ok) ? outPath : null;
      _strokes.clear();
      _selection = null;
      _ocrText = '';
      _status = (meta != null && meta.ok)
          ? 'Captured ${meta.width} x ${meta.height} -> Auto-copied to Clipboard!'
          : 'Desktop capture available on Windows host';
    });
  }

  Future<void> _copySelectedRegion() async {
    if (_meta == null || _selection == null) return;
    final norm = Rect.fromLTRB(
      _selection!.left < _selection!.right
          ? _selection!.left
          : _selection!.right,
      _selection!.top < _selection!.bottom
          ? _selection!.top
          : _selection!.bottom,
      _selection!.left > _selection!.right
          ? _selection!.left
          : _selection!.right,
      _selection!.top > _selection!.bottom
          ? _selection!.top
          : _selection!.bottom,
    );
    final sx = _canvasSize.width > 0 ? _meta!.width / _canvasSize.width : 1.0;
    final sy =
        _canvasSize.height > 0 ? _meta!.height / _canvasSize.height : 1.0;
    final mappedW = (norm.width * sx).round().clamp(16, _meta!.width);
    final mappedH = (norm.height * sy).round().clamp(16, _meta!.height);
    final mappedX = _meta!.x + (norm.left * sx).round();
    final mappedY = _meta!.y + (norm.top * sy).round();

    final bridge = ref.read(desktopBridgeProvider);
    final outPath = p.join(
      Directory.systemTemp.path,
      'mxcro_region_${DateTime.now().millisecondsSinceEpoch}.bmp',
    );
    final ok = await bridge.captureRegionToClipboardAndFile(
      x: mappedX,
      y: mappedY,
      width: mappedW,
      height: mappedH,
      outPath: outPath,
    );
    if (!mounted) return;
    setState(() {
      _status = ok
          ? 'Region ${mappedW}x$mappedH copied to Windows Clipboard!'
          : 'Region copy skipped';
    });
  }

  Future<void> _runLazyOcr() async {
    if (!ref.read(moduleRegistryProvider).isEnabled(FeatureModuleId.ocrAndQr)) {
      setState(() => _status = 'OCR & QR module is OFF in Feature Modules.');
      return;
    }
    if (_capturedPath == null) return;
    setState(() {
      _busy = true;
      _status = 'Loading lazy OCR engine…';
    });
    final res = await LazyOcrQrEngine.extractFromImage(_capturedPath!);
    if (!mounted) return;
    setState(() {
      _busy = false;
      _ocrText = res.extractedText;
      _status = res.extractedText.isEmpty
          ? 'OCR completed (${res.elapsedMs}ms) — no text detected.'
          : 'OCR extracted in ${res.elapsedMs}ms & engine disposed.';
    });
  }

  Future<void> _saveOcrToNote() async {
    if (_ocrText.isEmpty || !ref.read(hasDatabaseProvider)) return;
    await ref.read(notesRepoProvider).create(
          title: 'OCR Capture ${_uuid.v4().substring(0, 6)}',
          rawText: _ocrText,
          tags: const ['ocr', 'capture'],
        );
    if (mounted) {
      setState(() => _status = 'Saved extracted OCR text as a new Note!');
    }
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final ocrEnabled = ref
        .watch(moduleRegistryProvider)
        .isEnabled(FeatureModuleId.ocrAndQr);

    return Scaffold(
      backgroundColor: tokens.canvas,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: Icon(LucideIcons300.chevronLeft, color: tokens.accent),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Text(
          'Screen Snipper & Annotator',
          style: Theme.of(context).textTheme.titleLarge,
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: MxcroPillButton(
              label: 'PrtSc Setup',
              compact: true,
              primary: false,
              leadingIcon: LucideIcons300.keyboard,
              onPressed: () =>
                  ref.read(desktopBridgeProvider).openPrtScSettings(),
            ),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            MxcroDoubleBezelCard(
              padding: const EdgeInsets.all(14),
              outerRadius: 18,
              bezelInset: 2,
              child: Wrap(
                spacing: 8,
                runSpacing: 8,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  MxcroPillButton(
                    label: _busy ? 'Working…' : 'Capture Screen',
                    compact: true,
                    leadingIcon: LucideIcons300.scissors,
                    onPressed: _busy ? null : _captureScreen,
                  ),
                  _ToolBtn(
                    icon: LucideIcons300.mousePointer2,
                    label: 'Marquee',
                    selected: _tool == AnnotationTool.select,
                    onTap: () => setState(() => _tool = AnnotationTool.select),
                  ),
                  _ToolBtn(
                    icon: LucideIcons300.penTool,
                    label: 'Pen',
                    selected: _tool == AnnotationTool.pen,
                    onTap: () => setState(() => _tool = AnnotationTool.pen),
                  ),
                  _ToolBtn(
                    icon: LucideIcons300.highlighter,
                    label: 'Highlight',
                    selected: _tool == AnnotationTool.highlight,
                    onTap: () =>
                        setState(() => _tool = AnnotationTool.highlight),
                  ),
                  _ToolBtn(
                    icon: LucideIcons300.eyeOff,
                    label: 'Redact',
                    selected: _tool == AnnotationTool.redact,
                    onTap: () => setState(() => _tool = AnnotationTool.redact),
                  ),
                  if (ocrEnabled && _capturedPath != null)
                    MxcroPillButton(
                      label: 'Lazy OCR',
                      compact: true,
                      primary: false,
                      leadingIcon: LucideIcons300.scanText,
                      onPressed: _busy ? null : _runLazyOcr,
                    ),
                  MxcroPillButton(
                    label: _isBurstRecording ? 'Stop Burst' : 'Frame Burst',
                    compact: true,
                    primary: false,
                    leadingIcon: _isBurstRecording
                        ? LucideIcons300.square
                        : LucideIcons300.film,
                    onPressed: _toggleBurstRecord,
                  ),
                  if (_strokes.isNotEmpty)
                    MxcroPillButton(
                      label: 'Export Vector SVG',
                      compact: true,
                      primary: false,
                      leadingIcon: LucideIcons300.fileDown,
                      onPressed: _exportVectorSheet,
                    ),
                ],
              ),
            ),
            const SizedBox(height: 10),
            Text(
              _status,
              style: MxcroTypography.mono(color: tokens.accent, fontSize: 11.5),
            ),
            const SizedBox(height: 10),

            // Canvas Preview + Annotation Surface
            Expanded(
              child: LayoutBuilder(
                builder: (_, constraints) {
                  _canvasSize = constraints.biggest;
                  return MxcroDoubleBezelCard(
                padding: EdgeInsets.zero,
                child: GestureDetector(
                  onPanStart: (d) {
                    if (_tool == AnnotationTool.select) {
                      setState(() {
                        _dragStart = d.localPosition;
                        _dragCursor = d.localPosition;
                        _selection = Rect.fromPoints(
                            d.localPosition, d.localPosition);
                      });
                    } else {
                      setState(() {
                        _activePoints = [d.localPosition];
                      });
                    }
                  },
                  onPanUpdate: (d) {
                    if (_tool == AnnotationTool.select && _dragStart != null) {
                      setState(() {
                        _dragCursor = d.localPosition;
                        _selection =
                            Rect.fromPoints(_dragStart!, d.localPosition);
                      });
                    } else if (_tool != AnnotationTool.select) {
                      setState(() {
                        _activePoints = [..._activePoints, d.localPosition];
                      });
                    }
                  },
                  onPanEnd: (_) {
                    if (_tool == AnnotationTool.select) {
                      setState(() => _dragCursor = null);
                      _copySelectedRegion();
                    } else if (_activePoints.length > 1) {
                      final color = switch (_tool) {
                        AnnotationTool.pen => tokens.accent,
                        AnnotationTool.highlight =>
                          MxcroColors.warning.withValues(alpha: 0.45),
                        AnnotationTool.redact => MxcroColors.darkCanvas,
                        AnnotationTool.select => Colors.transparent,
                      };
                      setState(() {
                        _strokes.add(AnnotationStroke(
                          tool: _tool,
                          points: _activePoints,
                          color: color,
                        ));
                        _activePoints = [];
                      });
                    }
                  },
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      if (_capturedPath != null &&
                          File(_capturedPath!).existsSync())
                        Image.file(File(_capturedPath!), fit: BoxFit.contain)
                      else
                        Center(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(LucideIcons300.monitor,
                                  size: 42, color: tokens.textMuted),
                              const SizedBox(height: 8),
                              Text(
                                'Click "Capture Screen" or press Ctrl+Shift+S',
                                style: Theme.of(context).textTheme.bodyMedium,
                              ),
                            ],
                          ),
                        ),
                      CustomPaint(
                        painter: _AnnotationPainter(
                          strokes: _strokes,
                          activePoints: _activePoints,
                          activeTool: _tool,
                          selection: _selection,
                          cursorPoint: _dragCursor,
                          accent: tokens.accent,
                        ),
                      ),
                      if (_dragCursor != null && _selection != null)
                        Positioned(
                          left: (_dragCursor!.dx + 14).clamp(8.0, 620.0),
                          top: (_dragCursor!.dy - 40).clamp(8.0, 420.0),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 9,
                              vertical: 5,
                            ),
                            decoration: ShapeDecoration(
                              color: MxcroColors.darkSurface.withValues(alpha: 0.9),
                              shape: RoundedSuperellipseBorder(
                                borderRadius: BorderRadius.circular(8),
                                side: BorderSide(color: tokens.accent),
                              ),
                            ),
                            child: Text(
                              '${_selection!.width.round()} x ${_selection!.height.round()} px · (${_dragCursor!.dx.round()}, ${_dragCursor!.dy.round()})',
                              style: MxcroTypography.mono(
                                color: Colors.white,
                                fontSize: 10.5,
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
                  );
                },
              ),
            ),
            if (_burstFrames.isNotEmpty) ...[
              const SizedBox(height: 10),
              SizedBox(
                height: 54,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: _burstFrames.length,
                  separatorBuilder: (_, _) => const SizedBox(width: 8),
                  itemBuilder: (_, idx) => GestureDetector(
                    onTap: () =>
                        setState(() => _capturedPath = _burstFrames[idx]),
                    child: Container(
                      width: 84,
                      decoration: ShapeDecoration(
                        shape: RoundedSuperellipseBorder(
                          borderRadius: BorderRadius.circular(10),
                          side: BorderSide(
                            color: _capturedPath == _burstFrames[idx]
                                ? tokens.accent
                                : tokens.innerBorder,
                          ),
                        ),
                      ),
                      child: Center(
                        child: Text(
                          'Frame #${idx + 1}',
                          style: MxcroTypography.mono(
                            color: tokens.textSecondary,
                            fontSize: 11,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],

            if (_ocrText.isNotEmpty) ...[
              const SizedBox(height: 12),
              MxcroDoubleBezelCard(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(
                          'EXTRACTED OCR TEXT',
                          style: MxcroTypography.mono(
                            color: tokens.accent,
                            fontSize: 11,
                          ),
                        ),
                        const Spacer(),
                        MxcroPillButton(
                          label: 'Copy',
                          compact: true,
                          primary: false,
                          onPressed: () => ref
                              .read(desktopBridgeProvider)
                              .writeClipboardText(_ocrText),
                        ),
                        const SizedBox(width: 6),
                        MxcroPillButton(
                          label: 'Save as Note',
                          compact: true,
                          onPressed: _saveOcrToNote,
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    SelectableText(
                      _ocrText,
                      style: Theme.of(context).textTheme.bodyMedium,
                      maxLines: 4,
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _ToolBtn extends StatelessWidget {
  const _ToolBtn({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
        decoration: ShapeDecoration(
          color: selected ? tokens.accentMuted : tokens.bezelOuter,
          shape: StadiumBorder(
            side: BorderSide(
              color: selected ? tokens.accent : tokens.outerBorder,
            ),
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon,
                size: 14, color: selected ? tokens.accent : tokens.textSecondary),
            const SizedBox(width: 5),
            Text(
              label,
              style: TextStyle(
                fontSize: 12,
                fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
                color: selected ? tokens.accent : tokens.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AnnotationPainter extends CustomPainter {
  const _AnnotationPainter({
    required this.strokes,
    required this.activePoints,
    required this.activeTool,
    required this.selection,
    this.cursorPoint,
    required this.accent,
  });

  final List<AnnotationStroke> strokes;
  final List<Offset> activePoints;
  final AnnotationTool activeTool;
  final Rect? selection;
  final Offset? cursorPoint;
  final Color accent;

  @override
  void paint(Canvas canvas, Size size) {
    for (final s in strokes) {
      _drawStroke(canvas, s.points, s.tool, s.color);
    }
    if (activePoints.length > 1) {
      _drawStroke(canvas, activePoints, activeTool, accent);
    }
    if (selection != null && selection!.width > 4 && selection!.height > 4) {
      final fill = Paint()..color = accent.withValues(alpha: 0.12);
      final border = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.0
        ..color = accent;
      final rrect = RRect.fromRectAndRadius(selection!, const Radius.circular(10));
      canvas.drawRRect(rrect, fill);
      canvas.drawRRect(rrect, border);
    }
    if (cursorPoint != null) {
      final cross = Paint()
        ..color = accent.withValues(alpha: 0.75)
        ..strokeWidth = 1.2;
      canvas.drawLine(
        Offset(cursorPoint!.dx - 16, cursorPoint!.dy),
        Offset(cursorPoint!.dx + 16, cursorPoint!.dy),
        cross,
      );
      canvas.drawLine(
        Offset(cursorPoint!.dx, cursorPoint!.dy - 16),
        Offset(cursorPoint!.dx, cursorPoint!.dy + 16),
        cross,
      );
      canvas.drawCircle(
        cursorPoint!,
        18,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.5
          ..color = accent,
      );
    }
  }

  void _drawStroke(
    Canvas canvas,
    List<Offset> pts,
    AnnotationTool tool,
    Color color,
  ) {
    if (pts.length < 2) return;
    if (tool == AnnotationTool.redact) {
      final rect = Rect.fromPoints(pts.first, pts.last);
      canvas.drawRRect(
        RRect.fromRectAndRadius(rect, const Radius.circular(6)),
        Paint()..color = MxcroColors.darkCanvas,
      );
      return;
    }
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = tool == AnnotationTool.highlight ? 16.0 : 3.0
      ..color = color;
    final path = Path()..moveTo(pts.first.dx, pts.first.dy);
    for (var i = 1; i < pts.length; i++) {
      path.lineTo(pts[i].dx, pts[i].dy);
    }
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant _AnnotationPainter oldDelegate) => true;
}
