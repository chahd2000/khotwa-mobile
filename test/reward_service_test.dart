import 'package:flutter_test/flutter_test.dart';
import 'package:khotwa_tn/data/key_value_store.dart';
import 'package:khotwa_tn/data/local_database.dart';
import 'package:khotwa_tn/models/academic_profile.dart';
import 'package:khotwa_tn/models/auth_models.dart';
import 'package:khotwa_tn/services/reward_service.dart';

void main() {
  group('niveaux', () {
    test('le bon badge selon les points', () {
      expect(RewardService.levelFor(0).key, 'starter');
      expect(RewardService.levelFor(49).key, 'starter');
      expect(RewardService.levelFor(50).key, 'curious');
      expect(RewardService.levelFor(120).key, 'explorer');
      expect(RewardService.levelFor(999).key, 'champion');
    });

    test('avancement vers le niveau suivant', () {
      expect(RewardService.nextLevel(20)!.key, 'curious');
      expect(RewardService.progressToNext(25), closeTo(0.5, 0.001)); // 25 sur 0 → 50
      expect(RewardService.nextLevel(300), isNull);
      expect(RewardService.progressToNext(300), 1);
    });
  });

  test('une récompense ne rapporte des points qu\'une seule fois', () async {
    final db = LocalDatabase(MemoryStore());
    final s = Student(
      id: '1',
      fullName: 'Takwa',
      email: 't@example.tn',
      passwordHash: 'x',
      passwordSalt: 'y',
      profile: LicenceProfile(field: '', year: 3, updatedAt: DateTime(2026)),
      createdAt: DateTime(2026),
    );
    await db.saveStudent(s);
    final r = RewardService(db: db);
    expect(await r.award(s, 'riasec', RewardService.riasecPoints), isTrue);
    expect(await r.award(s, 'riasec', RewardService.riasecPoints), isFalse);
    expect(s.points, RewardService.riasecPoints);
    expect(await r.earned(s), {'riasec'});
  });
}
