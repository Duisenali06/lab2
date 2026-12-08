import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../core/api/api_exception.dart';
import '../../core/widgets/confirm_dialog.dart';
import '../../core/widgets/error_view.dart';
import 'booking.dart';
import 'booking_form_args.dart';
import 'booking_format.dart';
import 'booking_status.dart';
import 'booking_validators.dart';
import 'bookings_notifier.dart';
import 'session_date_field.dart';

/// Create and edit, one screen (R24, R25, R26).
/// Pops with the saved Booking; back pops with null.
class BookingFormScreen extends StatefulWidget {
  const BookingFormScreen({super.key, required this.args});

  final BookingFormArgs args;

  @override
  State<BookingFormScreen> createState() => _BookingFormScreenState();
}

class _BookingFormScreenState extends State<BookingFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final Booking? _existing = widget.args.existing;

  // Controllers live in State and are disposed below.
  late final _seats = TextEditingController(text: '${_existing?.seats ?? 1}');
  late final _price = TextEditingController(
    text: (_existing?.price ?? 2500).toStringAsFixed(0),
  );
  late final _note = TextEditingController(text: _existing?.note ?? '');
  late DateTime? _date = _existing?.sessionDate;
  late BookingFormat _format = _existing?.format ?? BookingFormat.standard;
  late BookingStatus _status = _existing?.status ?? BookingStatus.booked;

  bool _dirty = false;
  bool _saving = false;

  @override
  void dispose() {
    _seats.dispose();
    _price.dispose();
    _note.dispose();
    super.dispose();
  }

  void _changed() {
    if (!_dirty) setState(() => _dirty = true);
  }

  Booking _draft(DateTime date) {
    final note = _note.text.trim();
    return Booking(
      id: _existing?.id ?? '',
      movieId: widget.args.movieId,
      movieTitle: widget.args.movieTitle,
      sessionDate: date,
      seats: int.parse(_seats.text.trim()),
      format: _format,
      price: double.parse(_price.text.trim()),
      status: _status,
      createdAt: _existing?.createdAt ?? DateTime.now(),
      note: note.isEmpty ? null : note,
    );
  }

  Future<void> _save() async {
    final date = _date;
    if (!(_formKey.currentState?.validate() ?? false) || date == null) return;
    setState(() => _saving = true);
    final notifier = context.read<BookingsNotifier>();
    try {
      final saved = widget.args.isEdit
          ? await notifier.update(_draft(date))
          : await notifier.create(_draft(date));
      // Navigator.pop is not stopped by PopScope: Save never asks (R25).
      if (mounted) Navigator.pop(context, saved);
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() => _saving = false);
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(ErrorView.messageFor(e))));
    }
  }

  /// Back on a dirty form asks first; a clean form just closes (R25).
  Future<void> _onPopBlocked(bool didPop, Object? _) async {
    if (didPop) return;
    final leave = await ConfirmDialog.show(
      context,
      title: 'Выйти без сохранения?',
      message: 'Изменения в брони пропадут.',
      confirmLabel: 'Выйти',
    );
    if (leave && mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: !_dirty,
      onPopInvokedWithResult: _onPopBlocked,
      child: Scaffold(
        appBar: AppBar(
          title: Text(widget.args.isEdit ? 'Изменить бронь' : 'Новая бронь'),
        ),
        body: Form(
          key: _formKey,
          autovalidateMode: AutovalidateMode.onUserInteraction,
          onChanged: _changed,
          child: ListView(
            padding: const EdgeInsets.all(16),
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            children: [
              Text(
                widget.args.movieTitle,
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 16),
              ..._fields(),
              const SizedBox(height: 24),
              FilledButton.icon(
                onPressed: _saving ? null : _save,
                icon: _saving
                    ? const SizedBox.square(
                        dimension: 16,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.save),
                label: const Text('Сохранить'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  List<Widget> _fields() {
    const gap = SizedBox(height: 16);
    return [
      SessionDateField(
        value: _date,
        onChanged: (d) => setState(() {
          _date = d;
          _dirty = true;
        }),
        validator: (d) => BookingValidators.sessionDate(
          d,
          now: DateTime.now(),
          allowPast: widget.args.isEdit,
        ),
      ),
      gap,
      _numberField(_seats, 'Количество мест', BookingValidators.seats),
      gap,
      _numberField(_price, 'Цена одного места, ₸', BookingValidators.price),
      gap,
      DropdownButtonFormField<BookingFormat>(
        initialValue: _format,
        decoration: const InputDecoration(
          labelText: 'Формат',
          border: OutlineInputBorder(),
        ),
        items: [
          for (final f in BookingFormat.values)
            DropdownMenuItem(value: f, child: Text(f.code)),
        ],
        onChanged: (f) => setState(() => _format = f ?? _format),
      ),
      gap,
      DropdownButtonFormField<BookingStatus>(
        initialValue: _status,
        decoration: const InputDecoration(
          labelText: 'Статус',
          border: OutlineInputBorder(),
        ),
        items: [
          for (final s in BookingStatus.values)
            DropdownMenuItem(value: s, child: Text(s.label)),
        ],
        onChanged: (s) => setState(() => _status = s ?? _status),
      ),
      gap,
      TextFormField(
        controller: _note,
        maxLines: 3,
        maxLength: BookingValidators.maxNote,
        textInputAction: TextInputAction.done,
        onTapOutside: (_) => FocusScope.of(context).unfocus(),
        validator: BookingValidators.note,
        decoration: const InputDecoration(
          labelText: 'Заметка (необязательно)',
          border: OutlineInputBorder(),
        ),
      ),
    ];
  }

  Widget _numberField(
    TextEditingController controller,
    String label,
    FormFieldValidator<String> validator,
  ) {
    return TextFormField(
      controller: controller,
      keyboardType: TextInputType.number,
      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
      textInputAction: TextInputAction.next,
      onTapOutside: (_) => FocusScope.of(context).unfocus(),
      validator: validator,
      decoration: InputDecoration(
        labelText: label,
        border: const OutlineInputBorder(),
      ),
    );
  }
}
