class Task {
  final String title;
  final String? description;

  const Task({required this.title, this.description});

  Task copyWith({String? title, String? description}) {
    return Task(
      title: title ?? this.title,
      description: description ?? this.description,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'title': title,
      'description': description,
    };
  }

  factory Task.fromMap(Map<String, dynamic> map) {
    return Task(
      title: map['title'] as String,
      description: map['description'] as String?,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        other is Task &&
            runtimeType == other.runtimeType &&
            title == other.title &&
            description == other.description;
  }

  @override
  int get hashCode => Object.hash(title, description);
}
