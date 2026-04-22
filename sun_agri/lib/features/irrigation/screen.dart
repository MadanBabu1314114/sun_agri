import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/app.dart';

class IrrigationScreen extends StatefulWidget {
  final VoidCallback onBack;
  
  const IrrigationScreen({super.key, required this.onBack});

  @override
  State<IrrigationScreen> createState() => _IrrigationScreenState();
}

class _IrrigationScreenState extends State<IrrigationScreen> {
  final TextEditingController _cropController = TextEditingController();
  final TextEditingController _fieldSizeController = TextEditingController(text: '1');
  final TextEditingController _waterAvailabilityController = TextEditingController(text: ' Adequate');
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
        'waterAvailability': _waterAvailabilityController.text,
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
      body: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [const Color(0xFF00ACC1), const Color(0xFF26C6DA)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
            child: SafeArea(
              bottom: false,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  IconButton(onPressed: widget.onBack, icon: const Icon(Icons.arrow_back, color: Colors.white)),
                  const Text('Smart Irrigation', style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold)),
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
        ],
      ),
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
              decoration: BoxDecoration(color: Colors.cyan.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(12)),
              child: const Icon(Icons.water_drop, color: Colors.cyan),
            ),
            const SizedBox(width: 12),
            const Text('Smart Irrigation', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          ]),
          const SizedBox(height: 16),
          TextField(controller: _cropController, decoration: InputDecoration(hintText: 'Crop name', filled: true, fillColor: Colors.grey.shade50, border: OutlineInputBorder(borderRadius: BorderRadius.circular(30), borderSide: BorderSide.none))),
          const SizedBox(height: 12),
          TextField(controller: _fieldSizeController, decoration: InputDecoration(hintText: 'Field size (acres)', filled: true, fillColor: Colors.grey.shade50, border: OutlineInputBorder(borderRadius: BorderRadius.circular(30), borderSide: BorderSide.none)), keyboardType: TextInputType.number),
          const SizedBox(height: 12),
          TextField(controller: _waterAvailabilityController, decoration: InputDecoration(hintText: 'Water availability', filled: true, fillColor: Colors.grey.shade50, border: OutlineInputBorder(borderRadius: BorderRadius.circular(30), borderSide: BorderSide.none))),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: _isLoading ? null : _handleSubmit,
              style: ElevatedButton.styleFrom(backgroundColor: Colors.cyan, padding: const EdgeInsets.symmetric(vertical: 16), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30))),
              child: _isLoading ? const CircularProgressIndicator(color: Colors.white, strokeWidth: 2) : const Text('Get Recommendation', style: TextStyle(color: Colors.white)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildResultSection() {
    final schedule = _result!['schedule'] as Map<String, dynamic>? ?? {};
    final tips = _result!['waterSavingTips'] as List? ?? [];

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20), boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.1), blurRadius: 10)]),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Irrigation Schedule', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(color: Colors.cyan.shade50, borderRadius: BorderRadius.circular(12)),
            child: Column(children: [
              Row(children: [const Icon(Icons.schedule, color: Colors.cyan), const SizedBox(width: 8), Text('Best Time: ${schedule['time'] ?? 'N/A'}')]),
              const SizedBox(height: 8),
              Row(children: [const Icon(Icons.repeat, color: Colors.cyan), const SizedBox(width: 8), Text('Frequency: ${schedule['frequency'] ?? 'N/A'}')]),
            ]),
          ),
          const SizedBox(height: 16),
          _buildInfoCard('Best Method', _result!['bestMethod'] ?? '', Icons.opacity),
          const SizedBox(height: 12),
          _buildInfoCard('Recommendation', _result!['recommendation'] ?? '', Icons.lightbulb),
          if (tips.isNotEmpty) ...[
            const SizedBox(height: 16),
            const Text('Water Saving Tips', style: TextStyle(fontWeight: FontWeight.w600)),
            const SizedBox(height: 8),
            ...tips.map((tip) => Padding(padding: const EdgeInsets.only(bottom: 4), child: Row(children: [const Icon(Icons.check_circle, color: Colors.cyan, size: 16), const SizedBox(width: 8), Expanded(child: Text(tip))]))),
          ],
          _result!['warning'] != null ? Container(
            margin: const EdgeInsets.only(top: 16),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(color: Colors.orange.shade50, borderRadius: BorderRadius.circular(12)),
            child: Row(children: [const Icon(Icons.warning, color: Colors.orange), const SizedBox(width: 8), Expanded(child: Text(_result!['warning']))]),
          ) : const SizedBox(),
        ],
      ),
    );
  }

  Widget _buildInfoCard(String title, String value, IconData icon) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: Colors.grey.shade50, borderRadius: BorderRadius.circular(12)),
      child: Row(children: [Icon(icon, color: Colors.cyan), const SizedBox(width: 12), Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(title, style: const TextStyle(fontSize: 12, color: Colors.grey)), Text(value, style: const TextStyle(fontWeight: FontWeight.w600))]))]),
    );
  }

  @override
  void dispose() {
    _cropController.dispose();
    _fieldSizeController.dispose();
    _waterAvailabilityController.dispose();
    super.dispose();
  }
}