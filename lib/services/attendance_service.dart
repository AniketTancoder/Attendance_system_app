import 'package:uuid/uuid.dart';
import '../models/employee.dart';
import '../models/attendance.dart';
import 'local_storage_service.dart';
import 'logger_service.dart';

/// Attendance Service
/// Handles attendance recording logic
class AttendanceService {
  static AttendanceService? _instance;
  final LocalStorageService _storage = LocalStorageService.instance;
  final Uuid _uuid = const Uuid();

  AttendanceService._();

  static AttendanceService get instance {
    _instance ??= AttendanceService._();
    return _instance!;
  }

  /// Record attendance for an employee
  /// If check-in exists for today, creates check-out
  /// Otherwise creates check-in
  Future<AttendanceRecordResult> recordAttendance(Employee employee) async {
    AppLogger.instance.info(
      'Recording attendance for employee: ${employee.employeeId}',
      source: AppLogger.sourceAttendance,
    );

    try {
      // Check if attendance already exists for today
      final existingAttendance = _storage.getTodayAttendance(
        employee.employeeId,
      );

      if (existingAttendance != null) {
        // Already checked in - record check-out
        AppLogger.instance.info(
          'Existing check-in found, recording check-out',
          source: AppLogger.sourceAttendance,
        );
        return await _recordCheckOut(employee, existingAttendance);
      } else {
        // No check-in today - record check-in
        AppLogger.instance.info(
          'No existing check-in, recording new check-in',
          source: AppLogger.sourceAttendance,
        );
        return await _recordCheckIn(employee);
      }
    } catch (e, stackTrace) {
      AppLogger.instance.logError(
        'Failed to record attendance: $e',
        source: AppLogger.sourceAttendance,
        errorData: e,
        stackTrace: stackTrace,
      );
      return AttendanceRecordResult(
        success: false,
        message: 'Failed to record attendance: ${e.toString()}',
        attendance: null,
      );
    }
  }

  /// Record check-in
  Future<AttendanceRecordResult> _recordCheckIn(Employee employee) async {
    final now = DateTime.now();

    AppLogger.instance.debug(
      'Recording check-in at ${now.toIso8601String()}',
      source: AppLogger.sourceAttendance,
    );

    final attendance = Attendance(
      id: _uuid.v4(),
      employeeId: employee.employeeId,
      date: DateTime(now.year, now.month, now.day),
      checkInTime: now,
      status: AttendanceStatus.checkIn,
    );

    await _storage.saveAttendance(attendance);

    AppLogger.instance.info(
      'Check-in recorded successfully for ${employee.employeeId}',
      source: AppLogger.sourceAttendance,
      data: {'attendanceId': attendance.id},
    );

    return AttendanceRecordResult(
      success: true,
      message: 'Check-in recorded successfully',
      attendance: attendance,
      isCheckIn: true,
    );
  }

  /// Record check-out
  Future<AttendanceRecordResult> _recordCheckOut(
    Employee employee,
    Attendance existingAttendance,
  ) async {
    final now = DateTime.now();

    // If already checked out, don't allow another check-out
    if (existingAttendance.checkOutTime != null) {
      AppLogger.instance.warning(
        'Already checked out for today: ${employee.employeeId}',
        source: AppLogger.sourceAttendance,
      );
      return AttendanceRecordResult(
        success: false,
        message: 'Already checked out for today',
        attendance: existingAttendance,
        isCheckIn: false,
      );
    }

    AppLogger.instance.debug(
      'Recording check-out at ${now.toIso8601String()}',
      source: AppLogger.sourceAttendance,
    );

    final updatedAttendance = existingAttendance.copyWith(
      checkOutTime: now,
      status: AttendanceStatus.checkOut,
    );

    await _storage.saveAttendance(updatedAttendance);

    AppLogger.instance.info(
      'Check-out recorded successfully for ${employee.employeeId}',
      source: AppLogger.sourceAttendance,
      data: {'attendanceId': updatedAttendance.id},
    );

    return AttendanceRecordResult(
      success: true,
      message: 'Check-out recorded successfully',
      attendance: updatedAttendance,
      isCheckIn: false,
    );
  }

  /// Get attendance history for an employee
  List<Attendance> getAttendanceHistory(String employeeId) {
    return _storage.getAttendanceHistory(employeeId);
  }

  /// Get today's attendance for an employee
  Attendance? getTodayAttendance(String employeeId) {
    return _storage.getTodayAttendance(employeeId);
  }

  /// Get all attendance records
  List<Attendance> getAllAttendance() {
    return _storage.getAllAttendance();
  }

  /// Get attendance statistics for an employee
  AttendanceStatistics getStatistics(String employeeId) {
    final records = _storage.getAttendanceHistory(employeeId);

    if (records.isEmpty) {
      return AttendanceStatistics(
        totalDays: 0,
        totalCheckIns: 0,
        totalCheckOuts: 0,
        averageCheckInTime: null,
        averageCheckOutTime: null,
      );
    }

    int checkIns = 0;
    int checkOuts = 0;
    int totalCheckInMinutes = 0;
    int totalCheckOutMinutes = 0;

    for (final record in records) {
      if (record.checkInTime != null) {
        checkIns++;
        totalCheckInMinutes +=
            record.checkInTime!.hour * 60 + record.checkInTime!.minute;
      }
      if (record.checkOutTime != null) {
        checkOuts++;
        totalCheckOutMinutes +=
            record.checkOutTime!.hour * 60 + record.checkOutTime!.minute;
      }
    }

    final avgCheckInMinutes = checkIns > 0
        ? totalCheckInMinutes ~/ checkIns
        : null;
    final avgCheckOutMinutes = checkOuts > 0
        ? totalCheckOutMinutes ~/ checkOuts
        : null;

    return AttendanceStatistics(
      totalDays: records.length,
      totalCheckIns: checkIns,
      totalCheckOuts: checkOuts,
      averageCheckInTime: avgCheckInMinutes != null
          ? '${(avgCheckInMinutes ~/ 60).toString().padLeft(2, '0')}:${(avgCheckInMinutes % 60).toString().padLeft(2, '0')}'
          : null,
      averageCheckOutTime: avgCheckOutMinutes != null
          ? '${(avgCheckOutMinutes ~/ 60).toString().padLeft(2, '0')}:${(avgCheckOutMinutes % 60).toString().padLeft(2, '0')}'
          : null,
    );
  }
}

/// Attendance Record Result
class AttendanceRecordResult {
  final bool success;
  final String message;
  final Attendance? attendance;
  final bool? isCheckIn;

  AttendanceRecordResult({
    required this.success,
    required this.message,
    this.attendance,
    this.isCheckIn,
  });

  @override
  String toString() {
    return 'AttendanceRecordResult(success: $success, message: $message, isCheckIn: $isCheckIn)';
  }
}

/// Attendance Statistics
class AttendanceStatistics {
  final int totalDays;
  final int totalCheckIns;
  final int totalCheckOuts;
  final String? averageCheckInTime;
  final String? averageCheckOutTime;

  AttendanceStatistics({
    required this.totalDays,
    required this.totalCheckIns,
    required this.totalCheckOuts,
    this.averageCheckInTime,
    this.averageCheckOutTime,
  });
}
