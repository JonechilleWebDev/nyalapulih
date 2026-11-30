// lib/data/models/recent_activity_model.dart
class RecentActivityModel {
  final String id;
  final String treeCode;
  final String species;
  final String groupName;
  final String healthStatus; // 'sehat', 'butuh_perawatan', 'mati'
  final String verificationStatus; // 'pending', 'approved'
  final String syncStatus; // 'local', 'synced'
  final String recordedAt;

  const RecentActivityModel({
    required this.id,
    required this.treeCode,
    required this.species,
    required this.groupName,
    required this.healthStatus,
    required this.verificationStatus,
    required this.syncStatus,
    required this.recordedAt,
  });

  factory RecentActivityModel.fromJson(Map<String, dynamic> json) {
    return RecentActivityModel(
      id: (json['id'] ?? '').toString(),
      treeCode: (json['tree_code'] ?? '-').toString(),
      species: (json['species'] ?? 'Jenis belum diisi').toString(),
      groupName: (json['group_name'] ?? 'Tanpa Grup').toString(),
      healthStatus: (json['health_status'] ?? 'sehat').toString(),
      verificationStatus: (json['verification_status'] ?? 'pending').toString(),
      syncStatus: (json['sync_status'] ?? 'synced').toString(),
      recordedAt: (json['recorded_at'] ?? '').toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'tree_code': treeCode,
      'species': species,
      'group_name': groupName,
      'health_status': healthStatus,
      'verification_status': verificationStatus,
      'sync_status': syncStatus,
      'recorded_at': recordedAt,
    };
  }

  RecentActivityModel copyWith({
    String? syncStatus,
    String? verificationStatus,
  }) {
    return RecentActivityModel(
      id: id,
      treeCode: treeCode,
      species: species,
      groupName: groupName,
      healthStatus: healthStatus,
      verificationStatus: verificationStatus ?? this.verificationStatus,
      syncStatus: syncStatus ?? this.syncStatus,
      recordedAt: recordedAt,
    );
  }
}