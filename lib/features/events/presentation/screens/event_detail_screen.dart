import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../../l10n/app_localizations.dart';
import '../../../../shared/widgets/empty_state.dart';
import '../../../beneficiaries/presentation/providers/beneficiary_providers.dart';
import '../../../checkin/presentation/providers/check_in_providers.dart';
import '../../../tickets/presentation/providers/ticket_providers.dart';
import '../providers/event_providers.dart';

/// Hub of one event: the scanner first, then the three steps in the order a
/// new user has to do them.
class EventDetailScreen extends ConsumerWidget {
  const EventDetailScreen({required this.eventId, super.key});

  final int eventId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final locale = Localizations.localeOf(context).languageCode;
    final theme = Theme.of(context);
    final eventAsync = ref.watch(eventProvider(eventId));
    final event = eventAsync.valueOrNull;
    final beneficiaries =
        ref.watch(beneficiariesProvider(eventId)).valueOrNull?.length ?? 0;
    final passages =
        ref.watch(checkInsProvider(eventId)).valueOrNull?.length ?? 0;
    final tickets =
        ref.watch(ticketsProvider(eventId)).valueOrNull?.length ?? 0;
    final (checkedIn, total) = ref.watch(checkInCounterProvider(eventId));

    Widget step(int number, String label, int count, String path) => Card(
          margin: const EdgeInsets.only(bottom: 12),
          child: ListTile(
            leading: CircleAvatar(child: Text('$number')),
            title: Text(label, style: theme.textTheme.titleMedium),
            trailing: Text('$count', style: theme.textTheme.titleMedium),
            onTap: () => context.push('/events/$eventId/$path'),
          ),
        );

    return Scaffold(
      appBar: AppBar(
        title: Text(event?.name ?? ''),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit_outlined),
            tooltip: l10n.eventEditAction,
            onPressed: () async {
              await context.push('/events/$eventId/edit');
              ref.invalidate(eventProvider(eventId));
            },
          ),
        ],
      ),
      body: eventAsync.hasError
          ? ErrorState(
              message: l10n.eventsLoadError,
              onRetry: () => ref.invalidate(eventProvider(eventId)),
            )
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                if (event != null)
                  Text(
                    [
                      DateFormat.yMMMMd(locale).format(event.date),
                      if (event.location?.trim().isNotEmpty ?? false)
                        event.location!,
                    ].join(' - '),
                    textAlign: TextAlign.center,
                  ),
                const SizedBox(height: 16),
                Text(
                  l10n.checkinCounterLabel(checkedIn, total),
                  textAlign: TextAlign.center,
                  style: theme.textTheme.headlineSmall,
                ),
                const SizedBox(height: 12),
                FilledButton.icon(
                  onPressed: () => context.push('/events/$eventId/checkin'),
                  icon: const Icon(Icons.qr_code_scanner, size: 32),
                  label: Text(l10n.eventScanAction),
                ),
                const SizedBox(height: 24),
                step(1, l10n.eventsBeneficiariesAction, beneficiaries,
                    'beneficiaries'),
                step(2, l10n.eventsTicketsAction, tickets, 'tickets'),
                step(3, l10n.checkinHistoryAction, passages, 'checkin/history'),
              ],
            ),
    );
  }
}
