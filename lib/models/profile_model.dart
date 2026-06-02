import 'dart:convert';

class ProfileModel {
  int?   id;
  String name;
  String email;
  String location;
  String? avatarPath;
  int    followers;
  int    following;
  String aboutMe;
  List<String>              skills;
  List<Map<String, String>> workExperience;
  List<Map<String, String>> education;
  List<String>              languages;
  List<String>              appreciation;

  ProfileModel({
    this.id,
    required this.name,
    required this.email,
    this.location       = '',
    this.avatarPath,
    this.followers      = 0,
    this.following      = 0,
    this.aboutMe        = '',
    this.skills         = const [],
    this.workExperience = const [],
    this.education      = const [],
    this.languages      = const [],
    this.appreciation   = const [],
  });

  // Chuyển đối tượng → Map để lưu vào SQLite
  Map<String, dynamic> toMap() {
    return {
      'id':              id,
      'name':            name,
      'email':           email,
      'location':        location,
      'avatar_path':     avatarPath,
      'followers':       followers,
      'following':       following,
      'about_me':        aboutMe,
      'skills':          jsonEncode(skills),
      'work_experience': jsonEncode(workExperience),
      'education':       jsonEncode(education),
      'languages':       jsonEncode(languages),
      'appreciation':    jsonEncode(appreciation),
    };
  }

  // Chuyển Map từ SQLite → đối tượng
  factory ProfileModel.fromMap(Map<String, dynamic> map) {
    List<Map<String, String>> _decodeList(String? raw) {
      if (raw == null || raw.isEmpty) return [];
      return (jsonDecode(raw) as List)
          .map((e) => Map<String, String>.from(e as Map))
          .toList();
    }

    return ProfileModel(
      id:             map['id'],
      name:           map['name']       ?? '',
      email:          map['email']      ?? '',
      location:       map['location']   ?? '',
      avatarPath:     map['avatar_path'],
      followers:      map['followers']  ?? 0,
      following:      map['following']  ?? 0,
      aboutMe:        map['about_me']   ?? '',
      skills:         List<String>.from(jsonDecode(map['skills'] ?? '[]')),
      workExperience: _decodeList(map['work_experience']),
      education:      _decodeList(map['education']),
      languages:      List<String>.from(jsonDecode(map['languages'] ?? '[]')),
      appreciation:   List<String>.from(jsonDecode(map['appreciation'] ?? '[]')),
    );
  }

  // Tạo bản sao với các trường được thay đổi
  ProfileModel copyWith({
    int?    id,
    String? name,
    String? email,
    String? location,
    String? avatarPath,
    int?    followers,
    int?    following,
    String? aboutMe,
    List<String>?              skills,
    List<Map<String, String>>? workExperience,
    List<Map<String, String>>? education,
    List<String>?              languages,
    List<String>?              appreciation,
  }) {
    return ProfileModel(
      id:             id             ?? this.id,
      name:           name           ?? this.name,
      email:          email          ?? this.email,
      location:       location       ?? this.location,
      avatarPath:     avatarPath     ?? this.avatarPath,
      followers:      followers      ?? this.followers,
      following:      following      ?? this.following,
      aboutMe:        aboutMe        ?? this.aboutMe,
      skills:         skills         ?? this.skills,
      workExperience: workExperience ?? this.workExperience,
      education:      education      ?? this.education,
      languages:      languages      ?? this.languages,
      appreciation:   appreciation   ?? this.appreciation,
    );
  }
}