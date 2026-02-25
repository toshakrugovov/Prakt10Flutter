part of 'books_cubit.dart';

enum BooksStatus { initial, loading, loaded, error }

class BooksState extends Equatable {
  final BooksStatus status;
  final List<Book> books;
  final bool isMutating;

  const BooksState({
    required this.status,
    required this.books,
    required this.isMutating,
  });

  const BooksState.initial()
      : status = BooksStatus.initial,
        books = const [],
        isMutating = false;

  BooksState copyWith({
    BooksStatus? status,
    List<Book>? books,
    bool? isMutating,
  }) {
    return BooksState(
      status: status ?? this.status,
      books: books ?? this.books,
      isMutating: isMutating ?? this.isMutating,
    );
  }

  @override
  List<Object?> get props => [status, books, isMutating];
}

