import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:drdoctor/app/app.dart';
import 'package:drdoctor/features/strategy/data/strategy_models.dart';
import 'package:drdoctor/features/strategy/presentation/strategies_controller.dart';
import 'package:drdoctor/shared/models/paginated_response.dart';

void main() {
  testWidgets('App boots into Dashboard shell with bottom navigation', (
    tester,
  ) async {
    const emptyPage = PaginatedResponse<PlanListItemDto>(
      items: [],
      page: 1,
      pageSize: 5,
      totalCount: 0,
      totalPages: 0,
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          trendingPlansProvider.overrideWith((ref) async => emptyPage),
          latestPlansProvider.overrideWith((ref) async => emptyPage),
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
    expect(find.text('No strategies present yet.'), findsNWidgets(2));
  });
}
