class CloudTask {
  CloudTask({
    required this.id,
    required this.title,
    this.done = false,
    this.synced = false,
  });

  final String id;
  String title;
  bool done;
  bool synced;

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'done': done,
        'synced': synced,
      };

  factory CloudTask.fromJson(Map<String, dynamic> json) => CloudTask(
        id: json['id'] as String,
        title: json['title'] as String,
        done: json['done'] as bool? ?? false,
        synced: json['synced'] as bool? ?? false,
      );
}
