import 'package:material_ui/material_ui.dart';
import 'package:hayatuk/core/blood/blood_type.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hayatuk/core/utils/date_format.dart';
import 'package:hayatuk/features/donation/presentation/donation_providers.dart';
import 'package:hayatuk/features/donation/presentation/guidance/aftercare_sheet.dart';
import 'package:hayatuk/features/donation/presentation/guidance/prep_guide_sheet.dart';
import 'package:hayatuk/features/request/data/models/accepted_request.dart';
import 'package:hayatuk/features/request/presentation/request_providers.dart';
import 'package:hayatuk/features/user/presentation/user_providers.dart';
import 'package:hayatuk/l10n/generated/app_localizations.dart';
import 'package:url_launcher/url_launcher.dart';

class DonationsScreen extends ConsumerStatefulWidget {
  const DonationsScreen({super.key});

  @override
  ConsumerState<DonationsScreen> createState() => _DonationsScreenState();
}

class _DonationsScreenState extends ConsumerState<DonationsScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(acceptancesControllerProvider.notifier).fetch();
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final state = ref.watch(acceptancesControllerProvider);

    return SafeArea(
      child: Scaffold(
        body: RefreshIndicator(
          onRefresh: () =>
              ref.read(acceptancesControllerProvider.notifier).fetch(),
          child: _buildBody(l10n, state),
        ),
      ),
    );
  }

  Widget _buildBody(AppLocalizations l10n, AcceptancesState state) {
    if (state.isLoading && state.requests.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }

    if (state.error != null && state.requests.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(state.error!),
              const SizedBox(height: 16),
              FilledButton(
                onPressed: () =>
                    ref.read(acceptancesControllerProvider.notifier).fetch(),
                child: Text(l10n.retry),
              ),
            ],
          ),
        ),
      );
    }

    if (state.requests.isEmpty) {
      return ListView(
        children: [
          const SizedBox(height: 120),
          Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Text(l10n.noAcceptancesYet, textAlign: TextAlign.center),
            ),
          ),
        ],
      );
    }

    final pending = state.requests.where((r) => r.donatedAt == null).toList();
    final past = state.requests.where((r) => r.donatedAt != null).toList();

    return ListView(
      padding: const EdgeInsets.symmetric(vertical: 8),
      children: [
        if (pending.isNotEmpty) ...[
          _SectionHeader(title: l10n.sectionPending),
          ...pending.map((r) => _AcceptanceCard(request: r)),
        ],
        if (past.isNotEmpty) ...[
          _SectionHeader(title: l10n.sectionDonated),
          ...past.map((r) => _AcceptanceCard(request: r)),
        ],
      ],
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;

  const _SectionHeader({required this.title});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      child: Text(
        title,
        style: Theme.of(context).textTheme.titleSmall?.copyWith(
          color: Theme.of(context).colorScheme.onSurfaceVariant,
        ),
      ),
    );
  }
}

class _AcceptanceCard extends ConsumerWidget {
  final AcceptedRequest request;

  const _AcceptanceCard({required this.request});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final isDonated = request.donatedAt != null;

    final isPending =
        request.donatedAt == null &&
        request.status != 'cancelled' &&
        request.status != 'fulfilled';
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: Column(
        children: [
          ListTile(
            leading: CircleAvatar(
              backgroundColor: _statusColor(context, request.status, isDonated),
              child: isDonated
                  ? const Icon(Icons.check, color: Colors.white)
                  : Text(
                      bloodTypeLabel(request.bloodType),
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
            ),
            title: Text(request.notes ?? l10n.bloodRequest),
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (request.requesterName != null) Text(request.requesterName!),
                Text(
                  isDonated
                      ? l10n.donatedOn(formatDate(context, request.donatedAt!))
                      : l10n.acceptedOn(
                          formatDate(context, request.acceptedAt),
                        ),
                ),
                Text(
                  bloodTypeLabel(request.bloodType),
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
            trailing: isPending
                ? IconButton(
                    icon: const Icon(Icons.cancel_outlined),
                    tooltip: l10n.cancel,
                    onPressed: () => _confirmCancel(context, ref),
                  )
                : null,
          ),
          if (isPending)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Row(
                children: [
                  IconButton.outlined(
                    onPressed: () => showPrepGuideSheet(context),
                    icon: const Icon(Icons.menu_book_outlined),
                    tooltip: l10n.prepGuideTitle,
                  ),
                  const SizedBox(width: 8),
                  if (request.requesterPhone != null &&
                      request.requesterPhone!.isNotEmpty)
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () => _call(request.requesterPhone!),
                        icon: const Icon(Icons.phone),
                        label: Text(l10n.call),
                      ),
                    ),
                  if (request.requesterPhone != null &&
                      request.requesterPhone!.isNotEmpty)
                    const SizedBox(width: 8),
                  Expanded(
                    child: Consumer(
                      builder: (context, ref, _) {
                        final isLoading = ref.watch(donationControllerProvider);
                        return FilledButton.icon(
                          onPressed: isLoading
                              ? null
                              : () => _confirmDonation(context, ref),
                          icon: const Icon(Icons.bloodtype),
                          label: Text(l10n.iDonated),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Future<void> _confirmCancel(BuildContext context, WidgetRef ref) async {
    final l10n = AppLocalizations.of(context)!;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l10n.cancelAcceptanceTitle),
        content: Text(l10n.cancelAcceptanceContent),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text(l10n.keep),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: Text(l10n.cancelAcceptanceButton),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    final success = await ref
        .read(acceptancesControllerProvider.notifier)
        .cancelAcceptance(request.id);

    if (!context.mounted || success) return;

    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(l10n.cancelAcceptanceFailed)));
  }

  Color _statusColor(BuildContext context, String status, bool isDonated) {
    if (isDonated) return Colors.green;
    return switch (status) {
      'searching' => Colors.orange,
      'in_progress' => Colors.blue,
      'fulfilled' => Colors.green,
      'cancelled' => Colors.grey,
      _ => Theme.of(context).colorScheme.primary,
    };
  }

  Future<void> _call(String phone) async {
    final uri = Uri(scheme: 'tel', path: phone);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri);
    }
  }

  Future<void> _confirmDonation(BuildContext context, WidgetRef ref) async {
    final l10n = AppLocalizations.of(context)!;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l10n.confirmDonationTitle),
        content: Text(l10n.confirmDonationContent),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: Text(l10n.confirm),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    final success = await ref
        .read(donationControllerProvider.notifier)
        .record(request.id);

    if (!context.mounted) return;

    if (success) {
      final refreshed = ref.read(userControllerProvider).user?.cooldownUntil;
      final now = DateTime.now();
      // record() refreshed the user; if that silently failed (or the value
      // is stale/past), fall back to donation date + 3 months.
      final eligibleAgainOn = (refreshed != null && refreshed.isAfter(now))
          ? refreshed
          : DateTime(now.year, now.month + 3, now.day);
      await showAftercareSheet(context, eligibleAgainOn: eligibleAgainOn);
    } else {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(l10n.donationFailed)));
    }
  }
}
