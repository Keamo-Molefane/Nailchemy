import 'package:flutter/material.dart';

import '../constants/app_constants.dart';
import '../models/appointment.dart';
import '../services/database_service.dart';
import '../theme/app_colors.dart';

class AddAppointmentPage extends StatefulWidget {
  const AddAppointmentPage({super.key});

  @override
  State<AddAppointmentPage> createState() => _AddAppointmentPageState();
}

class _AddAppointmentPageState extends State<AddAppointmentPage> {
  final _formKey = GlobalKey<FormState>();
  final _clientNameController = TextEditingController();
  final _descriptionController = TextEditingController();

  int _price = AppConstants.priceOptions.first;
  String _nailLength = AppConstants.nailLengthOptions.first;
  DateTime _date = DateTime.now();
  TimeOfDay _time = TimeOfDay.now();

  bool _saving = false;

  @override
  void dispose() {
    _clientNameController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime.now().subtract(const Duration(days: 1)),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (picked != null) {
      setState(() => _date = picked);
    }
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(context: context, initialTime: _time);
    if (picked != null) {
      setState(() => _time = picked);
    }
  }

  // Backup for keyboards that ignore the capitalisation hint.
  String _capitalised(String text) =>
      text.isEmpty ? text : text[0].toUpperCase() + text.substring(1);

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _saving = true);

    final dateTime = DateTime(
      _date.year,
      _date.month,
      _date.day,
      _time.hour,
      _time.minute,
    );

    final appointment = Appointment(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      clientName: _clientNameController.text.trim(),
      price: _price,
      description: _capitalised(_descriptionController.text.trim()),
      nailLength: _nailLength,
      dateTime: dateTime,
      status: AppointmentStatus.upcoming,
    );

    await DatabaseService.instance.addAppointment(appointment);

    if (!mounted) return;

    ScaffoldMessenger.of(context)
        .showSnackBar(const SnackBar(content: Text('Appointment saved 💅🏽')));
    Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    final dateLabel = '${_date.day}/${_date.month}/${_date.year}';

    return Scaffold(
      appBar: AppBar(title: const Text('Add Appointment')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            TextFormField(
              controller: _clientNameController,
              decoration: const InputDecoration(labelText: 'Client name'),
              textCapitalization: TextCapitalization.words,
              validator: (value) => (value == null || value.trim().isEmpty)
                  ? 'Please enter a client name'
                  : null,
            ),
            const SizedBox(height: 20),
            Text('Price', style: Theme.of(context).textTheme.titleSmall),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              children: AppConstants.priceOptions.map((price) {
                final selected = _price == price;
                return ChoiceChip(
                  label: Text('R$price'),
                  selected: selected,
                  selectedColor: AppColors.deepMauve,
                  checkmarkColor: AppColors.softBlush,
                  labelStyle: TextStyle(
                    color: selected ? Colors.white : AppColors.deepPlum,
                  ),
                  onSelected: (_) => setState(() => _price = price),
                );
              }).toList(),
            ),
            const SizedBox(height: 20),
            Text('Nail length', style: Theme.of(context).textTheme.titleSmall),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              children: AppConstants.nailLengthOptions.map((length) {
                final selected = _nailLength == length;
                return ChoiceChip(
                  label: Text(length),
                  selected: selected,
                  selectedColor: AppColors.deepMauve,
                  checkmarkColor: AppColors.softBlush,
                  labelStyle: TextStyle(
                    color: selected ? Colors.white : AppColors.deepPlum,
                  ),
                  onSelected: (_) => setState(() => _nailLength = length),
                );
              }).toList(),
            ),
            const SizedBox(height: 20),
            TextFormField(
              controller: _descriptionController,
              decoration: const InputDecoration(
                labelText: 'Description / design',
                hintText: 'e.g. Chrome French tips',
              ),
              maxLines: 3,
              textCapitalization: TextCapitalization.sentences,
              validator: (value) => (value == null || value.trim().isEmpty)
                  ? 'Please add a description'
                  : null,
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: _pickDate,
                    icon: const Icon(Icons.calendar_today, size: 18),
                    label: Text(dateLabel),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: _pickTime,
                    icon: const Icon(Icons.access_time, size: 18),
                    label: Text(_time.format(context)),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 32),
            FilledButton(
              onPressed: _saving ? null : _save,
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.deepMauve,
                padding: const EdgeInsets.symmetric(vertical: 14),
              ),
              child: _saving
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : const Text('Save appointment'),
            ),
          ],
        ),
      ),
    );
  }
}
