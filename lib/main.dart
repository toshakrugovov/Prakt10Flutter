import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'core/app_theme.dart';
import 'features/auth/presentation/bloc/auth_cubit.dart';
import 'features/auth/presentation/pages/auth_gate_page.dart';
import 'features/books/presentation/bloc/books_cubit.dart';
import 'services/firebase_books_repository.dart';
import 'services/firebase_auth_repository.dart';
import 'services/notification_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: const FirebaseOptions(
      apiKey: 'AIzaSyBK779C1qEhzux_Fpj2W3YFbhM8_mipQpw',
      appId: '1:989803164697:ios:a27ab6e40799d713fda688',
      messagingSenderId: '989803164697',
      projectId: 'books-a2d57',
      storageBucket: 'books-a2d57.firebasestorage.app',
    ),
  );
  await NotificationService().init();

  final authRepository = FirebaseAuthRepository();
  final booksRepository = FirebaseBooksRepository();

  runApp(BookApp(
    authRepository: authRepository,
    booksRepository: booksRepository,
  ));
}

class BookApp extends StatelessWidget {
  final FirebaseAuthRepository authRepository;
  final FirebaseBooksRepository booksRepository;

  const BookApp({
    super.key,
    required this.authRepository,
    required this.booksRepository,
  });

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (_) => AuthCubit(authRepository: authRepository),
        ),
        BlocProvider(
          create: (_) => BooksCubit(booksRepository: booksRepository),
        ),
      ],
      child: MaterialApp(
        title: 'Book Library',
        theme: buildAppTheme(),
        home: const AuthGatePage(),
      ),
    );
  }
}
