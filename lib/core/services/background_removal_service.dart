import 'dart:io';
import 'dart:math';
import 'dart:ui' show Offset;
import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:image/image.dart' as img;
import 'package:native_cutout/native_cutout.dart';
import 'package:path_provider/path_provider.dart';
import '../constants/api_keys.dart';
import 'storage_service.dart';

class ManualStroke {
  final List<Offset> points;
  final bool isEraser; // true: eraser, false: restore
  final double brushRadius;

  ManualStroke({
    required this.points,
    required this.isEraser,
    required this.brushRadius,
  });
}

class BackgroundRemovalResult {
  final String outputPath;
  final Uint8List bytes;
  final bool isFromCloud;
  final bool usedAi;
  final String? fallbackReason;
  final int width;
  final int height;

  BackgroundRemovalResult({
    required this.outputPath,
    required this.bytes,
    required this.isFromCloud,
    this.usedAi = false,
    this.fallbackReason,
    required this.width,
    required this.height,
  });
}

class BackgroundRemovalService {
  // Optional legacy remove.bg-compatible API key. Primary engine is on-device ML Kit / Vision AI.
  static String? removeBgApiKey;

  /// Pre-downloads the on-device ML Kit Subject Segmentation model on Android
  /// so the first photo cutout is fast and works offline afterwards.
  static Future<bool> warmUpAiModel() async {
    if (kIsWeb || (!Platform.isAndroid && !Platform.isIOS)) return false;
    try {
      final available = await NativeCutout.isModelAvailable();
      if (available) return true;
      return await NativeCutout.downloadModel();
    } catch (e) {
      debugPrint('[BackgroundRemovalService] AI model warm-up notice: $e');
      return false;
    }
  }

  /// Main method: takes an image path, removes the background using on-device AI,
  /// and returns the output transparent PNG path.
  static Future<BackgroundRemovalResult> removeBackground({
    required String inputPath,
    double tolerance = 42.0,
    bool autoCrop = true,
    void Function(String statusAr, String statusEn)? onStatus,
  }) async {
    String? aiFailureReason;

    // 1. Primary Engine: On-Device AI (Android ML Kit Subject Segmentation / iOS Vision)
    if (!kIsWeb && (Platform.isAndroid || Platform.isIOS)) {
      try {
        final isReady = await NativeCutout.isModelAvailable();
        if (!isReady) {
          onStatus?.call(
            'جاري تحميل نموذج الذكاء الاصطناعي (لأول مرة فقط)...',
            'Downloading on-device AI model (first time only)...',
          );
          final downloaded = await NativeCutout.downloadModel();
          if (!downloaded) {
            aiFailureReason = 'model_download_failed';
          }
        }

        if (aiFailureReason == null) {
          onStatus?.call(
            'جاري عزل القطعة بالذكاء الاصطناعي...',
            'Segmenting garment with AI...',
          );
          final cutoutResult = await NativeCutout.removeBackground(
            inputPath,
            options: CutoutOptions(
              cropToSubject: autoCrop,
              writeToCache: true,
            ),
          );

          switch (cutoutResult) {
            case CutoutFileSuccess(:final path, :final subjectBounds):
              final outFile = File(path);
              if (outFile.existsSync()) {
                final bytes = await outFile.readAsBytes();
                return BackgroundRemovalResult(
                  outputPath: path,
                  bytes: bytes,
                  isFromCloud: false,
                  usedAi: true,
                  width: subjectBounds?.width.round() ?? 0,
                  height: subjectBounds?.height.round() ?? 0,
                );
              }
              aiFailureReason = 'output_file_missing';
            case CutoutBytesSuccess(:final pngBytes, :final subjectBounds):
              final tempDir = await getTemporaryDirectory();
              final outPath =
                  '${tempDir.path}/wardi_ai_cutout_${DateTime.now().millisecondsSinceEpoch}.png';
              await File(outPath).writeAsBytes(pngBytes);
              return BackgroundRemovalResult(
                outputPath: outPath,
                bytes: pngBytes,
                isFromCloud: false,
                usedAi: true,
                width: subjectBounds?.width.round() ?? 0,
                height: subjectBounds?.height.round() ?? 0,
              );
            case CutoutFailure(:final code, :final message):
              debugPrint(
                '[BackgroundRemovalService] NativeCutout failed (${code.name}): $message',
              );
              aiFailureReason = code.name;
          }
        }
      } catch (e) {
        debugPrint('[BackgroundRemovalService] NativeCutout error: $e');
        aiFailureReason = 'native_ai_error';
      }
    }

    // 2. Optional Cloud API (only if user explicitly configured a valid custom key)
    String activeKey = ApiKeys.removeBgApiKey.trim();
    if (activeKey.isEmpty && removeBgApiKey != null && removeBgApiKey!.trim().isNotEmpty) {
      activeKey = removeBgApiKey!.trim();
    }
    if (activeKey.isEmpty && Get.isRegistered<StorageService>()) {
      activeKey = StorageService.to.removeBgApiKey?.trim() ?? '';
    }

    if (activeKey.isNotEmpty && !activeKey.startsWith('YOUR_')) {
      try {
        final cloudResult = await _removeBackgroundViaApi(inputPath, activeKey);
        if (cloudResult != null) return cloudResult;
      } catch (e) {
        debugPrint('Cloud background removal failed, falling back to local: $e');
      }
    }

    // 3. Fallback: Pure-Dart local flood-fill segmentation
    onStatus?.call(
      'جاري عزل الحواف بالمعالجة المحلية...',
      'Refining edges locally...',
    );
    final tempDir = await getTemporaryDirectory();
    final tempDirPath = tempDir.path;

    final params = {
      'inputPath': inputPath,
      'tempDirPath': tempDirPath,
      'tolerance': tolerance,
      'autoCrop': autoCrop,
      'fallbackReason': aiFailureReason,
    };

    try {
      return await compute(_processImageLocally, params);
    } catch (e) {
      debugPrint('Isolate compute failed ($e), executing on main isolate...');
      return await _processImageLocally(params);
    }
  }

