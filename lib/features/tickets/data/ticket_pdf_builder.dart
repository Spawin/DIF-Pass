import 'dart:typed_data';

import 'package:flutter/services.dart' show rootBundle;
import 'package:intl/intl.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../../../shared/search.dart';
import '../../beneficiaries/domain/beneficiary.dart';
import '../../events/domain/custom_field.dart';
import '../../events/domain/event.dart';
import '../../events/domain/ticket_template.dart';
import '../domain/ticket.dart';

// The same IBM Plex Sans / IBM Plex Mono files bundled for the UI
// (assets/fonts/, jalon 8) are embedded directly in the PDF, giving it full
// Unicode support with no network access, unlike printing's PdfGoogleFonts
// (which fetches from fonts.gstatic.com at runtime). Never call
// pdfDefaultTheme() or PdfGoogleFonts.* here, it would break the
// offline-first requirement.

// ponytail: IBM Plex Sans does not cover every Unicode codepoint (verified:
// it lacks U+0186, used in some West African orthographies, e.g. Ewe). The
// pdf package renders a visible crossed-box placeholder for a codepoint it
// cannot draw, not a silent gap and not a crash, so this is left as a known
// limitation rather than adding a fallback font for one character with no
// reported real-world case yet. Upgrade path if it becomes one: pass a
// broader-coverage font via TextStyle.fontFallback on the affected text.
Future<pw.Font> _loadFont(String assetPath) async {
  final bytes = await rootBundle.load(assetPath);
  return pw.Font.ttf(bytes);
}

Future<pw.MemoryImage> _loadBadgeImage() async {
  final bytes = await rootBundle.load('assets/brand/icone_seule.png');
  return pw.MemoryImage(bytes.buffer.asUint8List());
}

const _indigo = PdfColor.fromInt(0xFF5B6EE8);
const _indigoTint = PdfColor.fromInt(0xFFF7F8FE);
const _ink = PdfColor.fromInt(0xFF1B1F3B);
const _singleMarginMm = 5.0;
const _pageMarginMm = 10.0;
const _cardSpacingMm = 4.0;

double _cardWidthMm(TicketTemplate template) {
  switch (template) {
    case TicketTemplate.compact:
      return 60;
    case TicketTemplate.standard:
      return 90;
    case TicketTemplate.elegant:
      return 130;
  }
}

double _cardMinHeightMm(TicketTemplate template) {
  switch (template) {
    case TicketTemplate.compact:
      return 38;
    case TicketTemplate.standard:
      return 58;
    case TicketTemplate.elegant:
      return 80;
  }
}

String ticketFileName(String eventName, String suffix) {
  final slug = slugify(eventName);
  return slug.isEmpty ? suffix : '$slug-$suffix';
}

List<String> visibleFieldLines(
  Beneficiary beneficiary,
  List<CustomField> customFields,
) {
  return [
    for (final field in customFields.where((f) => f.showOnTicket))
      if (beneficiary.customFieldValues[field.id] != null)
        '${field.label}: ${beneficiary.customFieldValues[field.id]}',
  ];
}

/// "12 mars 2027 · Salle des fêtes", or null if the event does not show it.
String? ticketDateLine(Event event, [String? locale]) {
  if (!event.showDateOnTicket) return null;
  final location = event.location?.trim() ?? '';
  return [
    DateFormat.yMMMMd(locale).format(event.date),
    if (location.isNotEmpty) location,
  ].join(' · ');
}

