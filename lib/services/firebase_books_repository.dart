import 'dart:typed_data';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';

import '../features/books/domain/book.dart';

class FirebaseBooksRepository {
  final _firestore = FirebaseFirestore.instance;
  final _auth = FirebaseAuth.instance;
  final _storage = FirebaseStorage.instance;

  CollectionReference<Map<String, dynamic>> get _books =>
      _firestore.collection('books');

  String get _userId => _auth.currentUser!.uid;

  Future<String> uploadPdf({
    required Uint8List data,
    required String fileName,
  }) async {
    final ref = _storage
        .ref()
        .child('books')
        .child(_userId)
        .child(fileName);
    final uploadTask = await ref.putData(
      data,
      SettableMetadata(contentType: 'application/pdf'),
    );
    return uploadTask.ref.getDownloadURL();
  }

  Future<List<Book>> loadBooks() async {
    final snapshot = await _books.get();
    return snapshot.docs.map((doc) {
      final data = doc.data();
      final favorites = List<String>.from(data['favorites'] ?? []);
      return Book(
        id: doc.id,
        title: data['title'] as String? ?? '',
        author: data['author'] as String? ?? '',
        coverUrl: data['coverUrl'] as String? ?? '',
        pdfUrl: data['pdfUrl'] as String? ?? '',
        isFavorite: favorites.contains(_userId),
        ownerEmail: data['ownerEmail'] as String? ?? '',
      );
    }).toList();
  }

  Future<void> addBook({
    required String title,
    required String author,
    required String coverUrl,
    required String pdfUrl,
  }) async {
    await _books.add({
      'title': title,
      'author': author,
      'coverUrl': coverUrl,
      'pdfUrl': pdfUrl,
      'favorites': <String>[],
      'createdAt': FieldValue.serverTimestamp(),
      'ownerEmail': _auth.currentUser?.email ?? '',
    });
  }

  Future<void> toggleFavorite(Book book) async {
    final docRef = _books.doc(book.id);
    await _firestore.runTransaction((tx) async {
      final snap = await tx.get(docRef);
      final data = snap.data() as Map<String, dynamic>? ?? {};
      final favorites = List<String>.from(data['favorites'] ?? []);

      if (favorites.contains(_userId)) {
        favorites.remove(_userId);
      } else {
        favorites.add(_userId);
      }

      tx.update(docRef, {'favorites': favorites});
    });
  }
}

