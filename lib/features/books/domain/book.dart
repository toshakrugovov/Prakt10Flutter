import 'package:equatable/equatable.dart';

class Book extends Equatable {
  final String id;
  final String title;
  final String author;
  final String coverUrl;
  final String pdfUrl;
  final bool isFavorite;
  final String ownerEmail;

  const Book({
    required this.id,
    required this.title,
    required this.author,
    required this.coverUrl,
    required this.pdfUrl,
    required this.isFavorite,
    required this.ownerEmail,
  });

  Book copyWith({
    String? id,
    String? title,
    String? author,
    String? coverUrl,
    String? pdfUrl,
    bool? isFavorite,
      String? ownerEmail,
  }) {
    return Book(
      id: id ?? this.id,
      title: title ?? this.title,
      author: author ?? this.author,
      coverUrl: coverUrl ?? this.coverUrl,
      pdfUrl: pdfUrl ?? this.pdfUrl,
      isFavorite: isFavorite ?? this.isFavorite,
        ownerEmail: ownerEmail ?? this.ownerEmail,
    );
  }

  @override
    List<Object?> get props =>
        [id, title, author, coverUrl, pdfUrl, isFavorite, ownerEmail];
}

