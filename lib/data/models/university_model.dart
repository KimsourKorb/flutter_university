import 'major_model.dart';

class UniversityModel {
  final int id;
  final String name;
  final String description;
  final String? logo;
  final String? coverImage;
  final String location;
  final String type; // public, private, international
  final double? ranking;
  final String country;
  final String? city;
  final String? website;
  final String? admissionRequirements;
  final bool isActive;
  final List<MajorModel> majors;
  final bool isFavorite;
  final DateTime? createdAt;

  UniversityModel({
    required this.id,
    required this.name,
    required this.description,
    this.logo,
    this.coverImage,
    required this.location,
    required this.type,
    this.ranking,
    required this.country,
    this.city,
    this.website,
    this.admissionRequirements,
    this.isActive = true,
    this.majors = const [],
    this.isFavorite = false,
    this.createdAt,
  });

  factory UniversityModel.fromJson(Map<String, dynamic> json) {
    return UniversityModel(
      id: json['id'] as int,
      name: json['name'] as String? ?? '',
      description: json['description'] as String? ?? '',
      logo: json['logo'] as String?,
      coverImage: json['cover_image'] as String?,
      location: json['location'] as String? ?? '',
      type: json['type'] as String? ?? 'public',
      ranking: json['ranking'] != null 
          ? double.tryParse(json['ranking'].toString()) 
          : null,
      country: json['country'] as String? ?? '',
      city: json['city'] as String?,
      website: json['website'] as String?,
      admissionRequirements: json['admission_requirements'] as String?,
      isActive: json['is_active'] as bool? ?? true,
      majors: json['majors'] != null
          ? (json['majors'] as List)
              .map((m) => MajorModel.fromJson(m as Map<String, dynamic>))
              .toList()
          : [],
      isFavorite: json['is_favorite'] as bool? ?? false,
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'] as String)
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'logo': logo,
      'cover_image': coverImage,
      'location': location,
      'type': type,
      'ranking': ranking,
      'country': country,
      'city': city,
      'website': website,
      'admission_requirements': admissionRequirements,
      'is_active': isActive,
      'majors': majors.map((m) => m.toJson()).toList(),
      'is_favorite': isFavorite,
      'created_at': createdAt?.toIso8601String(),
    };
  }

  UniversityModel copyWith({
    int? id,
    String? name,
    String? description,
    String? logo,
    String? coverImage,
    String? location,
    String? type,
    double? ranking,
    String? country,
    String? city,
    String? website,
    String? admissionRequirements,
    bool? isActive,
    List<MajorModel>? majors,
    bool? isFavorite,
    DateTime? createdAt,
  }) {
    return UniversityModel(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      logo: logo ?? this.logo,
      coverImage: coverImage ?? this.coverImage,
      location: location ?? this.location,
      type: type ?? this.type,
      ranking: ranking ?? this.ranking,
      country: country ?? this.country,
      city: city ?? this.city,
      website: website ?? this.website,
      admissionRequirements: admissionRequirements ?? this.admissionRequirements,
      isActive: isActive ?? this.isActive,
      majors: majors ?? this.majors,
      isFavorite: isFavorite ?? this.isFavorite,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  String toString() => 'UniversityModel(id: $id, name: $name)';

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is UniversityModel && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;
}