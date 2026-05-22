class Course {
  final String id;
  final String state;
  final String city;
  final String university;
  final String courseName;
  final String field;
  final String language;
  final String requirements;
  final String intake;
  final String pageLink;
  final DateTime createdAt;

  const Course({
    required this.id,
    required this.state,
    required this.city,
    required this.university,
    required this.courseName,
    required this.field,
    required this.language,
    required this.requirements,
    required this.intake,
    required this.pageLink,
    required this.createdAt,
  });

  factory Course.fromJson(Map<String, dynamic> json) => Course(
        id: json['id'] as String,
        state: json['state'] as String? ?? '',
        city: json['city'] as String? ?? '',
        university: json['university'] as String? ?? '',
        courseName: json['course_name'] as String? ?? '',
        field: json['field'] as String? ?? '',
        language: json['language'] as String? ?? '',
        requirements: json['requirements'] as String? ?? '',
        intake: json['intake'] as String? ?? '',
        pageLink: json['page_link'] as String? ?? '',
        createdAt: DateTime.parse(json['created_at'] as String),
      );

  Map<String, dynamic> toJson() => {
        'state': state,
        'city': city,
        'university': university,
        'course_name': courseName,
        'field': field,
        'language': language,
        'requirements': requirements,
        'intake': intake,
        'page_link': pageLink,
      };
}
