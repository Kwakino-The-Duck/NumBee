import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ProgressScreen extends StatefulWidget {
  final String profileId;

  const ProgressScreen({super.key, required this.profileId});

  @override
  State<ProgressScreen> createState() => _ProgressScreenState();
}

class _ProgressScreenState extends State<ProgressScreen> {
  Map<String, double> progressMap = {};

  final List<String> lessonKeys = [
    // EASY
    "nr", "co", "ns", "cn", "bs", "cp",

    // MEDIUM
    "add", "sub", "nb", "wp", "tt", "bm",

    // HARD
    "mul", "div", "fra", "mon", "tim", "gra",
  ];

  final List<String> lessonTitles = [
    // EASY
    "Number Recognition",
    "Counting Objects",
    "Number Sequencing",
    "Comparing Numbers",
    "Basic Shapes",
    "Colors and Patterns",

    // MEDIUM
    "Addition",
    "Subtraction",
    "Number Bonds",
    "Simple Word Problems",
    "Telling Time",
    "Basic Measurement",

    // HARD
    "Multiplication Basics",
    "Division Basics",
    "Fractions",
    "Money",
    "Time",
    "Simple Graphs and Data",
  ];

  @override
  void initState() {
    super.initState();
    loadProgress();
  }

  Future<void> loadProgress() async {
    final prefs = await SharedPreferences.getInstance();

    double getTotal(String key) {
      int lesson = prefs.getInt("${key}_${widget.profileId}") ?? 0;
      int test = prefs.getInt("${key}_test_${widget.profileId}") ?? 0;
      return (lesson + test) / 20;
    }

    if (!mounted) return;

    setState(() {
      progressMap = {
        for (var key in lessonKeys) key: getTotal(key),
      };
    });
  }

  // 🔷 SAME CARD STYLE AS REWARDS
  Widget buildCard(String title, Widget content) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      margin: const EdgeInsets.only(bottom: 30),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        boxShadow: const [
          BoxShadow(
            blurRadius: 8,
            color: Colors.black26,
          )
        ],
      ),
      child: Column(
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 16),
          content,
        ],
      ),
    );
  }

  // 📊 INDIVIDUAL PROGRESS TILE
  Widget buildProgressTile(String title, double progress) {
    bool completed = progress >= 1.0;

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: completed ? const Color(0xFFFFF9C4) : Colors.grey.shade100,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Icon(
                completed ? Icons.emoji_events : Icons.school,
                color: completed ? Colors.orange : Colors.blue,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 10),

          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 14,
              backgroundColor: Colors.grey.shade300,
              valueColor: AlwaysStoppedAnimation<Color>(
                completed ? Colors.orange : Colors.green,
              ),
            ),
          ),

          const SizedBox(height: 6),

          Text(
            "${(progress * 100).toInt()}% Complete",
            style: const TextStyle(fontSize: 13),
          ),
        ],
      ),
    );
  }

  // 📚 SECTION CONTENT
  Widget buildSection(int start, int end) {
    return Column(
      children: List.generate(end - start, (index) {
        int i = start + index;
        return buildProgressTile(
          lessonTitles[i],
          progressMap[lessonKeys[i]] ?? 0,
        );
      }),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF86D9FF),

      // 🔷 MATCHED APPBAR DESIGN
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(90),
        child: AppBar(
          backgroundColor: Colors.blue.shade700,
          automaticallyImplyLeading: false,
          flexibleSpace: SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(12, 18, 12, 0),
              child: Row(
                children: [
                  TextButton(
                    style: TextButton.styleFrom(
                      backgroundColor: const Color.fromARGB(255, 235, 211, 3),
                      foregroundColor: Colors.black,
                      minimumSize: const Size(80, 45),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                    onPressed: () {
                      Navigator.pop(context);
                    },
                    child: const Text(
                      "Back",
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),

                  const Spacer(),

                  const Text(
                    "Your Progress",
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),

                  const Spacer(),
                  const SizedBox(width: 80),
                ],
              ),
            ),
          ),
        ),
      ),

      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              const SizedBox(height: 10),

              const Text(
                "Let's see your progress! 🌟",
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
                textAlign: TextAlign.center,
              ),

              const SizedBox(height: 8),

              const Text(
                "You're doing amazing! Keep learning!",
                style: TextStyle(fontSize: 16),
                textAlign: TextAlign.center,
              ),

              const SizedBox(height: 20),

              // 🟢 EASY
              buildCard(
                "Easy",
                buildSection(0, 6),
              ),

              // 🔵 MEDIUM
              buildCard(
                "Medium",
                buildSection(6, 12),
              ),

              // 🔴 HARD
              buildCard(
                "Hard",
                buildSection(12, 18),
              ),

              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }
}