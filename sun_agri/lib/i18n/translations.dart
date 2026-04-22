class Translations {
  static const Map<String, dynamic> en = {
    'title': 'Smart Agri AI',
    'subtitle': 'Your Intelligent Farming Assistant',
    'common': {
      'launch': 'Launch Tool',
      'activeModule': 'Active Module',
      'activeSession': 'Active Session',
      'aboutTool': 'About this Tool',
      'keyBenefits': 'Key Benefits',
      'interactiveTool': 'Interactive Tool',
      'startAnalysis': 'Start Analysis',
      'searchPlaceholder': 'Search features...',
      'home': 'Home',
      'tools': 'Tools',
      'alerts': 'Alerts',
      'profile': 'Profile',
      'workingProcess': 'Working Process',
      'analyze': 'Analyze',
      'back': 'Back'
    },
    'sidebar': {
      'timetable': 'Crop Timetable',
      'irrigation': 'Smart Irrigation',
      'yieldYield': 'Yield Prediction',
      'protection': 'Yield Protection',
      'nutrient': 'Nutrition Analyzer',
      'pest': 'Pest Detection',
      'disease': 'Plant Disease Detection',
      'fertilizer': 'Fertilizer Guide',
      'market': 'Market Prices',
      'advisor': 'Crop Advisor',
      'planner': 'Smart Farm Planner',
      'guide': 'Farming Guide',
      'wellness': 'Farming Health Hub',
    },
    'languages': {
      'en': 'English',
      'te': 'Telugu',
      'hi': 'Hindi'
    },
  };

  static const Map<String, dynamic> te = {
    'title': 'Smart Agri AI',
    'subtitle': 'Smart Farming Assistant',
    'common': {
      'launch': 'Launch Tool',
      'activeModule': 'Active Module',
      'activeSession': 'Active Session',
      'aboutTool': 'About Tool',
      'keyBenefits': 'Key Benefits',
      'interactiveTool': 'Interactive Tool',
      'startAnalysis': 'Start Analysis',
      'searchPlaceholder': 'Search features...',
      'home': 'Home',
      'tools': 'Tools',
      'alerts': 'Alerts',
      'profile': 'Profile',
      'workingProcess': 'Working Process',
      'analyze': 'Analyze',
      'back': 'Back'
    },
    'sidebar': {
      'timetable': 'Crop Timetable',
      'irrigation': 'Smart Irrigation',
      'yield': 'Yield Prediction',
      'protection': 'Yield Protection',
      'nutrient': 'Nutrition Analyzer',
      'pest': 'Pest Detection',
      'disease': 'Plant Disease',
      'fertilizer': 'Fertilizer',
      'market': 'Market',
      'advisor': 'Crop Advisor',
      'planner': 'Planner',
      'guide': 'Guide',
      'wellness': 'Health',
    },
    'languages': {
      'en': 'English',
      'te': 'Telugu',
      'hi': 'Hindi'
    },
  };

  static const Map<String, dynamic> hi = {
    'title': 'Smart Agri AI',
    'subtitle': 'Smart Farming Assistant',
    'common': {
      'launch': 'Launch Tool',
      'activeModule': 'Active Module',
      'activeSession': 'Active Session',
      'aboutTool': 'About Tool',
      'keyBenefits': 'Key Benefits',
      'interactiveTool': 'Interactive Tool',
      'startAnalysis': 'Start Analysis',
      'searchPlaceholder': 'Search features...',
      'home': 'Home',
      'tools': 'Tools',
      'alerts': 'Alerts',
      'profile': 'Profile',
      'workingProcess': 'Working Process',
      'analyze': 'Analyze',
      'back': 'Back'
    },
    'sidebar': {
      'timetable': 'Timetable',
      'irrigation': 'Irrigation',
      'yield': 'Yield',
      'protection': 'Protection',
      'nutrient': 'Nutrient',
      'pest': 'Pest',
      'disease': 'Disease',
      'fertilizer': 'Fertilizer',
      'market': 'Market',
      'advisor': 'Advisor',
      'planner': 'Planner',
      'guide': 'Guide',
      'wellness': 'Health',
    },
    'languages': {
      'en': 'English',
      'te': 'Telugu',
      'hi': 'Hindi'
    },
  };

  static Map<String, dynamic> getTranslations(String lang) {
    switch (lang) {
      case 'te':
        return te;
      case 'hi':
        return hi;
      default:
        return en;
    }
  }
}

class AppTranslations {
  static const List<String> supportedLanguages = ['en', 'te', 'hi'];
  
  static String getLanguageName(String code) {
    switch (code) {
      case 'te':
        return 'Telugu';
      case 'hi':
        return 'Hindi';
      default:
        return 'English';
    }
  }
}