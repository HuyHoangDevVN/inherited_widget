import 'package:flutter/material.dart';
import '../widgets/student_list.dart';
import '../widgets/overview.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Danh sách sinh viên')),
      body: Column(
        children: const [
          Expanded(child: StudentList()),
          SizedBox(height: 12),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 12.0),
            child: OverviewCard(),
          ),
          SizedBox(height: 12),
        ],
      ),
    );
  }
}
