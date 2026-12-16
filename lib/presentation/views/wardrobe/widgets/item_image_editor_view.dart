import 'dart:io';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/services/background_removal_service.dart';

enum EditMode {
  none,
  eraser,
  restore,
}

class ItemImageEditorView extends StatefulWidget {
  final String initialImagePath;

  const ItemImageEditorView({
    super.key,
    required this.initialImagePath,
  });

  @override
  State<ItemImageEditorView> createState() => _ItemImageEditorViewState();
}

class _ItemImageEditorViewState extends State<ItemImageEditorView> {
  late String _originalPath;
  String? _bgRemovedPath;
  String? _currentDisplayPath;

  bool _isProcessing = false;
  bool _showBgRemoved = true;
  bool _usedAi = false;
  String? _processingStatusAr;
  String? _processingStatusEn;
  final double _tolerance = 42.0;
  int _currentRotation = 0;
  String _bgPreviewStyle = 'checker'; // 'checker', 'white', 'neutral'

  // Acloset-style Manual Editing Tools
  EditMode _currentMode = EditMode.none;
  double _brushRadius = 24.0;
  final List<ManualStroke> _strokes = [];
  ManualStroke? _currentActiveStroke;

  final GlobalKey _imageKey = GlobalKey();

  @override
  void initState() {
    super.initState();
    _originalPath = widget.initialImagePath;
    _currentDisplayPath = _originalPath;
    _runBackgroundRemoval();
  }

  Future<void> _runBackgroundRemoval() async {
    setState(() {
      _isProcessing = true;
      _processingStatusAr = 'جاري عزل القطعة بالذكاء الاصطناعي...';
      _processingStatusEn = 'Segmenting garment with AI...';
    });
    try {
      final result = await BackgroundRemovalService.removeBackground(
        inputPath: _originalPath,
        tolerance: _tolerance,
        // Keep full canvas during editing so Restore/Eraser strokes align 1:1 with original
        autoCrop: false,
        onStatus: (ar, en) {
          if (mounted) {
            setState(() {
              _processingStatusAr = ar;
              _processingStatusEn = en;
            });
          }
        },
      );
      if (mounted) {
        setState(() {
          _bgRemovedPath = result.outputPath;
          _showBgRemoved = true;
          _usedAi = result.usedAi;
          _currentDisplayPath = _bgRemovedPath;
          _strokes.clear();
          _isProcessing = false;
        });

        if (!result.usedAi) {
          final isArabic = Get.locale?.languageCode == 'ar';
          final reason = result.fallbackReason;
          final msg = reason == 'noSubjectFound'
              ? (isArabic
                  ? 'لم يتم العثور على قطعة واضحة في الصورة؛ تم تطبيق العزل السريع ويمكنك استخدام الممحاة اليدوية.'
                  : 'No clear foreground garment detected; applied quick cutout. Use manual tools to refine.')
              : (isArabic
                  ? 'تأكد من الاتصال بالإنترنت مرة واحدة لتحميل نموذج Google AI، تم استخدام العزل السريع حالياً.'
                  : 'Connect to internet once to download Google AI model; quick local cutout applied.');
          Get.snackbar(
            isArabic ? 'تنبيه العزل الذكي' : 'AI Cutout Notice',
            msg,
            snackPosition: SnackPosition.BOTTOM,
            backgroundColor: AppColors.cardBackground,
            colorText: AppColors.darkText,
            duration: const Duration(seconds: 4),
          );
        }
      }
    } catch (e, stack) {
      debugPrint('Background removal error: $e\n$stack');
      if (mounted) {
        final isArabic = Get.locale?.languageCode == 'ar';
        setState(() {
          _isProcessing = false;
          _usedAi = false;
          _currentDisplayPath = _originalPath;
        });
        Get.snackbar(
          isArabic ? 'تنبيه' : 'Notice',
          isArabic
              ? 'تعذر عزل الخلفية تلقائياً، يمكنك استخدام الممحاة اليدوية بالأسفل'
              : 'Auto cutout failed; you can use the manual eraser below',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: AppColors.cardBackground,
          colorText: AppColors.darkText,
          duration: const Duration(seconds: 4),
        );
      }
    }
  }

