class Roles {
  String? name;
  bool? isSuperuser;
  String? id;

  Roles({this.name, this.isSuperuser, this.id});

  Roles.fromJson(Map<String, dynamic> json) {
    name = json['name'];
    isSuperuser = json['is_superuser'];
    id = json['id'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['name'] = name;
    data['is_superuser'] = isSuperuser;
    data['id'] = id;
    return data;
  }
}
