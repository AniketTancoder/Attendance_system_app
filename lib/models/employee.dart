/// Employee Model for Smart Attendance System
class Employee {
  final String employeeId;
  final String name;
  final String designation;
  final List<double>? faceVector;
  final String? fingerprintTemplate;
  final DateTime createdAt;

  Employee({
    required this.employeeId,
    required this.name,
    required this.designation,
    this.faceVector,
    this.fingerprintTemplate,
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();

  /// Create a copy with updated fields
  Employee copyWith({
    String? employeeId,
    String? name,
    String? designation,
    List<double>? faceVector,
    String? fingerprintTemplate,
    DateTime? createdAt,
  }) {
    return Employee(
      employeeId: employeeId ?? this.employeeId,
      name: name ?? this.name,
      designation: designation ?? this.designation,
      faceVector: faceVector ?? this.faceVector,
      fingerprintTemplate: fingerprintTemplate ?? this.fingerprintTemplate,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  /// Convert to Map (JSON-like structure)
  Map<String, dynamic> toMap() {
    return {
      'employeeId': employeeId,
      'name': name,
      'designation': designation,
      'faceVector': faceVector,
      'fingerprintTemplate': fingerprintTemplate,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  /// Create from Map
  factory Employee.fromMap(Map<String, dynamic> map) {
    return Employee(
      employeeId: map['employeeId'] as String,
      name: map['name'] as String,
      designation: map['designation'] as String,
      faceVector: map['faceVector'] != null
          ? List<double>.from(map['faceVector'] as List)
          : null,
      fingerprintTemplate: map['fingerprintTemplate'] as String?,
      createdAt: map['createdAt'] != null
          ? DateTime.parse(map['createdAt'] as String)
          : null,
    );
  }

  @override
  String toString() {
    return 'Employee(employeeId: $employeeId, name: $name, designation: $designation)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is Employee && other.employeeId == employeeId;
  }

  @override
  int get hashCode => employeeId.hashCode;
}