  /// Remove background using remove.bg API
  static Future<BackgroundRemovalResult?> _removeBackgroundViaApi(String inputPath, String apiKey) async {
    final uri = Uri.parse('https://api.remove.bg/v1.0/removebg');
    final request = http.MultipartRequest('POST', uri);
    request.headers['X-Api-Key'] = apiKey;
    request.fields['size'] = 'auto';
    request.files.add(await http.MultipartFile.fromPath('image_file', inputPath));

    final streamedResponse = await request.send();
    final response = await http.Response.fromStream(streamedResponse);

    if (response.statusCode == 200) {
      final tempDir = await getTemporaryDirectory();
      final outPath = '${tempDir.path}/wardi_bg_removed_${DateTime.now().millisecondsSinceEpoch}.png';
      final file = File(outPath);
      await file.writeAsBytes(response.bodyBytes);

      final decoded = img.decodeImage(response.bodyBytes);
      return BackgroundRemovalResult(
        outputPath: outPath,
        bytes: response.bodyBytes,
        isFromCloud: true,
        usedAi: true,
        width: decoded?.width ?? 0,
        height: decoded?.height ?? 0,
      );
    }
    return null;
  }

  /// Pure-Dart on-device background removal fallback
  static Future<BackgroundRemovalResult> _processImageLocally(Map<String, dynamic> params) async {
    final inputPath = params['inputPath'] as String;
    final tempDirPath = params['tempDirPath'] as String;
    final tolerance = (params['tolerance'] as num).toDouble();
    final autoCrop = params['autoCrop'] as bool;
    final fallbackReason = params['fallbackReason'] as String?;

    final file = File(inputPath);
    if (!file.existsSync()) {
      throw Exception('Input image file does not exist at: $inputPath');
    }

    final bytes = await file.readAsBytes();
    img.Image? original = img.decodeImage(bytes);
    if (original == null) {
      throw Exception('Could not decode image format');
    }

    // Correct orientation from EXIF (important for camera captures)
    original = img.bakeOrientation(original);

    // Downscale if very large for fast processing & lower memory footprint
    const maxDimension = 960;
    if (original.width > maxDimension || original.height > maxDimension) {
      if (original.width > original.height) {
        original = img.copyResize(original, width: maxDimension);
      } else {
        original = img.copyResize(original, height: maxDimension);
      }
    }

    final width = original.width;
    final height = original.height;

    // Create 4-channel RGBA working image
    final processed = img.Image(
      width: width,
      height: height,
      numChannels: 4,
    );

    for (int y = 0; y < height; y++) {
      for (int x = 0; x < width; x++) {
        final p = original.getPixel(x, y);
        processed.setPixelRgba(x, y, p.r, p.g, p.b, 255);
      }
    }

    // Helper: perceptual color distance (Redmean metric)
    double colorDistance(int r1, int g1, int b1, double r2, double g2, double b2) {
      final dr = r1 - r2;
      final dg = g1 - g2;
      final db = b1 - b2;
      final rmean = (r1 + r2) / 2.0;
      return sqrt((2.0 + rmean / 256.0) * dr * dr + 4.0 * dg * dg + (2.0 + (255.0 - rmean) / 256.0) * db * db);
    }

    // 1. Sample Corner palettes (Corners are almost always background)
    final cornerSamples = <List<int>>[];
    const cornerSize = 12;
    void sampleCorner(int startX, int startY) {
      for (int cy = startY; cy < startY + cornerSize && cy < height; cy++) {
        for (int cx = startX; cx < startX + cornerSize && cx < width; cx++) {
          final p = processed.getPixel(cx, cy);
          cornerSamples.add([p.r.toInt(), p.g.toInt(), p.b.toInt()]);
        }
      }
    }

    sampleCorner(0, 0); // Top-left
    sampleCorner(max(0, width - cornerSize), 0); // Top-right
    sampleCorner(0, max(0, height - cornerSize)); // Bottom-left
    sampleCorner(max(0, width - cornerSize), max(0, height - cornerSize)); // Bottom-right

    double avgR = 0, avgG = 0, avgB = 0;
    if (cornerSamples.isNotEmpty) {
      for (final s in cornerSamples) {
        avgR += s[0];
        avgG += s[1];
        avgB += s[2];
      }
      avgR /= cornerSamples.length;
      avgG /= cornerSamples.length;
      avgB /= cornerSamples.length;
    }

    // 2. Flood Fill from boundaries
    final visited = Uint8List(width * height);
    final queue = <int>[];

    void tryEnqueueSeed(int x, int y) {
      final idx = y * width + x;
      if (visited[idx] == 0) {
        final p = processed.getPixel(x, y);
        final dist = colorDistance(p.r.toInt(), p.g.toInt(), p.b.toInt(), avgR, avgG, avgB);
        // Only start from borders that look like the background
        if (dist <= tolerance * 1.6) {
          visited[idx] = 1;
          queue.add(idx);
        }
      }
    }

    // Enqueue top, bottom, left, right perimeter edges
    for (int x = 0; x < width; x++) {
      tryEnqueueSeed(x, 0);
      tryEnqueueSeed(x, height - 1);
    }
    for (int y = 0; y < height; y++) {
      tryEnqueueSeed(0, y);
      tryEnqueueSeed(width - 1, y);
    }

    // If no seeds were close to corner average, enqueue all corners directly as safe baseline
    if (queue.isEmpty) {
      queue.add(0);
      queue.add(width - 1);
      queue.add((height - 1) * width);
      queue.add((height - 1) * width + (width - 1));
      visited[0] = 1;
      visited[width - 1] = 1;
      visited[(height - 1) * width] = 1;
      visited[(height - 1) * width + (width - 1)] = 1;
    }

    // Run Gradient-Aware Flood Fill
    int head = 0;
    final maxBgDistance = tolerance * 1.45;
    final maxLocalStep = tolerance * 0.8;

    while (head < queue.length) {
      final curr = queue[head++];
      final cx = curr % width;
      final cy = curr ~/ width;

      final currPixel = processed.getPixel(cx, cy);
      final cr = currPixel.r.toInt();
      final cg = currPixel.g.toInt();
      final cb = currPixel.b.toInt();

      // Set pixel transparent
      processed.setPixelRgba(cx, cy, cr, cg, cb, 0);

      // Check 4 neighbors
      const dx = [-1, 1, 0, 0];
      const dy = [0, 0, -1, 1];
      for (int i = 0; i < 4; i++) {
        final nx = cx + dx[i];
        final ny = cy + dy[i];
        if (nx >= 0 && nx < width && ny >= 0 && ny < height) {
          final nIdx = ny * width + nx;
          if (visited[nIdx] == 0) {
            final np = processed.getPixel(nx, ny);
            final nr = np.r.toInt();
            final ng = np.g.toInt();
            final nb = np.b.toInt();

            final distToBg = colorDistance(nr, ng, nb, avgR, avgG, avgB);
            final distToLocal = colorDistance(nr, ng, nb, cr.toDouble(), cg.toDouble(), cb.toDouble());

            // Propagate if matches background palette or flows smoothly along background gradient
            if (distToBg <= maxBgDistance || (distToLocal <= maxLocalStep && distToBg <= maxBgDistance * 1.4)) {
              visited[nIdx] = 1;
              queue.add(nIdx);
            }
          }
        }
      }
    }

    // 3. Smooth edges & fill any accidental tiny pinholes inside garment
    _smoothAlphaChannel(processed, width, height);

    // 4. Auto-crop to visible garment bounds
    img.Image finalImage = processed;
    if (autoCrop) {
      int minX = width, maxX = 0, minY = height, maxY = 0;
      bool hasVisible = false;

      for (int y = 0; y < height; y++) {
        for (int x = 0; x < width; x++) {
          final p = processed.getPixel(x, y);
          if (p.a > 30) {
            hasVisible = true;
            if (x < minX) minX = x;
            if (x > maxX) maxX = x;
            if (y < minY) minY = y;
            if (y > maxY) maxY = y;
          }
        }
      }

      if (hasVisible && maxX > minX && maxY > minY) {
        const pad = 16;
        minX = max(0, minX - pad);
        minY = max(0, minY - pad);
        maxX = min(width - 1, maxX + pad);
        maxY = min(height - 1, maxY + pad);

        final cropW = maxX - minX + 1;
        final cropH = maxY - minY + 1;
        finalImage = img.copyCrop(processed, x: minX, y: minY, width: cropW, height: cropH);
      }
    }

    final pngBytes = Uint8List.fromList(img.encodePng(finalImage));

    // Save using the tempDirPath provided by main isolate
    final outPath = '$tempDirPath/wardi_item_${DateTime.now().millisecondsSinceEpoch}.png';
    final outFile = File(outPath);
    await outFile.writeAsBytes(pngBytes);

    return BackgroundRemovalResult(
      outputPath: outPath,
      bytes: pngBytes,
      isFromCloud: false,
      usedAi: false,
      fallbackReason: fallbackReason,
      width: finalImage.width,
      height: finalImage.height,
    );
  }

