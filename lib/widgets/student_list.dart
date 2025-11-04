import 'package:flutter/material.dart';
import '../providers/grade_provider.dart';
import '../screens/score_entry_screen.dart';

class StudentList extends StatelessWidget {
  const StudentList({super.key});

  Color _scoreColor(double? score) {
    if (score == null) return Colors.grey.shade400;
    if (score >= 8) return Colors.green;
    if (score >= 5) return Colors.orange;
    return Colors.red;
  }

  String _initials(String name) {
    final parts = name.split(' ');
    if (parts.length == 1) return parts.first.substring(0, 1).toUpperCase();
    return '${parts[0][0]}${parts.last[0]}'.toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    final provider = GradeProvider.of(context);
    final students = provider.students;

    if (students.isEmpty) {
      return const Center(child: Text('Không có sinh viên'));
    }

    return ListView.separated(
      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
      itemCount: students.length,
      separatorBuilder: (_, __) => const SizedBox(height: 8),
      itemBuilder: (context, index) {
        final s = students[index];
        final bg = _scoreColor(s.score);
        return Card(
          elevation: 2,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
          child: ListTile(
            contentPadding: const EdgeInsets.symmetric(
              vertical: 8,
              horizontal: 12,
            ),
            leading: CircleAvatar(
              backgroundColor: bg,
              child: Text(
                _initials(s.name),
                style: const TextStyle(color: Colors.white),
              ),
            ),
            title: Text(
              s.name,
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 4),
                Text(
                  'Điểm: ${s.score != null ? s.score!.toStringAsFixed(1) : "Chưa có"}',
                ),
                const SizedBox(height: 6),
                if (s.score != null)
                  LinearProgressIndicator(
                    value: (s.score! / 10).clamp(0.0, 1.0),
                    color: bg,
                    backgroundColor: Colors.grey.shade200,
                  ),
              ],
            ),
            trailing: const Icon(Icons.chevron_right),
            onTap: () async {
              await Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => ScoreEntryScreen(studentId: s.id),
                ),
              );
            },
          ),
        );
      },
    );
  }
}
