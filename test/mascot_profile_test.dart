import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smartsteps/models/child_profile.dart';
import 'package:smartsteps/models/mascot_profile.dart';
import 'package:smartsteps/screens/profile/mascot_card.dart';
import 'package:smartsteps/widgets/dressed_mascot.dart';

void main() {
  test('Old profiles only show known, owned items', () {
    for (final data in [
      <String, dynamic>{},
      {'equipped': 'bow'},
      {
        'equipped': 'unknown',
        'accessories': ['unknown'],
      },
    ]) {
      expect(ChildProfile.fromJson(data).mascot.wearing, isEmpty);
    }
    final profile = ChildProfile.fromJson({
      'equipped': 'crown',
      'accessories': ['crown', 'crown'],
    });
    expect(profile.mascot.owned, {'crown'});
    expect(profile.mascot.wearing, 'crown');
  });

  testWidgets(
    'Preview is local until confirmed, removing and reusing are free',
    (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(320, 630);
      addTearDown(tester.view.reset);
      var child = ChildProfile.fromJson({
        'skillProgress': [
          {'situationId': 101, 'points': 2, 'completedCount': 2},
        ],
      });
      final wardrobe = ValueNotifier<MascotProfile>(child.mascot);
      addTearDown(wardrobe.dispose);
      await tester.pumpWidget(
        MascotScope(
          notifier: wardrobe,
          child: MaterialApp(
            home: Scaffold(
              body: Builder(
                builder: (context) {
                  final wearing = MascotScope.wearing(context);
                  return Column(
                    children: [
                      Text('active=$wearing'),
                      MascotCard(
                        profile: child,
                        onEquip: (key) {
                          child = child.equip(key);
                          wardrobe.value = child.mascot;
                        },
                      ),
                    ],
                  );
                },
              ),
            ),
          ),
        ),
      );
      Future<void> tap(String label) async {
        await tester.tap(find.text(label));
        await tester.pump(const Duration(milliseconds: 450));
        await tester.pump();
      }

      await tap('Vương miện');
      expect(find.text('Cần thêm 20 xu'), findsOneWidget);
      await tap('Mũ xanh');
      expect(find.text('active='), findsOneWidget);
      expect(child.coins, 40);
      await tap('Đổi 40 xu và đeo');
      expect(find.text('active=cap'), findsOneWidget);
      expect(child.coins, 0);
      await tap('Tháo phụ kiện');
      expect(find.text('active='), findsOneWidget);
      await tap('Mũ xanh');
      await tap('Đeo cho Miu');
      expect(ChildProfile.fromJson(child.toJson()).mascot.wearing, 'cap');
      expect(child.coins, 0);
      await tester.pumpWidget(const SizedBox());
    },
  );
}
