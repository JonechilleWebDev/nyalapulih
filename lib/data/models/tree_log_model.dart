class TreeLogModel {
  final String id;
  final String healthStatus;
  final int? heightCm;
  final String notes;
  final double latitude;
  final double longitude;
  final String recordedAt;
  final String photoUrl;
  final String photoPath;
  final String verificationStatus;
  final String syncStatus;

  const TreeLogModel({
    required this.id,
    required this.healthStatus,
    required this.heightCm,
    required this.notes,
    required this.latitude,
    required this.longitude,
    required this.recordedAt,
    required this.photoUrl,
    required this.photoPath,
    required this.verificationStatus,
    this.syncStatus = 'synced',
  });

  factory TreeLogModel.fromJson(Map<String, dynamic> json) {
    return TreeLogModel(
      id: (json['id_t_logs'] ?? json['id_tree_log'] ?? json['id'] ?? '')
          .toString(),
      healthStatus: (json['health_status'] ?? json['current_status'] ?? 'sehat')
          .toString(),
      heightCm: int.tryParse((json['height_cm'] ?? '').toString()),
      notes: (json['notes'] ?? '').toString(),
      latitude:
          double.tryParse(
            (json['captured_lat'] ?? json['latitude'] ?? 0).toString(),
          ) ??
          0,
      longitude:
          double.tryParse(
            (json['captured_lng'] ?? json['longitude'] ?? 0).toString(),
          ) ??
          0,
      recordedAt: (json['captured_at'] ?? json['recorded_at'] ?? '').toString(),
      photoUrl: (json['photo_url'] ?? json['image_url'] ?? json['photo'] ?? '')
          .toString(),
      photoPath: (json['photo_path'] ?? '').toString(),
      verificationStatus: (json['verification_status'] ?? 'pending').toString(),
      syncStatus: (json['sync_status'] ?? 'synced').toString(),
    );
  }
}
