import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:uuid/uuid.dart';

import '../config/firebase_config.dart';
import '../models/task_model.dart';

class TaskService {
  static const Uuid _uuid = Uuid();

  // Mevcut kullanıcı ID'sini al
  static String? get _currentUserId => FirebaseAuth.instance.currentUser?.uid;

  // Kullanıcının görev koleksiyonuna referans
  static CollectionReference? get _tasksCollection {
    final userId = _currentUserId;
    if (userId == null) return null;
    return FirebaseConfig.getTasksCollection(userId);
  }

  // Görev ekle
  static Future<void> addTask(Task task) async {
    final collection = _tasksCollection;
    if (collection == null) throw Exception('Kullanıcı oturumu açık değil');

    // Task'a userId ekle
    final taskWithUserId = task.copyWith(userId: _currentUserId!);

    await collection.doc(task.id).set(taskWithUserId.toFirestore());
  }

  // Tüm görevleri getir
  static Future<List<Task>> getAllTasks() async {
    final collection = _tasksCollection;
    if (collection == null) return [];

    final snapshot = await collection.get();
    return snapshot.docs
        .map(
          (doc) =>
              Task.fromFirestore(doc.data() as Map<String, dynamic>, doc.id),
        )
        .toList();
  }

  // Kategoriye göre görevleri getir
  static Future<List<Task>> getTasksByCategory(String category) async {
    final collection = _tasksCollection;
    if (collection == null) return [];

    if (category == 'planlanan') {
      await _cleanupExpiredPlannedTasks();
      final allSnapshot = await collection
          .orderBy('createdAt', descending: true)
          .get();
      return allSnapshot.docs
          .map(
            (doc) =>
                Task.fromFirestore(doc.data() as Map<String, dynamic>, doc.id),
          )
          .where((task) => task.dueDate != null || task.category == 'planlanan')
          .toList();
    }

    final snapshot = await collection
        .where('category', isEqualTo: category)
        .orderBy('createdAt', descending: true)
        .get();

    return snapshot.docs
        .map(
          (doc) =>
              Task.fromFirestore(doc.data() as Map<String, dynamic>, doc.id),
        )
        .toList();
  }

  // Önemli görevleri getir
  static Future<List<Task>> getImportantTasks() async {
    final collection = _tasksCollection;
    if (collection == null) return [];

    final snapshot = await collection
        .where('isImportant', isEqualTo: true)
        .orderBy('createdAt', descending: true)
        .get();

    return snapshot.docs
        .map(
          (doc) =>
              Task.fromFirestore(doc.data() as Map<String, dynamic>, doc.id),
        )
        .toList();
  }

  // Tamamlanmamış görevleri getir
  static Future<List<Task>> getIncompleteTasks() async {
    final collection = _tasksCollection;
    if (collection == null) return [];

    final snapshot = await collection
        .where('isCompleted', isEqualTo: false)
        .orderBy('createdAt', descending: true)
        .get();

    return snapshot.docs
        .map(
          (doc) =>
              Task.fromFirestore(doc.data() as Map<String, dynamic>, doc.id),
        )
        .toList();
  }

  // Bugünün görevlerini getir
  static Future<List<Task>> getTodayTasks() async {
    final collection = _tasksCollection;
    if (collection == null) return [];

    final today = DateTime.now();
    final todayStart = DateTime(today.year, today.month, today.day);
    final todayEnd = todayStart.add(Duration(days: 1));

    final snapshot = await collection
        .where(
          'dueDate',
          isGreaterThanOrEqualTo: Timestamp.fromDate(todayStart),
        )
        .where('dueDate', isLessThan: Timestamp.fromDate(todayEnd))
        .orderBy('dueDate')
        .get();

    return snapshot.docs
        .map(
          (doc) =>
              Task.fromFirestore(doc.data() as Map<String, dynamic>, doc.id),
        )
        .toList();
  }

  // Görev güncelle
  static Future<void> updateTask(Task task) async {
    final collection = _tasksCollection;
    if (collection == null) throw Exception('Kullanıcı oturumu açık değil');

    await collection.doc(task.id).update(task.toFirestore());
  }

  // Görev sil
  static Future<void> deleteTask(String taskId) async {
    final collection = _tasksCollection;
    if (collection == null) throw Exception('Kullanıcı oturumu açık değil');

    await collection.doc(taskId).delete();

    // Varsa bu göreve bağlı kopyaları da temizle
    try {
      final copies = await collection
          .where('originalTaskId', isEqualTo: taskId)
          .get();
      for (final doc in copies.docs) {
        await doc.reference.delete();
      }
    } catch (_) {}
  }

  // Görev tamamla/tamamlama iptal et
  static Future<void> toggleTaskCompletion(String taskId) async {
    final collection = _tasksCollection;
    if (collection == null) throw Exception('Kullanıcı oturumu açık değil');

    final doc = await collection.doc(taskId).get();
    if (doc.exists) {
      final task = Task.fromFirestore(
        doc.data() as Map<String, dynamic>,
        doc.id,
      );
      final updatedTask = task.copyWith(isCompleted: !task.isCompleted);
      await collection.doc(taskId).update(updatedTask.toFirestore());
    }
  }