pw.Widget _ticketCardPdf({
  required TicketTemplate template,
  required String eventName,
  String? dateLine,
  Uint8List? eventLogo,
  required String beneficiaryName,
  Uint8List? beneficiaryPhoto,
  required String readableId,
  required String qrPayload,
  required List<String> visibleFieldLines,
  required pw.Font monoFont,
  required pw.MemoryImage badgeImage,
  required String generatedByLabel,
  required String appName,
}) {
  final isCompact = template == TicketTemplate.compact;
  final isElegant = template == TicketTemplate.elegant;
  final qrSizeMm = isCompact ? 20.0 : 28.0;
  final frameBorderMm = isCompact ? 0.5 : 0.8;
  // White margin around the QR code: scanners need it, and the corner badge
  // must stay inside it without covering any module.
  final quietZoneMm = isCompact ? 2.5 : 3.0;
  final badgeSizeMm = isCompact ? 6.0 : 8.0;

  // An undecodable photo (e.g. from a hand-modified backup) must not abort
  // the whole export: skip just this card's photo instead of throwing.
  pw.MemoryImage? photoImage;
  if (beneficiaryPhoto != null) {
    try {
      photoImage = pw.MemoryImage(beneficiaryPhoto);
    } catch (_) {
      photoImage = null;
    }
  }

  return pw.Container(
    constraints: pw.BoxConstraints(
      minWidth: _cardWidthMm(template) * PdfPageFormat.mm,
      maxWidth: _cardWidthMm(template) * PdfPageFormat.mm,
      minHeight: _cardMinHeightMm(template) * PdfPageFormat.mm,
    ),
    padding: pw.EdgeInsets.all((isCompact ? 3 : 4) * PdfPageFormat.mm),
    decoration: pw.BoxDecoration(
      color: isElegant ? _indigoTint : null,
      border: pw.Border.all(
        color: isElegant ? _indigo : PdfColors.grey400,
        width: isElegant ? 1.5 : 0.5,
      ),
      borderRadius: pw.BorderRadius.all(const pw.Radius.circular(4)),
    ),
    child: pw.Column(
      mainAxisSize: pw.MainAxisSize.min,
      crossAxisAlignment: pw.CrossAxisAlignment.center,
      children: [
        if (eventLogo != null) ...[
          pw.Image(
            pw.MemoryImage(eventLogo),
            // Standard cards stay under 91 mm: three rows on an A4 sheet.
            height: (isCompact ? 9 : (isElegant ? 16 : 12)) * PdfPageFormat.mm,
            fit: pw.BoxFit.contain,
          ),
          pw.SizedBox(height: 1 * PdfPageFormat.mm),
        ],
        pw.Text(
          eventName,
          style: pw.TextStyle(
            fontSize: isCompact ? 9 : 14,
            color: _ink,
          ),
          textAlign: pw.TextAlign.center,
        ),
        if (dateLine != null)
          pw.Text(
            dateLine,
            style: pw.TextStyle(
              fontSize: isCompact ? 6 : 8,
              color: PdfColors.grey700,
            ),
            textAlign: pw.TextAlign.center,
          ),
        // Room for the badge, which sticks out above the QR frame.
        pw.SizedBox(height: (badgeSizeMm * 0.6 + 1) * PdfPageFormat.mm),
        pw.Stack(
          // The default clips the badge to the QR frame.
          overflow: pw.Overflow.visible,
          children: [
            pw.Container(
              padding: pw.EdgeInsets.all(quietZoneMm * PdfPageFormat.mm),
              decoration: pw.BoxDecoration(
                color: PdfColors.white,
                border: pw.Border.all(
                  color: _indigo,
                  width: frameBorderMm * PdfPageFormat.mm,
                ),
                borderRadius: pw.BorderRadius.all(
                  pw.Radius.circular((isCompact ? 3 : 4) * PdfPageFormat.mm),
                ),
              ),
              child: pw.BarcodeWidget(
                data: qrPayload,
                barcode: pw.Barcode.qrCode(),
                width: qrSizeMm * PdfPageFormat.mm,
                height: qrSizeMm * PdfPageFormat.mm,
                drawText: false,
              ),
            ),
            pw.Positioned(
              top: -badgeSizeMm * 0.6 * PdfPageFormat.mm,
              right: -badgeSizeMm * 0.6 * PdfPageFormat.mm,
              child: pw.Image(
                badgeImage,
                width: badgeSizeMm * PdfPageFormat.mm,
                height: badgeSizeMm * PdfPageFormat.mm,
              ),
            ),
          ],
        ),
        pw.SizedBox(height: 2 * PdfPageFormat.mm),
        if (photoImage != null) ...[
          pw.Container(
            width: (isCompact ? 12 : 16) * PdfPageFormat.mm,
            height: (isCompact ? 12 : 16) * PdfPageFormat.mm,
            decoration: pw.BoxDecoration(
              shape: pw.BoxShape.circle,
              image: pw.DecorationImage(
                image: photoImage,
                fit: pw.BoxFit.cover,
              ),
            ),
          ),
          pw.SizedBox(height: 1 * PdfPageFormat.mm),
        ],
        pw.Text(
          beneficiaryName,
          style: pw.TextStyle(fontSize: isCompact ? 10 : 15, color: _ink),
          textAlign: pw.TextAlign.center,
        ),
        pw.Text(
          readableId,
          style: pw.TextStyle(font: monoFont, fontSize: isCompact ? 7 : 9),
        ),
        pw.SizedBox(height: 0.5 * PdfPageFormat.mm),
        pw.RichText(
          text: pw.TextSpan(
            style: pw.TextStyle(
              fontSize: isCompact ? 5 : 6,
              color: PdfColors.grey700,
            ),
            children: [
              pw.TextSpan(text: '$generatedByLabel '),
              pw.TextSpan(
                text: appName,
                style: pw.TextStyle(
                  fontWeight: pw.FontWeight.bold,
                  color: _indigo,
                ),
              ),
            ],
          ),
        ),
        for (final line in visibleFieldLines) ...[
          pw.SizedBox(height: 1 * PdfPageFormat.mm),
          pw.Text(
            line,
            style: const pw.TextStyle(fontSize: 7),
            textAlign: pw.TextAlign.center,
          ),
        ],
      ],
    ),
  );
}

