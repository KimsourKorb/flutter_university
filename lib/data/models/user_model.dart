class UserModel {
  final int? id;
  final String name;
  final String email;
  final String? phone;
  final String? avatar;
  final List<String> interests;

  const UserModel({
    this.id,
    required this.name,
    required this.email,
    this.phone,
    this.avatar,
    this.interests = const [],
  });

  String get initials {
    final words = name.trim().split(' ');
    if (words.length >= 2) {
      return '${words[0][0]}${words[1][0]}'.toUpperCase();
    }
    return name.substring(0, name.length < 2 ? name.length : 2).toUpperCase();
  }

  factory UserModel.fromJson(Map<String, dynamic> json) {
    List<String> interests = [];
    final raw = json['interests'];
    if (raw is List) {
      interests = raw.map((e) => e.toString()).toList();
    }
    return UserModel(
      id: json['id'] as int?,
      name: json['name'] as String? ?? '',
      email: json['email'] as String? ?? '',
      phone: json['phone'] as String?,
      avatar: json['avatar'] as String?,
      interests: interests,
    );
  }

  Map<String, dynamic> toJson() => {
        if (id != null) 'id': id,
        'name': name,
        'email': email,
        if (phone != null) 'phone': phone,
        if (avatar != null) 'avatar': avatar,
        'interests': interests,
      };

  UserModel copyWith({
    int? id,
    String? name,
    String? email,
    String? phone,
    String? avatar,
    List<String>? interests,
  }) {
    return UserModel(
      id: id ?? this.id,
      name: name ?? this.name,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      avatar: avatar ?? this.avatar,
      interests: interests ?? this.interests,
    );
  }
}