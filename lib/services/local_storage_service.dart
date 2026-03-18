import 'dart:convert';
import 'package:hive_flutter/hive_flutter.dart';
import '../models/employee.dart';
import '../models/attendance.dart';
import '../utils/app_constants.dart';
import 'logger_service.dart';

/// Local Storage Service for Hive database operations
class LocalStorageService {
  static LocalStorageService? _instance;
  static late Box<String> _employeesBox;
  static late Box<String> _attendanceBox;
  static late Box<dynamic> _settingsBox;

  LocalStorageService._();

  static LocalStorageService get instance {
    _instance ??= LocalStorageService._();
    return _instance!;
  }

  /// Initialize Hive database
  Future<void> init() async {
    AppLogger.instance.info(
      'Initializing Hive database...',
      source: AppLogger.sourceStorage,
    );

    await Hive.initFlutter();
    _employeesBox = await Hive.openBox<String>(AppConstants.employeesBox);
    _attendanceBox = await Hive.openBox<String>(AppConstants.attendanceBox);
    _settingsBox = await Hive.openBox(AppConstants.settingsBox);

    AppLogger.instance.info(
      'Hive database initialized successfully',
      source: AppLogger.sourceStorage,
      data: {
        'employeesBox': _employeesBox.length,
        'attendanceBox': _attendanceBox.length,
      },
    );
  }

  // ==================== Employee Operations ====================

  /// Save employee to local database
  Future<void> saveEmployee(Employee employee) async {
    AppLogger.instance.debug(
      'Saving employee: ${employee.employeeId}',
      source: AppLogger.sourceStorage,
    );

    final key = employee.employeeId;
    final value = jsonEncode(employee.toMap());
    await _employeesBox.put(key, value);

    AppLogger.instance.debug(
      'Employee saved: ${employee.employeeId}',
      source: AppLogger.sourceStorage,
    );
  }

  /// Get employee by ID
  Employee? getEmployee(String employeeId) {
    final value = _employeesBox.get(employeeId);
    if (value != null) {
      AppLogger.instance.debug(
        'Employee found: $employeeId',
        source: AppLogger.sourceStorage,
      );
      return Employee.fromMap(jsonDecode(value));
    }
    AppLogger.instance.debug(
      'Employee not found: $employeeId',
      source: AppLogger.sourceStorage,
    );
    return null;
  }

  /// Get all employees
  List<Employee> getAllEmployees() {
    final employees = <Employee>[];
    for (final key in _employeesBox.keys) {
      final value = _employeesBox.get(key);
      if (value != null) {
        employees.add(Employee.fromMap(jsonDecode(value)));
      }
    }

    AppLogger.instance.debug(
      'Retrieved ${employees.length} employees',
      source: AppLogger.sourceStorage,
    );

    return employees;
  }

  /// Check if employee exists
  bool employeeExists(String employeeId) {
    return _employeesBox.containsKey(employeeId);
  }

  /// Delete employee
  Future<void> deleteEmployee(String employeeId) async {
    AppLogger.instance.info(
      'Deleting employee: $employeeId',
      source: AppLogger.sourceStorage,
    );

    await _employeesBox.delete(employeeId);

    AppLogger.instance.info(
      'Employee deleted: $employeeId',
      source: AppLogger.sourceStorage,
    );
  }

  // ==================== Attendance Operations ====================

  /// Save attendance record
  Future<void> saveAttendance(Attendance attendance) async {
    AppLogger.instance.debug(
      'Saving attendance: ${attendance.id}',
      source: AppLogger.sourceStorage,
    );

    final key = attendance.id;
    final value = jsonEncode(attendance.toMap());
    await _attendanceBox.put(key, value);
  }

  /// Get attendance by ID
  Attendance? getAttendance(String id) {
    final value = _attendanceBox.get(id);
    if (value != null) {
      return Attendance.fromMap(jsonDecode(value));
    }
    return null;
  }

  /// Get today's attendance for an employee
  Attendance? getTodayAttendance(String employeeId) {
    final today = DateTime.now();
    final todayString =
        '${today.year}-${today.month.toString().padLeft(2, '0')}-${today.day.toString().padLeft(2, '0')}';

    for (final key in _attendanceBox.keys) {
      final value = _attendanceBox.get(key);
      if (value != null) {
        final attendance = Attendance.fromMap(jsonDecode(value));
        if (attendance.employeeId == employeeId &&
            attendance.dateString == todayString) {
          return attendance;
        }
      }
    }
    return null;
  }

  /// Get all attendance records for an employee
  List<Attendance> getAttendanceHistory(String employeeId) {
    final records = <Attendance>[];
    for (final key in _attendanceBox.keys) {
      final value = _attendanceBox.get(key);
      if (value != null) {
        final attendance = Attendance.fromMap(jsonDecode(value));
        if (attendance.employeeId == employeeId) {
          records.add(attendance);
        }
      }
    }
    // Sort by date descending
    records.sort((a, b) => b.date.compareTo(a.date));
    return records;
  }

  /// Get all attendance records
  List<Attendance> getAllAttendance() {
    final records = <Attendance>[];
    for (final key in _attendanceBox.keys) {
      final value = _attendanceBox.get(key);
      if (value != null) {
        records.add(Attendance.fromMap(jsonDecode(value)));
      }
    }
    return records;
  }

  // ==================== Settings Operations ====================

  /// Save setting
  Future<void> saveSetting(String key, dynamic value) async {
    await _settingsBox.put(key, value);
  }

  /// Get setting
  T? getSetting<T>(String key, {T? defaultValue}) {
    return _settingsBox.get(key, defaultValue: defaultValue) as T?;
  }

  /// Check if kiosk mode is enabled
  bool isKioskModeEnabled() {
    return _settingsBox.get(AppConstants.kioskEnabledKey, defaultValue: false)
        as bool;
  }

  /// Set kiosk mode
  Future<void> setKioskMode(bool enabled) async {
    await _settingsBox.put(AppConstants.kioskEnabledKey, enabled);
  }

  /// Clear all data
  Future<void> clearAllData() async {
    AppLogger.instance.warning(
      'Clearing all data from local storage',
      source: AppLogger.sourceStorage,
    );

    await _employeesBox.clear();
    await _attendanceBox.clear();
    await _settingsBox.clear();

    AppLogger.instance.info(
      'All data cleared successfully',
      source: AppLogger.sourceStorage,
    );
  }
}
