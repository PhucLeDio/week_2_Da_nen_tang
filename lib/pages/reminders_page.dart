import 'package:flutter/material.dart';
import 'package:permission_handler/permission_handler.dart';
import '../services/notification_service.dart';

class RemindersPage extends StatefulWidget {
  const RemindersPage({super.key});

  @override
  State<RemindersPage> createState() => _RemindersPageState();
}

class _RemindersPageState extends State<RemindersPage> {
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _bodyController = TextEditingController();
  DateTime? _scheduledAt;
  int _idCounter = 0;

  @override
  void dispose() {
    _titleController.dispose();
    _bodyController.dispose();
    super.dispose();
  }

  Future<void> _pickDateTime() async {
    final now = DateTime.now();
    final date = await showDatePicker(context: context, firstDate: now, lastDate: DateTime(now.year + 2), initialDate: now);
    if (date == null) return;
    final time = await showTimePicker(context: context, initialTime: TimeOfDay.fromDateTime(now.add(const Duration(minutes: 1))));
    if (time == null) return;
    setState(() {
      _scheduledAt = DateTime(date.year, date.month, date.day, time.hour, time.minute);
    });
  }

  Future<void> _schedule() async {
    if (_scheduledAt == null) return;
    final status = await Permission.notification.request();
    if (!status.isGranted) return;
    await NotificationService.instance.scheduleNotification(
      id: _idCounter++,
      title: _titleController.text.trim().isEmpty ? 'Reminder' : _titleController.text.trim(),
      body: _bodyController.text.trim(),
      when: _scheduledAt!,
    );
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Reminder scheduled')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Create Reminder', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          TextField(controller: _titleController, decoration: const InputDecoration(labelText: 'Title')),
          const SizedBox(height: 8),
          TextField(controller: _bodyController, decoration: const InputDecoration(labelText: 'Body')),
          const SizedBox(height: 8),
          Row(
            children: [
              ElevatedButton.icon(
                onPressed: _pickDateTime,
                icon: const Icon(Icons.schedule),
                label: const Text('Pick Date & Time'),
              ),
              const SizedBox(width: 12),
              Text(_scheduledAt == null ? 'Not set' : _scheduledAt.toString()),
            ],
          ),
          const Spacer(),
          Align(
            alignment: Alignment.bottomRight,
            child: ElevatedButton.icon(
              onPressed: _schedule,
              icon: const Icon(Icons.notifications_active),
              label: const Text('Schedule Reminder'),
            ),
          )
        ],
      ),
    );
  }
}


