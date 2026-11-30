import 'package:json_annotation/json_annotation.dart';

part 'education.g.dart';

enum EducationDegree {
  @JsonValue('junior-high-school')
  middleSchool('Middle School'),
  @JsonValue('high-school')
  highSchool('High School'),
  diploma('Diploma'),
  bachelor("Bachelor's"),
  master("Master's"),
  doctorate('Doctorate'),
  certification('Certification');

  const EducationDegree(this.label);

  final String label;
}

@JsonSerializable(fieldRename: FieldRename.snake)
class Education {
  const Education({
    required this.institutionName,
    required this.fieldOfStudy,
    this.degree = EducationDegree.bachelor,
    this.logoUrl,
    this.description = '',
    this.endedAt,
    this.id,
    this.degreeDisplay,
    this.startedAt,
    this.isOngoing = false,
    this.starCount = 0,
    this.isStarred = false,
  });

  factory Education.fromJson(Map<String, dynamic> json) =>
      _$EducationFromJson(json);

  @JsonKey(includeToJson: false)
  final String? id;
  final String institutionName;
  final EducationDegree degree;
  @JsonKey(includeToJson: false)
  final String? degreeDisplay;
  final String fieldOfStudy;
  final String? logoUrl;
  final String description;
  @JsonKey(includeToJson: false)
  final DateTime? startedAt;
  final DateTime? endedAt;
  @JsonKey(includeToJson: false)
  final bool isOngoing;
  @JsonKey(includeToJson: false)
  final int starCount;
  @JsonKey(includeToJson: false)
  final bool isStarred;

  Map<String, dynamic> toJson() => _$EducationToJson(this);
}