  Future<void> _rotateImage() async {
    if (_currentDisplayPath == null) return;
    setState(() {
      _isProcessing = true;
      _processingStatusAr = 'جاري تدوير الصورة وعزلها...';
      _processingStatusEn = 'Rotating & segmenting...';
    });
    try {
      final rotatedOriginal = await BackgroundRemovalService.rotateImage(
        imagePath: _originalPath,
        angleDegrees: 90,
      );
      _originalPath = rotatedOriginal;
      _currentRotation = (_currentRotation + 90) % 360;

      final result = await BackgroundRemovalService.removeBackground(
        inputPath: _originalPath,
        tolerance: _tolerance,
        autoCrop: false,
      );

      if (mounted) {
        setState(() {
          _bgRemovedPath = result.outputPath;
          _usedAi = result.usedAi;
          _currentDisplayPath = _showBgRemoved ? _bgRemovedPath : _originalPath;
          _strokes.clear();
          _isProcessing = false;
        });
      }
    } catch (e) {
      if (mounted) setState(() => _isProcessing = false);
    }
  }

  void _toggleBackgroundMode() {
    setState(() {
      _showBgRemoved = !_showBgRemoved;
      _currentDisplayPath = (_showBgRemoved && _bgRemovedPath != null)
          ? _bgRemovedPath
          : _originalPath;
    });
  }

