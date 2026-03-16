import 'package:edu_management/models/roles_model.dart';

class MemberUser {
  String? username;
  String? phone;
  String? telegram;
  bool? isActive;
  String? id;
  List<Roles>? roles;

  MemberUser(
      {this.username,
      this.phone,
      this.telegram,
      this.isActive,
      this.id,
      this.roles});

  MemberUser.fromJson(Map<String, dynamic> json) {
    username = json['username'];
    phone = json['phone'];
    telegram = json['telegram'];
    isActive = json['is_active'];
    id = json['id'];
    if (json['roles'] != null) {
      roles = <Roles>[];
      json['roles'].forEach((v) {
        roles!.add(Roles.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['username'] = username;
    data['phone'] = phone;
    data['telegram'] = telegram;
    data['is_active'] = isActive;
    data['id'] = id;
    if (roles != null) {
      data['roles'] = roles!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}
