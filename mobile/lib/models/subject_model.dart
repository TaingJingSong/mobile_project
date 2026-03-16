class Subject {
  String? name;
  String? description;
  String? id;
  String? createdAt;
  String? updatedAt;

  Subject(
      {this.name, this.description, this.id, this.createdAt, this.updatedAt});

  Subject.fromJson(Map<String, dynamic> json) {
    name = json['name'];
    description = json['description'];
    id = json['id'];
    createdAt = json['created_at'];
    updatedAt = json['updated_at'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['name'] = name;
    data['description'] = description;
    data['id'] = id;
    data['created_at'] = createdAt;
    data['updated_at'] = updatedAt;
    return data;
  }
}
