class Draft {
  final int? id;
  final String title;
  final String body;
  final String createdAt;
  final bool synced;

  const Draft({
    this.id,
    required this.title,
    required this.body,
    required this.createdAt,
    this.synced = false,
  });

  Map<String, Object?> toMap() => {
        'id': id,
        'title': title,
        'body': body,
        'created_at': createdAt,
        'synced': synced ? 1 : 0,
      };

  factory Draft.fromMap(Map<String, Object?> map) => Draft(
        id: map['id'] as int?,
        title: map['title'] as String,
        body: map['body'] as String,
        createdAt: map['created_at'] as String,
        synced: (map['synced'] as int) == 1,
      );
}