  // Önem durumunu değiştir
  static Future<void> toggleTaskImportance(String taskId) async {
    final collection = _tasksCollection;
    if (collection == null) throw Exception('Kullanıcı oturumu açık değil');

    final doc = await collection.doc(taskId).get();
    if (doc.exists) {
      final task = Task.fromFirestore(
        doc.data() as Map<String, dynamic>,
        doc.id,
      );
      final updatedTask = task.copyWith(isImportant: !task.isImportant);
      await collection.doc(taskId).update(updatedTask.toFirestore());
    }
  }

  // Tek bir görevi getir
  static Future<Task?> getTask(String taskId) async {
    final collection = _tasksCollection;
    if (collection == null) return null;

    final doc = await collection.doc(taskId).get();
    if (doc.exists) {
      return Task.fromFirestore(doc.data() as Map<String, dynamic>, doc.id);
    }
    return null;
  }

  // Belirli bir tarihten önceki görevleri sil
  static Future<void> deleteTasksOlderThan(DateTime date) async {
    final collection = _tasksCollection;
    if (collection == null) return;

    final snapshot = await collection
        .where('dueDate', isLessThan: Timestamp.fromDate(date))
        .get();

    final batch = FirebaseFirestore.instance.batch();
    for (final doc in snapshot.docs) {
      batch.delete(doc.reference);
    }
    await batch.commit();
  }

  // Bugün dışındaki görevleri sil (bir gün geçince otomatik silme için)
  static Future<void> deleteOldDailyTasks() async {
    final collection = _tasksCollection;
    if (collection == null) return;

    final yesterday = DateTime.now().subtract(Duration(days: 1));
    final yesterdayEnd = DateTime(
      yesterday.year,
      yesterday.month,
      yesterday.day,
      23,
      59,
      59,
    );

    final snapshot = await collection
        .where('category', isEqualTo: 'gunum')
        .where('dueDate', isLessThan: Timestamp.fromDate(yesterdayEnd))
        .get();

    final batch = FirebaseFirestore.instance.batch();
    for (final doc in snapshot.docs) {
      batch.delete(doc.reference);
    }
    await batch.commit();
  }

  static Future<void> _cleanupExpiredPlannedTasks() async {
    final collection = _tasksCollection;
    if (collection == null) return;

    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    final snapshot = await collection
        .where('category', isEqualTo: 'planlanan')
        .where('dueDate', isLessThan: Timestamp.fromDate(today))
        .where('isCompleted', isEqualTo: false)
        .get();

    final batch = FirebaseFirestore.instance.batch();
    for (final doc in snapshot.docs) {
      batch.delete(doc.reference);
    }
    await batch.commit();
  }

  static Future<int> cleanupExpiredPlannedTasks() async {
    final collection = _tasksCollection;
    if (collection == null) return 0;

    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    final snapshot = await collection
        .where('category', isEqualTo: 'planlanan')
        .where('dueDate', isLessThan: Timestamp.fromDate(today))
        .where('isCompleted', isEqualTo: false)
        .get();

    final batch = FirebaseFirestore.instance.batch();
    for (final doc in snapshot.docs) {
      batch.delete(doc.reference);
    }
    await batch.commit();

    return snapshot.docs.length; // Silinen görev sayısını döndür
  }

  // Planlanan görevlerin durumunu kontrol et ve gerekirse temizle
  static Future<void> checkAndCleanupPlannedTasks() async {
    await _cleanupExpiredPlannedTasks();
  }

  // Yeni görev oluştur
  static Task createNewTask({
    required String title,
    String description = '',
    String category = 'gorevler',
    DateTime? dueDate,
    bool isImportant = false,
  }) {
    final userId = _currentUserId;
    if (userId == null) throw Exception('Kullanıcı oturumu açık değil');

    return Task(
      id: _uuid.v4(),
      title: title,
      description: description,
      category: category,
      dueDate: dueDate,
      isImportant: isImportant,
      createdAt: DateTime.now(),
      userId: userId,
    );
  }

  // Görev istatistikleri
  static Future<Map<String, int>> getTaskStats() async {
    final collection = _tasksCollection;
    if (collection == null) {
      return {'total': 0, 'completed': 0, 'important': 0, 'today': 0};
    }

    final allTasksSnapshot = await collection.get();
    final allTasks = allTasksSnapshot.docs
        .map(
          (doc) =>
              Task.fromFirestore(doc.data() as Map<String, dynamic>, doc.id),
        )
        .toList();

    final todayTasks = await getTodayTasks();

    return {
      'total': allTasks.length,
      'completed': allTasks.where((task) => task.isCompleted).length,
      'important': allTasks.where((task) => task.isImportant).length,
      'today': todayTasks.length,
    };
  }

