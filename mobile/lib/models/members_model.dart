import 'package:edu_management/register.dart';

class Members {
  String? id;
  String? classId;
  String? userId;
  String? role;
  String? joinedAt;
  UserModel? memberUser;

  Members({this.id, this.classId, this.userId, this.role, this.joinedAt, this.memberUser});

  Members.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    classId = json['class_id'];
    userId = json['user_id'];
    role = json['role'];
    joinedAt = json['joined_at'];
    memberUser = json['member_user'] != null
        ? UserModel.fromJson(json['member_user'])
        : null;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['class_id'] = classId;
    data['user_id'] = userId;
    data['role'] = role;
    data['joined_at'] = joinedAt;
    if (memberUser != null) {
      data['member_user'] = memberUser!.toJson();
    }
    return data;
  }
}
