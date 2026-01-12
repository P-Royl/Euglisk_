import 'package:flutter/material.dart';
import '../../Services/api_service.dart';
import '../auth/login_screen.dart';
import '../topic_screen.dart';
import '../practice_history_screen.dart';

/// ================= STREAK CALC =================
int calculateStreak(List<DateTime> days) {
  if (days.isEmpty) return 0;

  final uniqueDays = days
      .map((d) => DateTime(d.year, d.month, d.day))
      .toSet()
      .toList()
    ..sort((a, b) => b.compareTo(a));

  final today = DateTime.now();
  final todayDay = DateTime(today.year, today.month, today.day);
  final yesterday = todayDay.subtract(const Duration(days: 1));

  if (uniqueDays.first.isBefore(yesterday)) return 0;

  int streak = 1;
  DateTime checkDay = uniqueDays.first;

  for (int i = 1; i < uniqueDays.length; i++) {
    if (uniqueDays[i] == checkDay.subtract(const Duration(days: 1))) {
      streak++;
      checkDay = uniqueDays[i];
    } else {
      break;
    }
  }
  return streak;
}

/// ================= HOME =================
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen>
    with SingleTickerProviderStateMixin {
  final api = ApiService();

  late Future<int> _streakFuture;
  late AnimationController _fireCtrl;
  late Animation<double> _fireScale;

  @override
  void initState() {
    super.initState();

    _fireCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 700),
    );

    _fireScale = Tween<double>(begin: 1, end: 1.3).animate(
      CurvedAnimation(parent: _fireCtrl, curve: Curves.elasticOut),
    );

    _streakFuture = _loadStreak();
  }

  Future<int> _loadStreak() async {
    await api.init();
    if (!api.hasToken) return 0;

    final days = await api.getPracticeDays();
    final streak = calculateStreak(days);

    if (streak > 0) {
      _fireCtrl.forward(from: 0);
    }
    return streak;
  }

  @override
  void dispose() {
    _fireCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final name = api.userName ?? 'Learner';

    return Scaffold(
      backgroundColor: const Color(0xFF4B0082), // đồng bộ theme tím Euglisk
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              /// ================= HEADER =================
              Row(
                children: [
                  CircleAvatar(
                    radius: 24,
                    backgroundImage: NetworkImage(
                      'https://api.dicebear.com/7.x/bottts/png?seed=$name',
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Welcome back 👋',
                          style: TextStyle(color: Colors.white70),
                        ),
                        Text(
                          name,
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.logout, color: Colors.white),
                    onPressed: () async {
                      await api.logout();
                      if (!mounted) return;
                      Navigator.pushAndRemoveUntil(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const LoginScreen(),
                        ),
                        (_) => false,
                      );
                    },
                  )
                ],
              ),

              const SizedBox(height: 28),

              /// ================= LOGO =================
              Container(
                width: 160,
                height: 160,
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: SweepGradient(
                    colors: [
                      Color(0xFFFFC371),
                      Color(0xFFFF5F6D),
                      Color(0xFF36D1DC),
                      Color(0xFF5B86E5),
                      Color(0xFFFFC371),
                    ],
                  ),
                ),
                padding: const EdgeInsets.all(10),
                child: Container(
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    color: Color(0xFFFFFBF5),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: const [
                      Icon(Icons.send_rounded,
                          size: 42, color: Colors.amber),
                      SizedBox(height: 6),
                      Text(
                        'EUGLISK',
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 24),

              /// ================= STREAK =================
              FutureBuilder<int>(
                future: _streakFuture,
                builder: (context, snapshot) {
                  if (!snapshot.hasData) {
                    return const SizedBox(height: 60);
                  }

                  final streak = snapshot.data ?? 0;

                  return ScaleTransition(
                    scale: _fireScale,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          vertical: 14, horizontal: 22),
                      decoration: BoxDecoration(
                        color: Color.fromARGB(102, 255, 165, 0),
                        borderRadius: BorderRadius.circular(20),
                        boxShadow: [
                          BoxShadow(
                            color: Color.fromARGB(102, 255, 165, 0),
                            blurRadius: 12,
                            offset: const Offset(0, 6),
                          ),
                        ],
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Text('🔥', style: TextStyle(fontSize: 22)),
                          const SizedBox(width: 8),
                          Text(
                            '$streak day streak',
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                              color: Colors.white,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),

              const Spacer(),

              /// ================= ACTIONS =================
              _MainButton(
                icon: Icons.mic,
                text: 'Practice Speaking',
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const TopicScreen(),
                    ),
                  );
                },
              ),

              const SizedBox(height: 16),

              _MainButton(
                icon: Icons.history,
                text: 'Practice History',
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) =>
                          const PracticeHistoryScreen(),
                    ),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// ================= BUTTON =================
class _MainButton extends StatelessWidget {
  final IconData icon;
  final String text;
  final VoidCallback onTap;

  const _MainButton({
    required this.icon,
    required this.text,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 18),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(24),
          gradient: const LinearGradient(
            colors: [Color(0xFFFFC371), Color(0xFFFF5F6D)],
          ),
          boxShadow: const [
            BoxShadow(
              color: Colors.black26,
              blurRadius: 10,
              offset: Offset(0, 6),
            )
          ],
        ),
        child: Column(
          children: [
            Icon(icon, color: Colors.white, size: 30),
            const SizedBox(height: 6),
            Text(
              text,
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
