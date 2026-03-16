class AttendanceModel {
  final String classId; 
  final String userId;
  final String scheduleId;
  final DateTime date;
  final String status;
  final String? remark; 

  AttendanceModel({
    required this.classId,
    required this.userId,
    required this.scheduleId,
    required this.date,
    required this.status,
    required this.remark,
  });

  factory AttendanceModel.fromJson(Map<String, dynamic> json) {
    return AttendanceModel(
      classId: json['class_id'],
      userId: json['user_id'],
      scheduleId: json['schedule_id'],
      date: DateTime.parse(json['date']),
      status: json['status'] ?? '',
      remark: json['remark'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'class_id': classId,
      'user_id': userId,
      'schedule_id': scheduleId,
      'date': date.toIso8601String(),
      'status': status,
      'remark': remark,
    };
  }
}