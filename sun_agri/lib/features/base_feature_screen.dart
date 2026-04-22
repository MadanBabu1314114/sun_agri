import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/app.dart';

class BaseFeatureScreen extends StatefulWidget {
  final String featureId;
  final String title;
  final String subtitle;
  final Color color;
  final IconData icon;
  final Future<Map<String, dynamic>> Function(String cropName, String language) onSubmit;
  final VoidCallback onBack;
  
  const BaseFeatureScreen({
    super.key,
    required this.featureId,
    required this.title,
    required this.subtitle,
    required this.color,
    required this.icon,
    required this.onSubmit,
    required this.onBack,
  });

  @override
  State<BaseFeatureScreen> createState() => _BaseFeatureScreenState();
}

class _BaseFeatureScreenState extends State<BaseFeatureScreen> {
  final TextEditingController _cropController = TextEditingController();
  bool _isLoading = false;
  Map<String, dynamic>? _result;

  Future<void> _handleSubmit() async {
    if (_cropController.text.isEmpty) return;
    setState(() => _isLoading = true);

    try {
      final appProvider = context.read<AppProvider>();
      final result = await widget.onSubmit(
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
    final colorValue = widget.color;

    return Scaffold(
      body: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [colorValue.withValues(alpha: 0.8), colorValue.withValues(alpha: 0.5)],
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
                  Text(
                    widget.title,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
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
        boxShadow: [
          BoxShadow(color: Colors.black.withValues(alpha: 0.1), blurRadius: 10),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: widget.color.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(widget.icon, color: widget.color),
              ),
              const SizedBox(width: 12),
              Text(widget.title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            ],
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _cropController,
            decoration: InputDecoration(
              hintText: widget.subtitle,
              filled: true,
              fillColor: Colors.grey.shade50,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(30),
                borderSide: BorderSide.none,
              ),
            ),
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: _isLoading ? null : _handleSubmit,
              style: ElevatedButton.styleFrom(
                backgroundColor: widget.color,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(30),
                ),
              ),
              child: _isLoading
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                  )
                : const Text('Analyze', style: TextStyle(color: Colors.white)),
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
        boxShadow: [
          BoxShadow(color: Colors.black.withValues(alpha: 0.1), blurRadius: 10),
        ],
      ),
      child: Text(_result.toString()),
    );
  }

  @override
  void dispose() {
    _cropController.dispose();
    super.dispose();
  }
}