import 'package:flutter/material.dart';
import '../utils/app_colors.dart';

class AlertModel {
  final int id;
  final String title;
  final String message;
  final String category;
  final String severity;
  final String village;
  final String district;
  final String state;
  final String actionLabel;
  final String actionUrl;
  final DateTime createdAt;
  final DateTime? expiresAt;
  final double? latitude;
  final double? longitude;

  AlertModel({
    required this.id,
    required this.title,
    required this.message,
    required this.category,
    required this.severity,
    required this.village,
    required this.district,
    required this.state,
    required this.actionLabel,
    required this.actionUrl,
    required this.createdAt,
    this.expiresAt,
    this.latitude,
    this.longitude,
  });

  factory AlertModel.fromJson(Map<String, dynamic> json) {
    return AlertModel(
      id: json['id'],
      title: json['title'] ?? '',
      message: json['message'] ?? '',
      category: json['category'] ?? 'community',
      severity: json['severity'] ?? 'green',
      village: json['village'] ?? '',
      district: json['district'] ?? '',
      state: json['state'] ?? '',
      actionLabel: json['action_label'] ?? '',
      actionUrl: json['action_url'] ?? '',
      createdAt: DateTime.parse(json['created_at']),
      expiresAt: json['expires_at'] != null
          ? DateTime.tryParse(json['expires_at'])
          : null,
      latitude: json['latitude'] != null
          ? (json['latitude'] as num).toDouble()
          : null,
      longitude: json['longitude'] != null
          ? (json['longitude'] as num).toDouble()
          : null,
    );
  }

  // ── Category metadata ────────────────────────────────────────────────
  static const Map<String, Map<String, dynamic>> categoryMeta = {
    'weather': {
      'icon': Icons.water_drop_outlined,
      'label': 'Weather',
      'iconBg': AppColors.weatherIconBg,
      'iconFg': AppColors.weatherIconFg,
    },
    'pest': {
      'icon': Icons.bug_report_outlined,
      'label': 'Pest',
      'iconBg': AppColors.pestIconBg,
      'iconFg': AppColors.pestIconFg,
    },
    'water': {
      'icon': Icons.water_outlined,
      'label': 'Water',
      'iconBg': AppColors.waterIconBg,
      'iconFg': AppColors.waterIconFg,
    },
    'market': {
      'icon': Icons.trending_up,
      'label': 'Market',
      'iconBg': AppColors.marketIconBg,
      'iconFg': AppColors.marketIconFg,
    },
    'scheme': {
      'icon': Icons.account_balance_outlined,
      'label': 'Scheme',
      'iconBg': AppColors.schemeIconBg,
      'iconFg': AppColors.schemeIconFg,
    },
    'community': {
      'icon': Icons.people_outline,
      'label': 'Community',
      'iconBg': AppColors.communityIconBg,
      'iconFg': AppColors.communityIconFg,
    },
    'emergency': {
      'icon': Icons.warning_amber_rounded,
      'label': 'Emergency',
      'iconBg': AppColors.emergencyIconBg,
      'iconFg': AppColors.emergencyIconFg,
    },
  };

  Map<String, dynamic> get meta =>
      categoryMeta[category] ?? categoryMeta['community']!;

  // Severity
  String get severityLabel {
    switch (severity) {
      case 'red':
        return 'CRITICAL';
      case 'yellow':
        return 'WARNING';
      default:
        return 'ADVISORY';
    }
  }

  Color get severityColor {
    switch (severity) {
      case 'red':
        return AppColors.severityRed;
      case 'yellow':
        return AppColors.severityYellow;
      default:
        return AppColors.severityGreen;
    }
  }

  // Time ago
  String get timeAgo {
    final diff = DateTime.now().difference(createdAt.toLocal());
    if (diff.inMinutes < 1) return 'Just now';
    if (diff.inMinutes < 60) return '${diff.inMinutes} min ago';
    if (diff.inHours < 24) return '${diff.inHours} hr ago';
    if (diff.inDays == 1) return 'Yesterday';
    return '${diff.inDays} days ago';
  }

  bool get isToday {
    final now = DateTime.now();
    final local = createdAt.toLocal();
    return now.year == local.year &&
        now.month == local.month &&
        now.day == local.day;
  }
}

class WeatherInfo {
  final String condition;
  final double temperatureC;
  final int humidityPct;
  final double windKmh;
  final String severity;
  final String city;
  final String iconCode;

  WeatherInfo({
    required this.condition,
    required this.temperatureC,
    required this.humidityPct,
    required this.windKmh,
    required this.severity,
    required this.city,
    required this.iconCode,
  });

  factory WeatherInfo.fromJson(Map<String, dynamic> json) {
    return WeatherInfo(
      condition: json['condition'] ?? 'Clear',
      temperatureC: (json['temperature_c'] ?? 0).toDouble(),
      humidityPct: json['humidity_pct'] ?? 0,
      windKmh: (json['wind_kmh'] ?? 0).toDouble(),
      severity: json['severity'] ?? 'green',
      city: json['city'] ?? '',
      iconCode: json['icon_code'] ?? '01d',
    );
  }
}
