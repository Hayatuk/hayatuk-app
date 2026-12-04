import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hayatuk/core/fcm/fcm_service.dart';
import 'package:hayatuk/core/fcm/web_push_policy.dart';
import 'package:hayatuk/l10n/generated/app_localizations.dart';

/// Web only: asks for notification permission from a tap, which is the only
/// way Safari shows the prompt. Hidden unless [webPushPromptProvider] is set.
class EnableNotificationsBanner extends ConsumerWidget {
  const EnableNotificationsBanner({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (!ref.watch(webPushPromptProvider)) return const SizedBox.shrink();
    final l10n = AppLocalizations.of(context)!;

    return Card(
      margin: const EdgeInsetsDirectional.fromSTEB(12, 8, 12, 0),
      child: Padding(
        padding: const EdgeInsetsDirectional.fromSTEB(16, 8, 8, 8),
        child: Row(
          children: [
            const Icon(Icons.notifications_active_outlined),
            const SizedBox(width: 12),
            Expanded(child: Text(l10n.enableNotificationsBody)),
            TextButton(
              // No await before this call: Safari needs it straight from the tap.
              onPressed: () => ref.read(fcmServiceProvider).ensureEnabled(),
              child: Text(l10n.enableNotificationsAction),
            ),
          ],
        ),
      ),
    );
  }
}