  // Belirli bir kategorideki tamamlanmış görevlerin sayısını getir
  static Future<int> getCompletedTasksCount(String category) async {
    final collection = _tasksCollection;
    if (collection == null) return 0;

    final snapshot = await collection
        .where('category', isEqualTo: category)
        .where('isCompleted', isEqualTo: true)
        .get();

    return snapshot.docs.length;
  }

  // Belirli bir kategorideki toplam görev sayısını getir
  static Future<int> getTotalTasksCount(String category) async {
    final collection = _tasksCollection;
    if (collection == null) return 0;

    final snapshot = await collection
        .where('category', isEqualTo: category)
        .get();

    return snapshot.docs.length;
  }

  // Gelecek hafta bitiş tarihi olan görevleri getir
  static Future<List<Task>> getTasksDueThisWeek() async {
    final collection = _tasksCollection;
    if (collection == null) return [];

    final now = DateTime.now();
    final weekStart = DateTime(now.year, now.month, now.day);
    final weekEnd = weekStart.add(Duration(days: 7));

    final snapshot = await collection
        .where('dueDate', isGreaterThanOrEqualTo: Timestamp.fromDate(weekStart))
        .where('dueDate', isLessThan: Timestamp.fromDate(weekEnd))
        .orderBy('dueDate')
        .get();

    return snapshot.docs
        .map(
          (doc) =>
              Task.fromFirestore(doc.data() as Map<String, dynamic>, doc.id),
        )
        .toList();
  }

  // ----- Real-time Dinleyiciler -----

  // Real-time planlanan görev dinleyicisi (Son tarihi belirlenmiş TÜM görevler)
  static Stream<List<Task>> listenToPlannedTasks() {
    final collection = _tasksCollection;
    if (collection == null) return Stream.value([]);

    return collection
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map(
                (doc) => Task.fromFirestore(
                  doc.data() as Map<String, dynamic>,
                  doc.id,
                ),
              )
              .where(
                (task) => task.dueDate != null || task.category == 'planlanan',
              )
              .toList(),
        );
  }

  // Real-time görev dinleyicisi - kategoriye göre
  static Stream<List<Task>> listenToTasksByCategory(String category) {
    if (category == 'planlanan') {
      return listenToPlannedTasks();
    }

    final collection = _tasksCollection;
    if (collection == null) return Stream.value([]);

    return collection
        .where('category', isEqualTo: category)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map(
                (doc) => Task.fromFirestore(
                  doc.data() as Map<String, dynamic>,
                  doc.id,
                ),
              )
              .toList(),
        );
  }

  // Tüm görevleri dinle
  static Stream<List<Task>> listenToAllTasks() {
    final collection = _tasksCollection;
    if (collection == null) return Stream.value([]);

    return collection
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map(
                (doc) => Task.fromFirestore(
                  doc.data() as Map<String, dynamic>,
                  doc.id,
                ),
              )
              .toList(),
        );
  }

  // Önemli görevleri dinle
  static Stream<List<Task>> listenToImportantTasks() {
    final collection = _tasksCollection;
    if (collection == null) return Stream.value([]);

    return collection
        .where('isImportant', isEqualTo: true)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map(
                (doc) => Task.fromFirestore(
                  doc.data() as Map<String, dynamic>,
                  doc.id,
                ),
              )
              .toList(),
        );
  }

  static Stream<List<Task>> listenToTodayTasks() {
    final collection = _tasksCollection;
    if (collection == null) return Stream.value([]);

    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final tomorrow = today.add(Duration(days: 1));

    return collection
        .where('dueDate', isGreaterThanOrEqualTo: Timestamp.fromDate(today))
        .where('dueDate', isLessThan: Timestamp.fromDate(tomorrow))
        .orderBy('dueDate')
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map(
                (doc) => Task.fromFirestore(
                  doc.data() as Map<String, dynamic>,
                  doc.id,
                ),
              )
              .toList(),
        );
  }

  static Future<void> deleteTasksOlderThanToday() async {
    final collection = _tasksCollection;
    if (collection == null) return;

    final today = DateTime.now();
    final todayStart = DateTime(today.year, today.month, today.day);

    final snapshot = await collection
        .where('dueDate', isLessThan: Timestamp.fromDate(todayStart))
        .get();

    final batch = FirebaseFirestore.instance.batch();
    for (final doc in snapshot.docs) {
      batch.delete(doc.reference);
    }
    await batch.commit();
  }

  // Tamamlanmış görevleri dinle
  static Stream<List<Task>> listenToCompletedTasks() {
    final collection = _tasksCollection;
    if (collection == null) return Stream.value([]);

    return collection
        .where('isCompleted', isEqualTo: true)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map(
                (doc) => Task.fromFirestore(
                  doc.data() as Map<String, dynamic>,
                  doc.id,
                ),
              )
              .toList(),
        );
  }
}
