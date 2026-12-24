import 'package:flutter_test/flutter_test.dart';
import 'package:hayatuk/l10n/generated/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  Future<BuildContext> pumpIn(WidgetTester tester, String code) async {
    late BuildContext captured;
    await tester.pumpWidget(
      MaterialApp(
        locale: Locale(code),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Builder(
          builder: (context) {
            captured = context;
            return const SizedBox();
          },
        ),
      ),
    );
    return captured;
  }

  for (final code in ['en', 'fr', 'ar']) {
    testWidgets('$code resolves app and Material strings', (tester) async {
      final context = await pumpIn(tester, code);
      expect(AppLocalizations.of(context), isNotNull);
      expect(MaterialLocalizations.of(context), isNotNull);
      expect(
        Directionality.of(context),
        code == 'ar' ? TextDirection.rtl : TextDirection.ltr,
      );
    });
  }

  testWidgets('Arabic Material strings are translated', (tester) async {
    final en = MaterialLocalizations.of(await pumpIn(tester, 'en'));
    final ar = MaterialLocalizations.of(await pumpIn(tester, 'ar'));
    expect(ar.cancelButtonLabel, isNot(en.cancelButtonLabel));
  });
}
