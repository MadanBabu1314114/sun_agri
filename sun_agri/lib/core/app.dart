import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/gemini_service.dart';
import '../i18n/translations.dart';
import 'utils.dart';

class AppProvider extends ChangeNotifier {
  String _language = 'en';
  late GeminiService _geminiService;
  bool _isInitialized = false;
  
  String get language => _language;
  GeminiService get geminiService => _geminiService;
  bool get isInitialized => _isInitialized;
  Map<String, dynamic> get translations => Translations.getTranslations(_language);
  
  void init(String apiKey) {
    _geminiService = GeminiService(apiKey);
    _isInitialized = true;
    notifyListeners();
  }
  
  void setLanguage(String lang) {
    _language = lang;
    notifyListeners();
  }
}

class MainApp extends StatelessWidget {
  const MainApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => AppProvider()..init(const String.fromEnvironment('GEMINI_API_KEY', defaultValue: '')),
      child: const AppShell(),
    );
  }
}

class AppShell extends StatefulWidget {
  const AppShell({super.key});

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  int _currentIndex = 0;
  String? _activeFeature;

  final List<Feature> _features = [
    Feature(
      id: 'timetable',
      name: 'Daily Timetable',
      description: 'Crop schedule from sowing to harvest',
      icon: Icons.schedule,
      color: AppColors.blue,
      page: (ctx) => const SizedBox(),
    ),
    Feature(
      id: 'irrigation',
      name: 'Irrigation',
      description: 'Smart water scheduling',
      icon: Icons.water_drop,
      color: AppColors.cyan,
      page: (ctx) => const SizedBox(),
    ),
    Feature(
      id: 'yield_protection',
      name: 'Yield Protection',
      description: 'Yield prediction with protection plans',
      icon: Icons.shield,
      color: AppColors.orange,
      page: (ctx) => const SizedBox(),
    ),
    Feature(
      id: 'nutrient_analyzer',
      name: 'Nutrient Analyzer',
      description: 'Nutrient deficiency analysis',
      icon: Icons.science,
      color: AppColors.indigo,
      page: (ctx) => const SizedBox(),
    ),
    Feature(
      id: 'pest_detection',
      name: 'Pest Detection',
      description: 'Identify pests from images',
      icon: Icons.bug_report,
      color: AppColors.red,
      page: (ctx) => const SizedBox(),
    ),
    Feature(
      id: 'disease_detection',
      name: 'Disease Detection',
      description: 'Plant disease detection',
      icon: Icons.medical_services,
      color: AppColors.rose,
      page: (ctx) => const SizedBox(),
    ),
    Feature(
      id: 'fertilizer',
      name: 'Fertilizer',
      description: 'Fertilizer dosage calculator',
      icon: Icons.calculate,
      color: AppColors.amber,
      page: (ctx) => const SizedBox(),
    ),
    Feature(
      id: 'market_price',
      name: 'Market Price',
      description: 'Real-time prices and forecasts',
      icon: Icons.trending_up,
      color: AppColors.yellow,
      page: (ctx) => const SizedBox(),
    ),
    Feature(
      id: 'crop_recommendation',
      name: 'Crop Advisor',
      description: 'Land-use advisor',
      icon: Icons.eco,
      color: AppColors.lime,
      page: (ctx) => const SizedBox(),
    ),
    Feature(
      id: 'smart_planner',
      name: 'Smart Planner',
      description: 'Resource and budget planning',
      icon: Icons.pie_chart,
      color: AppColors.violet,
      page: (ctx) => const SizedBox(),
    ),
    Feature(
      id: 'farming_guidance',
      name: 'Farming Guide',
      description: 'Step-by-step guides',
      icon: Icons.menu_book,
      color: AppColors.teal,
      page: (ctx) => const SizedBox(),
    ),
    Feature(
      id: 'farmer_wellness',
      name: 'Farmer Wellness',
      description: 'Health and safety hub',
      icon: Icons.favorite,
      color: AppColors.pink,
      page: (ctx) => const SizedBox(),
    ),
  ];

  void _openFeature(String featureId) {
    setState(() => _activeFeature = featureId);
  }

  @override
  Widget build(BuildContext context) {
    final appProvider = context.watch<AppProvider>();
    
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [Colors.green.shade700, Colors.green.shade400],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: SafeArea(
          bottom: false,
          child: Column(
            children: [
              _buildHeader(appProvider),
              Expanded(
                child: _activeFeature != null 
                  ? _buildFeatureView(appProvider)
                  : _buildFeatureGrid(appProvider),
              ),
              _buildBottomNav(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(AppProvider appProvider) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                appProvider.translations['title'] ?? 'Smart Agri AI',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(
                appProvider.translations['subtitle'] ?? 'Your Farming Assistant',
                style: const TextStyle(color: Colors.white70, fontSize: 14),
              ),
            ],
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
    );
  }

  Widget _buildFeatureGrid(AppProvider appProvider) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: GridView.builder(
        padding: const EdgeInsets.only(bottom: 80),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 3,
          crossAxisSpacing: 12,
          mainAxisSpacing: 12,
          childAspectRatio: 0.85,
        ),
        itemCount: _features.length,
        itemBuilder: (context, index) {
          final feature = _features[index];
          return FeatureCard(
            feature: feature,
            onTap: () => _openFeature(feature.id),
          );
        },
      ),
    );
  }

  Widget _buildFeatureView(AppProvider appProvider) {
    return Center(
      child: Container(
        margin: const EdgeInsets.all(16),
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Feature: $_activeFeature'),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: () => setState(() => _activeFeature = null),
              child: Text(appProvider.translations['common']?['back'] ?? 'Back'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBottomNav() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _buildNavItem(0, Icons.home, 'Home'),
          _buildNavItem(1, Icons.apps, 'Tools'),
          _buildNavItem(2, Icons.notifications, 'Alerts'),
          _buildNavItem(3, Icons.person, 'Profile'),
        ],
      ),
    );
  }

  Widget _buildNavItem(int index, IconData icon, String label) {
    final isActive = _currentIndex == index;
    return GestureDetector(
      onTap: () => setState(() => _currentIndex = index),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: isActive 
          ? BoxDecoration(color: Colors.white24, borderRadius: BorderRadius.circular(20))
          : null,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: Colors.white, size: 24),
            Text(label, style: const TextStyle(color: Colors.white, fontSize: 12)),
          ],
        ),
      ),
    );
  }
}