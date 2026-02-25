import 'dart:typed_data';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/book.dart';
import '../../../../services/firebase_books_repository.dart';

part 'books_state.dart';

class BooksCubit extends Cubit<BooksState> {
  final FirebaseBooksRepository booksRepository;

  BooksCubit({required this.booksRepository}) : super(const BooksState.initial());

  Future<void> loadBooks() async {
    emit(state.copyWith(status: BooksStatus.loading));
    try {
      final books = await booksRepository.loadBooks();
      emit(state.copyWith(status: BooksStatus.loaded, books: books));
    } catch (_) {
      emit(state.copyWith(status: BooksStatus.error));
    }
  }

  Future<void> addBook({
    required String title,
    required String author,
    required String coverUrl,
    String? pdfUrl,
    Uint8List? pdfBytes,
    String? pdfFileName,
  }) async {
    if (pdfUrl == null && (pdfBytes == null || pdfFileName == null)) {
      throw ArgumentError('Не указан PDF (ни ссылка, ни файл)');
    }

    emit(state.copyWith(isMutating: true));
    try {
      final finalPdfUrl = pdfUrl ??
          await booksRepository.uploadPdf(
            data: pdfBytes!,
            fileName: pdfFileName!,
          );

      await booksRepository.addBook(
        title: title,
        author: author,
        coverUrl: coverUrl,
        pdfUrl: finalPdfUrl,
      );
      await loadBooks();
    } finally {
      emit(state.copyWith(isMutating: false));
    }
  }

  Future<void> toggleFavorite(Book book) async {
    await booksRepository.toggleFavorite(book);
    await loadBooks();
  }
}

