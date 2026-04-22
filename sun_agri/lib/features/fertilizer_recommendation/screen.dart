import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/app.dart';

class FertilizerRecommendationScreen extends StatefulWidget {
  final VoidCallback onBack;
  const FertilizerRecommendationScreen({super.key, required this.onBack});

  @override
  State<FertilizerRecommendationScreen> createState() => _FertilizerRecommendationScreenState();
}

class _FertilizerRecommendationScreenState extends State<FertilizerRecommendationScreen> {
  final TextEditingController _cropController = TextEditingController();
  final TextEditingController _fieldSizeController = TextEditingController(text: '1');
  final TextEditingController _soilTypeController = TextEditingController();
  String _stage = 'vegetative';
  bool _isLoading = false;
  Map<String, dynamic>? _result;

  Future<void> _handleSubmit() async {
    if (_cropController.text.isEmpty) return;
    setState(() => _isLoading = true);
    try {
      final appProvider = context.read<AppProvider>();
      final data = {
        'crop': _cropController.text,
        'fieldSize': _fieldSizeController.text,
        'soilType': _soilTypeController.text,
        'stage': _stage,
      };
      final result = await appProvider.geminiService.getIrrigationAdvice(data, appProvider.language);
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
              colors: [const Color(0xFFFFA000), const Color(0xFFFFCA28)],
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
                  'Fertilizer Guide',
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
              color: Colors.amber.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(Icons.calculate, color: Colors.amber),
          ),
          const SizedBox(width: 12),
          const Text('Fertilizer Guide', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        ]),
        const SizedBox(height: 16),
        TextField(controller: _cropController, decoration: InputDecoration(hintText: 'Crop name', filled: true, fillColor: Colors.grey.shade50, border: OutlineInputBorder(borderRadius: BorderRadius.circular(30), borderSide: BorderSide.none))),
        const SizedBox(height: 12),
        TextField(controller: _fieldSizeController, decoration: InputDecoration(hintText: 'Field size (acres)', filled: true, fillColor: Colors.grey.shade50, border: OutlineInputBorder(borderRadius: BorderRadius.circular(30), borderSide: BorderSide.none)), keyboardType: TextInputType.number),
        const SizedBox(height: 12),
        TextField(controller: _soilTypeController, decoration: InputDecoration(hintText: 'Soil type', filled: true, fillColor: Colors.grey.shade50, border: OutlineInputBorder(borderRadius: BorderRadius.circular(30), borderSide: BorderSide.none))),
        const SizedBox(height: 16),
        const Text('Growth Stage', style: TextStyle(fontWeight: FontWeight.w600)),
        const SizedBox(height: 8),
        Wrap(spacing: 8, children: [
          _buildStageChip('vegetative', 'Vegetative'),
          _buildStageChip('flowering', 'Flowering'),
          _buildStageChip('fruiting', 'Fruiting'),
        ]),
        const SizedBox(height: 16),
        SizedBox(
          width: double.infinity,
          child: ElevatedButton(
            onPressed: _isLoading ? null : _handleSubmit,
            style: ElevatedButton.styleFrom(backgroundColor: Colors.amber, padding: const EdgeInsets.symmetric(vertical: 16), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30))),
            child: _isLoading ? const CircularProgressIndicator(color: Colors.white, strokeWidth: 2) : const Text('Get Recommendation', style: TextStyle(color: Colors.white)),
          ),
        ),
      ]),
    );
  }

  Widget _buildStageChip(String stage, String label) {
    final isSelected = _stage == stage;
    return GestureDetector(
      onTap: () => setState(() => _stage = stage),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? Colors.amber : Colors.grey.shade100,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(label, style: TextStyle(color: isSelected ? Colors.white : Colors.black, fontWeight: FontWeight.w600)),
      ),
    );
  }

  Widget _buildResultSection() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20), boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.1), blurRadius: 10)]),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        _buildField('Recommended Method', _result!['bestMethod'] ?? ''),
        _buildField('Application', _result!['recommendation'] ?? ''),
      ]),
    );
  }

  Widget _buildField(String title, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(title, style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.grey)),
        Text(value),
      ]),
    );
  }

  @override
  void dispose() {
    _cropController.dispose();
    _fieldSizeController.dispose();
    _soilTypeController.dispose();
    super.dispose();
  }
}