  /// Crops transparent margins around the segmented garment on final save
  static Future<String> cropTransparentBounds(String imagePath) async {
    final tempDir = await getTemporaryDirectory();
    final params = {
      'imagePath': imagePath,
      'tempDirPath': tempDir.path,
    };
    try {
      return await compute(_cropTransparentBoundsIsolate, params);
    } catch (_) {
      return await _cropTransparentBoundsIsolate(params);
    }
  }

  static Future<String> _cropTransparentBoundsIsolate(Map<String, dynamic> params) async {
    final imagePath = params['imagePath'] as String;
    final tempDirPath = params['tempDirPath'] as String;

    final bytes = await File(imagePath).readAsBytes();
    final decoded = img.decodeImage(bytes);
    if (decoded == null) return imagePath;

    final width = decoded.width;
    final height = decoded.height;
    int minX = width, maxX = 0, minY = height, maxY = 0;
    bool hasVisible = false;

    for (int y = 0; y < height; y++) {
      for (int x = 0; x < width; x++) {
        if (decoded.getPixel(x, y).a > 24) {
          hasVisible = true;
          if (x < minX) minX = x;
          if (x > maxX) maxX = x;
          if (y < minY) minY = y;
          if (y > maxY) maxY = y;
        }
      }
    }

    if (!hasVisible || maxX <= minX || maxY <= minY) return imagePath;

    const pad = 16;
    minX = max(0, minX - pad);
    minY = max(0, minY - pad);
    maxX = min(width - 1, maxX + pad);
    maxY = min(height - 1, maxY + pad);

    // Skip re-encoding if already tightly cropped
    if (minX <= 16 && minY <= 16 && maxX >= width - 17 && maxY >= height - 17) {
      return imagePath;
    }

    final cropped = img.copyCrop(
      decoded,
      x: minX,
      y: minY,
      width: maxX - minX + 1,
      height: maxY - minY + 1,
    );
    final pngBytes = Uint8List.fromList(img.encodePng(cropped));
    final outPath = '$tempDirPath/wardi_cropped_${DateTime.now().millisecondsSinceEpoch}.png';
    await File(outPath).writeAsBytes(pngBytes);
    return outPath;
  }

