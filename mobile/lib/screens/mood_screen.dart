import 'package:flutter/material.dart';
import '../models/user.dart';
import '../services/api_service.dart';
import '../services/storage_service.dart';
import '../utils/constants.dart';

class MoodScreen extends StatefulWidget {
  const MoodScreen({super.key});

  @override
  State<MoodScreen> createState() => _MoodScreenState();
}

class _MoodScreenState extends State<MoodScreen> {
  int? _selectedMood;
  final _selectedTags = <String>[];
  final _noteController = TextEditingController();
  bool _loading = false;
  List<MoodEntry> _history = [];

  final _availableTags = [
    'calm', 'anxious', 'happy', 'sad', 'focused', 'tired',
    'energetic', 'stressed', 'peaceful', 'overwhelmed'
  ];

  @override
  void initState() {
    super.initState();
    _loadHistory();
  }

  Future<void> _loadHistory() async {
    try {
      final entries = await ApiService.getMoodEntries(limit: 7);
      setState(() => _history = entries);
    } catch (e) {
      // Offline mode
    }
  }

  Future<void> _submit() async {
    if (_selectedMood == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select a mood')),
      );
      return;
    }

    setState(() => _loading = true);
    final entry = MoodEntry(
      moodLevel: _selectedMood!,
      tags: _selectedTags,
      note: _noteController.text.isEmpty ? null : _noteController.text,
    );

    try {
      await ApiService.createMoodEntry(entry);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Mood saved')),
        );
        Navigator.pop(context);
      }
    } catch (e) {
      await StorageService.saveMoodOffline(entry);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Saved offline, will sync later')),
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
      appBar: AppBar(title: const Text('Mood Check')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppConstants.spacing16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'How are you feeling?',
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              const SizedBox(height: AppConstants.spacing24),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: List.generate(5, (index) {
                  final level = index + 1;
                  return GestureDetector(
                    onTap: () => setState(() => _selectedMood = level),
                    child: Container(
                      width: 56,
                      height: 56,
                      decoration: BoxDecoration(
                        color: _selectedMood == level
                            ? Theme.of(context).primaryColor.withOpacity(0.2)
                            : null,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                          color: _selectedMood == level
                              ? Theme.of(context).primaryColor
                              : Colors.grey,
                        ),
                      ),
                      child: Center(
                        child: Text(
                          MoodLevel.emoji(level),
                          style: const TextStyle(fontSize: 32),
                        ),
                      ),
                    ),
                  );
                }),
              ),
              const SizedBox(height: AppConstants.spacing24),
              Text(
                'Add tags (optional)',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: AppConstants.spacing8),
              Wrap(
                spacing: AppConstants.spacing8,
                children: _availableTags.map((tag) {
                  final selected = _selectedTags.contains(tag);
                  return FilterChip(
                    label: Text(tag),
                    selected: selected,
                    onSelected: (value) {
                      setState(() {
                        if (value && _selectedTags.length < 2) {
                          _selectedTags.add(tag);
                        } else {
                          _selectedTags.remove(tag);
                        }
                      });
                    },
                  );
                }).toList(),
              ),
              const SizedBox(height: AppConstants.spacing24),
              TextField(
                controller: _noteController,
                decoration: const InputDecoration(
                  labelText: 'Note (optional)',
                  border: OutlineInputBorder(),
                  hintText: 'How was your day?',
                ),
                maxLines: 3,
              ),
              const SizedBox(height: AppConstants.spacing24),
              SizedBox(
                width: double.infinity,
                height: AppConstants.minTapTarget,
                child: ElevatedButton(
                  onPressed: _loading ? null : _submit,
                  child: const Text('Save Mood'),
                ),
              ),
              if (_history.isNotEmpty) ...[
                const SizedBox(height: AppConstants.spacing32),
                Text(
                  'Recent Entries',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: AppConstants.spacing8),
                ..._history.map((entry) => Card(
                      child: ListTile(
                        leading: Text(
                          MoodLevel.emoji(entry.moodLevel),
                          style: const TextStyle(fontSize: 24),
                        ),
                        title: Text(entry.tags.join(', ')),
                        subtitle: entry.note != null ? Text(entry.note!) : null,
                      ),
                    )),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
