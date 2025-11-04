import 'package:flutter/material.dart';

import 'providers/grade_provider.dart';
import 'screens/home_screen.dart';

void main() => runApp(const GradeApp());

class GradeApp extends StatelessWidget {
  const GradeApp({super.key});

  @override
  Widget build(BuildContext context) {
    return GradeProvider(
      child: MaterialApp(
        title: 'Ứng dụng quản lý điểm sinh viên',
        theme: ThemeData(primarySwatch: Colors.blue),
        home: const HomeScreen(),
        debugShowCheckedModeBanner: false,
      ),
    );
  }
}
