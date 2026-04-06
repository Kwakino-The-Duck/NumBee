import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'addition.dart';
import 'subtraction.dart';
import 'number_bonds.dart';
import 'simple_word_problems.dart';
import 'telling_time.dart';
import 'basic_measurement.dart';

class MediumChoose extends StatefulWidget {
  final String profileId;

  const MediumChoose({super.key, required this.profileId});

  @override
  State<MediumChoose> createState() => _MediumChooseState();
}

class _MediumChooseState extends State<MediumChoose> {
  Map<String, double> progressMap = {};

  bool isCompleted(String key) {
    return (progressMap[key] ?? 0) >= 1.0;
  }

  final List<String> lessonKeys = [
    "add",
    "sub",
    "nb",
    "wp",
    "tt",
    "bm",
  ];

  final List<String> lessonTitles = [
    "Addition",
    "Subtraction",
    "Number Bonds",
    "Simple Word Problems",
    "Telling Time",
    "Basic Measurement",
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

    setState(() {
      progressMap = {
        for (var key in lessonKeys) key: getTotal(key),
      };
    });
  }

  bool isUnlocked(int index) {
    if (index == 0) return true;

    String prevKey = lessonKeys[index - 1];
    return (progressMap[prevKey] ?? 0) >= 1.0;
  }

  Widget getScreen(int index) {
    switch (index) {
      case 0:
        return Addition(profileId: widget.profileId);

      case 1:
        return Subtraction(profileId: widget.profileId);

      case 2:
        return NumberBonds(profileId: widget.profileId);

      case 3:
        return SimpleWordProblems(profileId: widget.profileId);

      case 4:
        return TellingTime(profileId: widget.profileId);

      case 5:
        return BasicMeasurement(profileId: widget.profileId);

      default:
        return const Scaffold(
          body: Center(child: Text("Coming Soon")),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF86D9FF),
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            children: [
              const SizedBox(height: 20),

              // ✅ MEDIUM BANNER
              Image.asset('assets/medium_banner.png', height: 110),

              const SizedBox(height: 30),

              // ✅ LESSON LIST
              ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: lessonTitles.length,
                itemBuilder: (context, index) {
                  return buildLesson(
                    context,
                    title: lessonTitles[index],
                    progress: progressMap[lessonKeys[index]] ?? 0,
                    unlocked: isUnlocked(index),
                    screen: getScreen(index),
                  );
                },
              ),

              const SizedBox(height: 30),

              // ✅ BACK BUTTON (HCI: BIG + CLEAR)
              SizedBox(
                width: 160,
                height: 50,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFEBD303),
                    foregroundColor: Colors.black,
                  ),
                  onPressed: () => Navigator.pop(context),
                  child: const Text(
                    "Back",
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 30),
            ],
          ),
        ),
      ),
    );
  }

  Widget buildLesson(
    BuildContext context, {
    required String title,
    required double progress,
    required bool unlocked,
    required Widget screen,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              // ✅ LESSON CARD
              Expanded(
                child: GestureDetector(
                  onTap: () async {
                    if (!unlocked) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content:
                              Text("Finish the previous lesson first 😊"),
                        ),
                      );
                      return;
                    }

                    // ✅ CHECK IF ALREADY COMPLETED
                    if (isCompleted(
                        lessonKeys[lessonTitles.indexOf(title)])) {
                      showDialog(
                        context: context,
                        builder: (_) => Dialog(
                          backgroundColor:
                              const Color.fromARGB(255, 255, 255, 255),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 20, vertical: 24),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Image.asset(
                                  "assets/celebrate.png",
                                  height: 100,
                                ),
                                const SizedBox(height: 16),
                                const Text(
                                  "Great Job! 🎉",
                                  style: TextStyle(
                                    fontSize: 26,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const SizedBox(height: 10),
                                const Text(
                                  "You already finished this lesson!",
                                  textAlign: TextAlign.center,
                                  style: TextStyle(fontSize: 18),
                                ),
                                const SizedBox(height: 20),
                                SizedBox(
                                  width: 140,
                                  height: 45,
                                  child: ElevatedButton(
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor:
                                          const Color(0xFFEBD303),
                                      foregroundColor: Colors.black,
                                    ),
                                    onPressed: () =>
                                        Navigator.pop(context),
                                    child: const Text(
                                      "OK",
                                      style: TextStyle(
                                        fontSize: 18,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                      return;
                    }

                    // ✅ NORMAL FLOW
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => screen),
                    ).then((result) {
                      if (result == true) {
                        loadProgress();
                      }
                    });
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                        vertical: 22, horizontal: 20),
                    decoration: BoxDecoration(
                      color: unlocked
                          ? Colors.grey.shade200
                          : Colors.grey.shade400,
                      borderRadius: BorderRadius.circular(25),
                      boxShadow: const [
                        BoxShadow(
                          color: Colors.black26,
                          blurRadius: 6,
                          offset: Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Text(
                      title,
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                        color: unlocked ? Colors.black : Colors.black54,
                      ),
                    ),
                  ),
                ),
              ),

              const SizedBox(width: 12),

              // ✅ LOCK ICON
              Icon(
                unlocked ? Icons.lock_open : Icons.lock,
                size: 30,
                color: unlocked ? Colors.green : Colors.black54,
              ),
            ],
          ),

          const SizedBox(height: 10),

          // ✅ PROGRESS (ONLY IF UNLOCKED)
          if (unlocked)
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  "Progress",
                  style: TextStyle(fontSize: 14),
                ),
                const SizedBox(height: 6),
                LinearProgressIndicator(
                  value: progress,
                  minHeight: 12,
                  backgroundColor: Colors.grey.shade300,
                  valueColor:
                      const AlwaysStoppedAnimation<Color>(Colors.green),
                ),
              ],
            ),
        ],
      ),
    );
  }
}