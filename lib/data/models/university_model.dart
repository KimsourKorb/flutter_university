class UniversityModel {
  final int id;
  final String name;
  final String description;
  final String type;
  final String country;
  final String? city;
  final String? website;
  final String? logo;
  final double? ranking;
  final String? admissionRequirements;
  final int? establishedYear;
  final bool isFavorite;
  final bool isActive;
  final String? coverImage;
  final List<String> images;
  final List<UniversityMajor> majors;

  const UniversityModel({
    required this.id,
    required this.name,
    required this.description,
    required this.type,
    required this.country,
    this.city,
    this.website,
    this.logo,
    this.ranking,
    this.admissionRequirements,
    this.establishedYear,
    this.isFavorite = false,
    this.isActive = true,
    this.coverImage,
    this.images = const [],
    this.majors = const [],
  });

  factory UniversityModel.fromJson(Map<String, dynamic> json) {
    final majorsList = json['majors'] as List? ?? [];
    return UniversityModel(
      id: json['id'] as int,
      name: json['name'] as String,
      description: json['description'] as String? ?? '',
      type: json['type'] as String? ?? 'public',
      country: json['country'] as String? ?? '',
      city: json['city'] as String?,
      website: json['website'] as String?,
      logo: json['logo'] as String?,
      ranking: json['ranking'] == null
          ? null
          : double.tryParse(json['ranking'].toString()),
      admissionRequirements: json['admission_requirements'] as String?,
      establishedYear: json['established_year'] as int?,
      isFavorite: (json['is_favorite'] as dynamic) == true ||
          (json['is_favorite'] as dynamic) == 1,
      isActive: (json['is_active'] as dynamic) == true ||
          (json['is_active'] as dynamic) == 1,
      coverImage: json['cover_image'] as String?,
      images: (json['images'] as List? ?? []).map((e) => e.toString()).toList(),
      majors: majorsList
          .map((e) => UniversityMajor.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }

  UniversityModel copyWith({
    int? id,
    String? name,
    String? description,
    String? type,
    String? country,
    String? city,
    String? website,
    String? logo,
    double? ranking,
    String? admissionRequirements,
    int? establishedYear,
    bool? isFavorite,
    bool? isActive,
    String? coverImage,
    List<String>? images,
    List<UniversityMajor>? majors,
  }) {
    return UniversityModel(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      type: type ?? this.type,
      country: country ?? this.country,
      city: city ?? this.city,
      website: website ?? this.website,
      logo: logo ?? this.logo,
      ranking: ranking ?? this.ranking,
      admissionRequirements:
          admissionRequirements ?? this.admissionRequirements,
      establishedYear: establishedYear ?? this.establishedYear,
      isFavorite: isFavorite ?? this.isFavorite,
      isActive: isActive ?? this.isActive,
      coverImage: coverImage ?? this.coverImage,
      images: images ?? this.images,
      majors: majors ?? this.majors,
    );
  }
}

/// Lightweight major reference nested inside a university.
class UniversityMajor {
  final int id;
  final String name;
  final String categoryName;
  final int durationYears;

  const UniversityMajor({
    required this.id,
    required this.name,
    required this.categoryName,
    required this.durationYears,
  });

  factory UniversityMajor.fromJson(Map<String, dynamic> json) {
    return UniversityMajor(
      id: json['id'] as int,
      name: json['name'] as String,
      categoryName: (json['category'] as Map<String, dynamic>?)?['name']
              as String? ??
          json['category_name'] as String? ??
          '',
      durationYears: json['duration_years'] as int? ?? 4,
    );
  }
}