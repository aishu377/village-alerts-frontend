import 'package:flutter/foundation.dart';
import 'package:geolocator/geolocator.dart';
import 'package:geocoding/geocoding.dart';
import 'package:shared_preferences/shared_preferences.dart';

class LocationProvider with ChangeNotifier {
  double? latitude;
  double? longitude;
  String village = '';
  String district = '';
  String state = '';
  bool isLoading = false;
  String? error;

  Future<void> loadSavedLocation() async {
    final prefs = await SharedPreferences.getInstance();
    village = prefs.getString('village') ?? '';
    district = prefs.getString('district') ?? '';
    state = prefs.getString('state') ?? '';
    latitude = prefs.getDouble('lat');
    longitude = prefs.getDouble('lon');
    if (village.isEmpty && district.isEmpty) {
      village = 'Vijayapura';
      district = 'Bengaluru Rural';
      state = 'Karnataka';
    }
    notifyListeners();
  }

  Future<void> detectLocation() async {
    isLoading = true;
    error = null;
    notifyListeners();

    if (kIsWeb) {
      village = 'Vijayapura';
      district = 'Bengaluru Rural';
      state = 'Karnataka';
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('village', village);
      await prefs.setString('district', district);
      await prefs.setString('state', state);
      isLoading = false;
      notifyListeners();
      return;
    }

    try {
      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      if (permission == LocationPermission.deniedForever) {
        error = 'Location permission permanently denied.';
        isLoading = false;
        notifyListeners();
        return;
      }

      final position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.medium,
      );
      latitude = position.latitude;
      longitude = position.longitude;

      final placemarks = await placemarkFromCoordinates(
          position.latitude, position.longitude);
      if (placemarks.isNotEmpty) {
        final p = placemarks.first;
        village = p.subLocality ?? p.locality ?? p.name ?? '';
        district = p.subAdministrativeArea ?? '';
        state = p.administrativeArea ?? '';
      }

      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('village', village);
      await prefs.setString('district', district);
      await prefs.setString('state', state);
      await prefs.setDouble('lat', latitude!);
      await prefs.setDouble('lon', longitude!);
    } catch (e) {
      // fallback if GPS fails on mobile too
      village = 'Vijayapura';
      district = 'Bengaluru Rural';
      state = 'Karnataka';
    }

    isLoading = false;
    notifyListeners();
  }

  Future<void> setManualLocation(String v, String d, String s) async {
    village = v;
    district = d;
    state = s;
    latitude = null;
    longitude = null;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('village', village);
    await prefs.setString('district', district);
    await prefs.setString('state', state);
    await prefs.remove('lat');
    await prefs.remove('lon');
    notifyListeners();
  }

  bool get hasLocation =>
      (latitude != null && longitude != null) || district.isNotEmpty;

  /// e.g. "Vijayapura · Bengaluru Rural"
  String get locationLine {
    final parts = <String>[];
    if (village.isNotEmpty) parts.add(village);
    if (district.isNotEmpty) parts.add(district);
    return parts.join(' · ');
  }
}