  Future<void> _onDone() async {
    setState(() {
      _isProcessing = true;
      _processingStatusAr = 'جاري حفظ القطعة...';
      _processingStatusEn = 'Saving cutout...';
    });
    try {
      String finalPath = (_showBgRemoved && _bgRemovedPath != null)
          ? _bgRemovedPath!
          : _originalPath;

      // Apply any manual strokes like Acloset
      if (_strokes.isNotEmpty && _showBgRemoved && _bgRemovedPath != null) {
        final renderBox = _imageKey.currentContext?.findRenderObject() as RenderBox?;
        final size = renderBox?.size ?? const Size(300, 300);

        finalPath = await BackgroundRemovalService.applyManualStrokes(
          originalPath: _originalPath,
          cutoutPath: _bgRemovedPath!,
          strokes: _strokes,
          canvasRenderWidth: size.width,
          canvasRenderHeight: size.height,
        );
      }

      // Tightly crop transparent edges for clean closet cards
      if (_showBgRemoved && _bgRemovedPath != null) {
        finalPath = await BackgroundRemovalService.cropTransparentBounds(finalPath);
      }

      Get.back(result: finalPath);
    } catch (e) {
      debugPrint('Error saving edited image: $e');
      Get.back(result: _currentDisplayPath);
    } finally {
      if (mounted) setState(() => _isProcessing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isArabic = Get.locale?.languageCode == 'ar';

    return Scaffold(
      backgroundColor: const Color(0xFF141414),
      appBar: AppBar(
        backgroundColor: const Color(0xFF141414),
        elevation: 0,
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.close_rounded, color: Colors.white),
          onPressed: () => Get.back(result: null),
        ),
        title: Text(
          isArabic ? 'تعديل وتفريغ القطعة' : 'Edit & Cutout Item',
          style: const TextStyle(
            color: Colors.white,
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
        ),
        actions: [
          // Save Button
          Center(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14),
              child: GestureDetector(
                onTap: _isProcessing ? null : _onDone,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 7),
                  decoration: BoxDecoration(
                    color: _isProcessing
                        ? AppColors.primary.withValues(alpha: 0.4)
                        : AppColors.primary,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    isArabic ? 'حفظ القطعة' : 'Save Item',
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w700,
                      fontSize: 13,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            // ── Top Bar: Mode Toggle + AI Key + BG Palette ─────────────────
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 6, 16, 10),
              child: Row(
                children: [
                  // Before/After Switcher
                  GestureDetector(
                    onTap: _isProcessing ? null : _toggleBackgroundMode,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: _showBgRemoved
                            ? AppColors.primary.withValues(alpha: 0.25)
                            : Colors.white.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: _showBgRemoved ? AppColors.primary : Colors.white24,
                          width: 1.2,
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            _showBgRemoved ? Icons.auto_fix_high_rounded : Icons.photo_rounded,
                            size: 15,
                            color: _showBgRemoved ? AppColors.primary : Colors.white,
                          ),
                          const SizedBox(width: 5),
                          Text(
                            _showBgRemoved
                                ? (isArabic ? 'بدون خلفية ✨' : 'Cutout ✨')
                                : (isArabic ? 'الأصلية' : 'Original'),
                            style: TextStyle(
                              color: _showBgRemoved ? AppColors.primary : Colors.white,
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  if (_usedAi && _showBgRemoved) ...[
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: const Color(0xFF2E7D32).withValues(alpha: 0.25),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: const Color(0xFF66BB6A).withValues(alpha: 0.5)),
                      ),
                      child: const Text(
                        'ML Kit AI ✓',
                        style: TextStyle(
                          color: Color(0xFFA5D6A7),
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],

                  const Spacer(),

                  // Background Preview Palette Switcher
                  Row(
                    children: [
                      _bgOptionButton(type: 'checker', label: '🏁', isSelected: _bgPreviewStyle == 'checker'),
                      const SizedBox(width: 5),
                      _bgOptionButton(type: 'white', label: '⚪', isSelected: _bgPreviewStyle == 'white'),
                      const SizedBox(width: 5),
                      _bgOptionButton(type: 'neutral', label: '🟤', isSelected: _bgPreviewStyle == 'neutral'),
                    ],
                  ),
                ],
              ),
            ),

            // ── Main Canvas with Touch Painting (Eraser / Restore like Acloset)
            Expanded(
              child: Center(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(22),
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        // Background Pattern Layer
                        Positioned.fill(child: _buildBackgroundPattern()),

                        // Clothing Image Display
                        if (_currentDisplayPath != null &&
                            File(_currentDisplayPath!).existsSync())
                          Padding(
                            padding: const EdgeInsets.all(12),
                            child: LayoutBuilder(
                              builder: (context, constraints) {
                                return GestureDetector(
                                  onPanStart: _currentMode == EditMode.none
                                      ? null
                                      : (details) {
                                          final localPos = details.localPosition;
                                          setState(() {
                                            _currentActiveStroke = ManualStroke(
                                              points: [localPos],
                                              isEraser: _currentMode == EditMode.eraser,
                                              brushRadius: _brushRadius,
                                            );
                                            _strokes.add(_currentActiveStroke!);
                                          });
                                        },
                                  onPanUpdate: _currentMode == EditMode.none
                                      ? null
                                      : (details) {
                                          final localPos = details.localPosition;
                                          if (_currentActiveStroke != null) {
                                            setState(() {
                                              _currentActiveStroke!.points.add(localPos);
                                            });
                                          }
                                        },
                                  onPanEnd: _currentMode == EditMode.none
                                      ? null
                                      : (_) {
                                          _currentActiveStroke = null;
                                        },
                                  child: CustomPaint(
                                    key: _imageKey,
                                    foregroundPainter: _StrokePainter(
                                      strokes: _strokes,
                                      currentStroke: _currentActiveStroke,
                                    ),
                                    child: Image.file(
                                      File(_currentDisplayPath!),
                                      fit: BoxFit.contain,
                                    ),
                                  ),
                                );
                              },
                            ),
                          ),

                        // Processing Indicator Overlay
                        if (_isProcessing)
                          Container(
                            color: Colors.black.withValues(alpha: 0.7),
                            padding: const EdgeInsets.all(24),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const SizedBox(
                                  width: 44,
                                  height: 44,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 3.5,
                                    valueColor: AlwaysStoppedAnimation<Color>(AppColors.primary),
                                  ),
                                ),
                                const SizedBox(height: 16),
                                Text(
                                  isArabic
                                      ? (_processingStatusAr ?? 'جاري عزل القطعة بالذكاء الاصطناعي...')
                                      : (_processingStatusEn ?? 'Segmenting garment with AI...'),
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 14,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  isArabic ? 'عزل أقمشة، حواف وتفاصيل المظهر' : 'Fabrics, trims & edges precision',
                                  style: TextStyle(
                                    color: Colors.white.withValues(alpha: 0.7),
                                    fontSize: 12,
                                  ),
                                ),
                              ],
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ),
            ),

            // ── Brush Radius Slider (Shown when Eraser or Restore is selected)
            if (_currentMode != EditMode.none)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
                color: const Color(0xFF1B1B1B),
                child: Row(
                  children: [
                    Text(
                      _currentMode == EditMode.eraser
                          ? (isArabic ? 'حجم الممحاة' : 'Eraser size')
                          : (isArabic ? 'حجم الفرشاة' : 'Brush size'),
                      style: const TextStyle(color: Colors.white70, fontSize: 12),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      width: _brushRadius * 0.8,
                      height: _brushRadius * 0.8,
                      decoration: BoxDecoration(
                        color: _currentMode == EditMode.eraser ? Colors.redAccent : Colors.greenAccent,
                        shape: BoxShape.circle,
                      ),
                    ),
                    Expanded(
                      child: Slider(
                        value: _brushRadius,
                        min: 8.0,
                        max: 60.0,
                        activeColor: _currentMode == EditMode.eraser ? Colors.redAccent : Colors.greenAccent,
                        onChanged: (v) => setState(() => _brushRadius = v),
                      ),
                    ),
                    Text(
                      '${_brushRadius.toInt()}px',
                      style: const TextStyle(color: Colors.white70, fontSize: 12, fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
              ),

            // ── Acloset-Style Bottom Toolbar ──────────────────────────────
            Container(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 18),
              decoration: const BoxDecoration(
                color: Color(0xFF1C1C1C),
                borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  // 1. Auto AI
                  _toolButton(
                    icon: Icons.auto_awesome_rounded,
                    label: isArabic ? 'تفريغ تلقائي' : 'Auto AI',
                    isActive: _currentMode == EditMode.none && _showBgRemoved,
                    activeColor: AppColors.primary,
                    onTap: _isProcessing
                        ? null
                        : () {
                            setState(() => _currentMode = EditMode.none);
                            _runBackgroundRemoval();
                          },
                  ),

                  // 2. Eraser (ممحاة مثل Acloset)
                  _toolButton(
                    icon: Icons.cleaning_services_rounded,
                    label: isArabic ? 'ممحاة يدوية' : 'Eraser',
                    isActive: _currentMode == EditMode.eraser,
                    activeColor: Colors.redAccent,
                    onTap: () {
                      setState(() {
                        _currentMode = _currentMode == EditMode.eraser ? EditMode.none : EditMode.eraser;
                      });
                    },
                  ),

                  // 3. Restore Brush (ترميم مثل Acloset)
                  _toolButton(
                    icon: Icons.brush_rounded,
                    label: isArabic ? 'فرشاة ترميم' : 'Restore',
                    isActive: _currentMode == EditMode.restore,
                    activeColor: Colors.greenAccent,
                    onTap: () {
                      setState(() {
                        _currentMode = _currentMode == EditMode.restore ? EditMode.none : EditMode.restore;
                      });
                    },
                  ),

                  // 4. Undo
                  _toolButton(
                    icon: Icons.undo_rounded,
                    label: isArabic ? 'تراجع' : 'Undo',
                    isActive: false,
                    onTap: _strokes.isEmpty
                        ? null
                        : () {
                            setState(() => _strokes.removeLast());
                          },
                  ),

                  // 5. Rotate
                  _toolButton(
                    icon: Icons.rotate_right_rounded,
                    label: isArabic ? 'تدوير 90°' : 'Rotate',
                    isActive: false,
                    onTap: _isProcessing ? null : _rotateImage,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBackgroundPattern() {
    switch (_bgPreviewStyle) {
      case 'white':
        return Container(color: Colors.white);
      case 'neutral':
        return Container(color: const Color(0xFFF0EAE1));
      case 'checker':
      default:
        return CustomPaint(
          painter: _CheckerboardPainter(),
        );
    }
  }

  Widget _bgOptionButton({
    required String type,
    required String label,
    required bool isSelected,
  }) {
    return GestureDetector(
      onTap: () => setState(() => _bgPreviewStyle = type),
      child: Container(
        padding: const EdgeInsets.all(5),
        decoration: BoxDecoration(
          color: isSelected ? Colors.white24 : Colors.transparent,
          shape: BoxShape.circle,
          border: Border.all(
            color: isSelected ? AppColors.primary : Colors.transparent,
            width: 1.5,
          ),
        ),
        child: Text(label, style: const TextStyle(fontSize: 13)),
      ),
    );
  }

  Widget _toolButton({
    required IconData icon,
    required String label,
    required bool isActive,
    Color activeColor = AppColors.primary,
    required VoidCallback? onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: isActive
                  ? activeColor.withValues(alpha: 0.25)
                  : Colors.white.withValues(alpha: 0.08),
              shape: BoxShape.circle,
              border: Border.all(
                color: isActive ? activeColor : Colors.transparent,
                width: 1.5,
              ),
            ),
            child: Icon(
              icon,
              size: 20,
              color: isActive ? activeColor : (onTap == null ? Colors.white24 : Colors.white),
            ),
          ),
          const SizedBox(height: 5),
          Text(
            label,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w500,
              color: isActive ? activeColor : (onTap == null ? Colors.white24 : Colors.white70),
            ),
          ),
        ],
      ),
    );
  }
}

/// Paints manual touch strokes in real-time on screen
class _StrokePainter extends CustomPainter {
  final List<ManualStroke> strokes;
  final ManualStroke? currentStroke;

  _StrokePainter({
    required this.strokes,
    required this.currentStroke,
  });

  @override
  void paint(Canvas canvas, Size size) {
    for (final stroke in strokes) {
      _paintStroke(canvas, stroke);
    }
    if (currentStroke != null) {
      _paintStroke(canvas, currentStroke!);
    }
  }

  void _paintStroke(Canvas canvas, ManualStroke stroke) {
    if (stroke.points.isEmpty) return;

    final paint = Paint()
      ..color = stroke.isEraser
          ? const Color(0x99202020) // Dark semi-transparent indicator for erased areas
          : const Color(0x664CAF50) // Green indicator for restored areas
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..strokeWidth = stroke.brushRadius * 2
      ..style = PaintingStyle.stroke;

    if (stroke.points.length == 1) {
      canvas.drawCircle(stroke.points.first, stroke.brushRadius, paint..style = PaintingStyle.fill);
      return;
    }

    final path = Path()..moveTo(stroke.points.first.dx, stroke.points.first.dy);
    for (int i = 1; i < stroke.points.length; i++) {
      path.lineTo(stroke.points[i].dx, stroke.points[i].dy);
    }
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant _StrokePainter oldDelegate) => true;
}

/// Draws classic transparency checkerboard pattern
class _CheckerboardPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    const squareSize = 14.0;
    final paint1 = Paint()..color = const Color(0xFF282828);
    final paint2 = Paint()..color = const Color(0xFF343434);

    for (double y = 0; y < size.height; y += squareSize) {
      for (double x = 0; x < size.width; x += squareSize) {
        final isEven = ((x / squareSize).floor() + (y / squareSize).floor()) % 2 == 0;
        final rect = Rect.fromLTWH(x, y, squareSize, squareSize);
        canvas.drawRect(rect, isEven ? paint1 : paint2);
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
