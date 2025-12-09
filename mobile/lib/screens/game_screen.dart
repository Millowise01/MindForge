import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import '../models/user.dart';
import '../services/api_service.dart';
import '../services/storage_service.dart';
import '../utils/constants.dart';

class GameScreen extends StatefulWidget {
  const GameScreen({super.key});

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> {
  final _random = Random();
  List<int> _pattern = [];
  List<int> _userInput = [];
  bool _showingPattern = false;
  bool _gameActive = false;
  int _score = 0;
  int _level = 1;
  int _startTime = 0;

  void _startGame() {
    setState(() {
      _score = 0;
      _level = 1;
      _gameActive = true;
      _startTime = DateTime.now().millisecondsSinceEpoch;
    });
    _nextRound();
  }

  void _nextRound() {
    setState(() {
      _pattern = List.generate(3 + _level, (_) => _random.nextInt(9));
      _userInput = [];
      _showingPattern = true;
    });

    Timer(const Duration(seconds: 2), () {
      if (mounted) setState(() => _showingPattern = false);
    });
  }

  void _onTileTap(int index) {
    if (_showingPattern || !_gameActive) return;

    setState(() => _userInput.add(index));

    if (_userInput.length == _pattern.length) {
      if (_userInput.toString() == _pattern.toString()) {
        setState(() {
          _score += 100 * _level;
          _level++;
        });
        Timer(const Duration(milliseconds: 500), _nextRound);
      } else {
        _endGame();
      }
    }
  }

  Future<void> _endGame() async {
    setState(() => _gameActive = false);
    final duration = (DateTime.now().millisecondsSinceEpoch - _startTime) ~/ 1000;
    
    final score = GameScore(
      gameType: 'pattern_memory',
      score: _score,
      durationSeconds: duration,
      metadata: {'level': _level, 'accuracy': _score / (_level * 100)},
    );

    try {
      await ApiService.saveGameScore(score);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Score saved: $_score')),
        );
      }
    } catch (e) {
      await StorageService.saveGameScoreOffline(score);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Score saved offline')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Pattern Memory'),
        actions: [
          if (_gameActive)
            Padding(
              padding: const EdgeInsets.all(AppConstants.spacing16),
              child: Center(child: Text('Score: $_score')),
            ),
        ],
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppConstants.spacing16),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (!_gameActive) ...[
                Text(
                  'Pattern Memory Game',
                  style: Theme.of(context).textTheme.headlineMedium,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: AppConstants.spacing16),
                const Text(
                  'Watch the pattern, then repeat it!',
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: AppConstants.spacing32),
                if (_score > 0) ...[
                  Text(
                    'Final Score: $_score',
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                  const SizedBox(height: AppConstants.spacing16),
                ],
                SizedBox(
                  width: double.infinity,
                  height: AppConstants.minTapTarget,
                  child: ElevatedButton(
                    onPressed: _startGame,
                    child: Text(_score > 0 ? 'Play Again' : 'Start Game'),
                  ),
                ),
              ] else ...[
                Text(
                  _showingPattern ? 'Watch!' : 'Your Turn',
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
                const SizedBox(height: AppConstants.spacing32),
                GridView.builder(
                  shrinkWrap: true,
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 3,
                    crossAxisSpacing: AppConstants.spacing8,
                    mainAxisSpacing: AppConstants.spacing8,
                  ),
                  itemCount: 9,
                  itemBuilder: (context, index) {
                    final isPattern = _showingPattern && _pattern.contains(index);
                    final isUserInput = _userInput.contains(index);
                    
                    return GestureDetector(
                      onTap: () => _onTileTap(index),
                      child: Container(
                        decoration: BoxDecoration(
                          color: isPattern || isUserInput
                              ? Theme.of(context).primaryColor
                              : Colors.grey[300],
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                    );
                  },
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
