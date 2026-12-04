import 'package:flutter/material.dart';
import 'package:hayatuk/l10n/generated/app_localizations.dart';

/// Shown to iPhone/iPad visitors in a browser tab. iOS only delivers web
/// push to web apps added to the Home Screen, so the app starts from there.
class InstallGuideScreen extends StatelessWidget {
  const InstallGuideScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final steps = [
      (Icons.ios_share, l10n.installStepShare),
      (Icons.add_box_outlined, l10n.installStepAdd),
      (Icons.touch_app_outlined, l10n.installStepOpen),
    ];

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
                  l10n.installTitle,
                  style: theme.textTheme.headlineSmall,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 12),
                Text(
                  l10n.installWhy,
                  style: theme.textTheme.bodyMedium,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 24),
                for (final (index, (icon, text)) in steps.indexed)
                  ListTile(
                    leading: CircleAvatar(child: Text('${index + 1}')),
                    title: Text(text),
                    trailing: Icon(icon),
                  ),
                const SizedBox(height: 16),
                Text(
                  l10n.installUseSafari,
                  style: theme.textTheme.bodySmall,
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