  /// Soften edges and close single-pixel holes inside garment
  static void _smoothAlphaChannel(img.Image image, int width, int height) {
    for (int y = 1; y < height - 1; y++) {
      for (int x = 1; x < width - 1; x++) {
        final p = image.getPixel(x, y);
        if (p.a == 0) {
          int opaqueCount = 0;
          if (image.getPixel(x - 1, y).a > 128) opaqueCount++;
          if (image.getPixel(x + 1, y).a > 128) opaqueCount++;
          if (image.getPixel(x, y - 1).a > 128) opaqueCount++;
          if (image.getPixel(x, y + 1).a > 128) opaqueCount++;

          if (opaqueCount >= 3) {
            image.setPixelRgba(x, y, p.r, p.g, p.b, 255);
          }
        }
      }
    }
  }

  /// Rotates an image by 90 degrees
  static Future<String> rotateImage({
    required String imagePath,
    required int angleDegrees,
  }) async {
    final bytes = await File(imagePath).readAsBytes();
    img.Image? decoded = img.decodeImage(bytes);
    if (decoded == null) return imagePath;

    final rotated = img.copyRotate(decoded, angle: angleDegrees);
    final pngBytes = Uint8List.fromList(img.encodePng(rotated));

    final tempDir = await getTemporaryDirectory();
    final outPath = '${tempDir.path}/wardi_rotated_${DateTime.now().millisecondsSinceEpoch}.png';
    await File(outPath).writeAsBytes(pngBytes);
    return outPath;
  }

