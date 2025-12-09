import 'package:flutter/material.dart';
import '../utils/constants.dart';
import '../utils/responsive.dart';
import '../utils/connection_test.dart';
import '../services/sync_service.dart';
import 'mood_screen.dart';
import 'sessions_screen.dart';
import 'game_screen.dart';
import 'sleep_screen.dart';
import 'profile_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  bool _isConnected = true;

  @override
  void initState() {
    super.initState();
    _checkConnection();
    SyncService.syncOfflineData();
  }

  Future<void> _checkConnection() async {
    final connected = await ConnectionTest.testBackendConnection();
    if (mounted) {
      setState(() => _isConnected = connected);
      if (!connected) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Offline mode - data will sync when connected'),
            duration: Duration(seconds: 3),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(AppConstants.appName),
        actions: [
          if (!_isConnected)
            const Padding(
              padding: EdgeInsets.all(8.0),
              child: Icon(Icons.cloud_off, color: Colors.orange),
            ),
          IconButton(
            icon: const Icon(Icons.person),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const ProfileScreen()),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: Responsive.getMaxWidth(context)),
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(AppConstants.spacing16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
              Text(
                'Today',
                style: Theme.of(context).textTheme.headlineMedium,
              ),
              const SizedBox(height: AppConstants.spacing24),
              _ActionCard(
                title: 'Check Your Mood',
                icon: Icons.mood,
                color: Colors.blue,
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const MoodScreen()),
                ),
              ),
              const SizedBox(height: AppConstants.spacing16),
              _ActionCard(
                title: 'Guided Session',
                icon: Icons.self_improvement,
                color: Colors.purple,
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const SessionsScreen()),
                ),
              ),
              const SizedBox(height: AppConstants.spacing16),
              _ActionCard(
                title: 'Memory Game',
                icon: Icons.psychology,
                color: Colors.orange,
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const GameScreen()),
                ),
              ),
              const SizedBox(height: AppConstants.spacing16),
              _ActionCard(
                title: 'Sleep Tools',
                icon: Icons.bedtime,
                color: Colors.indigo,
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const SleepScreen()),
                ),
              ),
              const SizedBox(height: AppConstants.spacing32),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(AppConstants.spacing16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Icon(Icons.emergency, color: Colors.red),
                          const SizedBox(width: AppConstants.spacing8),
                          Text(
                            'Need Help?',
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                        ],
                      ),
                      const SizedBox(height: AppConstants.spacing8),
                      const Text('Crisis Hotline: ${AppConstants.crisisHotline}'),
                      const Text('Crisis Text: ${AppConstants.crisisText}'),
                    ],
                  ),
                ),
              ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ActionCard extends StatelessWidget {
  final String title;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  const _ActionCard({
    required this.title,
    required this.icon,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: InkWell(
        onTap: onTap,
        child: Container(
          height: AppConstants.minTapTarget * 2,
          padding: const EdgeInsets.all(AppConstants.spacing16),
          child: Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: color.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(icon, color: color),
              ),
              const SizedBox(width: AppConstants.spacing16),
              Text(
                title,
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const Spacer(),
              const Icon(Icons.arrow_forward_ios),
            ],
          ),
        ),
      ),
    );
  }
}
