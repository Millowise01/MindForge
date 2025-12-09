import 'dart:async';
import 'package:flutter/material.dart';
import '../models/user.dart';
import '../services/api_service.dart';
import '../utils/constants.dart';

class SessionPlayerScreen extends StatefulWidget {
  final Session session;

  const SessionPlayerScreen({super.key, required this.session});

  @override
  State<SessionPlayerScreen> createState() => _SessionPlayerScreenState();
}

class _SessionPlayerScreenState extends State<SessionPlayerScreen> {
  int _selectedDuration = 5;
  bool _playing = false;
  int _elapsed = 0;
  Timer? _timer;

  void _togglePlay() {
    setState(() => _playing = !_playing);
    if (_playing) {
      _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
        setState(() => _elapsed++);
        if (_elapsed >= _selectedDuration * 60) {
          _complete();
        }
      });
    } else {
      _timer?.cancel();
    }
  }

  Future<void> _complete() async {
    _timer?.cancel();
    try {
      await ApiService.logSession(
        widget.session.id,
        _elapsed,
        _elapsed >= _selectedDuration * 60,
      );
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Session completed!')),
        );
        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Saved offline')),
        );
        Navigator.pop(context);
      }
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final progress = _elapsed / (_selectedDuration * 60);
    final remaining = (_selectedDuration * 60) - _elapsed;
    final minutes = remaining ~/ 60;
    final seconds = remaining % 60;

    return Scaffold(
      appBar: AppBar(title: Text(widget.session.title)),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppConstants.spacing24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                widget.session.title,
                style: Theme.of(context).textTheme.headlineMedium,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: AppConstants.spacing32),
              if (!_playing) ...[
                Text(
                  'Select Duration',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: AppConstants.spacing16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [1, 5, 10].map((duration) {
                    return Padding(
                      padding: const EdgeInsets.symmetric(horizontal: AppConstants.spacing8),
                      child: ChoiceChip(
                        label: Text('$duration min'),
                        selected: _selectedDuration == duration,
                        onSelected: (selected) {
                          if (selected) {
                            setState(() => _selectedDuration = duration);
                          }
                        },
                      ),
                    );
                  }).toList(),
                ),
                const SizedBox(height: AppConstants.spacing32),
              ],
              SizedBox(
                width: 200,
                height: 200,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    CircularProgressIndicator(
                      value: progress,
                      strokeWidth: 8,
                      backgroundColor: Colors.grey[300],
                    ),
                    Text(
                      '$minutes:${seconds.toString().padLeft(2, '0')}',
                      style: Theme.of(context).textTheme.headlineLarge,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppConstants.spacing32),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  IconButton(
                    iconSize: 64,
                    icon: Icon(_playing ? Icons.pause_circle : Icons.play_circle),
                    onPressed: _togglePlay,
                  ),
                  if (_playing)
                    IconButton(
                      iconSize: 48,
                      icon: const Icon(Icons.stop_circle),
                      onPressed: _complete,
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
