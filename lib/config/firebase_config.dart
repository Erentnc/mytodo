// ignore_for_file: deprecated_member_use, avoid_print

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';

class FirebaseConfig {
  static FirebaseFirestore get firestore => FirebaseFirestore.instance;
  static FirebaseAuth get auth => FirebaseAuth.instance;
  static FirebaseStorage get storage => FirebaseStorage.instance;

  // Koleksiyon ID'leri - Sabitler
  static const String usersCollection = 'users';
  static const String tasksSubCollection = 'tasks';
  static const String todoListsSubCollection = 'todo_lists';
  static const String userDataSubCollection = 'user_data';
  static const String userProfileDocument = 'profile';
  static const String userSettingsDocument = 'settings';

  static DocumentReference? getUserDocument(String userId) {
    return firestore.collection(usersCollection).doc(userId);
  }

  static DocumentReference? getUserProfileDocument(String userId) {
    return getUserDocument(
      userId,
    )?.collection(userDataSubCollection).doc(userProfileDocument);
  }

  static DocumentReference? getUserSettingsDocument(String userId) {
    return getUserDocument(
      userId,
    )?.collection(userDataSubCollection).doc(userSettingsDocument);
  }

  static CollectionReference? getTasksCollection(String userId) {
    return getUserDocument(userId)?.collection(tasksSubCollection);
  }

  static CollectionReference? getTodoListsCollection(String userId) {
    return getUserDocument(userId)?.collection(todoListsSubCollection);
  }

  static CollectionReference? getUserDataCollection(String userId) {
    return getUserDocument(userId)?.collection(userDataSubCollection);
  }

  static Future<void> createUserDocument(
    String userId,
    Map<String, dynamic> userData,
  ) async {
    try {
      await getUserDocument(userId)?.set({
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
        'email': userData['email'],
        'displayName': userData['displayName'],
        'photoURL': userData['photoURL'],
        ...userData,
      });

      // Kullanıcı profil dokümanını oluştur
      await getUserProfileDocument(userId)?.set({
        'displayName': userData['displayName'] ?? '',
        'email': userData['email'] ?? '',
        'photoURL': userData['photoURL'] ?? '',
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      });

      // Varsayılan ayarları oluştur
      await getUserSettingsDocument(userId)?.set({
        'theme': 'system', // light, dark, system
        'language': 'tr',
        'notifications': true,
        'soundEnabled': true,
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      });

      print('Kullanıcı dokümanları başarıyla oluşturuldu: $userId');
    } catch (e) {
      print('Kullanıcı dokümanı oluşturulurken hata: $e');
      rethrow;
    }
  }

  // Kullanıcı dokümanının var olup olmadığını kontrol et
  static Future<bool> userDocumentExists(String userId) async {
    try {
      final doc = await getUserDocument(userId)?.get();
      return doc?.exists ?? false;
    } catch (e) {
      print('Kullanıcı dokümanı kontrol edilirken hata: $e');
      return false;
    }
  }

  // Kullanıcı verilerini güncelle
  static Future<void> updateUserData(
    String userId,
    Map<String, dynamic> data,
  ) async {
    try {
      await getUserDocument(
        userId,
      )?.update({...data, 'updatedAt': FieldValue.serverTimestamp()});
    } catch (e) {
      print('Kullanıcı verisi güncellenirken hata: $e');
      rethrow;
    }
  }

  // Kullanıcı profilini güncelle
  static Future<void> updateUserProfile(
    String userId,
    Map<String, dynamic> profileData,
  ) async {
    try {
      await getUserProfileDocument(
        userId,
      )?.update({...profileData, 'updatedAt': FieldValue.serverTimestamp()});
    } catch (e) {
      print('Kullanıcı profili güncellenirken hata: $e');
      rethrow;
    }
  }

  // Kullanıcı ayarlarını güncelle
  static Future<void> updateUserSettings(
    String userId,
    Map<String, dynamic> settings,
  ) async {
    try {
      await getUserSettingsDocument(
        userId,
      )?.update({...settings, 'updatedAt': FieldValue.serverTimestamp()});
    } catch (e) {
      print('Kullanıcı ayarları güncellenirken hata: $e');
      rethrow;
    }
  }

  // Kullanıcının tüm verilerini sil
  static Future<void> deleteUserData(String userId) async {
    try {
      final batch = firestore.batch();

      // Görevleri sil
      final tasksSnapshot = await getTasksCollection(userId)?.get();
      if (tasksSnapshot != null) {
        for (final doc in tasksSnapshot.docs) {
          batch.delete(doc.reference);
        }
      }

      // Todo listelerini sil
      final todoListsSnapshot = await getTodoListsCollection(userId)?.get();
      if (todoListsSnapshot != null) {
        for (final doc in todoListsSnapshot.docs) {
          batch.delete(doc.reference);
        }
      }

      // Kullanıcı verisini sil
      final userDataSnapshot = await getUserDataCollection(userId)?.get();
      if (userDataSnapshot != null) {
        for (final doc in userDataSnapshot.docs) {
          batch.delete(doc.reference);
        }
      }

      // Ana kullanıcı dokümanını sil
      final userDoc = getUserDocument(userId);
      if (userDoc != null) {
        batch.delete(userDoc);
      }

      await batch.commit();
      print('Kullanıcı verileri başarıyla silindi: $userId');
    } catch (e) {
      print('Kullanıcı verileri silinirken hata: $e');
      rethrow;
    }
  }

  // Firestore ayarları
  static Future<void> initializeFirestore() async {
    try {
      // Web için persistence ayarları
      if (FirebaseAuth.instance.currentUser != null) {
        await firestore.enablePersistence(
          const PersistenceSettings(synchronizeTabs: true),
        );
      }
    } catch (e) {
      print('Firestore persistence etkinleştirilemedi: $e');
    }

    // Firestore ayarları
    firestore.settings = const Settings(
      persistenceEnabled: true,
      cacheSizeBytes: Settings.CACHE_SIZE_UNLIMITED,
    );

    print('Firestore başarıyla yapılandırıldı');
  }

  // Collection Group sorguları için yardımcı metodlar
  static Query getAllUserTasks() {
    return firestore.collectionGroup(tasksSubCollection);
  }

  static Query getAllUserTodoLists() {
    return firestore.collectionGroup(todoListsSubCollection);
  }

  // Batch operations için yardımcı metodlar
  static WriteBatch createBatch() {
    return firestore.batch();
  }

  // Transaction yardımcı metodu
  static Future<T> runTransaction<T>(
    Future<T> Function(Transaction transaction) updateFunction,
  ) async {
    return await firestore.runTransaction(updateFunction);
  }
}