Future<pw.Document> buildSingleTicketDocument({
  required Event event,
  required Ticket ticket,
  required Beneficiary beneficiary,
  required List<CustomField> customFields,
  required String generatedByLabel,
  required String appName,
  String? locale,
}) async {
  final sansFont = await _loadFont('assets/fonts/IBMPlexSans-Variable.ttf');
  final monoFont = await _loadFont('assets/fonts/IBMPlexMono-Regular.ttf');
  final badgeImage = await _loadBadgeImage();
  final doc = pw.Document(
    theme: pw.ThemeData.withFont(base: sansFont, bold: sansFont),
  );
  doc.addPage(
    pw.Page(
      // A page the size of the ticket: readable when opened on a phone, and
      // exactly what the in-app preview shows.
      pageFormat: PdfPageFormat(
        (_cardWidthMm(event.ticketTemplate) + 2 * _singleMarginMm) *
            PdfPageFormat.mm,
        double.infinity,
        marginAll: _singleMarginMm * PdfPageFormat.mm,
      ),
      build: (context) => _ticketCardPdf(
          template: event.ticketTemplate,
          eventName: event.name,
          dateLine: ticketDateLine(event, locale),
          eventLogo: event.logo,
          beneficiaryName: beneficiary.name,
          beneficiaryPhoto: beneficiary.photo,
          readableId: ticket.readableId,
          qrPayload: ticket.qrPayload,
          visibleFieldLines: visibleFieldLines(beneficiary, customFields),
          monoFont: monoFont,
          badgeImage: badgeImage,
          generatedByLabel: generatedByLabel,
          appName: appName,
      ),
    ),
  );
  return doc;
}

Future<Uint8List> buildSingleTicketPdf({
  required Event event,
  required Ticket ticket,
  required Beneficiary beneficiary,
  required List<CustomField> customFields,
  required String generatedByLabel,
  required String appName,
  String? locale,
}) async {
  final doc = await buildSingleTicketDocument(
    event: event,
    ticket: ticket,
    beneficiary: beneficiary,
    customFields: customFields,
    generatedByLabel: generatedByLabel,
    appName: appName,
    locale: locale,
  );
  return doc.save();
}

Future<pw.Document> buildEventTicketsDocument({
  required Event event,
  required List<Ticket> tickets,
  required Map<int, Beneficiary> beneficiariesById,
  required List<CustomField> customFields,
  required String generatedByLabel,
  required String appName,
  String? locale,
}) async {
  final sansFont = await _loadFont('assets/fonts/IBMPlexSans-Variable.ttf');
  final monoFont = await _loadFont('assets/fonts/IBMPlexMono-Regular.ttf');
  final badgeImage = await _loadBadgeImage();
  final doc = pw.Document(
    theme: pw.ThemeData.withFont(base: sansFont, bold: sansFont),
  );
  doc.addPage(
    pw.MultiPage(
      pageFormat: PdfPageFormat.a4,
      margin: pw.EdgeInsets.all(_pageMarginMm * PdfPageFormat.mm),
      build: (context) => [
        pw.Wrap(
          spacing: _cardSpacingMm * PdfPageFormat.mm,
          runSpacing: _cardSpacingMm * PdfPageFormat.mm,
          children: [
            for (final ticket in tickets)
              if (beneficiariesById[ticket.beneficiaryId] != null)
                _ticketCardPdf(
                  template: event.ticketTemplate,
                  eventName: event.name,
                  dateLine: ticketDateLine(event, locale),
                  eventLogo: event.logo,
                  beneficiaryName:
                      beneficiariesById[ticket.beneficiaryId]!.name,
                  beneficiaryPhoto: beneficiariesById[ticket.beneficiaryId]!.photo,
                  readableId: ticket.readableId,
                  qrPayload: ticket.qrPayload,
                  visibleFieldLines: visibleFieldLines(
                    beneficiariesById[ticket.beneficiaryId]!,
                    customFields,
                  ),
                  monoFont: monoFont,
                  badgeImage: badgeImage,
                  generatedByLabel: generatedByLabel,
                  appName: appName,
                ),
          ],
        ),
      ],
    ),
  );
  return doc;
}

Future<Uint8List> buildEventTicketsPdf({
  required Event event,
  required List<Ticket> tickets,
  required Map<int, Beneficiary> beneficiariesById,
  required List<CustomField> customFields,
  required String generatedByLabel,
  required String appName,
  String? locale,
}) async {
  final doc = await buildEventTicketsDocument(
    event: event,
    tickets: tickets,
    beneficiariesById: beneficiariesById,
    customFields: customFields,
    generatedByLabel: generatedByLabel,
    appName: appName,
    locale: locale,
  );
  return doc.save();
}
