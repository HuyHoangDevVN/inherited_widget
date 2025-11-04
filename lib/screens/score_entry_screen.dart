import 'package:flutter/material.dart';
import '../providers/grade_provider.dart';

class ScoreEntryScreen extends StatefulWidget {
  final String studentId;
  const ScoreEntryScreen({super.key, required this.studentId});

  @override
  State<ScoreEntryScreen> createState() => _ScoreEntryScreenState();
}

class _ScoreEntryScreenState extends State<ScoreEntryScreen> {
  final _formKey = GlobalKey<FormState>();
  final _controller = TextEditingController();
  double? _sliderValue;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final provider = GradeProvider.of(context);
    final student = provider.students.firstWhere(
      (s) => s.id == widget.studentId,
    );
    _controller.text = student.score != null ? student.score!.toString() : '';
    _sliderValue = student.score;
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _save() {
    if (_formKey.currentState?.validate() ?? false) {
      final text = _controller.text.trim();
      double? value;
      if (text.isNotEmpty) value = double.tryParse(text.replaceAll(',', '.'));
      // prefer slider value if set
      if (_sliderValue != null) value = _sliderValue;
      GradeProvider.of(context).setScore(widget.studentId, value);
      Navigator.of(context).pop();
    }
  }

  void _clear() {
    setState(() {
      _controller.clear();
      _sliderValue = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final provider = GradeProvider.of(context);
    final student = provider.students.firstWhere(
      (s) => s.id == widget.studentId,
    );

    return Scaffold(
      appBar: AppBar(title: Text('Nhập điểm: ${student.name}')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Tên: ${student.name}',
                style: const TextStyle(fontSize: 18),
              ),
              const SizedBox(height: 12),
              const Text('Chọn bằng slider (hoặc nhập thủ công)'),
              const SizedBox(height: 8),
              Slider(
                value: (_sliderValue ?? 0.0).clamp(0.0, 10.0),
                min: 0,
                max: 10,
                divisions: 20,
                label: _sliderValue != null
                    ? (_sliderValue!.toStringAsFixed(1))
                    : 'Chưa chọn',
                onChanged: (v) => setState(() {
                  _sliderValue = v;
                  _controller.text = v.toStringAsFixed(1);
                }),
              ),
              TextFormField(
                controller: _controller,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: const InputDecoration(
                  labelText: 'Điểm (0-10), để trống = chưa có',
                ),
                validator: (v) {
                  if (v == null || v.isEmpty) return null; // allow empty
                  final d = double.tryParse(v.replaceAll(',', '.'));
                  if (d == null) return 'Sai định dạng';
                  if (d < 0 || d > 10) return 'Điểm phải trong [0,10]';
                  return null;
                },
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton(
                      onPressed: _save,
                      child: const Text('Lưu'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  OutlinedButton(onPressed: _clear, child: const Text('Xóa')),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
