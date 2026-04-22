import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/app.dart';

class YieldProtectionScreen extends StatefulWidget {
  final VoidCallback onBack;
  const YieldProtectionScreen({super.key, required this.onBack});

  @override
  State<YieldProtectionScreen> createState() => _YieldProtectionScreenState();
}

class _YieldProtectionScreenState extends State<YieldProtectionScreen> {
  final TextEditingController _cropController = TextEditingController();
  String _selectedMode = '2R';
  bool _isLoading = false;
  Map<String, dynamic>? _result;

  Future<void> _handleSubmit() async {
    if (_cropController.text.isEmpty) return;
    setState(() => _isLoading = true);
    try {
      final appProvider = context.read<AppProvider>();
      final result = await appProvider.geminiService.getYieldProtectionAdvice(
        _cropController.text,
        _selectedMode,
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
              colors: [const Color(0xFFF57C00), const Color(0xFFFFB74D)],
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
                  'Yield Protection',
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
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.1), blurRadius: 10)],
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: Colors.orange.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(Icons.shield, color: Colors.orange),
          ),
          const SizedBox(width: 12),
          const Text(
            'Yield Protection',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
        ]),
        const SizedBox(height: 16),
        TextField(
          controller: _cropController,
          decoration: InputDecoration(
            hintText: 'Crop name',
            filled: true,
            fillColor: Colors.grey.shade50,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(30),
              borderSide: BorderSide.none,
            ),
          ),
        ),
        const SizedBox(height: 16),
        const Text('Select Mode', style: TextStyle(fontWeight: FontWeight.w600)),
        const SizedBox(height: 8),
        Row(children: [
          _buildModeChip('1R', 'Basic'),
          _buildModeChip('2R', 'Detailed'),
          _buildModeChip('3R', 'Full'),
        ]),
        const SizedBox(height: 16),
        SizedBox(
          width: double.infinity,
          child: ElevatedButton(
            onPressed: _isLoading ? null : _handleSubmit,
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.orange,
              padding: const EdgeInsets.symmetric(vertical: 16),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
            ),
            child: _isLoading
                ? const CircularProgressIndicator(color: Colors.white, strokeWidth: 2)
                : const Text(
                    'Get Protection Plan',
                    style: TextStyle(color: Colors.white),
                  ),
          ),
        ),
      ]),
    );
  }

  Widget _buildModeChip(String mode, String label) {
    final isSelected = _selectedMode == mode;
    return GestureDetector(
      onTap: () => setState(() => _selectedMode = mode),
      child: Container(
        margin: const EdgeInsets.only(right: 8),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? Colors.orange : Colors.grey.shade100,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: isSelected ? Colors.white : Colors.black,
            fontWeight: FontWeight.w600,
          ),
        ),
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
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              _result!['yieldPrediction'] ?? '',
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              decoration: BoxDecoration(
                color: Colors.orange.shade50,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                _result!['yieldLevel'] ?? '',
                style: const TextStyle(color: Colors.orange),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        _buildInfoCard('Water Protection', _result!['waterProtection'] ?? '', Icons.water_drop),
        _buildInfoCard('Fertilizer Plan', _result!['fertilizerPlan'] ?? '', Icons.science),
        _buildInfoCard('Pest Control', _result!['pestControl'] ?? '', Icons.bug_report),
        _buildInfoCard('Disease Protection', _result!['diseaseProtection'] ?? '', Icons.medical_services),
        _buildInfoCard('Risks', _result!['risks'] ?? '', Icons.warning),
        _buildInfoCard('Profit Tips', _result!['profitTips'] ?? '', Icons.trending_up),
      ]),
    );
  }

  Widget _buildInfoCard(String title, String value, IconData icon) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.grey.shade50,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            Icon(icon, color: Colors.orange),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(fontSize: 12, color: Colors.grey),
                  ),
                  Text(value, style: const TextStyle(fontWeight: FontWeight.w600)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    _cropController.dispose();
    super.dispose();
  }
}