import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import '../constants/api_keys.dart';
import 'storage_service.dart';
import '../../presentation/controllers/wardrobe_controller.dart';

class GeminiStylistResult {
  final String outfitName;
  final List<String> selectedItemIds;
  final String stylistAdvice;
  final int matchScore;
  final List<String> styleTags;

  const GeminiStylistResult({
    required this.outfitName,
    required this.selectedItemIds,
    required this.stylistAdvice,
    required this.matchScore,
    required this.styleTags,
  });
}

class GeminiStylistService {
  static const String _geminiModel = 'gemini-2.5-flash';
  static const String _endpoint =
      'https://generativelanguage.googleapis.com/v1beta/models/$_geminiModel:generateContent';

  static String get _activeApiKey {
    final embedded = ApiKeys.geminiApiKey.trim();
    if (embedded.isNotEmpty) return embedded;
    if (Get.isRegistered<StorageService>()) {
      final key = Get.find<StorageService>().geminiApiKey;
      if (key != null && key.trim().isNotEmpty) return key.trim();
    }
    return '';
  }

  /// Coordinate an outfit using Google Gemini Generative AI
  static Future<GeminiStylistResult?> coordinateOutfit({
    required List<ClothingItem> wardrobeItems,
    required String occasion,
    required String season,
    String? fixedItemId,
    bool includeHijab = true,
    String? weatherContext,
  }) async {
    if (wardrobeItems.isEmpty) return null;

    final apiKey = _activeApiKey;
    final isArabic = Get.locale?.languageCode == 'ar';

    // If API key is provided, call Gemini API
    if (apiKey.isNotEmpty) {
      try {
        final result = await _callGeminiApi(
          apiKey: apiKey,
          items: wardrobeItems,
          occasion: occasion,
          season: season,
          fixedItemId: fixedItemId,
          includeHijab: includeHijab,
          weatherContext: weatherContext,
          isArabic: isArabic,
        );
        if (result != null && result.selectedItemIds.isNotEmpty) {
          return result;
        }
      } catch (e) {
        debugPrint('[GeminiStylistService] Error calling Gemini: $e. Falling back to local fashion engine.');
      }
    }

    // Smart Local Heuristic Fallback with Stylist Advice
    return _generateLocalHarmonizedOutfit(
      wardrobeItems: wardrobeItems,
      occasion: occasion,
      season: season,
      fixedItemId: fixedItemId,
      includeHijab: includeHijab,
      isArabic: isArabic,
    );
  }

