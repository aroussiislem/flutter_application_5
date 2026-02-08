class UserModel {
  String? jwt;
  String? id;
  String? username;
  String? email;

  UserModel({this.jwt, this.id, this.username, this.email});

  factory UserModel.fromJson(Map<String, dynamic> json) {
    final jwt = json['jwt'] ?? json['token'];
    final userMap = json['user'] ?? json;
    return UserModel(
      jwt: jwt,
      id: userMap['id']?.toString(),
      username: userMap['username'] ?? userMap['name'] ?? (userMap['email'] != null ? (userMap['email'] as String).split('@').first : null),
      email: userMap['email'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'jwt': jwt,
      'user': {
        'id': id,
        'username': username,
        'email': email,
      }
    };
  }
}