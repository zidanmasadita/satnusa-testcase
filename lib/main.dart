import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:test_case/core/constants/app_theme.dart';
import 'package:test_case/providers/post_provider.dart';
import 'package:test_case/providers/user_provider.dart';
import 'package:test_case/screens/user_list_screen.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => UserProvider()),
        ChangeNotifierProvider(create: (_) => PostProvider()),
      ],
      child: MaterialApp(
        title: 'User Directory',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.theme,
        home: const UserListScreen(),
      ),
    );
  }
}