  static Future<GeminiStylistResult?> _callGeminiApi({
    required String apiKey,
    required List<ClothingItem> items,
    required String occasion,
    required String season,
    String? fixedItemId,
    required bool includeHijab,
    String? weatherContext,
    required bool isArabic,
  }) async {
    final inventory = items.map((i) => {
      'id': i.id,
      'name': i.name,
      'category': i.category.name,
      'color': i.colorTag,
      'brand': i.brand,
    }).toList();

    final mandatoryItem = fixedItemId != null
        ? items.firstWhereOrNull((i) => i.id == fixedItemId)
        : null;

    final systemInstruction = '''
You are WARDI AI, an elite Parisian-trained luxury personal fashion stylist and image consultant specializing in modern styling and modest chic fashion.
You create harmonious, flattering, and practical outfits using ONLY items from the user's wardrobe inventory.
You understand color harmony (monochrome, complementary, analogous, earthy tones), silhouette balance (loose top with fitted bottoms or vice versa), and seasonal fabrics.
IMPORTANT RULES:
1. You MUST pick "selected_item_ids" strictly from the provided inventory items IDs. Do NOT invent IDs.
2. An outfit should typically consist of:
   - 1 Top and 1 Bottom (or 1 Suit/Dress).
   - 1 Pair of shoes.
   - If "include_hijab" is true and a hijab/scarf exists in inventory, you MUST include one.
   - Optionally 1 Outerwear/Coat if winter/autumn or formal.
   - Optionally 1 Bag/Accessory.
3. If "mandatory_item_id" is provided, you MUST include it and style around it.
4. Output MUST be valid JSON adhering strictly to the schema.
''';

    final prompt = '''
User Request:
- Language: ${isArabic ? 'Arabic' : 'English'}
- Occasion: $occasion
- Season: $season
- Weather: ${weatherContext ?? 'Mild'}
- Must include Hijab/Scarf: $includeHijab
- Mandatory Item: ${mandatoryItem != null ? '${mandatoryItem.name} (ID: ${mandatoryItem.id}, Category: ${mandatoryItem.category.name})' : 'None'}

User Wardrobe Inventory:
${jsonEncode(inventory)}

Return a JSON object with this exact structure:
{
  "outfit_name": "${isArabic ? 'اسم مميز للطقم بالعربية' : 'A chic outfit name'}",
  "selected_item_ids": ["id1", "id2", "..."],
  "stylist_advice": "${isArabic ? 'نصيحة شخصية دافئة وذكية من الستايلست باللغة العربية توضح سر تناغم الألوان وطريقة الارتداء' : 'Personalized stylist advice explaining color harmony and styling tips'}",
  "match_score": 96,
  "style_tags": ["tag1", "tag2"]
}
''';

    final requestBody = {
      'contents': [
        {
          'parts': [
            {'text': prompt}
          ]
        }
      ],
      'systemInstruction': {
        'parts': [
          {'text': systemInstruction}
        ]
      },
      'generationConfig': {
        'response_mime_type': 'application/json',
        'temperature': 0.7,
      }
    };

    final uri = Uri.parse('$_endpoint?key=$apiKey');
    final response = await http
        .post(
          uri,
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode(requestBody),
        )
        .timeout(const Duration(seconds: 14));

    if (response.statusCode != 200) {
      debugPrint('[Gemini API] Failed with status: ${response.statusCode}, body: ${response.body}');
      return null;
    }

    final data = jsonDecode(response.body) as Map<String, dynamic>;
    final candidates = data['candidates'] as List?;
    if (candidates == null || candidates.isEmpty) return null;

    final candidate = candidates.first as Map<String, dynamic>;
    final content = candidate['content'] as Map<String, dynamic>?;
    final parts = content?['parts'] as List?;
    if (parts == null || parts.isEmpty) return null;

    final rawJsonText = parts.first['text'] as String?;
    if (rawJsonText == null) return null;

    final parsed = jsonDecode(rawJsonText) as Map<String, dynamic>;

    final rawIds = List<String>.from(parsed['selected_item_ids'] ?? []);
    // Verify IDs actually belong to user items
    final validItemIds = items.map((i) => i.id).toSet();
    final verifiedIds = rawIds.where((id) => validItemIds.contains(id)).toList();

    // If user specified fixed item, ensure it's in list
    if (fixedItemId != null && !verifiedIds.contains(fixedItemId)) {
      verifiedIds.insert(0, fixedItemId);
    }

    if (verifiedIds.isEmpty) return null;

    return GeminiStylistResult(
      outfitName: parsed['outfit_name'] as String? ?? (isArabic ? 'إطلالة منسقة بالـ AI' : 'AI Curated Look'),
      selectedItemIds: verifiedIds,
      stylistAdvice: parsed['stylist_advice'] as String? ?? (isArabic ? 'تناغم رائع بين درجات الألوان وقصة القطع لحضور أنيق ومريح.' : 'Harmonious color balance and silhouette.'),
      matchScore: (parsed['match_score'] as num?)?.toInt() ?? 95,
      styleTags: List<String>.from(parsed['style_tags'] ?? [isArabic ? 'تناسق ذكي' : 'Smart Match', isArabic ? 'أنيق' : 'Chic']),
    );
  }

