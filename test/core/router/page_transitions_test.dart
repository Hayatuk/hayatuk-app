import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('go_router builds Material pages under MaterialApp.router', (
    tester,
  ) async {
    final router = GoRouter(
      routes: [
        GoRoute(path: '/', builder: (_, _) => const Text('home')),
        GoRoute(path: '/next', builder: (_, _) => const Text('next')),
      ],
    );
    await tester.pumpWidget(MaterialApp.router(routerConfig: router));
    router.push('/next');
    await tester.pumpAndSettle();

    final navigator = tester.widget<Navigator>(find.byType(Navigator).first);
    expect(navigator.pages, everyElement(isA<MaterialPage<void>>()));
  });
}
