import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'theme/app_theme.dart';
import 'screens/splash_screen.dart';
import 'screens/main_attendance_screen.dart';
import 'screens/face_scan_screen.dart';
import 'screens/fingerprint_scan_screen.dart';
import 'screens/success_screen.dart';
import 'screens/failure_screen.dart';
import 'screens/registration_screen.dart';
import 'screens/device_status_screen.dart';
import 'models/employee.dart';
import 'utils/app_constants.dart';
import 'services/local_storage_service.dart';
import 'services/kiosk_mode_service.dart';
import 'services/face_recognition_service.dart';
import 'services/fingerprint_service.dart';
import 'services/logger_service.dart';

void main() async {
  // Initialize logger first
  AppLogger.instance.initialize();
  AppLogger.instance.info(
    'Application starting...',
    source: AppLogger.sourceMain,
  );

  WidgetsFlutterBinding.ensureInitialized();

  // Set preferred orientations for tablets
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.landscapeLeft,
    DeviceOrientation.landscapeRight,
    DeviceOrientation.portraitUp,
  ]);

  // Set system UI overlay style
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.dark,
      systemNavigationBarColor: AppTheme.backgroundColor,
      systemNavigationBarIconBrightness: Brightness.dark,
    ),
  );

  // Initialize services
  try {
    AppLogger.instance.info(
      'Initializing LocalStorageService...',
      source: AppLogger.sourceMain,
    );
    await LocalStorageService.instance.init();
    AppLogger.instance.logServiceInit('LocalStorageService', true);

    AppLogger.instance.info(
      'Initializing KioskModeService...',
      source: AppLogger.sourceMain,
    );
    await KioskModeService.instance.enableKioskMode();
    AppLogger.instance.logServiceInit('KioskModeService', true);

    AppLogger.instance.info(
      'Initializing FaceRecognitionService...',
      source: AppLogger.sourceMain,
    );
    await FaceRecognitionService.instance.initialize();
    AppLogger.instance.logServiceInit('FaceRecognitionService', true);

    AppLogger.instance.info(
      'Initializing FingerprintService...',
      source: AppLogger.sourceMain,
    );
    await FingerprintService.instance.initializeScanner();
    AppLogger.instance.logServiceInit('FingerprintService', true);

    AppLogger.instance.info(
      'All services initialized successfully',
      source: AppLogger.sourceMain,
    );
  } catch (e, stackTrace) {
    AppLogger.instance.logError(
      'Service initialization error: $e',
      source: AppLogger.sourceMain,
      errorData: e,
      stackTrace: stackTrace,
    );
  }

  runApp(const SmartAttendanceApp());
}

/// Main Application Widget
class SmartAttendanceApp extends StatelessWidget {
  const SmartAttendanceApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: AppConstants.appName,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      initialRoute: AppConstants.splashScreen,
      onGenerateRoute: _generateRoute,
    );
  }

  Route<dynamic>? _generateRoute(RouteSettings settings) {
    switch (settings.name) {
      case AppConstants.splashScreen:
        return _buildRoute(const SplashScreen(), settings);

      case AppConstants.mainAttendanceScreen:
        return _buildRoute(const MainAttendanceScreen(), settings);

      case AppConstants.faceScanScreen:
        final employee = settings.arguments as Employee;
        return _buildRoute(FaceScanScreen(employee: employee), settings);

      case AppConstants.fingerprintScanScreen:
        final employee = settings.arguments as Employee;
        return _buildRoute(FingerprintScanScreen(employee: employee), settings);

      case AppConstants.successScreen:
        final employee = settings.arguments as Employee;
        return _buildRoute(SuccessScreen(employee: employee), settings);

      case AppConstants.failureScreen:
        final args = settings.arguments as Map<String, dynamic>;
        return _buildRoute(FailureScreen(args: args), settings);

      case AppConstants.registrationScreen:
        return _buildRoute(const RegistrationScreen(), settings);

      case AppConstants.deviceStatusScreen:
        return _buildRoute(const DeviceStatusScreen(), settings);

      default:
        return _buildRoute(const SplashScreen(), settings);
    }
  }

  Route<dynamic> _buildRoute(Widget page, RouteSettings settings) {
    return PageRouteBuilder(
      settings: settings,
      pageBuilder: (context, animation, secondaryAnimation) => page,
      transitionDuration: const Duration(milliseconds: 300),
      reverseTransitionDuration: const Duration(milliseconds: 300),
      transitionsBuilder: (context, animation, secondaryAnimation, child) {
        return FadeTransition(opacity: animation, child: child);
      },
    );
  }
}
