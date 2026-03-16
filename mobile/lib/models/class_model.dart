import 'package:edu_management/register.dart';

class Class {
  String? id;
  String? name;
  String? image;
  String? teacherId;
  String? description;
  List<Subject>? subject;
  int? year;
  String? semester;
  String? latlng;
  Teacher? teacher;
  String? imageLink;
  String? inviteCode;
  List<Members>? members;
  List<Schedules>? schedules;
  List<AssignmentModel>? assignments;
  List<AttendanceModel>? attendances;
  String? createdAt;
  String? updatedAt;

  Class(
      {this.id,
      this.name,
      this.image,
      this.teacherId,
      this.description,
      this.year,
      this.subject,
      this.semester,
      this.latlng,
      this.teacher,
      this.imageLink,
      this.members,
      this.schedules,
      this.updatedAt});

  Class.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    name = json['name'];
    image = json['image'];
    teacherId = json['teacher_id'];
    description = json['description'];
    year = json['year'];
    semester = json['semester'];
    latlng = json['latlng'];
    inviteCode = json['invite_code'];
    teacher = json['teacher'] != null ? Teacher.fromJson(json['teacher']) : null;
    imageLink = json['image_link'];
    if (json['subject'] != null) {
      subject = (json['subject'] as List).map((e) => Subject.fromJson(e)).toList();
    }
    if (json['members'] != null) {
      members = <Members>[];
      json['members'].forEach((v) {
        members!.add(Members.fromJson(v));
      });
    }
    if (json['schedules'] != null) {
      schedules = <Schedules>[];
      json['schedules'].forEach((v) {
        schedules!.add(Schedules.fromJson(v));
      });
    }
    if (json['assignments'] != null) {
      assignments = (json['assignments'] as List).map((e) => AssignmentModel.fromJson(e)).toList();
    }
    if (json['attendances'] != null) {
      attendances = (json['attendances'] as List).map((e) => AttendanceModel.fromJson(e)).toList();
    }
    createdAt = json['created_at'];
    updatedAt = json['updated_at'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['name'] = name;
    data['image'] = image;
    data['description'] = description;
    data['members'] = members?.map((v) => v.toJson()).toList() ?? [];
    data['schedules'] = schedules?.map((v) => v.toJson()).toList() ?? [];
    if (subject != null) {
      data['subject'] = {
        'name': subject?.firstOrNull?.name, 
        'description': subject?.firstOrNull?.description, 
      };
    }
    data['invite_code'] = inviteCode;
    return data;
  }
}
