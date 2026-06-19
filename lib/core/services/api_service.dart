import "dart:convert";
import "dart:io";
import "package:dio/dio.dart";
import "package:path_provider/path_provider.dart";
import "package:shared_preferences/shared_preferences.dart";

class ApiService {
  static final ApiService _instance = ApiService._internal();
  factory ApiService() => _instance;
  ApiService._internal();

  late Dio _dio;
  String _baseUrl = "https://api.openai.com/v1";
  String _apiKey = "";
  String _llmModel = "gpt-4o-mini";
  String _imageModel = "dall-e-3";
  String _imageSize = "auto";
  String _imageQuality = "auto";

  static const String _keyBaseUrl = "api_base_url";
  static const String _keyApiKey = "api_key";
  static const String _keyLlmModel = "api_llm_model";
  static const String _keyImageModel = "api_image_model";
  static const String _keyImageSize = "api_image_size";
  static const String _keyImageQuality = "api_image_quality";

  Future<void> init() async {
    final prefs = await SharedPreferences.getInstance();
    _baseUrl = prefs.getString(_keyBaseUrl) ?? "https://api.openai.com/v1";
    _apiKey = prefs.getString(_keyApiKey) ?? "";
    _llmModel = prefs.getString(_keyLlmModel) ?? "gpt-4o-mini";
    _imageModel = prefs.getString(_keyImageModel) ?? "dall-e-3";
    _imageSize = prefs.getString(_keyImageSize) ?? "auto";
    _imageQuality = prefs.getString(_keyImageQuality) ?? "auto";
    _buildDio();
  }

