import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../services/notification_service.dart';
import '../../../books/presentation/pages/books_home_page.dart';
import '../bloc/auth_cubit.dart';
import 'login_page.dart';

class AuthGatePage extends StatelessWidget {
  const AuthGatePage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<AuthCubit, AuthState>(
      listener: (context, state) {
        if (state.errorMessage != null) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(state.errorMessage!)),
          );
        }
        if (state.user != null && !state.isLoading) {
          NotificationService().showSimpleNotification(
            title: 'Добро пожаловать',
            body: 'Вы успешно вошли в аккаунт',
          );
        }
      },
      builder: (context, state) {
        if (state.isLoading) {
          return const Scaffold(
            body: Center(
              child: AnimatedOpacity(
                opacity: 1,
                duration: Duration(milliseconds: 400),
                child: CircularProgressIndicator(),
              ),
            ),
          );
        }

        if (state.user == null) {
          return const LoginPage();
        }

        return const BooksHomePage();
      },
    );
  }
}

