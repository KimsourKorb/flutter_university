class CareerPathModel {
  final int id;
  final int majorId;
  final String title;
  final String description;
  final String? averageSalary;
  final String? demandLevel; // low, medium, high, very_high

  CareerPathModel({
    required this.id,
    required this.majorId,
    required this.title,
    required this.description,
    this.averageSalary,
    this.demandLevel,
  });

  factory CareerPathModel.fromJson(Map<String, dynamic> json) {
    return CareerPathModel(
      id: json['id'] as int,
      majorId: json['major_id'] as int,
      title: json['title'] as String? ?? '',
      description: json['description'] as String? ?? '',
      averageSalary: json['average_salary'] as String?,
      demandLevel: json['demand_level'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'major_id': majorId,
      'title': title,
      'description': description,
      'average_salary': averageSalary,
      'demand_level': demandLevel,
    };
  }

  CareerPathModel copyWith({
    int? id,
    int? majorId,
    String? title,
    String? description,
    String? averageSalary,
    String? demandLevel,
  }) {
    return CareerPathModel(
      id: id ?? this.id,
      majorId: majorId ?? this.majorId,
      title: title ?? this.title,
      description: description ?? this.description,
      averageSalary: averageSalary ?? this.averageSalary,
      demandLevel: demandLevel ?? this.demandLevel,
    );
  }

  String get demandLevelDisplay {
    switch (demandLevel?.toLowerCase()) {
      case 'very_high':
        return 'Very High Demand';
      case 'high':
        return 'High Demand';
      case 'medium':
        return 'Medium Demand';
      case 'low':
        return 'Low Demand';
      default:
        return 'Unknown';
    }
  }

  @override
  String toString() => 'CareerPathModel(id: $id, title: $title)';

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is CareerPathModel && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;
}