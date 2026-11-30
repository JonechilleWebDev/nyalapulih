// lib/data/models/home_summary_model.dart
import 'recent_activity_model.dart';

class HomeSummaryModel {
  final String activeLocation;
  final int totalTrees;
  final int totalGroups;
  final int healthyCount;
  final int needsCareCount;
  final int deadCount;
  final List<RecentActivityModel> recentActivities;

  const HomeSummaryModel({
    required this.activeLocation,
    required this.totalTrees,
    required this.totalGroups,
    required this.healthyCount,
    required this.needsCareCount,
    required this.deadCount,
    required this.recentActivities,
  });

  double get survivalRate {
    if (totalTrees <= 0) return 0.0;
    return (healthyCount / totalTrees) * 100;
  }

  factory HomeSummaryModel.empty() {
    return const HomeSummaryModel(
      activeLocation: 'Belum ada lokasi aktif',
      totalTrees: 0,
      totalGroups: 0,
      healthyCount: 0,
      needsCareCount: 0,
      deadCount: 0,
      recentActivities: [],
    );
  }

  factory HomeSummaryModel.fromJson(Map<String, dynamic> json) {
    final rawList = json['recent_activities'] as List<dynamic>? ?? [];
    return HomeSummaryModel(
      activeLocation:
          (json['active_location'] ?? 'Zona Reboisasi Pasca-Karhutla')
              .toString(),
      totalTrees: int.tryParse((json['total_trees'] ?? 0).toString()) ?? 0,
      totalGroups: int.tryParse((json['total_groups'] ?? 0).toString()) ?? 0,
      healthyCount: int.tryParse((json['healthy_count'] ?? 0).toString()) ?? 0,
      needsCareCount:
          int.tryParse((json['needs_care_count'] ?? 0).toString()) ?? 0,
      deadCount: int.tryParse((json['dead_count'] ?? 0).toString()) ?? 0,
      recentActivities: rawList
          .map(
            (e) => RecentActivityModel.fromJson(
              Map<String, dynamic>.from(e as Map),
            ),
          )
          .toList(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'active_location': activeLocation,
      'total_trees': totalTrees,
      'total_groups': totalGroups,
      'healthy_count': healthyCount,
      'needs_care_count': needsCareCount,
      'dead_count': deadCount,
      'recent_activities': recentActivities.map((e) => e.toJson()).toList(),
    };
  }
}