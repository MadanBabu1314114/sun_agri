import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/app.dart';

class CropRecommendationScreen extends StatefulWidget {
  final VoidCallback onBack;
  const CropRecommendationScreen({super.key, required this.onBack});

  @override
  State<CropRecommendationScreen> createState() => _CropRecommendationScreenState();
}

class _CropRecommendationScreenState extends State<CropRecommendationScreen> {
  final TextEditingController _soilPhController = TextEditingController(text: '6.5');
  final TextEditingController _rainfallController = TextEditingController(text: '1000');
  final TextEditingController _temperatureController = TextEditingController(text: '25');
  bool _isLoading = false;
  String? _result;

  Future<void> _handleSubmit() async {
    setState(() => _isLoading = true);
    try {
      final appProvider = context.read<AppProvider>();
      final prompt = 'Recommend best crops for soil pH ${_soilPhController.text}, rainfall ${_rainfallController.text}mm, temperature ${_temperatureController.text}C';
      final result = await appProvider.geminiService.getFarmingAdvice(prompt, language: appProvider.language);
      setState(() => _result = result);
    } catch (e) {
      debugPrint('Error: $e');
    } finally {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final appProvider = context.watch<AppProvider>();
    return Scaffold(
      body: Column(children: [
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [const Color(0xFF689F38), const Color(0xFF9CCC65)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
          child: SafeArea(
            bottom: false,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                IconButton(
                  onPressed: widget.onBack,
                  icon: const Icon(Icons.arrow_back, color: Colors.white),
                ),
                const Text(
                  'Crop Advisor',
                  style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold),
                ),
                PopupMenuButton<String>(
                  onSelected: (lang) => appProvider.setLanguage(lang),
                  icon: const Icon(Icons.language, color: Colors.white),
                  itemBuilder: (_) => [
                    const PopupMenuItem(value: 'en', child: Text('English')),
                    const PopupMenuItem(value: 'te', child: Text('Telugu')),
                    const PopupMenuItem(value: 'hi', child: Text('Hindi')),
                  ],
                ),
              ],
            ),
          ),
        ),
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                _buildInputSection(),
                const SizedBox(height: 24),
                if (_result != null) _buildResultSection(),
              ],
            ),
          ),
        ),
      ]),
    );
  }

  Widget _buildInputSection() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.1), blurRadius: 10)],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: const Color(0xFF9CCC65).withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(Icons.eco, color: Color(0xFF9CCC65)),
            ),
            const SizedBox(width: 12),
            const Text('Crop Advisor', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          ]),
          const SizedBox(height: 16),
          TextField(
            controller: _soilPhController,
            decoration: InputDecoration(
              hintText: 'Soil pH',
              filled: true,
              fillColor: Colors.grey.shade50,
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(30), borderSide: BorderSide.none),
            ),
            keyboardType: TextInputType.number,
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _rainfallController,
            decoration: InputDecoration(
              hintText: 'Annual rainfall (mm)',
              filled: true,
              fillColor: Colors.grey.shade50,
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(30), borderSide: BorderSide.none),
            ),
            keyboardType: TextInputType.number,
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _temperatureController,
            decoration: InputDecoration(
              hintText: 'Temperature (C)',
              filled: true,
              fillColor: Colors.grey.shade50,
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(30), borderSide: BorderSide.none),
            ),
            keyboardType: TextInputType.number,
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: _isLoading ? null : _handleSubmit,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF9CCC65),
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
              ),
              child: _isLoading
                ? const CircularProgressIndicator(color: Colors.white, strokeWidth: 2)
                : const Text('Get Recommendations', style: TextStyle(color: Colors.white)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildResultSection() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.1), blurRadius: 10)],
      ),
      child: Text(_result ?? '', style: const TextStyle(fontSize: 16)),
    );
  }

  @override
  void dispose() {
    _soilPhController.dispose();
    _rainfallController.dispose();
    _temperatureController.dispose();
    super.dispose();
  }
}