import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../core/app.dart';

class MarketPriceScreen extends StatefulWidget {
  final VoidCallback onBack;
  const MarketPriceScreen({super.key, required this.onBack});

  @override
  State<MarketPriceScreen> createState() => _MarketPriceScreenState();
}

class _MarketPriceScreenState extends State<MarketPriceScreen> {
  final TextEditingController _cropController = TextEditingController();
  final TextEditingController _regionController = TextEditingController();
  final TextEditingController _quantityController = TextEditingController(text: '100');
  bool _isLoading = false;
  Map<String, dynamic>? _result;

  Future<void> _handleSubmit() async {
    if (_cropController.text.isEmpty) return;
    setState(() => _isLoading = true);
    try {
      final appProvider = context.read<AppProvider>();
      final result = await appProvider.geminiService.getMarketPriceAdvice(
        _cropController.text,
        _regionController.text,
        _quantityController.text,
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
                const Text('Market Prices', style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold)),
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
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20), boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.1), blurRadius: 10)]),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(color: Colors.amber.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(12)),
            child: const Icon(Icons.trending_up, color: Colors.amber),
          ),
          const SizedBox(width: 12),
          const Text('Market Prices', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        ]),
        const SizedBox(height: 16),
        TextField(controller: _cropController, decoration: InputDecoration(hintText: 'Crop type', filled: true, fillColor: Colors.grey.shade50, border: OutlineInputBorder(borderRadius: BorderRadius.circular(30), borderSide: BorderSide.none))),
        const SizedBox(height: 12),
        TextField(controller: _regionController, decoration: InputDecoration(hintText: 'Region', filled: true, fillColor: Colors.grey.shade50, border: OutlineInputBorder(borderRadius: BorderRadius.circular(30), borderSide: BorderSide.none))),
        const SizedBox(height: 12),
        TextField(controller: _quantityController, decoration: InputDecoration(hintText: 'Quantity (kg)', filled: true, fillColor: Colors.grey.shade50, border: OutlineInputBorder(borderRadius: BorderRadius.circular(30), borderSide: BorderSide.none)), keyboardType: TextInputType.number),
        const SizedBox(height: 16),
        SizedBox(
          width: double.infinity,
          child: ElevatedButton(
            onPressed: _isLoading ? null : _handleSubmit,
            style: ElevatedButton.styleFrom(backgroundColor: Colors.amber, padding: const EdgeInsets.symmetric(vertical: 16), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30))),
            child: _isLoading ? const CircularProgressIndicator(color: Colors.white, strokeWidth: 2) : const Text('Get Prices', style: TextStyle(color: Colors.white)),
          ),
        ),
      ]),
    );
  }

  Widget _buildResultSection() {
    final forecast = _result!['forecastData'] as List? ?? [];
    final nearbyMarkets = _result!['nearbyMarkets'] as List? ?? [];

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20), boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.1), blurRadius: 10)]),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('Current Price: ${_result!['currentPricePerKg']}', style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
        Text('Total Value: ${_result!['totalValue']}', style: const TextStyle(color: Colors.grey)),
        const SizedBox(height: 16),
        const Text('6-Month Forecast', style: TextStyle(fontWeight: FontWeight.bold)),
        if (forecast.isNotEmpty)
          SizedBox(
            height: 200,
            child: LineChart(
              LineChartData(
                gridData: const FlGridData(show: false),
                titlesData: const FlTitlesData(show: false),
                borderData: FlBorderData(show: false),
                lineBarsData: [
                  LineChartBarData(
                    spots: forecast.asMap().entries.map((e) => FlSpot(e.key.toDouble(), (e.value['price'] as num).toDouble())).toList(),
                    isCurved: true,
                    color: Colors.amber,
                    barWidth: 3,
                  ),
                ],
              ),
            ),
          ),
        const SizedBox(height: 16),
        Text('Best Time to Sell: ${_result!['bestTimeToSell']}', style: const TextStyle(fontWeight: FontWeight.w600)),
        const SizedBox(height: 16),
        const Text('Nearby Markets', style: TextStyle(fontWeight: FontWeight.bold)),
        ...nearbyMarkets.map((m) => Container(
          margin: const EdgeInsets.only(bottom: 8),
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(color: Colors.grey.shade50, borderRadius: BorderRadius.circular(12)),
          child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
            Text(m['name'] ?? ''),
            Text(m['currentPrice'] ?? ''),
            Text(m['distance'] ?? '', style: const TextStyle(color: Colors.grey)),
          ]),
        )),
        const SizedBox(height: 16),
        Text(_result!['marketAnalysis'] ?? ''),
      ]),
    );
  }

  @override
  void dispose() {
    _cropController.dispose();
    _regionController.dispose();
    _quantityController.dispose();
    super.dispose();
  }
}