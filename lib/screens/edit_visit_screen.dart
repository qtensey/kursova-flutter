import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:uuid/uuid.dart';
import '../models/visit_model.dart';
import '../providers/visit_provider.dart';

class EditVisitScreen extends StatefulWidget {
  final Visit? visit;

  const EditVisitScreen({Key? key, this.visit}) : super(key: key);

  @override
  _EditVisitScreenState createState() => _EditVisitScreenState();
}

class _EditVisitScreenState extends State<EditVisitScreen> {
  final _formKey = GlobalKey<FormState>();

  late TextEditingController _doctorController;
  late TextEditingController _specialtyController;
  late TextEditingController _notesController;
  late DateTime _selectedDate;

  @override
  void initState() {
    super.initState();
    _doctorController = TextEditingController(text: widget.visit?.doctorName ?? '');
    _specialtyController = TextEditingController(text: widget.visit?.specialty ?? '');
    _notesController = TextEditingController(text: widget.visit?.notes ?? '');
    _selectedDate = widget.visit?.date ?? DateTime.now();
  }

  @override
  void dispose() {
    _doctorController.dispose();
    _specialtyController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _pickDateTime() async {
    final date = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (date == null) return;

    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(_selectedDate),
    );
    if (time == null) return;

    setState(() {
      _selectedDate = DateTime(
          date.year, date.month, date.day, time.hour, time.minute
      );
    });
  }

  void _saveForm() {
    if (_formKey.currentState!.validate()) {
      final newVisit = Visit(
        id: widget.visit?.id ?? const Uuid().v4(),
        doctorName: _doctorController.text,
        specialty: _specialtyController.text,
        date: _selectedDate,
        notes: _notesController.text,
      );

      final provider = Provider.of<VisitProvider>(context, listen: false);

      if (widget.visit == null) {
        provider.addVisit(newVisit);
      } else {
        provider.updateVisit(newVisit);
      }

      Navigator.of(context).pop();
    }
  }

  void _deleteVisit() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Видалити запис?'),
        content: const Text('Цю дію не можна буде скасувати.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Ні'),
          ),
          TextButton(
            onPressed: () {
              Navigator.of(ctx).pop();
              if (widget.visit != null) {
                Provider.of<VisitProvider>(context, listen: false)
                    .deleteVisit(widget.visit!.id);
                Navigator.of(context).pop();
              }
            },
            child: const Text('Так, видалити', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => FocusScope.of(context).unfocus(),
      child: Scaffold(
        appBar: AppBar(
          title: Text(widget.visit == null ? 'Новий запис' : 'Редагування'),
          actions: [
            if (widget.visit != null)
              IconButton(
                icon: const Icon(Icons.delete, color: Colors.redAccent),
                onPressed: _deleteVisit,
              ),
          ],
        ),
        body: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Form(
            key: _formKey,
            child: ListView(
              children: [
                TextFormField(
                  controller: _specialtyController,
                  textInputAction: TextInputAction.next,
                  decoration: const InputDecoration(
                    labelText: 'Спеціалізація (напр. Окуліст)',
                  ),
                  validator: (val) => val!.isEmpty ? 'Введіть спеціалізацію' : null,
                ),

                const SizedBox(height: 20), // Відступ збережено

                TextFormField(
                  controller: _doctorController,
                  textInputAction: TextInputAction.next,
                  decoration: const InputDecoration(
                    labelText: 'Лікар / Клініка',
                  ),
                  validator: (val) => val!.isEmpty ? 'Введіть ім\'я лікаря' : null,
                ),

                const SizedBox(height: 20),

                // Вибір дати без фону
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(
                    'Дата: ${DateFormat('dd.MM.yyyy HH:mm').format(_selectedDate)}',
                    style: const TextStyle(fontSize: 16),
                  ),
                  trailing: const Icon(Icons.calendar_today),
                  onTap: _pickDateTime,
                ),

                const SizedBox(height: 20),

                TextFormField(
                  controller: _notesController,
                  decoration: const InputDecoration(
                    labelText: 'Рекомендації / Діагноз',
                    alignLabelWithHint: true,
                    border: OutlineInputBorder(), // Рамка для великого текстового поля
                  ),
                  maxLines: 5,
                  keyboardType: TextInputType.multiline,
                ),

                const SizedBox(height: 30),

                ElevatedButton(
                  onPressed: _saveForm,
                  child: const Text('Зберегти', style: TextStyle(fontSize: 18)),
                  style: ElevatedButton.styleFrom(padding: const EdgeInsets.all(12)),
                )
              ],
            ),
          ),
        ),
      ),
    );
  }
}