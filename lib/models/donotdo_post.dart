class DoNotDoPost {
  final String id;
  final String userId;
  final String heading;
  final String description;
  final String authorUniversity;
  final DateTime createdAt;

  const DoNotDoPost({
    required this.id,
    required this.userId,
    required this.heading,
    required this.description,
    required this.authorUniversity,
    required this.createdAt,
  });

  factory DoNotDoPost.fromJson(Map<String, dynamic> json) => DoNotDoPost(
        id: json['id'] as String,
        userId: json['user_id'] as String,
        heading: json['heading'] as String? ?? '',
        description: json['description'] as String? ?? '',
        authorUniversity:
            (json['profiles'] as Map<String, dynamic>?)?['university']
                as String? ??
            '',
        createdAt: DateTime.parse(json['created_at'] as String),
      );
}
