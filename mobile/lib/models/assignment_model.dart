import 'package:edu_management/register.dart';

class AssignmentModel {
  String? classId;
  String? title;
  String? description;
  String? dueDate;
  String? fileUrl;
  String? fileLink;
  String? id;
  SubmissionModel? submission;
  DateTime? createdAt;

  DateTime? get date => DateFormat('yyyy-MM-dd').tryParse(dueDate ?? '');

  AssignmentModel({
      this.classId,
      this.title,
      this.description,
      this.dueDate,
      this.fileUrl,
      this.fileLink,
      this.id,
      this.createdAt,
    });

  AssignmentModel.fromJson(Map<String, dynamic> json) {
    classId = json['class_id'];
    title = json['title'];
    description = json['description'];
    dueDate = json['due_date'];
    fileUrl = json['file_url'];
    fileLink = json['file_link'];
    id = json['id'];
    submission = json['submission'] != null ? SubmissionModel.fromJson(json['submission']) : null;
    createdAt = json['created_at'] != null ? DateTime.parse(json['created_at']) : null;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['class_id'] = classId;
    data['title'] = title;
    data['description'] = description;
    data['due_date'] = dueDate;
    data['file_url'] = fileUrl;
    data['id'] = id;
    return data;
  }
}

class ClassAssignmentGroup {
  final String classId;
  final String className;
  final String? year;
  final String? semester;
  final List<AssignmentModel> assignments;

  ClassAssignmentGroup({
    required this.classId,
    required this.className,
    this.year,
    this.semester,
    required this.assignments,
  });

  factory ClassAssignmentGroup.fromJson(Map<String, dynamic> json) {
    return ClassAssignmentGroup(
      classId: json['class_id'],
      className: json['class_name'],
      year: json['year'],
      semester: json['semester'],
      assignments: (json['assignments'] as List)
          .map((a) => AssignmentModel.fromJson(a))
          .toList(),
    );
  }
}

class SubmissionModel {
  String? id;
  String? assignmentId;
  String? userId;
  String? fileUrl;
  String? fileLink;
  String? description;
  String? submittedAt;
  UserModel? member;

  SubmissionModel({this.id, this.assignmentId, this.userId, this.fileUrl, this.fileLink, this.description, this.submittedAt, this.member});

  SubmissionModel.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    assignmentId = json['assignment_id'];
    userId = json['user_id'];
    fileUrl = json['file_url'];
    fileLink = json['file_link'];
    description = json['description'];
    submittedAt = json['submitted_at'];
    member = json['member'] != null ? UserModel.fromJson(json['member']) : null;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['assignment_id'] = assignmentId;
    data['user_id'] = userId;
    data['file_url'] = fileUrl;
    data['description'] = description;
    return data;
  }
}
