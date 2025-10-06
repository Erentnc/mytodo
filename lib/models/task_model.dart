class Task {
  String id;
  String title;
  String description;
  bool isCompleted;
  bool isImportant;
  DateTime createdAt;
  DateTime? dueDate;
  String category; // 'gorevler', 'onemli', 'planlanan', vs.
  String? originalTaskId; // Orijinal görevin ID'si (görevlerdeki kopyalar için)
  String userId; // Firebase için kullanıcı ID'si

  Task({
    required this.id,
    required this.title,
    this.description = '',
    this.isCompleted = false,
    this.isImportant = false,
    required this.createdAt,
    this.dueDate,
    this.category = 'gorevler',
    this.originalTaskId,
    required this.userId,
  });

  // Firestore'a kaydetmek için Map'e çevir
  Map<String, dynamic> toFirestore() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'isCompleted': isCompleted,
      'isImportant': isImportant,
      'createdAt': createdAt,
      'dueDate': dueDate,
      'category': category,
      'originalTaskId': originalTaskId,
      'userId': userId,
    };
  }

  // Firestore'dan oluşturmak için factory constructor
  factory Task.fromFirestore(Map<String, dynamic> data, String documentId) {
    return Task(
      id: documentId,
      title: data['title'] ?? '',
      description: data['description'] ?? '',
      isCompleted: data['isCompleted'] ?? false,
      isImportant: data['isImportant'] ?? false,
      createdAt: (data['createdAt'] as dynamic).toDate(),
      dueDate: data['dueDate'] != null ? (data['dueDate'] as dynamic).toDate() : null,
      category: data['category'] ?? 'gorevler',
      originalTaskId: data['originalTaskId'],
      userId: data['userId'] ?? '',
    );
  }

  // JSON serialization için (yerel cache veya debug için)
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'isCompleted': isCompleted,
      'isImportant': isImportant,
      'createdAt': createdAt.toIso8601String(),
      'dueDate': dueDate?.toIso8601String(),
      'category': category,
      'originalTaskId': originalTaskId,
      'userId': userId,
    };
  }

  factory Task.fromJson(Map<String, dynamic> json) {
    return Task(
      id: json['id'],
      title: json['title'],
      description: json['description'] ?? '',
      isCompleted: json['isCompleted'] ?? false,
      isImportant: json['isImportant'] ?? false,
      createdAt: DateTime.parse(json['createdAt']),
      dueDate: json['dueDate'] != null ? DateTime.parse(json['dueDate']) : null,
      category: json['category'] ?? 'gorevler',
      originalTaskId: json['originalTaskId'],
      userId: json['userId'] ?? '',
    );
  }

  // Task kopyalama için
  Task copyWith({
    String? id,
    String? title,
    String? description,
    bool? isCompleted,
    bool? isImportant,
    DateTime? createdAt,
    DateTime? dueDate,
    String? category,
    String? originalTaskId,
    String? userId,
  }) {
    return Task(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      isCompleted: isCompleted ?? this.isCompleted,
      isImportant: isImportant ?? this.isImportant,
      createdAt: createdAt ?? this.createdAt,
      dueDate: dueDate ?? this.dueDate,
      category: category ?? this.category,
      originalTaskId: originalTaskId ?? this.originalTaskId,
      userId: userId ?? this.userId,
    );
  }
}