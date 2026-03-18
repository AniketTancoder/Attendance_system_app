import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../theme/app_theme.dart';
import '../utils/app_constants.dart';

/// Splash Screen
/// Displays company logo, app name, loading indicator
/// Duration: 2-3 seconds
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  bool _navigated = false;
  bool _isLoading = true;
  double _loadingProgress = 0.0;
  final bool _isAdminMode = false;
  int _longPressCount = 0;
  DateTime? _longPressStartTime;

  @override
  void initState() {
    super.initState();
    _simulateLoading();
  }

  Future<void> _simulateLoading() async {
    // Simulate loading progress
    for (int i = 0; i <= 100; i += 10) {
      await Future.delayed(const Duration(milliseconds: 200));
      if (mounted) {
        setState(() {
          _loadingProgress = i / 100;
        });
      }
    }
    if (mounted) {
      setState(() {
        _isLoading = false;
      });
    }
  }

  void _handleLongPress() {
    final now = DateTime.now();
    if (_longPressStartTime == null) {
      _longPressStartTime = now;
      _longPressCount = 1;
    } else {
      final diff = now.difference(_longPressStartTime!);
      if (diff.inSeconds < 3) {
        _longPressCount++;
        if (_longPressCount >= 3) {
          _showAdminDialog();
          _longPressCount = 0;
          _longPressStartTime = null;
        }
      } else {
        _longPressCount = 1;
        _longPressStartTime = now;
      }
    }
  }

  void _showAdminDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Admin Access'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('Enter Admin PIN:'),
            const SizedBox(height: 16),
            const TextField(
              keyboardType: TextInputType.number,
              obscureText: true,
              decoration: InputDecoration(
                hintText: 'PIN',
                border: OutlineInputBorder(),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              // Show admin menu
              _showAdminMenu();
            },
            child: const Text('Submit'),
          ),
        ],
      ),
    );
  }

  void _showAdminMenu() {
    showModalBottomSheet(
      context: context,
      builder: (context) => Container(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'Admin Menu',
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 24),
            ListTile(
              leading: const Icon(Icons.devices),
              title: const Text('Device Settings'),
              onTap: () {
                Navigator.pop(context);
                // Open device settings
              },
            ),
            ListTile(
              leading: const Icon(Icons.exit_to_app),
              title: const Text('Exit Kiosk Mode'),
              onTap: () {
                Navigator.pop(context);
                // Exit kiosk mode
              },
            ),
            ListTile(
              leading: const Icon(Icons.settings),
              title: const Text('System Configuration'),
              onTap: () {
                Navigator.pop(context);
                // Open system config
              },
            ),
          ],
        ),
      ),
    );
  }

  void _navigateToMain() {
    if (!_navigated && mounted) {
      _navigated = true;
      Navigator.of(
        context,
      ).pushReplacementNamed(AppConstants.mainAttendanceScreen);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [AppTheme.primaryColor, Color(0xFF3b82f6)],
          ),
        ),
        child: SafeArea(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Company Logo with long press detection
              GestureDetector(
                onLongPress: _handleLongPress,
                child: Image.asset('assets/images/asdr_logo.png', width: 400),
              ),
              const SizedBox(height: 20),

              // App Title
              const Text(
                'Welcome to ASDR Infotech',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                  letterSpacing: 1,
                ),
              ),
              const Text(
                'Attendance System',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 18,
                  color: Colors.white70,
                  letterSpacing: 1,
                ),
              ),
              const SizedBox(height: 100),

              // Device Status Indicators
              Container(
                width: 800,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.grey.shade200,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: Colors.grey.shade400, width: 1),
                ),
                child: Column(
                  children: [
                    const Text(
                      'System Status',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Colors.black87,
                        letterSpacing: 1,
                      ),
                    ),
                    const SizedBox(height: 8),
                    // Camera Status
                    _StatusRow(
                      icon: Icons.camera_alt,
                      label: 'Camera',
                      isReady: true,
                    ),
                    const SizedBox(height: 4),
                    // Fingerprint Status
                    _StatusRow(
                      icon: Icons.fingerprint,
                      label: 'Fingerprint',
                      isReady: true,
                    ),
                    const SizedBox(height: 4),
                    // Internet Status
                    _StatusRow(
                      icon: Icons.wifi,
                      label: 'Internet',
                      isReady: true,
                      isOnline: true,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 100),

              // Get Started Button
              SizedBox(
                width: 400,
                child: ElevatedButton(
                  onPressed: _isLoading ? null : _navigateToMain,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.white,
                    foregroundColor: AppTheme.primaryColor,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 48,
                      vertical: 16,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    elevation: 4,
                  ),
                  child: const Text(
                    'Get Started',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 1,
                      color: AppTheme.primaryColor,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // Tablet Device Info Footer
              const Text(
                'Developed by ASDR INFOTECH with 2026 copyright',
                style: TextStyle(fontSize: 11, color: Colors.white38),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Status Row Widget for Device Status
class _StatusRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool isReady;
  final bool isOnline;

  const _StatusRow({
    required this.icon,
    required this.label,
    required this.isReady,
    this.isOnline = false,
  });

  @override
  Widget build(BuildContext context) {
    Color statusColor;
    String statusText;

    if (isOnline) {
      statusColor = Colors.green;
      statusText = 'Online';
    } else if (isReady) {
      statusColor = Colors.green;
      statusText = 'Ready';
    } else {
      statusColor = Colors.orange;
      statusText = 'Offline';
    }

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Row(
          children: [
            Icon(icon, color: Colors.black54, size: 20),
            const SizedBox(width: 8),
            Text(
              label,
              style: const TextStyle(color: Colors.black87, fontSize: 14),
            ),
          ],
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          decoration: BoxDecoration(
            color: statusColor.withValues(alpha: 0.2),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: statusColor, width: 1),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 8,
                height: 8,
                decoration: BoxDecoration(
                  color: statusColor,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 4),
              Text(
                statusText,
                style: TextStyle(
                  color: statusColor,
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
