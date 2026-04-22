import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/app.dart';

class PestDetectionScreen extends StatefulWidget {
  final VoidCallback onBack;
  const PestDetectionScreen({super.key, required this.onBack});

  @override
  State<PestDetectionScreen> createState() => _PestDetectionScreenState();
}

class _PestDetectionScreenState extends State<PestDetectionScreen> {
  String? _base64Image;
  bool _isLoading = false;
  Map<String, dynamic>? _result;

  Future<void> _handleAnalyze() async {
    if (_base64Image == null) return;
    setState(() => _isLoading = true);
    try {
      final appProvider = context.read<AppProvider>();
      final result = await appProvider.geminiService.detectPestAndDisease(
        _base64Image!,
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
              colors: [const Color(0xFFD32F2F), const Color(0xFFEF5350)],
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
                const Text('Pest Detection', style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold)),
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
            child: Column(children: [_buildInputSection(), const SizedBox(height: 24), if (_result != null) _buildResultSection()]),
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
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(color: Colors.red.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(12)),
            child: const Icon(Icons.bug_report, color: Colors.red),
          ),
          const SizedBox(width: 12),
          const Text('Pest Detection', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        ]),
        const SizedBox(height: 16),
        const Text('Upload or capture an image of the affected plant/leaf to identify pests.', style: TextStyle(color: Colors.grey)),
        const SizedBox(height: 16),
        if (_base64Image != null)
          Container(
            height: 150,
            width: double.infinity,
            margin: const EdgeInsets.only(bottom: 16),
            decoration: BoxDecoration(
              color: Colors.grey.shade200,
              borderRadius: BorderRadius.circular(12),
              image: DecorationImage(
                image: MemoryImage(base64Decode(_base64Image!)),
                fit: BoxFit.cover,
              ),
            ),
          ),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            ElevatedButton.icon(
              onPressed: () {},
              icon: const Icon(Icons.camera_alt),
              label: const Text('Camera'),
            ),
          ],
        ),
        const SizedBox(height: 8),
        SizedBox(
          width: double.infinity,
          child: ElevatedButton(
            onPressed: _isLoading ? null : _handleAnalyze,
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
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
    final recoveryTips = _result!['recoveryTips'] as List? ?? [];
    final preventionTips = _result!['preventionTips'] as List? ?? [];
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.1), blurRadius: 10)],
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(_result!['name'] ?? 'Unknown', style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              decoration: BoxDecoration(color: Colors.red.shade50, borderRadius: BorderRadius.circular(20)),
              child: Text(_result!['severity'] ?? '', style: const TextStyle(color: Colors.red)),
            ),
          ],
        ),
        Text('${_result!['type']} - ${_result!['confidence']}', style: const TextStyle(color: Colors.grey)),
        const SizedBox(height: 16),
        _buildInfoSection('Chemical Treatment', _result!['chemicalTreatment'], Icons.science),
        _buildInfoSection('Organic Treatment', _result!['organicTreatment'], Icons.eco),
        _buildInfoSection('Fertilizer', _result!['fertilizerRecommendation'], Icons.grass),
        if (recoveryTips.isNotEmpty) ...[
          const SizedBox(height: 16),
          const Text('Recovery Tips', style: TextStyle(fontWeight: FontWeight.bold)),
          ...recoveryTips.map((tip) => Padding(padding: const EdgeInsets.only(bottom: 4), child: Row(children: [const Icon(Icons.check, color: Colors.red, size: 16), const SizedBox(width: 8), Expanded(child: Text(tip.toString()))]))),
        ],
        if (preventionTips.isNotEmpty) ...[
          const SizedBox(height: 16),
          const Text('Prevention Tips', style: TextStyle(fontWeight: FontWeight.bold)),
          ...preventionTips.map((tip) => Padding(padding: const EdgeInsets.only(bottom: 4), child: Row(children: [const Icon(Icons.shield, color: Colors.red, size: 16), const SizedBox(width: 8), Expanded(child: Text(tip.toString()))]))),
        ],
      ]),
    );
  }

  Widget _buildInfoSection(String title, Map<String, dynamic>? data, IconData icon) {
    if (data == null) return const SizedBox();
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(color: Colors.grey.shade50, borderRadius: BorderRadius.circular(12)),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
          if (data['pesticide'] != null) Text(data['pesticide'].toString()),
          if (data['dosage'] != null) Text(data['dosage'].toString(), style: const TextStyle(color: Colors.grey)),
          if (data['method'] != null) Text(data['method'].toString(), style: const TextStyle(color: Colors.grey)),
        ]),
      ),
    );
  }

  @override
  void dispose() {
    super.dispose();
  }
}