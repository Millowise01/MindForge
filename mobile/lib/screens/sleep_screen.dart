import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/user.dart';
import '../services/api_service.dart';
import '../services/storage_service.dart';
import '../utils/constants.dart';

class SleepScreen extends StatefulWidget {
  const SleepScreen({super.key});

  @override
  State<SleepScreen> createState() => _SleepScreenState();
}

class _SleepScreenState extends State<SleepScreen> {
  DateTime _selectedDate = DateTime.now();
  int? _quality;
  double? _hours;
  final _notesController = TextEditingController();
  bool _loading = false;

  Future<void> _submit() async {
    if (_quality == null || _hours == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter quality and hours')),
      );
      return;
    }

    setState(() => _loading = true);
    final entry = SleepEntry(
      sleepDate: _selectedDate,
      quality: _quality,
      hours: _hours,
      notes: _notesController.text.isEmpty ? null : _notesController.text,
    );

    try {
      await ApiService.createSleepEntry(entry);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Sleep entry saved')),
        );
        Navigator.pop(context);
      }
    } catch (e) {
      await StorageService.saveSleepOffline(entry);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Saved offline')),
        );
        Navigator.pop(context);
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Sleep Diary')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppConstants.spacing16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Sleep Date',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: AppConstants.spacing8),
              ListTile(
                title: Text(DateFormat('MMM dd, yyyy').format(_selectedDate)),
                trailing: const Icon(Icons.calendar_today),
                onTap: () async {
                  final date = await showDatePicker(
                    context: context,
                    initialDate: _selectedDate,
                    firstDate: DateTime.now().subtract(const Duration(days: 30)),
                    lastDate: DateTime.now(),
                  );
                  if (date != null) {
                    setState(() => _selectedDate = date);
                  }
                },
              ),
              const SizedBox(height: AppConstants.spacing24),
              Text(
                'Sleep Quality',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: AppConstants.spacing8),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: List.generate(5, (index) {
                  final level = index + 1;
                  return GestureDetector(
                    onTap: () => setState(() => _quality = level),
                    child: Container(
                      width: 56,
                      height: 56,
                      decoration: BoxDecoration(
                        color: _quality == level
                            ? Theme.of(context).primaryColor.withOpacity(0.2)
                            : null,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                          color: _quality == level
                              ? Theme.of(context).primaryColor
                              : Colors.grey,
                        ),
                      ),
                      child: Center(child: Text('$level')),
                    ),
                  );
                }),
              ),
              const SizedBox(height: AppConstants.spacing24),
              Text(
                'Hours Slept',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: AppConstants.spacing8),
              Slider(
                value: _hours ?? 7.0,
                min: 0,
                max: 12,
                divisions: 24,
                label: _hours?.toStringAsFixed(1) ?? '7.0',
                onChanged: (value) => setState(() => _hours = value),
              ),
              Text(
                '${_hours?.toStringAsFixed(1) ?? '7.0'} hours',
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: AppConstants.spacing24),
              TextField(
                controller: _notesController,
                decoration: const InputDecoration(
                  labelText: 'Notes (optional)',
                  border: OutlineInputBorder(),
                  hintText: 'How did you sleep?',
                ),
                maxLines: 3,
              ),
              const SizedBox(height: AppConstants.spacing24),
              SizedBox(
                width: double.infinity,
                height: AppConstants.minTapTarget,
                child: ElevatedButton(
                  onPressed: _loading ? null : _submit,
                  child: const Text('Save Sleep Entry'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
