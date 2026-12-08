import 'package:flutter/material.dart';

import '../../core/format/date_label.dart';

/// A read-only field that opens the date picker, then the time picker (R24).
class SessionDateField extends StatefulWidget {
  const SessionDateField({
    super.key,
    required this.value,
    required this.onChanged,
    required this.validator,
  });

  final DateTime? value;
  final ValueChanged<DateTime> onChanged;
  final FormFieldValidator<DateTime> validator;

  @override
  State<SessionDateField> createState() => _SessionDateFieldState();
}

class _SessionDateFieldState extends State<SessionDateField> {
  late final _controller = TextEditingController(text: _label(widget.value));

  static String _label(DateTime? d) => d == null ? '' : DateLabel.of(d);

  @override
  void didUpdateWidget(SessionDateField oldWidget) {
    super.didUpdateWidget(oldWidget);
    _controller.text = _label(widget.value);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _pick() async {
    final now = DateTime.now();
    final initial = widget.value ?? now.add(const Duration(days: 1));
    final date = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(now.year - 1),
      lastDate: DateTime(now.year + 2),
    );
    if (date == null || !mounted) return; // Cancel → keep the old value
    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(initial),
    );
    if (time == null) return;
    widget.onChanged(
      DateTime(date.year, date.month, date.day, time.hour, time.minute),
    );
  }

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: _controller,
      readOnly: true,
      onTap: _pick,
      validator: (_) => widget.validator(widget.value),
      decoration: const InputDecoration(
        labelText: 'Дата и время сеанса',
        prefixIcon: Icon(Icons.calendar_month),
        border: OutlineInputBorder(),
      ),
    );
  }
}
