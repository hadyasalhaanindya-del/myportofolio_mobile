import 'package:json_annotation/json_annotation.dart';

part 'education.g.dart';

/// Portfolio education synchronized with the Django REST Framework API.
@JsonSerializable(fieldRename: FieldRename.snake)
class Education {
  const Education({
    required this.title,
    required this.description,
    required this.category,
    this.thumbnail,
    this.startedAt,
    this.endedAt,
    required this.status,
    this.id,
  });

  factory Education.fromJson(Map<String, dynamic> json) =>
      _$EducationFromJson(json);

  @JsonKey(includeToJson: false)
  final String? id;
  final String title;
  final String description;
  final String category;
  @JsonKey(includeIfNull: false)
  final String? thumbnail;
  final DateTime? startedAt;
  final DateTime? endedAt;
  final String status;

  bool get isOngoing => endedAt == null;

  Map<String, dynamic> toJson() => _$EducationToJson(this);
}
