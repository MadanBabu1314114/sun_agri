import 'dart:convert';
import 'package:google_generative_ai/google_generative_ai.dart';

class GeminiService {
  static const String _modelName = 'gemini-1.5-flash-latest';
  late final GenerativeModel _model;
  
  GeminiService(String apiKey) {
    _model = GenerativeModel(model: _modelName, apiKey: apiKey);
  }

  String _getLangName(String lang) {
    return lang == 'te' ? 'Telugu' : lang == 'hi' ? 'Hindi' : 'English';
  }

  Future<String> analyzeImage(String base64Image, String prompt, String language) async {
    final finalPrompt = '$prompt\n\nIMPORTANT: Provide the response strictly in ${_getLangName(language)}. Use simple, farmer-friendly language.';
    final bytes = base64Decode(base64Image);
    
    final response = await _model.generateContent([
      Content.multi([
        TextPart(finalPrompt),
        DataPart('image/jpeg', bytes),
      ]),
    ]);
    return response.text ?? '';
  }

  Future<String> getFarmingAdvice(String prompt, {String? systemInstruction, String language = 'en'}) async {
    final finalPrompt = '$prompt\n\nRespond strictly in ${_getLangName(language)}.';
    
    final response = await _model.generateContent([
      Content.text(finalPrompt),
    ]);
    return response.text ?? '';
  }

  Future<Map<String, dynamic>> getStructuredAdvice(String prompt, Map<String, dynamic> schema, String language) async {
    final finalPrompt = '$prompt\n\nIMPORTANT: Provide all text fields in the JSON response strictly in ${_getLangName(language)}. Use simple, farmer-friendly language.';
    
    final response = await _model.generateContent([
      Content.text(finalPrompt),
    ]);
    
    final text = response.text ?? '{}';
    try {
      return jsonDecode(text) as Map<String, dynamic>;
    } catch (_) {
      return {};
    }
  }

  Future<Map<String, dynamic>> predictCropYield(Map<String, dynamic> data, {String? base64Image, String language = 'en'}) async {
    final langName = _getLangName(language);
    String prompt;
    if (base64Image != null) {
      prompt = 'As a Smart Agriculture AI Assistant, analyze the provided satellite image and the following farm data to predict crop yield and provide farming advice. '
        'Farmer Input: ${jsonEncode(data)}\n\n'
        'Your job:\n'
        '1. Analyze weather patterns, soil suitability, crop data, and market trends.\n'
        '2. Predict: Best crop, if selected crop is good, expected yield, and profit.\n'
        '3. Give practical suggestions for fertilizer, water, and sowing time.\n'
        '4. Use VERY SIMPLE language.\n\n'
        'IMPORTANT: Provide all text fields strictly in $langName.';
    } else {
      prompt = 'As a Smart Agriculture AI Assistant, predict the crop yield and provide farming advice based on: ${jsonEncode(data)}.\n\n'
        'IMPORTANT: Provide all text fields strictly in $langName.';
    }

    final response = await _model.generateContent([Content.text(prompt)]);
    final text = response.text ?? '{}';
    try {
      return jsonDecode(text) as Map<String, dynamic>;
    } catch (_) {
      return {};
    }
  }

  Future<Map<String, dynamic>> getCombinedFarmPlan(String cropName, double fieldSize, String language) async {
    final langName = _getLangName(language);
    final prompt = 'As an AI Agricultural Consultant, create a combined Resource and Budget Plan for: Crop: "$cropName", Field Size: $fieldSize acres.\n\n'
      'IMPORTANT: Provide all text fields strictly in $langName.';

    final response = await _model.generateContent([Content.text(prompt)]);
    final text = response.text ?? '{}';
    try {
      return jsonDecode(text) as Map<String, dynamic>;
    } catch (_) {
      return {};
    }
  }

  Future<Map<String, dynamic>> getFarmerWellnessAdvice(String language) async {
    final langName = _getLangName(language);
    final prompt = 'As an AI Health & Agricultural Wellness Expert, provide a comprehensive wellness guide for farmers.\n\n'
      'IMPORTANT: Provide all text fields strictly in $langName.';

    final response = await _model.generateContent([Content.text(prompt)]);
    final text = response.text ?? '{}';
    try {
      return jsonDecode(text) as Map<String, dynamic>;
    } catch (_) {
      return {};
    }
  }

  Future<Map<String, dynamic>> getCropTimetable(String cropName, String language) async {
    final langName = _getLangName(language);
    final prompt = 'As an AI Agricultural Expert, generate a full crop timetable for "$cropName".\n\n'
      'IMPORTANT: Provide all text fields strictly in $langName.';

    final response = await _model.generateContent([Content.text(prompt)]);
    final text = response.text ?? '{}';
    try {
      return jsonDecode(text) as Map<String, dynamic>;
    } catch (_) {
      return {};
    }
  }

