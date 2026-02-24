import 'category_model.dart';
import 'career_path_model.dart';

class MajorModel {
  final int id;
  final String name;
  final String description;
  final int categoryId;
  final String categoryName;
  final String? image;
  final int durationYears;
  final List<String> subjects;
  final bool isActive;
  final List<CareerPathModel> careerPaths;
  final bool isFavorite;
  final int? universityCount;
  final DateTime? createdAt;

  MajorModel({
    required this.id,
    required this.name,
    required this.description,
    required this.categoryId,
    required this.categoryName,
    this.image,
    this.durationYears = 4,
    this.subjects = const [],
    this.isActive = true,
    this.careerPaths = const [],
    this.isFavorite = false,
    this.universityCount,
    this.createdAt,
  });

  factory MajorModel.fromJson(Map<String, dynamic> json) {
    return MajorModel(
      id: json['id'] as int,
      name: json['name'] as String? ?? '',
      description: json['description'] as String? ?? '',
      categoryId: json['category_id'] as int,
      categoryName: json['category_name'] as String? ?? 
                    (json['category'] != null 
                        ? json['category']['name'] as String? ?? ''
                        : ''),
      image: json['image'] as String?,
      durationYears: json['duration_years'] as int? ?? 4,
      subjects: json['subjects'] != null
          ? List<String>.from(json['subjects'] as List)
          : [],
      isActive: json['is_active'] as bool? ?? true,
      careerPaths: json['career_paths'] != null
          ? (json['career_paths'] as List)
              .map((c) => CareerPathModel.fromJson(c as Map<String, dynamic>))
              .toList()
          : [],
      isFavorite: json['is_favorite'] as bool? ?? false,
      universityCount: json['university_count'] as int?,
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
      'category_id': categoryId,
      'category_name': categoryName,
      'image': image,
      'duration_years': durationYears,
      'subjects': subjects,
      'is_active': isActive,
      'career_paths': careerPaths.map((c) => c.toJson()).toList(),
      'is_favorite': isFavorite,
      'university_count': universityCount,
      'created_at': createdAt?.toIso8601String(),
    };
  }

  MajorModel copyWith({
    int? id,
    String? name,
    String? description,
    int? categoryId,
    String? categoryName,
    String? image,
    int? durationYears,
    List<String>? subjects,
    bool? isActive,
    List<CareerPathModel>? careerPaths,
    bool? isFavorite,
    int? universityCount,
    DateTime? createdAt,
  }) {
    return MajorModel(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      categoryId: categoryId ?? this.categoryId,
      categoryName: categoryName ?? this.categoryName,
      image: image ?? this.image,
      durationYears: durationYears ?? this.durationYears,
      subjects: subjects ?? this.subjects,
      isActive: isActive ?? this.isActive,
      careerPaths: careerPaths ?? this.careerPaths,
      isFavorite: isFavorite ?? this.isFavorite,
      universityCount: universityCount ?? this.universityCount,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  String toString() => 'MajorModel(id: $id, name: $name)';

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is MajorModel && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;
}