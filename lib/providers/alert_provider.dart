import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/alert_model.dart';
import '../services/api_service.dart';

class AlertProvider with ChangeNotifier {
  final _api = ApiService();

  List<AlertModel> _alerts = [];
  WeatherInfo? weather;
  bool isLoading = false;
  String? error;

  String selectedCategory = '';   // '' = All
  String searchQuery = '';

  Set<String> subscribedCategories = {
    'weather', 'pest', 'water', 'market',
    'scheme', 'community', 'emergency',
  };

  // ── Preferences ──────────────────────────────────────────────────────

  Future<void> loadPreferences() async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getStringList('subscribed_categories');
    if (saved != null) subscribedCategories = saved.toSet();
    notifyListeners();
  }

  Future<void> _savePreferences() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(
        'subscribed_categories', subscribedCategories.toList());
  }

  void toggleCategory(String cat) {
    if (subscribedCategories.contains(cat)) {
      subscribedCategories.remove(cat);
    } else {
      subscribedCategories.add(cat);
    }
    _savePreferences();
    notifyListeners();
  }

  // ── UI filters ────────────────────────────────────────────────────────

  void setSelectedCategory(String cat) {
    selectedCategory = cat;
    notifyListeners();
  }

  void setSearchQuery(String q) {
    searchQuery = q;
    notifyListeners();
  }

  List<AlertModel> get filteredAlerts {
    var list = List<AlertModel>.from(_alerts);
    if (selectedCategory.isNotEmpty) {
      list = list.where((a) => a.category == selectedCategory).toList();
    }
    if (searchQuery.isNotEmpty) {
      final q = searchQuery.toLowerCase();
      list = list
          .where((a) =>
              a.title.toLowerCase().contains(q) ||
              a.message.toLowerCase().contains(q) ||
              a.village.toLowerCase().contains(q) ||
              a.district.toLowerCase().contains(q))
          .toList();
    }

    // Critical → Warning → Advisory
    const severityOrder = {'red': 0, 'yellow': 1, 'green': 2};
    list.sort((a, b) =>
        (severityOrder[a.severity] ?? 2)
            .compareTo(severityOrder[b.severity] ?? 2));

    return list;
  }

  // ── Data fetching ─────────────────────────────────────────────────────

  Future<void> fetchAlerts({
    double? lat,
    double? lon,
    String? district,
  }) async {
    isLoading = true;
    error = null;
    notifyListeners();

    try {
      _alerts = await _api.fetchAlerts(
        lat: lat,
        lon: lon,
        categories: subscribedCategories.toList(),
        district: district,
      );
    } catch (e) {
      error = e.toString();
    }

    isLoading = false;
    notifyListeners();
  }

  Future<void> fetchWeather(double lat, double lon) async {
    try {
      weather = await _api.fetchWeather(lat, lon);
      notifyListeners();
    } catch (_) {}
  }

  // ── Computed ──────────────────────────────────────────────────────────

  int get totalAlerts => _alerts.length;
  int get criticalCount => _alerts.where((a) => a.severity == 'red').length;
}
