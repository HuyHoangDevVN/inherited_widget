# GIÁO ÁN MỚI - Phần thực hành chi tiết

## 4. THỰC HÀNH — CHI TIẾT (0:10–0:45) — 35 phút

### Bước 4.1: Tạo cấu trúc thư mục (0:10–0:12) — 2 phút

**Mục tiêu:** Học viên hiểu cấu trúc dự án, tổ chức code theo module.

**Lời dẫn mẫu:**

> "Ta sẽ tổ chức code theo cấu trúc rõ ràng: models cho dữ liệu, providers cho state management, screens cho màn hình, widgets cho các thành phần tái sử dụng."

**Cấu trúc:**

```
lib/
├── main.dart
├── models/
│   └── student.dart
├── providers/
│   └── grade_provider.dart
├── screens/
│   ├── home_screen.dart
│   └── score_entry_screen.dart
└── widgets/
    ├── student_list.dart
    └── overview.dart
```

**Hoạt động:** Học viên tạo các thư mục trong project.

---

### Bước 4.2: Model Student (0:12–0:15) — 3 phút

**Mục tiêu:** Tạo class Student lưu id, name, score.

**Code mẫu (`lib/models/student.dart`):**

```dart
class Student {
  final String id;
  final String name;
  double? score;

  Student({required this.id, required this.name, this.score});
}
```

**Giải thích:**

- `id`: unique identifier
- `name`: tên sinh viên
- `score`: nullable (có thể chưa có điểm)

**Kiểm tra:** "Tại sao score là nullable?" → Vì sinh viên có thể chưa có điểm.

---

### Bước 4.3: GradeProvider (InheritedWidget) (0:15–0:22) — 7 phút

**Mục tiêu:** Viết GradeProvider và GradeInherited để chia sẻ danh sách sinh viên + hàm setScore.

**Lời dẫn mẫu:**

> "GradeProvider là StatefulWidget giữ danh sách sinh viên. Khi gọi setScore, ta setState và tăng \_version. GradeInherited (InheritedWidget) wrap toàn bộ app, cung cấp students, average, và setScore cho các widget con."

**Code mẫu (`lib/providers/grade_provider.dart`):**

```dart
import 'package:flutter/material.dart';
import '../models/student.dart';

class GradeProvider extends StatefulWidget {
  final Widget child;
  const GradeProvider({super.key, required this.child});

  @override
  State<GradeProvider> createState() => _GradeProviderState();

  static GradeInherited of(BuildContext context) => GradeInherited._of(context);
}

class _GradeProviderState extends State<GradeProvider> {
  List<Student> students = [
    Student(id: 's1', name: 'Nguyễn Văn A'),
    Student(id: 's2', name: 'Trần Thị B'),
    Student(id: 's3', name: 'Lê Văn C'),
    Student(id: 's4', name: 'Phạm Thị D'),
  ];

  int _version = 0;

  void setScore(String id, double? score) {
    setState(() {
      final s = students.firstWhere((e) => e.id == id);
      s.score = score;
      _version++;
    });
  }

  double get average {
    final scores = students.map((s) => s.score).where((s) => s != null).cast<double>().toList();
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
  final int version;

  const GradeInherited({
    super.key,
    required this.students,
    required this.setScore,
    required this.average,
    required this.version,
    required super.child,
  });

  static GradeInherited _of(BuildContext context) {
    final result = context.dependOnInheritedWidgetOfExactType<GradeInherited>();
    assert(result != null, 'No GradeInherited found in context');
    return result!;
  }

  @override
  bool updateShouldNotify(covariant GradeInherited oldWidget) => version != oldWidget.version;
}
```

**Giải thích từng phần:**

- `GradeProvider`: StatefulWidget giữ state
- `setScore`: tìm sinh viên theo id, cập nhật score, tăng version
- `average`: tính trung bình điểm
- `GradeInherited`: InheritedWidget, `updateShouldNotify` dựa vào version
- `of(context)`: helper static method để lấy provider

**Kiểm tra:** "Tại sao dùng version thay vì so sánh danh sách?" → Tối ưu performance, tránh so sánh deep equality.

---

### Bước 4.4: StudentList widget (0:22–0:28) — 6 phút

**Mục tiêu:** Hiển thị danh sách sinh viên với Card, Avatar, progress bar.

**Code mẫu (`lib/widgets/student_list.dart`):**

```dart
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

    return ListView.separated(
      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
      itemCount: students.length,
      separatorBuilder: (_, __) => const SizedBox(height: 8),
      itemBuilder: (context, index) {
        final s = students[index];
        final bg = _scoreColor(s.score);
        return Card(
          elevation: 2,
          child: ListTile(
            leading: CircleAvatar(backgroundColor: bg, child: Text(_initials(s.name))),
            title: Text(s.name, style: const TextStyle(fontWeight: FontWeight.w600)),
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Điểm: ${s.score != null ? s.score!.toStringAsFixed(1) : "Chưa có"}'),
                if (s.score != null) LinearProgressIndicator(value: (s.score! / 10).clamp(0.0, 1.0), color: bg),
              ],
            ),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => ScoreEntryScreen(studentId: s.id))),
          ),
        );
      },
    );
  }
}
```

**Hoạt động:** Học viên copy/paste, giải thích `_scoreColor` và `_initials`.

---

### Bước 4.5: OverviewCard widget (0:28–0:32) — 4 phút

**Code mẫu (`lib/widgets/overview.dart`):**