  Future<void> updateConfig({
    required String baseUrl,
    required String apiKey,
    String? llmModel,
    String? imageModel,
    String? imageSize,
    String? imageQuality,
  }) async {
    _baseUrl = baseUrl;
    _apiKey = apiKey;
    if (llmModel != null) {
      _llmModel = llmModel;
    }
    if (imageModel != null) {
      _imageModel = imageModel;
    }
    if (imageSize != null) {
      _imageSize = imageSize;
    }
    if (imageQuality != null) {
      _imageQuality = imageQuality;
    }
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyBaseUrl, baseUrl);
    await prefs.setString(_keyApiKey, apiKey);
    if (llmModel != null) {
      await prefs.setString(_keyLlmModel, llmModel);
    }
    if (imageModel != null) {
      await prefs.setString(_keyImageModel, imageModel);
    }
    if (imageSize != null) {
      await prefs.setString(_keyImageSize, imageSize);
    }
    if (imageQuality != null) {
      await prefs.setString(_keyImageQuality, imageQuality);
    }
    _buildDio();
  }

  void _buildDio() {
    _dio = Dio(BaseOptions(
      baseUrl: _baseUrl,
      headers: {"Authorization": "Bearer $_apiKey", "Content-Type": "application/json"},
      connectTimeout: const Duration(seconds: 45),
      receiveTimeout: const Duration(minutes: 5), // 增加到 5 分钟以处理耗时的图像编辑任务
    ));
  }

  Future<String?> generateImage({
    required String prompt,
    String? size,
    String? quality,
    String? model,
    int n = 1,
  }) async {
    try {
      final Map<String, dynamic> requestData = {
        "prompt": prompt,
        "model": model ?? _imageModel,
        "n": n,
      };

      final selectedSize = size ?? _imageSize;
      if (selectedSize != "auto") {
        requestData["size"] = selectedSize;
      } else if (_imageModel.contains("dall-e")) {
        requestData["size"] = "1024x1024";
      } else {
        requestData["size"] = "auto";
      }

      final selectedQuality = quality ?? _imageQuality;
      if (selectedQuality != "auto") {
        requestData["quality"] = selectedQuality;
      } else if (!_imageModel.contains("dall-e")) {
        requestData["quality"] = "auto";
      }

      final res = await _dio.post("/images/generations", data: requestData);
      final dataList = res.data["data"] as List?;
      if (dataList == null || dataList.isEmpty) return null;

      final dataItem = dataList[0] as Map<String, dynamic>;
      final url = dataItem["url"] as String?;
      if (url != null) {
        return await _downloadImage(url);
      }

      final b64Json = dataItem["b64_json"] as String?;
      if (b64Json != null) {
        return await _saveBase64Image(b64Json);
      }

      return null;
    } on DioException catch (e) {
      throw ApiException(e.response?.data?["error"]?["message"] ?? e.message ?? "Unknown API error");
    }
  }

  Future<String?> editImage({
    required String prompt,
    required String imagePath,
    String? maskPath,
    String? size,
    String? quality,
  }) async {
    try {
      final formData = FormData.fromMap({
        "model": "gpt-image-2",
        "prompt": prompt,
        "image[]": await MultipartFile.fromFile(imagePath),
      });

      if (maskPath != null) {
        formData.files.add(MapEntry("mask", await MultipartFile.fromFile(maskPath)));
      }

      final selectedSize = size ?? _imageSize;
      if (selectedSize != "auto") {
        formData.fields.add(MapEntry("size", selectedSize));
      }

      final selectedQuality = quality ?? _imageQuality;
      if (selectedQuality != "auto") {
        formData.fields.add(MapEntry("quality", selectedQuality));
      }

      final res = await _dio.post("/images/edits", data: formData);
      final dataList = res.data["data"] as List?;
      if (dataList == null || dataList.isEmpty) return null;

      final dataItem = dataList[0] as Map<String, dynamic>;

      final url = dataItem["url"] as String?;
      if (url != null) {
        return await _downloadImage(url);
      }

      final b64Json = dataItem["b64_json"] as String?;
      if (b64Json != null) {
        return await _saveBase64Image(b64Json);
      }

      return null;
    } on DioException catch (e) {
      throw ApiException(e.response?.data?["error"]?["message"] ?? e.message ?? "Unknown API error");
    }
  }

  Future<String> getChatCompletion({
    required String systemPrompt,
    required String userPrompt,
    double temperature = 0.7,
  }) async {
    try {
      final res = await _dio.post("/chat/completions", data: {
        "model": _llmModel,
        "messages": [
          {"role": "system", "content": systemPrompt},
          {"role": "user", "content": userPrompt}
        ],
        "temperature": temperature,
      });
      return res.data["choices"][0]["message"]["content"] as String;
    } on DioException catch (e) {
      throw ApiException(e.response?.data?["error"]?["message"] ?? e.message ?? "Unknown API error");
    } catch (e) {
      throw ApiException("Chat completion failed: $e");
    }
  }

  Future<List<Map<String, String>>> extractPromptChips(String content) async {
    if (content.isEmpty) return [];
    try {
      final systemPrompt = "You are an AI assistant designed to extract artistic prompt elements/chips from text (inspirations, tutorials, prompts, formulas). "
          "Analyze the input text and extract English prompt fragments, categorizing them into four namespaces:\n"
          "1. \"@\" (Artistic style/genre/medium, e.g. \"cyberpunk\", \"watercolor\", \"anime\", \"oil painting\")\n"
          "2. \"#\" (Scene/subject/composition, e.g. \"rainy city street\", \"symmetrical composition\", \"close-up portrait\")\n"
          "3. \"\$\" (Lighting/atmosphere/color scheme, e.g. \"neon lights\", \"golden hour\", \"dramatic lighting\", \"pastel colors\")\n"
          "4. \"%\" (Model/technology/version used, e.g. \"SDXL\", \"Midjourney v6\")\n\n"
          "Provide your output ONLY as a valid JSON array of objects, with no markdown formatting or extra text. Each object must have \"content\" (the English prompt fragment) and \"namespace\" (one of \"@\", \"#\", \"\$\", \"%\").";

      final responseText = await getChatCompletion(
        systemPrompt: systemPrompt,
        userPrompt: content,
        temperature: 0.2,
      );

      String cleanJson = responseText.trim();
      if (cleanJson.startsWith("```json")) {
        cleanJson = cleanJson.substring(7);
      } else if (cleanJson.startsWith("```")) {
        cleanJson = cleanJson.substring(3);
      }
      if (cleanJson.endsWith("```")) {
        cleanJson = cleanJson.substring(0, cleanJson.length - 3);
      }
      cleanJson = cleanJson.trim();

      final List<dynamic> decoded = jsonDecode(cleanJson);
      final List<Map<String, String>> chips = [];
      for (final item in decoded) {
        if (item is Map) {
          final c = item["content"]?.toString() ?? "";
          final ns = item["namespace"]?.toString() ?? "";
          if (c.isNotEmpty && (ns == "@" || ns == "#" || ns == "\$" || ns == "%")) {
            chips.add({"content": c, "namespace": ns});
          }
        }
      }
      return chips;
    } catch (e) {
      throw ApiException("Failed to parse AI response: $e");
    }
  }

  Future<String> _downloadImage(String url) async {
    final dir = await getApplicationDocumentsDirectory();
    final name = "img_${DateTime.now().millisecondsSinceEpoch}.png";
    final path = "${dir.path}/$name";
    await _dio.download(url, path);
    return path;
  }

  Future<String> _saveBase64Image(String b64Str) async {
    final dir = await getApplicationDocumentsDirectory();
    final name = "img_${DateTime.now().millisecondsSinceEpoch}.png";
    final path = "${dir.path}/$name";

    String cleanB64 = b64Str.trim();
    if (cleanB64.startsWith("data:image")) {
      final commaIndex = cleanB64.indexOf(",");
      if (commaIndex != -1) {
        cleanB64 = cleanB64.substring(commaIndex + 1);
      }
    }

    final bytes = base64Decode(cleanB64);
    await File(path).writeAsBytes(bytes);
    return path;
  }

  String get currentBaseUrl => _baseUrl;
  String get currentLlmModel => _llmModel;
  String get currentImageModel => _imageModel;
  String get currentImageSize => _imageSize;
  String get currentImageQuality => _imageQuality;
  bool get isConfigured => _apiKey.isNotEmpty && _baseUrl.isNotEmpty;
}

class ApiException implements Exception {
  final String message;
  const ApiException(this.message);
  @override String toString() => "ApiException: $message";
}

enum ApiProvider {
  openai("OpenAI", "https://api.openai.com/v1"),
  stability("Stability AI", "https://api.stability.ai/v1"),
  custom("Custom", "");

  final String label;
  final String defaultBaseUrl;
  const ApiProvider(this.label, this.defaultBaseUrl);
}