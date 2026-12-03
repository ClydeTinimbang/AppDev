import 'package:flutter/material.dart';

/// Shows a small dialog with one text field. Returns the text, or null if cancelled.
Future<String?> showEditValueDialog(
  BuildContext context, {
  required String title,
  String initial = '',
  String? hint,
  TextInputType keyboardType = TextInputType.text,
}) {
  return showDialog<String>(
    context: context,
    builder: (_) => _EditValueDialog(
      title: title,
      initial: initial,
      hint: hint,
      keyboardType: keyboardType,
    ),
  );
}

class _EditValueDialog extends StatefulWidget {
  const _EditValueDialog({
    required this.title,
    required this.initial,
    required this.hint,
    required this.keyboardType,
  });

  final String title;
  final String initial;
  final String? hint;
  final TextInputType keyboardType;

  @override
  State<_EditValueDialog> createState() => _EditValueDialogState();
}

class _EditValueDialogState extends State<_EditValueDialog> {
  late final TextEditingController _controller =
      TextEditingController(text: widget.initial);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.title),
      content: TextField(
        controller: _controller,
        autofocus: true,
        keyboardType: widget.keyboardType,
        decoration: InputDecoration(hintText: widget.hint),
        onSubmitted: (v) => Navigator.pop(context, v),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        TextButton(
          onPressed: () => Navigator.pop(context, _controller.text),
          child: const Text('Save'),
        ),
      ],
    );
  }
}
