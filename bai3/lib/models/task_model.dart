class TaskModel {
  final int? id;
  final String title;
  final bool isDone;

  const TaskModel({
    this.id,
    required this.title,
    this.isDone = false,
  });

  TaskModel copyWith({
    int? id,
    String? title,
    bool? isDone,
  }) {
    return TaskModel(
      id: id ?? this.id,
      title: title ?? this.title,
      isDone: isDone ?? this.isDone,
    );
  }

  Map<String, dynamic> toDbMap() {
    return <String, dynamic>{
      'id': id,
      'title': title,
      'isDone': isDone ? 1 : 0,
    };
  }

  Map<String, dynamic> toJsonMap() {
    return <String, dynamic>{
      'id': id,
      'title': title,
      'isDone': isDone,
    };
  }

  factory TaskModel.fromDbMap(Map<String, dynamic> map) {
    return TaskModel(
      id: map['id'] as int?,
      title: (map['title'] ?? '').toString(),
      isDone: (map['isDone'] as int? ?? 0) == 1,
    );
  }

  factory TaskModel.fromJsonMap(Map<String, dynamic> map) {
    final dynamic rawValue = map['isDone'];
    final bool parsedDone = switch (rawValue) {
      bool value => value,
      num value => value == 1,
      String value =>
        value.toLowerCase() == 'true' || value.toLowerCase() == '1',
      _ => false,
    };

    return TaskModel(
      id: map['id'] as int?,
      title: (map['title'] ?? '').toString(),
      isDone: parsedDone,
    );
  }
}
