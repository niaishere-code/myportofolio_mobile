import 'package:json_annotation/json_annotation.dart';

part 'project.g.dart';

@JsonSerializable(fieldRename: FieldRename.snake)
class Project {
  const Project({
    this.id = '',
    required this.title,
    required this.category,
    required this.year,
    required this.photoBw,
    required this.photoColor,
    this.projectImageUrl = '',
    this.starCount = 0,
    this.isStarred = false,
    this.starredByNames = '',
  });

  factory Project.fromJson(Map<String, dynamic> json) =>
      _$ProjectFromJson(json);

  @JsonKey(includeToJson: false)
  final String id;

  final String title;
  final String category;
  final int year;
  final String photoBw;
  final String photoColor;
  final String projectImageUrl;

  @JsonKey(includeToJson: false)
  final int starCount;

  @JsonKey(includeToJson: false)
  final bool isStarred;

  @JsonKey(includeToJson: false)
  final String starredByNames;

  Map<String, dynamic> toJson() => _$ProjectToJson(this);

  String get categoryLabel {
    switch (category) {
      case 'event_management':
        return 'Event Management';
      case 'writing':
        return 'Writing';
      case 'business_case':
        return 'Business Case';
      case 'product_management':
        return 'Product Management';
      default:
        return category;
    }
  }

  String get displayImageUrl {
    if (projectImageUrl.trim().isNotEmpty) return projectImageUrl.trim();
    if (photoColor.trim().isNotEmpty) return photoColor.trim();
    return photoBw.trim();
  }
}
