import 'package:flutter/material.dart';

import '../../../../l10n/app_localizations.dart';
import '../../../../shared/search.dart';

class CheckInManualEntryField extends StatefulWidget {
  const CheckInManualEntryField({
    required this.onSubmit,
    this.enabled = true,
    this.suggestions = const [],
    super.key,
  });

  final Future<void> Function(String rawInput) onSubmit;
  final bool enabled;

  /// Ticket holders that can be picked by name, for a lost ticket.
  final List<({String name, String readableId})> suggestions;

  @override
  State<CheckInManualEntryField> createState() =>
      _CheckInManualEntryFieldState();
}

class _CheckInManualEntryFieldState extends State<CheckInManualEntryField> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  List<({String name, String readableId})> get _matches {
    final query = _controller.text.trim();
    if (query.isEmpty) return const [];
    return widget.suggestions
        .where((s) => matchesQuery(s.name, query))
        .take(5)
        .toList();
  }

  void _submit([String? readableId]) {
    final value = readableId ?? _controller.text.trim();
    if (value.isEmpty) return;
    widget.onSubmit(value);
    _controller.clear();
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(
            controller: _controller,
            enabled: widget.enabled,
            textCapitalization: TextCapitalization.characters,
            decoration: InputDecoration(labelText: l10n.checkinManualEntryLabel),
            onChanged: (_) => setState(() {}),
            onSubmitted: (_) => _submit(),
          ),
          const SizedBox(height: 16),
          FilledButton(
            onPressed: widget.enabled ? _submit : null,
            child: Text(l10n.checkinManualEntryAction),
          ),
          for (final match in _matches)
            ListTile(
              enabled: widget.enabled,
              leading: const Icon(Icons.person_outline),
              title: Text(match.name),
              subtitle: Text(match.readableId),
              onTap: () => _submit(match.readableId),
            ),
        ],
      ),
    );
  }
}
