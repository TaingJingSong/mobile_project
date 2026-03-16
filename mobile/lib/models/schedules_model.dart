import 'package:edu_management/register.dart';

class Schedules {
  String? classId;
  String? subjectId;
  int? dayOfWeek;
  String? startTime;
  String? endTime;
  String? room;
  String? id;
  String? createdAt;
  String? updatedAt;
  Subject? subject;

  Schedules(
      {this.classId,
      this.subjectId,
      this.dayOfWeek,
      this.startTime,
      this.endTime,
      this.room,
      this.id,
      this.createdAt,
      this.updatedAt,
      this.subject});

  Schedules.fromJson(Map<String, dynamic> json) {
    classId = json['class_id'];
    subjectId = json['subject_id'];
    dayOfWeek = json['day_of_week'];
    startTime = json['start_time'];
    endTime = json['end_time'];
    room = json['room'];
    id = json['id'];
    createdAt = json['created_at'];
    updatedAt = json['updated_at'];
    subject =
        json['subject'] != null ? Subject.fromJson(json['subject']) : null;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['class_id'] = classId;
    data['subject_id'] = subjectId;
    data['day_of_week'] = dayOfWeek;
    data['start_time'] = DateUtil.convertTo24h(DateUtil.format12Time(startTime ?? ''));
    data['end_time'] = DateUtil.convertTo24h(DateUtil.format12Time(endTime ?? ''));
    data['room'] = room;
    if (subject != null) {
      data['subject'] = subject!.toJson();
    }
    return data;
  }
}