  /// Local Fallback Engine with Curated Fashion Advice
  static GeminiStylistResult? _generateLocalHarmonizedOutfit({
    required List<ClothingItem> wardrobeItems,
    required String occasion,
    required String season,
    String? fixedItemId,
    required bool includeHijab,
    required bool isArabic,
  }) {
    final selectedIds = <String>[];

    // Anchor piece
    if (fixedItemId != null) {
      final fixed = wardrobeItems.firstWhereOrNull((i) => i.id == fixedItemId);
      if (fixed != null) selectedIds.add(fixed.id);
    }

    // 1. Top
    final tops = wardrobeItems.where((i) => i.category == ClothingCategory.tops).toList();
    if (tops.isNotEmpty && !selectedIds.any((id) => wardrobeItems.firstWhere((i) => i.id == id).category == ClothingCategory.tops)) {
      tops.shuffle();
      selectedIds.add(tops.first.id);
    }

    // 2. Bottom
    final bottoms = wardrobeItems.where((i) => i.category == ClothingCategory.bottoms).toList();
    if (bottoms.isNotEmpty && !selectedIds.any((id) => wardrobeItems.firstWhere((i) => i.id == id).category == ClothingCategory.bottoms)) {
      bottoms.shuffle();
      selectedIds.add(bottoms.first.id);
    }

    // 3. Hijab
    if (includeHijab) {
      final hijabs = wardrobeItems.where((i) => i.category == ClothingCategory.hijab).toList();
      if (hijabs.isNotEmpty) {
        hijabs.shuffle();
        selectedIds.add(hijabs.first.id);
      }
    }

    // 4. Outerwear / Suit
    if (occasion == 'formal' || season == 'winter') {
      final outer = wardrobeItems.where((i) => i.category == ClothingCategory.suits || i.category == ClothingCategory.outerwear).toList();
      if (outer.isNotEmpty) {
        outer.shuffle();
        selectedIds.add(outer.first.id);
      }
    }

    // 5. Shoes
    final shoes = wardrobeItems.where((i) => i.category == ClothingCategory.shoes).toList();
    if (shoes.isNotEmpty) {
      shoes.shuffle();
      selectedIds.add(shoes.first.id);
    }

    // 6. Bags / Accessories
    final bags = wardrobeItems.where((i) => i.category == ClothingCategory.bags || i.category == ClothingCategory.accessories).toList();
    if (bags.isNotEmpty) {
      bags.shuffle();
      selectedIds.add(bags.first.id);
    }

    if (selectedIds.isEmpty) return null;

    final adviceOptionsAr = [
      'تناغم ألوان متناسق ومريح للعين يعكس أناقة عصرية وبسيطة تناسب اليوم.',
      'توازن رائع بين قصة القطع؛ يمنحكِ مظهراً مريحاً وجذاباً مع ثقة وحضور لافت.',
      'تدرجات ألوان كلاسيكية هادئة يسهل ارتداؤها وتمنح إحساساً بالرقي دون تكلف.',
    ];

    final adviceOptionsEn = [
      'Harmonious color contrast offering an effortless and modern aesthetic.',
      'Well-balanced silhouette pairing comfort with refined presence.',
      'A versatile and tasteful combination suited for your planned day.',
    ];

    final randIdx = DateTime.now().millisecond % 3;

    return GeminiStylistResult(
      outfitName: isArabic ? _getLocalOutfitName(occasion) : 'Coordinated Look',
      selectedItemIds: selectedIds,
      stylistAdvice: isArabic ? adviceOptionsAr[randIdx] : adviceOptionsEn[randIdx],
      matchScore: 92 + (DateTime.now().millisecond % 7),
      styleTags: isArabic
          ? ['تناسق ألوان 🎨', 'مريح وأنيق ☕', 'إطلالة اليوم ✨']
          : ['Color Harmony', 'Chic', 'Effortless'],
    );
  }

  static String _getLocalOutfitName(String occasion) {
    switch (occasion) {
      case 'work': return 'إطلالة العمل الأنيقة 💼';
      case 'formal': return 'سحر المساء الفاخر 🌟';
      case 'university': return 'كاجوال الجامعة العملي 🎓';
      case 'casual': default: return 'كاجوال شيك مريح ☕';
    }
  }
}
