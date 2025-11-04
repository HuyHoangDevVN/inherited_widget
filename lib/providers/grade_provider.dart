import 'package:flutter/material.dart';
import '../models/student.dart';

class GradeProvider extends StatefulWidget {
  final Widget child;
  const GradeProvider({super.key, required this.child});

  @override
  State<GradeProvider> createState() => _GradeProviderState();

  /// Convenience method to obtain provider from context.
  static GradeInherited of(BuildContext context) => GradeInherited._of(context);
}

class _GradeProviderState extends State<GradeProvider> {
  // sample students
  List<Student> students = [
    Student(id: 's1', name: 'Nguyễn Văn A'),
    Student(id: 's2', name: 'Trần Thị B'),
    Student(id: 's3', name: 'Lê Văn C'),
    Student(id: 's4', name: 'Phạm Thị D'),
  ];

  int _version = 0; // bump to notify dependent widgets

  void setScore(String id, double? score) {
    setState(() {
      final s = students.firstWhere((e) => e.id == id);
      s.score = score;
      _version++;
    });
  }

  double get average {
    final scores = students
        .map((s) => s.score)
        .where((s) => s != null)
        .cast<double>()
        .toList();
    if (scores.isEmpty) return 0.0;
    return scores.reduce((a, b) => a + b) / scores.length;
  }

  @override
  Widget build(BuildContext context) {
    return GradeInherited(
      students: students,
      setScore: setScore,
      average: average,
      version: _version,
      child: widget.child,
    );
  }
}

class GradeInherited extends InheritedWidget {
  final List<Student> students;
  final void Function(String id, double? score) setScore;
  final double average;
  final int version; // change indicator

  const GradeInherited({
    super.key,
    required this.students,
    required this.setScore,
    required this.average,
    required this.version,
    required super.child,
  });

  static GradeInherited _of(BuildContext context) {
    final GradeInherited? result = context
        .dependOnInheritedWidgetOfExactType<GradeInherited>();
    assert(result != null, 'No GradeInherited found in context');
    return result!;
  }

  /// Only notify dependents when version changes (state updated)
  @override
  bool updateShouldNotify(covariant GradeInherited oldWidget) =>
      version != oldWidget.version;
}
