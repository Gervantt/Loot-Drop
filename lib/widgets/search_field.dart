import 'package:flutter/material.dart';

/// Rounded "Search games" field. The × button shows only when there is text.
/// Pure UI: what happens on change/clear is decided by the parent.
class SearchField extends StatelessWidget {
  const SearchField({super.key, required this.controller, required this.onChanged, required this.onCleared});

  final TextEditingController controller;
  final ValueChanged<String> onChanged;
  final VoidCallback onCleared;

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      onChanged: onChanged,
      textInputAction: TextInputAction.search,
      onTapOutside: (_) => FocusScope.of(context).unfocus(),
      decoration: InputDecoration(
        hintText: 'Search games',
        prefixIcon: const Icon(Icons.search),
        // Rebuilds just the suffix when the text changes.
        suffixIcon: ValueListenableBuilder<TextEditingValue>(
          valueListenable: controller,
          builder: (context, value, _) => value.text.isEmpty
              ? const SizedBox.shrink()
              : IconButton(tooltip: 'Clear search', icon: const Icon(Icons.close), onPressed: onCleared),
        ),
      ),
    );
  }
}
