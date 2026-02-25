import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../services/notification_service.dart';
import '../bloc/books_cubit.dart';

class EditBookPage extends StatefulWidget {
  const EditBookPage({super.key});

  @override
  State<EditBookPage> createState() => _EditBookPageState();
}

class _EditBookPageState extends State<EditBookPage> {
  final _titleController = TextEditingController();
  final _authorController = TextEditingController();
  final _coverUrlController = TextEditingController();
  final _pdfUrlController = TextEditingController();

  @override
  void dispose() {
    _titleController.dispose();
    _authorController.dispose();
    _coverUrlController.dispose();
    _pdfUrlController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final title = _titleController.text.trim();
    final author = _authorController.text.trim();

    if (title.isEmpty || author.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Введите название и автора')),
      );
      return;
    }

    final booksCubit = context.read<BooksCubit>();
    await booksCubit.addBook(
      title: title,
      author: author,
      coverUrl: _coverUrlController.text.trim(),
      pdfUrl: _pdfUrlController.text.trim(),
    );

    if (mounted) {
      await NotificationService().showSimpleNotification(
        title: 'Книга добавлена',
        body: '«$title» успешно сохранена в библиотеке',
      );
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Добавить книгу'),
      ),
      body: BlocBuilder<BooksCubit, BooksState>(
        builder: (context, state) {
          final isSaving = state.isMutating;

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                TextField(
                  controller: _titleController,
                  decoration: const InputDecoration(
                    labelText: 'Название книги',
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _authorController,
                  decoration: const InputDecoration(
                    labelText: 'Автор',
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _coverUrlController,
                  decoration: const InputDecoration(
                    labelText: 'Ссылка на обложку (из интернета)',
                  ),
                  onChanged: (_) => setState(() {}),
                ),
                if (_coverUrlController.text.trim().isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: 12),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: AspectRatio(
                        aspectRatio: 3 / 4,
                        child: Image.network(
                          _coverUrlController.text.trim(),
                          fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) => const Center(
                            child: Text('Не удалось загрузить изображение'),
                          ),
                        ),
                      ),
                    ),
                  ),
                const SizedBox(height: 12),
                TextField(
                  controller: _pdfUrlController,
                  decoration: const InputDecoration(
                    labelText: 'Ссылка на PDF',
                  ),
                ),
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: isSaving ? null : _save,
                    child: isSaving
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              valueColor:
                                  AlwaysStoppedAnimation(Colors.white),
                            ),
                          )
                        : const Text('Сохранить'),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

