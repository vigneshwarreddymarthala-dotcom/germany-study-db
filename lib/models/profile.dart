class Profile {
  final String id;
  final String university;
  final String course;
  final String language;
  final String intake;
  final DateTime createdAt;

  const Profile({
    required this.id,
    required this.university,
    required this.course,
    required this.language,
    required this.intake,
    required this.createdAt,
  });

  factory Profile.fromJson(Map<String, dynamic> json) => Profile(
        id: json['id'] as String,
        university: json['university'] as String? ?? '',
        course: json['course'] as String? ?? '',
        language: json['language'] as String? ?? '',
        intake: json['intake'] as String? ?? '',
        createdAt: DateTime.parse(json['created_at'] as String),
      );
}
