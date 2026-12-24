import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hayatuk/core/web/web_platform.dart';
import 'package:hayatuk/features/web/presentation/install_guide_screen.dart';
import 'package:hayatuk/features/web/presentation/unsupported_device_screen.dart';

import '../../helpers/l10n.dart';

void main() {
  testWidgets('install guide shows the three Add to Home Screen steps', (
    tester,
  ) async {
    await tester.pumpWidget(wrapWithL10n(const InstallGuideScreen()));

    expect(find.text('Tap the Share button in Safari'), findsOneWidget);
    expect(find.text('Choose "Add to Home Screen"'), findsOneWidget);
    expect(find.text('Open Hayatuk from your Home Screen'), findsOneWidget);
  });

  testWidgets('Android visitors are sent to Google Play', (tester) async {
    await tester.pumpWidget(
      wrapWithL10n(
        const UnsupportedDeviceScreen(platform: WebPlatform.android),
      ),
    );

    expect(find.text('Get it on Google Play'), findsOneWidget);
    expect(find.text('Visit hayatuk.org'), findsNothing);
  });

  testWidgets('desktop visitors are sent to the website', (tester) async {
    await tester.pumpWidget(
      wrapWithL10n(
        const UnsupportedDeviceScreen(platform: WebPlatform.desktop),
      ),
    );

    expect(find.text('Visit hayatuk.org'), findsOneWidget);
    expect(find.text('Get it on Google Play'), findsNothing);
  });

  testWidgets('install guide lays out right-to-left in Arabic', (tester) async {
    await tester.pumpWidget(
      wrapWithL10n(const InstallGuideScreen(), locale: const Locale('ar')),
    );

    final direction = Directionality.of(
      tester.element(find.byType(InstallGuideScreen)),
    );
    expect(direction, TextDirection.rtl);
  });
}