  /// Applies manual eraser/restore strokes onto the cutout image, exactly like Acloset
  static Future<String> applyManualStrokes({
    required String originalPath,
    required String cutoutPath,
    required List<ManualStroke> strokes,
    required double canvasRenderWidth,
    required double canvasRenderHeight,
  }) async {
    if (strokes.isEmpty) return cutoutPath;

    final originalBytes = await File(originalPath).readAsBytes();
    final cutoutBytes = await File(cutoutPath).readAsBytes();

    img.Image? originalImg = img.decodeImage(originalBytes);
    img.Image? cutoutImg = img.decodeImage(cutoutBytes);

    if (cutoutImg == null || originalImg == null) return cutoutPath;

    originalImg = img.bakeOrientation(originalImg);
    if (originalImg.width != cutoutImg.width || originalImg.height != cutoutImg.height) {
      originalImg = img.copyResize(originalImg, width: cutoutImg.width, height: cutoutImg.height);
    }

    final scaleX = cutoutImg.width / canvasRenderWidth;
    final scaleY = cutoutImg.height / canvasRenderHeight;

    for (final stroke in strokes) {
      final radius = stroke.brushRadius * ((scaleX + scaleY) / 2.0);
      final r2 = radius * radius;

      for (final pt in stroke.points) {
        final imgCenterX = (pt.dx * scaleX).round();
        final imgCenterY = (pt.dy * scaleY).round();

        final minX = max(0, (imgCenterX - radius).floor());
        final maxX = min(cutoutImg.width - 1, (imgCenterX + radius).ceil());
        final minY = max(0, (imgCenterY - radius).floor());
        final maxY = min(cutoutImg.height - 1, (imgCenterY + radius).ceil());

        for (int y = minY; y <= maxY; y++) {
          for (int x = minX; x <= maxX; x++) {
            final dx = x - imgCenterX;
            final dy = y - imgCenterY;
            if (dx * dx + dy * dy <= r2) {
              if (stroke.isEraser) {
                final p = cutoutImg.getPixel(x, y);
                cutoutImg.setPixelRgba(x, y, p.r, p.g, p.b, 0);
              } else {
                final origP = originalImg.getPixel(x, y);
                cutoutImg.setPixelRgba(x, y, origP.r, origP.g, origP.b, 255);
              }
            }
          }
        }
      }
    }

    final pngBytes = Uint8List.fromList(img.encodePng(cutoutImg));
    final tempDir = await getTemporaryDirectory();
    final outPath = '${tempDir.path}/wardi_manual_${DateTime.now().millisecondsSinceEpoch}.png';
    await File(outPath).writeAsBytes(pngBytes);
    return outPath;
  }

  /// Extracts dominant color of the clothing piece
  static Future<String> detectDominantColor(String imagePath) async {
    try {
      final bytes = await File(imagePath).readAsBytes();
      final decoded = img.decodeImage(bytes);
      if (decoded == null) return '#1E3A5F';

      int totalR = 0, totalG = 0, totalB = 0, count = 0;
      for (int y = 0; y < decoded.height; y += 4) {
        for (int x = 0; x < decoded.width; x += 4) {
          final p = decoded.getPixel(x, y);
          if (p.a > 100) {
            totalR += p.r.toInt();
            totalG += p.g.toInt();
            totalB += p.b.toInt();
            count++;
          }
        }
      }
      if (count == 0) return '#FFFFFF';
      final avgR = (totalR / count).round().clamp(0, 255);
      final avgG = (totalG / count).round().clamp(0, 255);
      final avgB = (totalB / count).round().clamp(0, 255);

      return '#${avgR.toRadixString(16).padLeft(2, '0')}${avgG.toRadixString(16).padLeft(2, '0')}${avgB.toRadixString(16).padLeft(2, '0')}'.toUpperCase();
    } catch (_) {
      return '#808080';
    }
  }
}
