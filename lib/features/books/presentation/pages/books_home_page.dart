import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/book.dart';
import '../../../auth/presentation/bloc/auth_cubit.dart';
import '../../../../services/notification_service.dart';
import '../bloc/books_cubit.dart';
import 'edit_book_page.dart';
import 'pdf_reader_page.dart';

class BooksHomePage extends StatefulWidget {
  const BooksHomePage({super.key});

  @override
  State<BooksHomePage> createState() => _BooksHomePageState();
}

class _BooksHomePageState extends State<BooksHomePage> {
  int _currentIndex = 0;

  @override
  void initState() {
    super.initState();
    context.read<BooksCubit>().loadBooks();
  }

  @override
  Widget build(BuildContext context) {
    final authState = context.watch<AuthCubit>().state;
    final titles = ['Моя библиотека', 'Избранное', 'Профиль'];

    return Scaffold(
      appBar: AppBar(
        title: Text(titles[_currentIndex]),
        actions: [
          IconButton(
            tooltip: 'Выйти',
            icon: const Icon(Icons.logout),
            onPressed: () {
              context.read<AuthCubit>().signOut();
            },
          ),
        ],
      ),
      body: BlocBuilder<BooksCubit, BooksState>(
        builder: (context, state) {
          if (_currentIndex == 2) {
            // Профиль
            final email = authState.user?.email ?? 'Неизвестный пользователь';
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const CircleAvatar(
                    radius: 32,
                    child: Icon(Icons.person, size: 32),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    email,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ],
              ),
            );
          }

          if (state.status == BooksStatus.loading) {
            return const Center(
              child: AnimatedOpacity(
                opacity: 1,
                duration: Duration(milliseconds: 400),
                child: CircularProgressIndicator(),
              ),
            );
          }

          if (state.status == BooksStatus.error) {
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text('Ошибка загрузки книг'),
                  const SizedBox(height: 8),
                  ElevatedButton(
                    onPressed: () =>
                        context.read<BooksCubit>().loadBooks(),
                    child: const Text('Повторить'),
                  ),
                ],
              ),
            );
          }

          final allBooks = state.books;
          final visibleBooks = _currentIndex == 1
              ? allBooks.where((b) => b.isFavorite).toList()
              : allBooks;

          if (visibleBooks.isEmpty) {
            if (_currentIndex == 1) {
              return const Center(
                child: Text('У вас пока нет избранных книг.'),
              );
            } else {
              return const Center(
                child: Text('Список книг пуст. Добавьте первую книгу.'),
              );
            }
          }

          return AnimatedSwitcher(
            duration: const Duration(milliseconds: 300),
            child: ListView.builder(
              key: ValueKey('${_currentIndex}-${visibleBooks.length}'),
              padding: const EdgeInsets.all(16),
              itemCount: visibleBooks.length,
              itemBuilder: (context, index) {
                final book = visibleBooks[index];
                return _BookCard(book: book);
              },
            ),
          );
        },
      ),
      floatingActionButton: _currentIndex == 0
          ? FloatingActionButton(
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => const EditBookPage(),
                  ),
                );
              },
              child: const Icon(Icons.add),
            )
          : null,
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (index) {
          setState(() {
            _currentIndex = index;
          });
        },
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.library_books),
            label: 'Книги',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.favorite),
            label: 'Избранное',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person),
            label: 'Профиль',
          ),
        ],
      ),
    );
  }
}

class _BookCard extends StatelessWidget {
  final Book book;

  const _BookCard({required this.book});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: AnimatedScale(
        duration: const Duration(milliseconds: 200),
        scale: 1,
        child: Card(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          child: ListTile(
            leading: book.coverUrl.isNotEmpty
                ? ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: Image.network(
                      book.coverUrl,
                      width: 40,
                      height: 60,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => const Icon(Icons.book),
                    ),
                  )
                : const Icon(Icons.book),
            title: Text(book.title),
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(book.author),
                if (book.ownerEmail.isNotEmpty)
                  Text(
                    'Добавил: ${book.ownerEmail}',
                    style: Theme.of(context)
                        .textTheme
                        .bodySmall
                        ?.copyWith(color: Colors.grey[600]),
                  ),
              ],
            ),
            trailing: IconButton(
              icon: AnimatedSwitcher(
                duration: const Duration(milliseconds: 200),
                transitionBuilder: (child, animation) => ScaleTransition(
                  scale: animation,
                  child: child,
                ),
                child: Icon(
                  book.isFavorite ? Icons.favorite : Icons.favorite_border,
                  key: ValueKey(book.isFavorite),
                  color: book.isFavorite ? Colors.red : null,
                ),
              ),
              onPressed: () async {
                final wasFavorite = book.isFavorite;
                await context.read<BooksCubit>().toggleFavorite(book);
                if (!wasFavorite) {
                  await NotificationService().showSimpleNotification(
                    title: 'Добавлено в избранное',
                    body: '«${book.title}» добавлена в избранное',
                  );
                }
              },
            ),
            onTap: () {
              if (book.pdfUrl.isEmpty) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Для книги не указана ссылка на PDF')),
                );
                return;
              }
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => PdfReaderPage(book: book),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

