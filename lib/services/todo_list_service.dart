// ignore_for_file: deprecated_member_use

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:uuid/uuid.dart';
import '../models/todo_list_model.dart';
import '../config/firebase_config.dart';

class TodoListService {
  static const Uuid _uuid = Uuid();

  static String? get _currentUserId => FirebaseAuth.instance.currentUser?.uid;

  static CollectionReference? get _todoListsCollection {
    final userId = _currentUserId;
    if (userId == null) return null;
    return FirebaseConfig.getTodoListsCollection(userId);
  }

  static Future<List<TodoListModel>> getAllLists() async {
    final collection = _todoListsCollection;
    if (collection == null) return [];

    final snapshot = await collection
        .orderBy('isDefault', descending: true)
        .get();

    return snapshot.docs
        .map(
          (doc) => TodoListModel.fromFirestore(
            doc.data() as Map<String, dynamic>,
            doc.id,
          ),
        )
        .toList();
  }

  static Future<String> addList(CustomList list) async {
    final collection = _todoListsCollection;
    if (collection == null) throw Exception('Kullanıcı oturumu açık değil');

    final id = _uuid.v4();
    final userId = _currentUserId!;

    final todoListModel = TodoListModel.fromCustomList(list, id, userId);

    await collection.doc(id).set(todoListModel.toFirestore());
    return id;
  }

  static Future<void> updateList(String id, CustomList updatedList) async {
    final collection = _todoListsCollection;
    if (collection == null) throw Exception('Kullanıcı oturumu açık değil');

    final userId = _currentUserId!;

    final todoListModel = TodoListModel(
      id: id,
      title: updatedList.title,
      iconKey: updatedList.icon.codePoint.toString(),
      colorValue: updatedList.color.value,
      backgroundImage: updatedList.backgroundImage,
      userId: userId,
    );

    await collection.doc(id).update(todoListModel.toFirestore());
  }

  // Liste sil
  static Future<void> deleteList(String id) async {
    final collection = _todoListsCollection;
    if (collection == null) throw Exception('Kullanıcı oturumu açık değil');

    await collection.doc(id).delete();
  }

  // Tüm custom listeleri getir
  static Future<List<CustomList>> getAllCustomLists() async {
    final lists = await getAllLists();
    return lists.map((model) => model.toCustomList()).toList();
  }

  // Belirli bir liste getir
  static Future<TodoListModel?> getList(String id) async {
    final collection = _todoListsCollection;
    if (collection == null) return null;

    final doc = await collection.doc(id).get();
    if (doc.exists) {
      return TodoListModel.fromFirestore(
        doc.data() as Map<String, dynamic>,
        doc.id,
      );
    }
    return null;
  }

  // Kullanıcı değiştiğinde temizlik yap
  static void clearCache() {
    // Gerekirse local cache temizliği yapılabilir
  }

  // Real-time listener
  static Stream<List<TodoListModel>> listenToLists() {
    final collection = _todoListsCollection;
    if (collection == null) return Stream.value([]);

    return collection
        .orderBy('isDefault', descending: true)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map(
                (doc) => TodoListModel.fromFirestore(
                  doc.data() as Map<String, dynamic>,
                  doc.id,
                ),
              )
              .toList(),
        );
  }
}
