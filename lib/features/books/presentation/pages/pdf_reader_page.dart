import 'package:flutter/material.dart';
import 'package:syncfusion_flutter_pdfviewer/pdfviewer.dart';

import '../../domain/book.dart';

class PdfReaderPage extends StatelessWidget {
  final Book book;

  const PdfReaderPage({super.key, required this.book});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(book.title),
      ),
      body: Column(
        children: [
          Expanded(
            child: SfPdfViewer.network(
              book.pdfUrl,
              canShowScrollStatus: true,
              canShowScrollHead: true,
              onDocumentLoadFailed: (details) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      'Не удалось открыть PDF: ${details.error} (${details.description})',
                    ),
                  ),
                );
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Автор книги: ${book.author}',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
                if (book.ownerEmail.isNotEmpty)
                  Text(
                    'Добавил: ${book.ownerEmail}',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