```dart
import 'package:flutter/material.dart';
import '../providers/grade_provider.dart';

class OverviewCard extends StatelessWidget {
  const OverviewCard({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = GradeProvider.of(context);
    final avg = provider.average;
    final count = provider.students.length;

    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Row(
          children: [
            Container(
              width: 84,
              height: 84,
              decoration: BoxDecoration(color: Colors.green[50], borderRadius: BorderRadius.circular(8)),
              child: Center(child: Text(avg.toStringAsFixed(2), style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold))),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Tổng quan lớp', style: Theme.of(context).textTheme.titleMedium),
                  const SizedBox(height: 8),
                  Text('Số sinh viên: $count'),
                  const SizedBox(height: 12),
                  LinearProgressIndicator(value: (avg / 10).clamp(0.0, 1.0)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
```

---

### Bước 4.6: ScoreEntryScreen (0:32–0:38) — 6 phút

**Code mẫu (`lib/screens/score_entry_screen.dart`):**

```dart
import 'package:flutter/material.dart';
import '../providers/grade_provider.dart';

class ScoreEntryScreen extends StatefulWidget {
  final String studentId;
  const ScoreEntryScreen({super.key, required this.studentId});

  @override
  State<ScoreEntryScreen> createState() => _ScoreEntryScreenState();
}

class _ScoreEntryScreenState extends State<ScoreEntryScreen> {
  final _controller = TextEditingController();
  double? _sliderValue;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final provider = GradeProvider.of(context);
    final student = provider.students.firstWhere((s) => s.id == widget.studentId);
    _controller.text = student.score?.toString() ?? '';
    _sliderValue = student.score;
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _save() {
    double? value;
    if (_controller.text.trim().isNotEmpty) value = double.tryParse(_controller.text.replaceAll(',', '.'));
    if (_sliderValue != null) value = _sliderValue;
    GradeProvider.of(context).setScore(widget.studentId, value);
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final provider = GradeProvider.of(context);
    final student = provider.students.firstWhere((s) => s.id == widget.studentId);

    return Scaffold(
      appBar: AppBar(title: Text('Nhập điểm: ${student.name}')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            Slider(
              value: (_sliderValue ?? 0.0).clamp(0.0, 10.0),
              min: 0,
              max: 10,
              divisions: 20,
              label: _sliderValue?.toStringAsFixed(1) ?? 'Chưa chọn',
              onChanged: (v) => setState(() {
                _sliderValue = v;
                _controller.text = v.toStringAsFixed(1);
              }),
            ),
            TextField(controller: _controller, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Điểm (0-10)')),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(child: ElevatedButton(onPressed: _save, child: const Text('Lưu'))),
                const SizedBox(width: 12),
                OutlinedButton(onPressed: () => setState(() { _controller.clear(); _sliderValue = null; }), child: const Text('Xóa')),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
```

---

### Bước 4.7: HomeScreen & main.dart (0:38–0:42) — 4 phút

**HomeScreen (`lib/screens/home_screen.dart`):**

```dart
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
          Padding(padding: EdgeInsets.symmetric(horizontal: 12.0), child: OverviewCard()),
          SizedBox(height: 12),
        ],
      ),
    );
  }
}
```

**main.dart:**

```dart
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
```

---

### Bước 4.8: Demo & kiểm tra luồng (0:42–0:45) — 3 phút

**Lời dẫn:**

> "Chạy app, tap vào sinh viên, nhập điểm bằng slider, bấm Lưu. Quan sát: (1) Danh sách cập nhật, (2) Thẻ tổng quan cập nhật điểm trung bình. Hô to 'IT WORKS!' nếu thấy cập nhật."

**Hoạt động:**

- Học viên chạy app
- Cập nhật điểm 2-3 sinh viên
- Quan sát average thay đổi

**Kiểm tra:** "Widget nào được rebuild khi setScore?" → StudentList, OverviewCard (vì cả hai gọi `GradeProvider.of(context)`).

---

## 5. TỔNG KẾT (0:45–0:48)

**Lượng hóa kiến thức:**

- **60% Thực hành:** App chạy, navigation hoạt động, average tự động cập nhật
- **30% Phân tích:** Vẽ sơ đồ luồng dữ liệu từ Provider → Widgets
- **10% Đánh giá:** So sánh với prop-drilling

**Bài tập về nhà:**

1. Thêm chức năng xóa sinh viên
2. Thêm chức năng thêm sinh viên mới
3. Refactor sang `ChangeNotifier` + `provider` package

---

## 6. LỖI THƯỜNG GẶP & GIẢI PHÁP

| Lỗi                                  | Nguyên nhân                         | Giải pháp                                           |
| ------------------------------------ | ----------------------------------- | --------------------------------------------------- |
| `GradeProvider.of(context)` trả null | Provider không bọc đúng scope       | Kiểm tra MaterialApp có wrap trong GradeProvider    |
| Widget không rebuild                 | Không gọi `of(context)` trong build | Dùng `GradeProvider.of(context)` trong build method |
| Hot reload không cập nhật            | Stateful widget cache state         | Hot restart hoặc kiểm tra didChangeDependencies     |

---

## 7. PHIẾU PHÁT TAY (1 trang)

**3 điều cần nhớ:**

1. **GradeProvider = hộp dữ liệu** đặt ở ancestor chung
2. **setState + version** → trigger rebuild widgets phụ thuộc
3. **of(context) trong build** → đăng ký phụ thuộc tự động

**Mẹo:**

- Muốn rebuild: gọi `GradeProvider.of(context)` trong `build()`
- Không muốn rebuild: lấy giá trị 1 lần trong `didChangeDependencies`

---

## 8. TÀI NGUYÊN

- Flutter docs: [InheritedWidget](https://api.flutter.dev/flutter/widgets/InheritedWidget-class.html)
- Provider package: [pub.dev/packages/provider](https://pub.dev/packages/provider)
- Source code: Xem các file trong `lib/`
