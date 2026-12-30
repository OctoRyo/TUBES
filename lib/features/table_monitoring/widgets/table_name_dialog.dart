import 'package:flutter/material.dart';
import 'package:tracko/core/constants/app_colors.dart';
import 'package:tracko/core/utils/app_localization.dart';

class TableNameDialog extends StatefulWidget {
  final String title;
  final String initialName;

  const TableNameDialog({
    super.key,
    required this.title,
    this.initialName = '',
  });

  static Future<String?> show(
    BuildContext context, {
    required String title,
    String initialName = '',
  }) {
    return showDialog<String>(
      context: context,
      builder: (_) => TableNameDialog(title: title, initialName: initialName),
    );
  }

  @override
  State<TableNameDialog> createState() => _TableNameDialogState();
}

class _TableNameDialogState extends State<TableNameDialog> {
  late final TextEditingController _textController;
  String? _errorText;

  @override
  void initState() {
    super.initState();
    _textController = TextEditingController(text: widget.initialName);
  }

  @override
  void dispose() {
    _textController.dispose();
    super.dispose();
  }

  void _submit(AppLocalizations localization) {
    final value = _textController.text.trim();
    if (value.isEmpty) {
      setState(() {
        _errorText = localization.translate('table_name_required');
      });
      return;
    }
    Navigator.of(context).pop(value);
  }

  @override
  Widget build(BuildContext context) {
    final localization = AppLocalizations.of(context)!;

    return AlertDialog(
      title: Text(widget.title),
      content: TextField(
        controller: _textController,
        autofocus: true,
        textCapitalization: TextCapitalization.words,
        decoration: InputDecoration(
          hintText: localization.translate('table_name_hint'),
          errorText: _errorText,
          border: const OutlineInputBorder(),
        ),
        onChanged: (_) {
          if (_errorText != null) {
            setState(() => _errorText = null);
          }
        },
        onSubmitted: (_) => _submit(localization),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(localization.translate('cancel')),
        ),
        ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.primary,
            foregroundColor: AppColors.textWhite,
          ),
          onPressed: () => _submit(localization),
          child: Text(localization.translate('save')),
        ),
      ],
    );
  }
}
