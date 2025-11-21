class Note {
  String id;
  String title;
  String content;
  DateTime createdAt;
  String? color;

  Note({required this.id, required this.title, required this.content, required this.createdAt, this.color});

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'content': content,
      'createdAt': createdAt.toIso8601String(),
      'color': color,
    };
  }

  factory Note.fromJson(Map<String, dynamic> json) {
    return Note(
      id: json['id'],
      title: json['title'],
      content: json['content'],
      createdAt: DateTime.parse(json['createdAt']),
      color: json['color'],
    );
  }
}
