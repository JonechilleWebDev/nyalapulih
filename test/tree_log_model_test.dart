import 'package:flutter_test/flutter_test.dart';
import 'package:nyalapulih/data/models/tree_log_model.dart';

void main() {
  test('reads the tree log ID and photo path returned by the PHP API', () {
    final log = TreeLogModel.fromJson({
      'id_t_logs': 27,
      'health_status': 'sehat',
      'captured_lat': '-6.2',
      'captured_lng': '106.8',
      'captured_at': '2026-12-01 08:30:00',
      'photo_path': 'uploads/tree-photos/abc123.jpg',
      'verification_status': 'pending',
    });

    expect(log.id, '27');
    expect(log.photoPath, 'uploads/tree-photos/abc123.jpg');
    expect(log.healthStatus, 'sehat');
  });
}
