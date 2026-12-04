import 'package:flutter/material.dart';
import 'package:hayatuk/core/web/web_platform.dart';
import 'package:hayatuk/l10n/generated/app_localizations.dart';
import 'package:url_launcher/url_launcher.dart';

const _playStoreUrl =
    'https://play.google.com/store/apps/details?id=io.github.hayatuk.hayatuk';
const _websiteUrl = 'https://hayatuk.org';

/// Shown to Android and desktop browsers: the web build is for iPhone only.
/// Android has the native app; a desktop has no GPS for nearby requests.
class UnsupportedDeviceScreen extends StatelessWidget {
  const UnsupportedDeviceScreen({super.key, required this.platform});

  final WebPlatform platform;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final isAndroid = platform == WebPlatform.android;

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 480),
            child: ListView(
              shrinkWrap: true,
              padding: const EdgeInsetsDirectional.all(24),
              children: [
                Icon(
                  Icons.bloodtype,
                  size: 72,
                  color: theme.colorScheme.primary,
                ),
                const SizedBox(height: 24),
                Text(
                  l10n.unsupportedTitle,
                  style: theme.textTheme.headlineSmall,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 12),
                Text(
                  isAndroid
                      ? l10n.unsupportedAndroidBody
                      : l10n.unsupportedDesktopBody,
                  style: theme.textTheme.bodyMedium,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 24),
                FilledButton(
                  onPressed: () => launchUrl(
                    Uri.parse(isAndroid ? _playStoreUrl : _websiteUrl),
                    webOnlyWindowName: '_self',
                  ),
                  child: Text(
                    isAndroid ? l10n.getOnGooglePlay : l10n.visitWebsite,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
