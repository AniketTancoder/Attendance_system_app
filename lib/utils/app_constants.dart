/// App Constants for Smart Attendance System
class AppConstants {
  AppConstants._();

  // App Info
  static const String appName = 'Smart Attendance System';
  static const String companyName = 'ASDR Solutions';
  static const String version = '1.0.0';

  // Hive Box Names
  static const String employeesBox = 'employees';
  static const String attendanceBox = 'attendance';
  static const String settingsBox = 'settings';

  // Timeouts
  static const int splashDuration = 2500; // milliseconds
  static const int animationDuration = 300;
  static const int successDisplayDuration = 3000; // milliseconds

  // Verification Thresholds
  static const double faceSimilarityThreshold = 0.75;
  static const double fingerprintSimilarityThreshold = 0.80;

  // Admin PIN for kiosk unlock
  static const String adminPin = '1234';
  static const int logoLongPressDuration = 5000; // milliseconds

  // Screen Names
  static const String splashScreen = '/';
  static const String mainAttendanceScreen = '/main';
  static const String faceScanScreen = '/face-scan';
  static const String fingerprintScanScreen = '/fingerprint-scan';
  static const String successScreen = '/success';
  static const String failureScreen = '/failure';
  static const String registrationScreen = '/registration';
  static const String deviceStatusScreen = '/device-status';

  // Database Keys
  static const String employeeIdKey = 'employee_id';
  static const String employeeNameKey = 'employee_name';
  static const String employeeDesignationKey = 'designation';
  static const String faceVectorKey = 'face_vector';
  static const String fingerprintTemplateKey = 'fingerprint_template';
  static const String checkInTimeKey = 'check_in_time';
  static const String checkOutTimeKey = 'check_out_time';
  static const String dateKey = 'date';

  // Kiosk Mode
  static const String kioskEnabledKey = 'kiosk_enabled';
  static const String lastSyncKey = 'last_sync';

  // Device Status
  static const String cameraStatusKey = 'camera_status';
  static const String fingerprintStatusKey = 'fingerprint_status';
  static const String serverStatusKey = 'server_status';
}
