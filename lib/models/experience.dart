import 'package:json_annotation/json_annotation.dart';

part 'experience.g.dart';

@JsonSerializable(fieldRename: FieldRename.snake)
class Experience {
  const Experience({
    this.id = '',
    required this.title,
    this.organization = '',
    this.period = '',
    required this.description,
    this.category = 'full-time',
    this.categoryDisplay = '',
    this.thumbnail,
    this.isOngoing = true,
    this.starCount = 0,
    this.isStarred = false,
    this.starredByNames = '',
  });

  factory Experience.fromJson(Map<String, dynamic> json) =>
      _$ExperienceFromJson(json);

  @JsonKey(includeToJson: false)
  final String id;

  final String title;
  final String organization;
  final String period;
  final String description;
  final String category;

  @JsonKey(includeToJson: false)
  final String categoryDisplay;

  final String? thumbnail;

  @JsonKey(includeToJson: false)
  final bool isOngoing;

  @JsonKey(includeToJson: false)
  final int starCount;

  @JsonKey(includeToJson: false)
  final bool isStarred;

  @JsonKey(includeToJson: false)
  final String starredByNames;

  Map<String, dynamic> toJson() => _$ExperienceToJson(this);

  String get resolvedCategoryDisplay {
    if (categoryDisplay.trim().isNotEmpty) return categoryDisplay;
    switch (category) {
      case 'internship':
        return 'Internship';
      case 'research':
        return 'Research';
      case 'volunteer':
        return 'Volunteer';
      case 'part-time':
        return 'Part-Time';
      case 'full-time':
        return 'Full-Time';
      case 'freelance':
        return 'Freelance';
      default:
        return category;
    }
  }
}
