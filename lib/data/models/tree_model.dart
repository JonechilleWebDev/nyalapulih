class TreeModel {
  final String id;
  final String treeCode;
  final int locationId;
  final int groupId;
  final String? tempGroupId;
  final String groupName;
  final String locationName;
  final String species;
  final double latitude;
  final double longitude;
  final String plantedAt;
  final String currentStatus; // 'sehat', 'butuh_perawatan', 'mati'
  final String verificationStatus; // 'pending', 'approved', 'rejected'
  final String syncStatus; // 'synced', 'local'

  const TreeModel({
    required this.id,
    required this.treeCode,
    required this.locationId,
    required this.groupId,
    this.tempGroupId,
    required this.groupName,
    required this.locationName,
    required this.species,
    required this.latitude,
    required this.longitude,
    required this.plantedAt,
    required this.currentStatus,
    required this.verificationStatus,
    this.syncStatus = 'synced',
  });
  //id tree = id
  factory TreeModel.fromJson(Map<String, dynamic> json) {
    return TreeModel(
      id: (json['id_tree'] ?? json['id'] ?? '').toString(),
      treeCode: (json['tree_code'] ?? '-').toString(),
      locationId: int.tryParse((json['id_p_location'] ?? 1).toString()) ?? 1,
      groupId: int.tryParse((json['id_t_groups'] ?? 0).toString()) ?? 0,
      tempGroupId: (json['temp_group_id'] ?? json['tempGroupId'])?.toString(),
      groupName: (json['group_name'] ?? 'Klaster Reboisasi').toString(),
      locationName: (json['location_name'] ?? 'Lokasi Tanam').toString(),
      species: (json['species'] ?? '-').toString(),
      latitude: double.tryParse((json['latitude'] ?? 0).toString()) ?? 0.0,
      longitude: double.tryParse((json['longitude'] ?? 0).toString()) ?? 0.0,
      plantedAt: (json['planted_at'] ?? '').toString(),
      currentStatus: (json['current_status'] ?? 'sehat').toString(),
      verificationStatus: (json['verification_status'] ?? 'pending').toString(),
      syncStatus: (json['sync_status'] ?? 'synced').toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id_tree': id,
      'tree_code': treeCode,
      'id_p_location': locationId,
      'id_t_groups': groupId,
      if (tempGroupId != null) 'temp_group_id': tempGroupId,
      'group_name': groupName,
      'location_name': locationName,
      'species': species,
      'latitude': latitude,
      'longitude': longitude,
      'planted_at': plantedAt,
      'current_status': currentStatus,
      'verification_status': verificationStatus,
      'sync_status': syncStatus,
    };
  }

  TreeModel copyWith({
    String? currentStatus,
    String? verificationStatus,
    String? syncStatus,
  }) {
    return TreeModel(
      id: id,
      treeCode: treeCode,
      locationId: locationId,
      groupId: groupId,
      tempGroupId: tempGroupId,
      groupName: groupName,
      locationName: locationName,
      species: species,
      latitude: latitude,
      longitude: longitude,
      plantedAt: plantedAt,
      currentStatus: currentStatus ?? this.currentStatus,
      verificationStatus: verificationStatus ?? this.verificationStatus,
      syncStatus: syncStatus ?? this.syncStatus,
    );
  }
}