  Future<Map<String, dynamic>> detectPestAndDisease(String base64Image, String language) async {
    final prompt = 'As an AI Agricultural Expert, analyze this plant image and identify the pest or disease.\n\nIMPORTANT: Provide all text fields in ${_getLangName(language)}.';

    final bytes = base64Decode(base64Image);
    final response = await _model.generateContent([
      Content.multi([
        TextPart(prompt),
        DataPart('image/jpeg', bytes),
      ]),
    ]);

    final text = response.text ?? '{}';
    try {
      return jsonDecode(text) as Map<String, dynamic>;
    } catch (_) {
      return {};
    }
  }

  Future<Map<String, dynamic>> detectPlantDisease(String base64Image, String language) async {
    final prompt = 'As an AI Plant Pathologist, analyze this image for plant diseases.\n\nIMPORTANT: Provide all text fields in ${_getLangName(language)}.';

    final bytes = base64Decode(base64Image);
    final response = await _model.generateContent([
      Content.multi([
        TextPart(prompt),
        DataPart('image/jpeg', bytes),
      ]),
    ]);

    final text = response.text ?? '{}';
    try {
      return jsonDecode(text) as Map<String, dynamic>;
    } catch (_) {
      return {};
    }
  }

  Future<Map<String, dynamic>> getRealtimeWeatherAdvice(String location, String crop, String language) async {
    final prompt = 'Fetch current weather and farming advice for $location, crop: $crop.\n\nIMPORTANT: Provide all text fields in ${_getLangName(language)}.';

    final response = await _model.generateContent([Content.text(prompt)]);
    final text = response.text ?? '{}';
    try {
      return jsonDecode(text) as Map<String, dynamic>;
    } catch (_) {
      return {};
    }
  }

  Future<Map<String, dynamic>> detectNutrients(String base64Image, String language) async {
    final prompt = 'As an AI Soil and Plant Nutrition Expert, analyze this image for nutrient deficiencies.\n\nIMPORTANT: Provide all text fields in ${_getLangName(language)}.';

    final bytes = base64Decode(base64Image);
    final response = await _model.generateContent([
      Content.multi([
        TextPart(prompt),
        DataPart('image/jpeg', bytes),
      ]),
    ]);

    final text = response.text ?? '{}';
    try {
      return jsonDecode(text) as Map<String, dynamic>;
    } catch (_) {
      return {};
    }
  }

  Future<Map<String, dynamic>> detectAnything(String base64Image, String language) async {
    final prompt = 'As an AI Agricultural Scientist, analyze this image and identify any issues.\n\nIMPORTANT: Provide all text fields in ${_getLangName(language)}.';

    final bytes = base64Decode(base64Image);
    final response = await _model.generateContent([
      Content.multi([
        TextPart(prompt),
        DataPart('image/jpeg', bytes),
      ]),
    ]);

    final text = response.text ?? '{}';
    try {
      return jsonDecode(text) as Map<String, dynamic>;
    } catch (_) {
      return {};
    }
  }

  Future<Map<String, dynamic>> getIrrigationAdvice(Map<String, dynamic> data, String language) async {
    final langName = _getLangName(language);
    final prompt = 'As a Smart Irrigation Assistant, provide a detailed irrigation plan based on: ${jsonEncode(data)}.\n\nIMPORTANT: Provide all text fields in $langName.';

    final response = await _model.generateContent([Content.text(prompt)]);
    final text = response.text ?? '{}';
    try {
      return jsonDecode(text) as Map<String, dynamic>;
    } catch (_) {
      return {};
    }
  }

  Future<Map<String, dynamic>> getYieldProtectionAdvice(String cropName, String mode, String language) async {
    final langName = _getLangName(language);
    final prompt = 'As a Smart Agriculture AI for Yield Protection, analyze crop "$cropName" for mode "$mode".\n\nIMPORTANT: Provide all text fields in $langName.';

    final response = await _model.generateContent([Content.text(prompt)]);
    final text = response.text ?? '{}';
    try {
      return jsonDecode(text) as Map<String, dynamic>;
    } catch (_) {
      return {};
    }
  }

  Future<Map<String, dynamic>> getNutrientAnalysisAdvice(String cropName, String language) async {
    final langName = _getLangName(language);
    final prompt = 'As a Smart Crop Nutrition Analyzer AI, analyze nutrition requirements for "$cropName".\n\nIMPORTANT: Provide all text fields in $langName.';

    final response = await _model.generateContent([Content.text(prompt)]);
    final text = response.text ?? '{}';
    try {
      return jsonDecode(text) as Map<String, dynamic>;
    } catch (_) {
      return {};
    }
  }

  Future<Map<String, dynamic>> getMarketPriceAdvice(String cropType, String region, String quantity, String language) async {
    final langName = _getLangName(language);
    final prompt = 'As an AI Market Analyst, fetch market prices for $cropType in $region. Quantity: $quantity kg.\n\nIMPORTANT: Provide all text fields in $langName.';

    final response = await _model.generateContent([Content.text(prompt)]);
    final text = response.text ?? '{}';
    try {
      return jsonDecode(text) as Map<String, dynamic>;
    } catch (_) {
      return {};
    }
  }
}