import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/app.dart';

class DiseaseDetectionScreen extends StatefulWidget {
  final VoidCallback onBack;
  const DiseaseDetectionScreen({super.key, required this.onBack});

  @override
  State<DiseaseDetectionScreen> createState() => _DiseaseDetectionScreenState();
}

class _DiseaseDetectionScreenState extends State<DiseaseDetectionScreen> {
  String? _base64Image;
  bool _isLoading = false;
  Map<String, dynamic>? _result;

  Future<void> _handleAnalyze() async {
    if (_base64Image == null) return;
    setState(() => _isLoading = true);
    try {
      final appProvider = context.read<AppProvider>();
      final result = await appProvider.geminiService.detectPlantDisease(_base64Image!, appProvider.language);
      setState(() => _result = result);
    } catch (e) { debugPrint('Error: $e'); } 
    finally { setState(() => _isLoading = false); }
  }

  @override
  Widget build(BuildContext context) {
    final appProvider = context.watch<AppProvider>();
    return Scaffold(
      body: Column(children: [
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(gradient: LinearGradient(colors: [Colors.pink.shade700, Colors.pink.shade400], begin: Alignment.topLeft, end: Alignment.bottomRight)),
          child: SafeArea(bottom: false, child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
            IconButton(onPressed: widget.onBack, icon: const Icon(Icons.arrow_back, color: Colors.white)),
            const Text('Disease Detection', style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold)),
            PopupMenuButton<String>(onSelected: (lang) => appProvider.setLanguage(lang), icon: const Icon(Icons.language, color: Colors.white), itemBuilder: (_) => [const PopupMenuItem(value: 'en', child: Text('English')), const PopupMenuItem(value: 'te', child: Text('Telugu')), const PopupMenuItem(value: 'hi', child: Text('Hindi'))]),
          ])),
        ),
        Expanded(child: SingleChildScrollView(padding: const EdgeInsets.all(16), child: Column(children: [_buildInputSection(), const SizedBox(height: 24), if (_result != null) _buildResultSection()]))),
      ]),
    );
  }

  Widget _buildInputSection() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20), boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.1), blurRadius: 10)]),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [Container(padding: const EdgeInsets.all(10), decoration: BoxDecoration(color: Colors.pink.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(12)), child: const Icon(Icons.medical_services, color: Colors.pink)), const SizedBox(width: 12), const Text('Disease Detection', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold))]),
        const SizedBox(height: 16),
        const Text('Upload or capture a leaf image to detect plant diseases.', style: TextStyle(color: Colors.grey)),
        const SizedBox(height: 16),
        if (_base64Image != null) Container(height: 150, width: double.infinity, margin: const EdgeInsets.only(bottom: 16), decoration: BoxDecoration(color: Colors.grey.shade200, borderRadius: BorderRadius.circular(12))),
        Row(mainAxisAlignment: MainAxisAlignment.center, children: [ElevatedButton.icon(onPressed: () {}, icon: const Icon(Icons.camera_alt), label: const Text('Camera'))]),
        const SizedBox(height: 8),
        SizedBox(width: double.infinity, child: ElevatedButton(onPressed: _isLoading ? null : _handleAnalyze, style: ElevatedButton.styleFrom(backgroundColor: Colors.pink, padding: const EdgeInsets.symmetric(vertical: 16), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30))), child: _isLoading ? const CircularProgressIndicator(color: Colors.white, strokeWidth: 2) : const Text('Analyze', style: TextStyle(color: Colors.white)))),
      ]),
    );
  }

  Widget _buildResultSection() {
    final symptoms = _result!['symptoms'] as List? ?? [];
    final prevention = _result!['prevention'] as List? ?? [];
    final recovery = _result!['recoveryTips'] as List? ?? [];
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20), boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.1), blurRadius: 10)]),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          Text(_result!['diseaseName'] ?? 'Unknown', style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
          Container(padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4), decoration: BoxDecoration(color: Colors.pink.shade50, borderRadius: BorderRadius.circular(20)), child: Text(_result!['severity'] ?? '', style: const TextStyle(color: Colors.pink))),
        ]),
        Text('${_result!['diseaseType']} - ${_result!['confidence']}', style: const TextStyle(color: Colors.grey)),
        const SizedBox(height: 16),
        if (_result!['aboutDisease'] != null) Text(_result!['aboutDisease'], style: const TextStyle(fontSize: 14)),
        if (symptoms.isNotEmpty) ...[const SizedBox(height: 16), const Text('Symptoms', style: TextStyle(fontWeight: FontWeight.bold)), ...symptoms.map((s) => Padding(padding: const EdgeInsets.only(bottom: 4), child: Row(children: [const Icon(Icons.circle, color: Colors.pink, size: 8), const SizedBox(width: 8), Expanded(child: Text(s))])))],
        const SizedBox(height: 16),
        Row(children: [
          Expanded(child: Container(padding: const EdgeInsets.all(12), decoration: BoxDecoration(color: Colors.green.shade50, borderRadius: BorderRadius.circular(12)), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [const Text('Organic', style: TextStyle(fontWeight: FontWeight.bold)), ...(_result!['organicTreatment'] as List? ?? [])]))),
          const SizedBox(width: 8),
          Expanded(child: Container(padding: const EdgeInsets.all(12), decoration: BoxDecoration(color: Colors.blue.shade50, borderRadius: BorderRadius.circular(12)), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [const Text('Chemical', style: TextStyle(fontWeight: FontWeight.bold)), ...(_result!['chemicalTreatment'] as List? ?? [])]))),
        ]),
        if (recovery.isNotEmpty) ...[const SizedBox(height: 16), const Text('Recovery Tips', style: TextStyle(fontWeight: FontWeight.bold)), ...recovery.map((r) => Text(r))],
        if (prevention.isNotEmpty) ...[const SizedBox(height: 16), const Text('Prevention', style: TextStyle(fontWeight: FontWeight.bold)), ...prevention.map((p) => Text(p))],
      ]),
    );
  }

  @override
  void dispose() { super.dispose(); }
}