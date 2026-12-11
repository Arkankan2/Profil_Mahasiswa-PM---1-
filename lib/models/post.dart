class Post {
  final int userId;
  final int id;
  final String title;
  final String body;

  const Post({
    required this.userId,
    required this.id,
    required this.title,
    required this.body,
  });

  factory Post.fromJson(Map<String, dynamic> json) {
    return Post(
      userId: json['userId'] as int,
      id: json['id'] as int,
      title: json['title'] as String,
      body: json['body'] as String,
    );
  }

  Map<String, dynamic> toJson() => {
    'userId': userId,
    'title': title,
    'body': body,
  };

  /// Konversi ke Map untuk disimpan ke SQLite.
  Map<String, Object?> toMap() => {
        'id': id,
        'user_id': userId,
        'title': title,
        'body': body,
      };

  /// Membuat instance Post dari Map hasil query SQLite.
  factory Post.fromMap(Map<String, Object?> map) => Post(
        userId: map['user_id'] as int,
        id: map['id'] as int,
        title: map['title'] as String,
        body: map['body'] as String,
      );
}

