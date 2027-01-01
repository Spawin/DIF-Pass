import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:printing/printing.dart';

import '../../../../l10n/app_localizations.dart';
import '../../../../shared/widgets/empty_state.dart';
import '../../../beneficiaries/presentation/providers/beneficiary_providers.dart';
import '../../../events/presentation/providers/event_providers.dart';
import '../../data/ticket_pdf_builder.dart';
import '../../domain/ticket.dart';
import '../providers/ticket_providers.dart';
import '../widgets/ticket_image.dart';

class TicketPreviewScreen extends ConsumerWidget {
  const TicketPreviewScreen({required this.ticketId, super.key});

  final int ticketId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final ticketAsync = ref.watch(ticketProvider(ticketId));

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.ticketPreviewTitle),
        actions: [
          IconButton(
            icon: const Icon(Icons.share_outlined),
            tooltip: l10n.ticketPreviewShareAction,
            onPressed: ticketAsync.hasValue
                ? () => _shareTicket(context, ref, ticketAsync.value!)
                : null,
          ),
        ],
      ),
      body: ticketAsync.when(
        data: (ticket) {
          final beneficiaryAsync = ref.watch(
            beneficiaryProvider(ticket.beneficiaryId),
          );
          final eventAsync = ref.watch(eventProvider(ticket.eventId));
          final customFieldsAsync = ref.watch(
            customFieldsProvider(ticket.eventId),
          );

          if (!beneficiaryAsync.hasValue ||
              !eventAsync.hasValue ||
              !customFieldsAsync.hasValue) {
            if (beneficiaryAsync.hasError ||
                eventAsync.hasError ||
                customFieldsAsync.hasError) {
              return ErrorState(
                message: l10n.ticketsLoadError,
                onRetry: () {
                  ref.invalidate(beneficiaryProvider(ticket.beneficiaryId));
                  ref.invalidate(eventProvider(ticket.eventId));
                  ref.invalidate(customFieldsProvider(ticket.eventId));
                },
              );
            }
            return const Center(child: CircularProgressIndicator());
          }

          return Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: TicketImage(
                event: eventAsync.value!,
                ticket: ticket,
                beneficiary: beneficiaryAsync.value!,
                customFields: customFieldsAsync.value!,
              ),
            ),
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stack) => ErrorState(
          message: l10n.ticketsLoadError,
          onRetry: () => ref.invalidate(ticketProvider(ticketId)),
        ),
      ),
    );
  }

  Future<void> _shareTicket(
    BuildContext context,
    WidgetRef ref,
    Ticket ticket,
  ) async {
    final l10n = AppLocalizations.of(context)!;
    final messenger = ScaffoldMessenger.of(context);
    try {
      final beneficiary = await ref.read(
        beneficiaryProvider(ticket.beneficiaryId).future,
      );
      final event = await ref.read(eventProvider(ticket.eventId).future);
      final customFields = await ref.read(
        customFieldsProvider(ticket.eventId).future,
      );
      final bytes = await buildSingleTicketPdf(
        event: event,
        ticket: ticket,
        beneficiary: beneficiary,
        customFields: customFields,
        generatedByLabel: l10n.ticketPreviewGeneratedByLabel,
        appName: l10n.appTitle,
        locale: l10n.localeName,
      );
      final shared = await Printing.sharePdf(
        bytes: bytes,
        filename: '${ticketFileName(event.name, ticket.readableId)}.pdf',
      );
      if (!context.mounted || !shared) return;
      HapticFeedback.lightImpact();
      messenger.showSnackBar(
        SnackBar(content: Text(l10n.ticketPreviewShareSuccess)),
      );
    } catch (e) {
      if (!context.mounted) return;
      messenger.showSnackBar(
        SnackBar(content: Text(l10n.ticketPreviewShareError)),
      );
    }
  }
}
