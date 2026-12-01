import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await preloadNotes();
  runApp(const XylophoneApp());
}

/// 7 player, mỗi phím một player, đã nạp sẵn âm thanh.
final List<AudioPlayer> notePlayers = [];

/// Nạp sẵn 7 nốt ở chế độ độ trễ thấp (lowLatency) để bấm là phát ngay,
/// không phải tạo player và đọc file lại mỗi lần bấm.
Future<void> preloadNotes() async {
  for (var i = 1; i <= kKeyColors.length; i++) {
    final player = AudioPlayer();
    await player.setPlayerMode(PlayerMode.lowLatency);
    // ReleaseMode.stop: giữ âm thanh trong bộ nhớ sau khi dừng.
    await player.setReleaseMode(ReleaseMode.stop);
    await player.setSource(AssetSource('note$i.wav'));
    notePlayers.add(player);
  }
}

/// Màu của 7 phím đàn, theo thứ tự note1 ... note7.
const List<Color> kKeyColors = [
  Colors.red,
  Colors.orange,
  Colors.yellow,
  Colors.green,
  Colors.teal,
  Colors.blue,
  Colors.purple,
];

/// Tên nốt nhạc hiển thị trên mỗi phím.
const List<String> kNoteNames = ['Đô', 'Rê', 'Mi', 'Fa', 'Sol', 'La', 'Si'];

class XylophoneApp extends StatelessWidget {
  const XylophoneApp({super.key});

  /// Phát âm thanh của phím đàn thứ [soundNumber] (1..7) từ assets/.
  Future<void> playSound(int soundNumber) async {
    final player = notePlayers[soundNumber - 1];
    await player.stop(); // Dừng lần phát trước của phím này (nếu còn).
    await player.resume(); // Phát lại từ đầu.
  }

  /// Một phím đàn: Expanded chia đều chiều cao, TextButton để nhấn.
  /// [index] từ 0..6: phím càng cao (nốt càng cao) càng ngắn, giống đàn thật.
  Widget buildKey({
    required Color color,
    required int soundNumber,
    required int index,
  }) {
    return Expanded(
      child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: 12.0 + index * 10,
          vertical: 5,
        ),
        child: TextButton(
          key: ValueKey('key-$soundNumber'),
          onPressed: () => playSound(soundNumber),
          style: TextButton.styleFrom(
            backgroundColor: color,
            // Hiệu ứng sáng lên khi nhấn phím.
            overlayColor: Colors.white,
            elevation: 6,
            shadowColor: Colors.black,
            padding: EdgeInsets.zero,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
          ),
          // Ink vẽ lớp bóng sáng trên mặt phím mà vẫn thấy hiệu ứng khi nhấn.
          child: Ink(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(14),
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Colors.white.withValues(alpha: 0.35),
                  Colors.white.withValues(alpha: 0.0),
                  Colors.black.withValues(alpha: 0.25),
                ],
                stops: const [0.0, 0.5, 1.0],
              ),
            ),
            // SizedBox.expand: lớp bóng sáng phủ kín cả mặt phím.
            child: SizedBox.expand(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 18),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const _KeyPin(),
                    // Tên nốt ở giữa phím
                    Text(
                      kNoteNames[index],
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        shadows: [Shadow(color: Colors.black54, blurRadius: 3)],
                      ),
                    ),
                    const _KeyPin(),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Xylophone',
      debugShowCheckedModeBanner: false,
      home: Scaffold(
        backgroundColor: const Color(0xFF4E342E),
        appBar: AppBar(
          backgroundColor: const Color(0xFF3E2723),
          foregroundColor: Colors.white,
          title: const Text('Xylophone'),
          centerTitle: true,
        ),
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (var i = 0; i < kKeyColors.length; i++)
                  buildKey(color: kKeyColors[i], soundNumber: i + 1, index: i),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Chốt tròn kim loại ở hai đầu phím đàn.
class _KeyPin extends StatelessWidget {
  const _KeyPin();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 12,
      height: 12,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: const RadialGradient(
          center: Alignment(-0.4, -0.4),
          colors: [Color(0xFFF5F5F5), Color(0xFF8A8A8A)],
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.4),
            blurRadius: 2,
            offset: const Offset(0, 1),
          ),
        ],
      ),
    );
  }
}
