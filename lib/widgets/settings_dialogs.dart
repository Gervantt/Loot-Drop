import 'package:flutter/material.dart';

import '../core/utils/validators.dart';
import '../models/store.dart';

/// Result of the store picker: [storeId] null means "All stores".
class StoreChoice {
  const StoreChoice(this.storeId);

  final String? storeId;
}

/// Lets the user pick the default store. Returns null when dismissed.
Future<StoreChoice?> showStorePicker(
  BuildContext context, {
  required List<Store> stores,
  String? selectedId,
}) {
  Widget option(String? id, String label) => SimpleDialogOption(
    onPressed: () => Navigator.of(context).pop(StoreChoice(id)),
    child: ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 40),
      child: Row(
        children: [
          Expanded(child: Text(label)),
          if (id == selectedId) Icon(Icons.check, color: Theme.of(context).colorScheme.primary),
        ],
      ),
    ),
  );

  return showDialog<StoreChoice>(
    context: context,
    builder: (context) => SimpleDialog(
      title: const Text('Default store filter'),
      children: [
        option(null, 'All stores'),
        for (final store in stores) option(store.storeID, store.storeName),
      ],
    ),
  );
}

/// Asks for the price-alert email. Returns the text (possibly empty = remove)
/// or null when cancelled.
Future<String?> showAlertEmailDialog(BuildContext context, {String? current}) {
  return showDialog<String>(
    context: context,
    builder: (_) => _AlertEmailDialog(initial: current ?? ''),
  );
}

class _AlertEmailDialog extends StatefulWidget {
  const _AlertEmailDialog({required this.initial});

  final String initial;

  @override
  State<_AlertEmailDialog> createState() => _AlertEmailDialogState();
}

class _AlertEmailDialogState extends State<_AlertEmailDialog> {
  late final _controller = TextEditingController(text: widget.initial);
  final _formKey = GlobalKey<FormState>();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _save() {
    // Validation at the UI boundary; the repository checks again.
    if (_formKey.currentState?.validate() ?? false) Navigator.of(context).pop(_controller.text.trim());
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Price alert email'),
      content: Form(
        key: _formKey,
        child: TextFormField(
          controller: _controller,
          autofocus: true,
          keyboardType: TextInputType.emailAddress,
          autofillHints: const [AutofillHints.email],
          decoration: const InputDecoration(hintText: 'name@example.com'),
          validator: validateAlertEmail,
          onFieldSubmitted: (_) => _save(),
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.of(context).pop(), child: const Text('Cancel')),
        FilledButton(onPressed: _save, child: const Text('Save')),
      ],
    );
  }
}

/// "Clear cached data?" confirmation. True when confirmed.
Future<bool> confirmClearCache(BuildContext context) async {
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: const Text('Clear cached data?'),
      content: const Text('Saved deals and images will be downloaded again. Your Watchlist is kept.'),
      actions: [
        TextButton(onPressed: () => Navigator.of(context).pop(false), child: const Text('Cancel')),
        FilledButton(onPressed: () => Navigator.of(context).pop(true), child: const Text('Clear')),
      ],
    ),
  );
  return confirmed ?? false;
}
