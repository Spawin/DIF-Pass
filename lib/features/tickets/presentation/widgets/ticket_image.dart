import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:printing/printing.dart';

import '../../../../l10n/app_localizations.dart';
import '../../../beneficiaries/domain/beneficiary.dart';
import '../../../events/domain/custom_field.dart';
import '../../../events/domain/event.dart';
import '../../data/ticket_pdf_builder.dart';
import '../../domain/ticket.dart';

/// First page of a PDF as a PNG. Overridden in tests, where the platform
/// plugin is not available.
final pdfRasterizerProvider = Provider<Future<Uint8List> Function(Uint8List)>(
  (ref) => (pdf) async =>
      (await Printing.raster(pdf, pages: [0], dpi: 300).first).toPng(),
);

/// The ticket exactly as it is exported: the PDF itself, drawn on screen.
class TicketImage extends ConsumerStatefulWidget {
  const TicketImage({
    required this.event,
    required this.ticket,
    required this.beneficiary,
    required this.customFields,
    super.key,
  });

  final Event event;
  final Ticket ticket;
  final Beneficiary beneficiary;
  final List<CustomField> customFields;

  @override
  ConsumerState<TicketImage> createState() => _TicketImageState();
}

class _TicketImageState extends ConsumerState<TicketImage> {
  Future<Uint8List>? _png;

  Future<Uint8List> _render(AppLocalizations l10n) async {
    final pdf = await buildSingleTicketPdf(
      event: widget.event,
      ticket: widget.ticket,
      beneficiary: widget.beneficiary,
      customFields: widget.customFields,
      generatedByLabel: l10n.ticketPreviewGeneratedByLabel,
      appName: l10n.appTitle,
      locale: l10n.localeName,
    );
    return ref.read(pdfRasterizerProvider)(pdf);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return FutureBuilder<Uint8List>(
      future: _png ??= _render(l10n),
      builder: (context, snapshot) {
        if (snapshot.hasError) return Text(l10n.ticketsLoadError);
        if (!snapshot.hasData) {
          return const Center(child: CircularProgressIndicator());
        }
        // The PDF page is transparent where the card has no fill.
        return ColoredBox(
          color: Colors.white,
          child: Image.memory(snapshot.data!, fit: BoxFit.contain),
        );
      },
    );
  }
}

/// Shows what tickets will look like before any is generated, with a made-up
/// person unless [beneficiary] is given.
Future<void> showSampleTicket(
  BuildContext context, {
  required Event event,
  required List<CustomField> customFields,
  Beneficiary? beneficiary,
}) {
  final l10n = AppLocalizations.of(context)!;
  final sample = beneficiary ??
      Beneficiary(
        id: 0,
        eventId: event.id,
        name: l10n.ticketSampleName,
        customFieldValues: {
          for (final field in customFields) field.id: l10n.ticketSampleValue,
        },
        createdAt: event.createdAt,
      );
  return showDialog<void>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      content: SingleChildScrollView(
        child: SizedBox(
          width: 320,
          child: TicketImage(
            event: event,
            customFields: customFields,
            beneficiary: sample,
            ticket: Ticket(
              id: 0,
              eventId: event.id,
              beneficiaryId: sample.id,
              readableId: '0001',
              randomPart: 'XXXX',
              qrPayload: '${event.shortCode}-0001-XXXX',
              createdAt: event.createdAt,
            ),
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(dialogContext).pop(),
          child: Text(MaterialLocalizations.of(dialogContext).closeButtonLabel),
        ),
      ],
    ),
  );
}
