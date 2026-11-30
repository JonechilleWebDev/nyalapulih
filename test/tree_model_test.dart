import 'package:flutter_test/flutter_test.dart';
import 'package:nyalapulih/data/models/tree_model.dart';

void main() {
  test('preserves temporary group ID on offline trees', () {
    final tree = TreeModel.fromJson({
      'id_tree': 'tmp_tree_1',
      'tree_code': 'OFFLINE-1',
      'id_t_groups': 0,
      'temp_group_id': 'tmp_grp_1',
      'group_name': 'Kelompok Lokal',
      'species': 'Mahoni',
      'sync_status': 'local',
    });

    expect(tree.tempGroupId, 'tmp_grp_1');
    expect(tree.groupName, 'Kelompok Lokal');
    expect(tree.toJson()['temp_group_id'], 'tmp_grp_1');
  });
}
