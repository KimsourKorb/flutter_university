class MajorModel {
  final int id;
  final String name;
  final String description;
  final int categoryId;
  final String categoryName;
  final int durationYears;
  final bool isActive;
  final bool isFavorite;
  final List<MajorUniversity> universities;

  const MajorModel({
    required this.id,
    required this.name,
    required this.description,
    required this.categoryId,
    required this.categoryName,
    required this.durationYears,
    required this.isActive,
    this.isFavorite = false,
    this.universities = const [],
  });

  factory MajorModel.fromJson(Map<String, dynamic> json) {
    final univList = json['universities'] as List? ?? [];
    return MajorModel(
      id: json['id'] as int,
      name: json['name'] as String,
      description: json['description'] as String? ?? '',
      categoryId: json['category_id'] as int? ?? 0,
      categoryName: (json['category'] as Map<String, dynamic>?)?['name']
              as String? ??
          json['category_name'] as String? ??
          '',
      durationYears: json['duration_years'] as int? ?? 4,
      isActive: (json['is_active'] as dynamic) == true ||
          (json['is_active'] as dynamic) == 1,
      isFavorite: (json['is_favorite'] as dynamic) == true ||
          (json['is_favorite'] as dynamic) == 1,
      universities: univList
          .map((e) => MajorUniversity.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }

  MajorModel copyWith({
    int? id,
    String? name,
    String? description,
    int? categoryId,
    String? categoryName,
    int? durationYears,
    bool? isActive,
    bool? isFavorite,
    List<MajorUniversity>? universities,
  }) {
    return MajorModel(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      categoryId: categoryId ?? this.categoryId,
      categoryName: categoryName ?? this.categoryName,
      durationYears: durationYears ?? this.durationYears,
      isActive: isActive ?? this.isActive,
      isFavorite: isFavorite ?? this.isFavorite,
      universities: universities ?? this.universities,
    );
  }
}

/// Lightweight university reference nested inside a major.
class MajorUniversity {
  final int id;
  final String name;
  final String type;
  final String? city;
  final String? logo;
  final String? coverImage;

  const MajorUniversity({
    required this.id,
    required this.name,
    required this.type,
    this.city,
    this.logo,
    this.coverImage,
  });

  factory MajorUniversity.fromJson(Map<String, dynamic> json) {
    return MajorUniversity(
      id: json['id'] as int,
      name: json['name'] as String,
      type: json['type'] as String? ?? 'public',
      city: json['city'] as String?,
      logo: json['logo'] as String?,
      coverImage: json['cover_image'] as String?,
    );
  }
}