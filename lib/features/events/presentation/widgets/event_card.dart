import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/event.dart';

enum _EventCardMenuAction { beneficiaries, archive, history }

class EventCard extends StatelessWidget {
  const EventCard({
    required this.event,
    required this.onTap,
    required this.onManageBeneficiaries,
    required this.onArchive,
    required this.onViewHistory,
    super.key,
  });

  final Event event;
  final VoidCallback onTap;
  final VoidCallback onManageBeneficiaries;
  final VoidCallback onArchive;
  final VoidCallback onViewHistory;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final locale = Localizations.localeOf(context).languageCode;
    final dateLabel = DateFormat.yMMMMd(locale).format(event.date);
    final subtitleParts = [
      dateLabel,
      if (event.location != null && event.location!.trim().isNotEmpty)
        event.location!,
    ];

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        onTap: onTap,
        title: Text(event.name, style: Theme.of(context).textTheme.titleMedium),
        subtitle: Text(subtitleParts.join(' - ')),
        leading: CircleAvatar(
          backgroundColor: AppColors.indigo.withValues(alpha: 0.12),
          backgroundImage: event.logo != null ? MemoryImage(event.logo!) : null,
          child: event.logo == null
              ? const Icon(Icons.event, color: AppColors.indigo)
              : null,
        ),
        // Tickets and check-in live on the event screen, one tap away: extra
        // icons here squeezed the title and date on narrow phones.
        trailing: PopupMenuButton<_EventCardMenuAction>(
          tooltip: l10n.eventsMoreActions,
          onSelected: (action) {
            switch (action) {
              case _EventCardMenuAction.beneficiaries:
                onManageBeneficiaries();
              case _EventCardMenuAction.archive:
                onArchive();
              case _EventCardMenuAction.history:
                onViewHistory();
            }
          },
          itemBuilder: (context) => [
            PopupMenuItem(
              value: _EventCardMenuAction.beneficiaries,
              child: Text(l10n.eventsBeneficiariesAction),
            ),
            PopupMenuItem(
              value: _EventCardMenuAction.archive,
              child: Text(l10n.eventsArchiveEventAction),
            ),
            PopupMenuItem(
              value: _EventCardMenuAction.history,
              child: Text(l10n.checkinHistoryAction),
            ),
          ],
        ),
      ),
    );
  }
}
