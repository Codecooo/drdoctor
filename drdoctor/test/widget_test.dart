import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:drdoctor/app/app.dart';
import 'package:drdoctor/features/tags/data/tag_dto.dart';
import 'package:drdoctor/features/tags/data/tag_repository.dart';

void main() {
  testWidgets('App boots into Dashboard shell with bottom navigation', (
    tester,
  ) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          tagsProvider.overrideWith(
            (ref) async => const [
              TagDto(
                id: '1',
                name: 'Low Rarity',
                slug: 'low-rarity',
                displayOrder: 1,
              ),
            ],
          ),
        ],
        child: const DrDoctorApp(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Dashboard'), findsOneWidget);
    expect(find.text('Home'), findsOneWidget);
    expect(find.text('Planner'), findsOneWidget);
    expect(find.text('Search'), findsOneWidget);
    expect(find.text('Strategies'), findsOneWidget);
    expect(find.text('Profile'), findsOneWidget);
    expect(find.text('Low Rarity'), findsOneWidget);
  });
}
