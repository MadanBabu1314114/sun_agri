import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/app.dart';

class NutrientAnalyzerScreen extends StatefulWidget {
  final VoidCallback onBack;
  const NutrientAnalyzerScreen({super.key, required this.onBack});

  @override
  State<NutrientAnalyzerScreen> createState() => _NutrientAnalyzerScreenState();
}

class _NutrientAnalyzerScreenState extends State<NutrientAnalyzerScreen> {
  final TextEditingController _cropController = TextEditingController();
  bool _isLoading = false;
  Map<String, dynamic>? _result;

  Future<void> _handleSubmit() async {
    if (_cropController.text.isEmpty) return;
    setState(() => _isLoading = true);
    try {
      final appProvider = context.read<AppProvider>();
      final result = await appProvider.geminiService.getNutrientAnalysisAdvice(
        _cropController.text,
        appProvider.language,
      );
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
              colors: [const Color(0xFF3F51B5), const Color(0xFF7986CB)],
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
                  'Nutrient Analyzer',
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
            child: Column(children: [
              _buildInputSection(),
              const SizedBox(height: 24),
              if (_result != null) _buildResultSection(),
            ]),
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
        boxShadow: [
          BoxShadow(color: Colors.black.withValues(alpha: 0.1), blurRadius: 10),
        ],
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: Colors.indigo.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(Icons.science, color: Colors.indigo),
          ),
          const SizedBox(width: 12),
          const Text('Nutrient Analyzer', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        ]),
        const SizedBox(height: 16),
        TextField(
          controller: _cropController,
          decoration: InputDecoration(
            hintText: 'Crop name',
            filled: true,
            fillColor: Colors.grey.shade50,
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(30), borderSide: BorderSide.none),
          ),
        ),
        const SizedBox(height: 16),
        SizedBox(
          width: double.infinity,
          child: ElevatedButton(
            onPressed: _isLoading ? null : _handleSubmit,
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.indigo,
              padding: const EdgeInsets.symmetric(vertical: 16),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
            ),
            child: _isLoading
              ? const CircularProgressIndicator(color: Colors.white, strokeWidth: 2)
              : const Text('Analyze', style: TextStyle(color: Colors.white)),
          ),
        ),
      ]),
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
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(_result!['importantNutrients'] ?? '', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        const SizedBox(height: 16),
        _buildInfoItem('Role', _result!['nutrientRole']),
        _buildInfoItem('Deficiency Signs', _result!['deficiencySigns']),
        _buildInfoItem('Nutrition Plan', _result!['nutritionPlan']),
        _buildInfoItem('When to Apply', _result!['whenToApply']),
        _buildInfoItem('Harvest Tips', _result!['healthyCropTips']),
        _buildInfoItem('Yield Improvement', _result!['yieldImprovementAdvice']),
      ]),
    );
  }

  Widget _buildInfoItem(String title, String? value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(title, style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.grey)),
        Text(value ?? ''),
      ]),
    );
  }

  @override
  void dispose() {
    _cropController.dispose();
    super.dispose();
  }
}