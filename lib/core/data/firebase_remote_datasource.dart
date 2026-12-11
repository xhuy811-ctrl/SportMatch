// ignore_for_file: avoid_print

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:sportmatch/core/enum/app_enum.dart';
import 'package:sportmatch/features/admin/profile/data/models/user_model.dart';

/// A generic Firestore DataSource for basic CRUD operations.
/// T = Model type that represents the Firestore document.
class FirebaseRemoteDS<T> {
  final String collectionName;
  final T Function(DocumentSnapshot doc) fromFirestore;
  final Map<String, dynamic> Function(T item) toFirestore;

  FirebaseRemoteDS({
    required this.collectionName,
    required this.fromFirestore,
    required this.toFirestore,
  });

  CollectionReference get _collection =>
      FirebaseFirestore.instance.collection(collectionName);

  Future<void> _ensureAuthenticated() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      throw FirebaseAuthException(
        code: 'no-current-user',
        message: 'Cần đăng nhập để truy cập dữ liệu.',
      );
    }

    // Firebase caches valid tokens and refreshes them when they expire.
    // Firestore automatically attaches the current Firebase token to requests.
    final idToken = await user.getIdToken();
    if (idToken == null || idToken.isEmpty) {
      throw FirebaseAuthException(
        code: 'missing-id-token',
        message: 'Không thể lấy token phiên đăng nhập.',
      );
    }
  }

  /// Get all documents in the collection
  Future<List<T>> getAll() async {
    await _ensureAuthenticated();
    final snapshot = await _collection.get();
    return snapshot.docs.map((doc) {
      final data = fromFirestore(doc);
      return data;
    }).toList();
  }

  /// Get a single document by ID
  Future<T?> getById(String id) async {
    await _ensureAuthenticated();
    final doc = await _collection.doc(id).get();
    if (!doc.exists) return null;
    return fromFirestore(doc);
  }

  /// Add a new document
  Future<String> add(T item) async {
    await _ensureAuthenticated();
    final docRef = await _collection.add(toFirestore(item));
    return docRef.id;
  }

  Future<void> set(String id, T item) async {
    await _ensureAuthenticated();
    await _collection.doc(id).set(toFirestore(item));
  }

  /// Update an existing document
  Future<void> update(String id, T item) async {
    await _ensureAuthenticated();
    await _collection.doc(id).update(toFirestore(item));
  }

  /// Delete a document
  Future<void> delete(String id) async {
    await _ensureAuthenticated();
    await _collection.doc(id).delete();
  }

  /// Listen to realtime changes in a collection
  Stream<List<T>> watchAll() async* {
    await _ensureAuthenticated();
    yield* _collection
        .orderBy('created_at', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs.map((e) => fromFirestore(e)).toList());
  }

  Future<List<T>> searchByField({
    required String field,
    required String prefix,
    int? limit,
  }) async {
    if (prefix.isEmpty) {
      return [];
    }
    try {
      await _ensureAuthenticated();
      Query query = _collection;

      query = query
          .where(field, isGreaterThanOrEqualTo: prefix)
          .where(field, isLessThan: '$prefix\uf8ff')
          .orderBy(field);
      if (limit != null) {
        query = query.limit(limit);
      }

      final snapshot = await query.get();
      return snapshot.docs.map((e) => fromFirestore(e)).toList();
    } on FirebaseAuthException {
      rethrow;
    } catch (e) {
      print("Lỗi khi tìm kiếm theo prefix trong Firestore: $e");
      return [];
    }
  }

  Future<List<T>> getAllById(String field, String id) async {
    await _ensureAuthenticated();
    final snapshot = await _collection.where(field, isEqualTo: id).get();   
    final list = snapshot.docs.map((doc) => fromFirestore(doc)).toList();

    // 3. Trả về đúng kiểu List<T>
    return list;
  }

  Future<List<AppRole>> getRolesByUserId(String userId) async {
    try {
      await _ensureAuthenticated();
      final userDoc = await FirebaseFirestore.instance
          .collection('users')
          .doc(userId)
          .get();
      final userData = userDoc.data();
      if (!userDoc.exists || userData == null) {
        return const [];
      }

      final user = UserModel.fromMap(userData, documentId: userDoc.id);
      return user.roles;
    } on FirebaseException catch (error) {
      print('Không thể tải role của user "$userId": $error');
      rethrow;
    }
  }
}
