import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:namer_app/main.dart';

void main() {
  testWidgets('Next generates another word pair', (tester) async {
    await tester.pumpWidget(const MyApp());
    String pair() =>
        tester.widget<BigCard>(find.byType(BigCard)).pair.asLowerCase;

    final initial = pair();
    for (var attempt = 0; attempt < 3 && pair() == initial; attempt++) {
      await tester.tap(find.text('Next'));
      await tester.pump();
    }
    expect(pair(), isNot(initial));
  });

  testWidgets('Favorites updates when a pair is liked and unliked', (
    tester,
  ) async {
    await tester.pumpWidget(const MyApp());

    await tester.tap(find.text('Favorites'));
    await tester.pumpAndSettle();
    expect(find.text('No favorites yet.'), findsOneWidget);

    await tester.tap(find.text('Home'));
    await tester.pumpAndSettle();
    final pair = tester.widget<BigCard>(find.byType(BigCard)).pair;
    await tester.tap(find.text('Like'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Favorites'));
    await tester.pumpAndSettle();
    expect(find.text('You have 1 favorite:'), findsOneWidget);
    expect(find.text(pair.asLowerCase), findsOneWidget);

    await tester.tap(find.text('Home'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Like'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Favorites'));
    await tester.pumpAndSettle();
    expect(find.text('No favorites yet.'), findsOneWidget);
  });

  testWidgets('Navigation rail adapts to the viewport width', (tester) async {
    await tester.binding.setSurfaceSize(const Size(390, 844));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(const MyApp());

    final rail = find.byType(NavigationRail);
    expect(tester.widget<NavigationRail>(rail).extended, isFalse);
    expect(tester.takeException(), isNull);

    await tester.binding.setSurfaceSize(const Size(600, 844));
    await tester.pumpAndSettle();
    expect(tester.widget<NavigationRail>(rail).extended, isTrue);
  });
}
