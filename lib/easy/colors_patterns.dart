import 'package:flutter/material.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'colors_patterns_test.dart';

class ColorsPatterns extends StatefulWidget {
  final String profileId;

  const ColorsPatterns({super.key, required this.profileId});

  @override
  State<ColorsPatterns> createState() => _ColorsPatternsState();
}

class _ColorsPatternsState extends State<ColorsPatterns> {
  int currentStep = 1;
  final int totalSteps = 10;
  final FlutterTts tts = FlutterTts();

  final List<Map<String, String>> lessonData = [
  {"image": "assets/lessons_and_tests/colors_patterns/cp1.png", "text": "Green and blue is just repeating. So blue is the answer."},
  {"image": "assets/lessons_and_tests/colors_patterns/cp2.png", "text": "Red can be found on the left side of orange. That is why we answered red."},
  {"image": "assets/lessons_and_tests/colors_patterns/cp3.png", "text": "Orange is always before pink."},
  {"image": "assets/lessons_and_tests/colors_patterns/cp4.png", "text": "Yellow will always be in between of green and orange."},
  {"image": "assets/lessons_and_tests/colors_patterns/cp5.png", "text": "All pinks are inside of reds. That is why pink is the answer."},
  {"image": "assets/lessons_and_tests/colors_patterns/cp6.png", "text": "After green, it will be pink."},
  {"image": "assets/lessons_and_tests/colors_patterns/cp7.png", "text": "Yellow is before red."},
  {"image": "assets/lessons_and_tests/colors_patterns/cp8.png", "text": "Red is before blue."},
  {"image": "assets/lessons_and_tests/colors_patterns/cp9.png", "text": "Yellow is always between blue and pink."},
  {"image": "assets/lessons_and_tests/colors_patterns/cp10.png", "text": "It is just alternating. 2 yellows and 1 blue."},
];


  @override
  void initState() {
    super.initState();
    loadProgress();
  }

  @override
  void dispose() {
    tts.stop();
    super.dispose();
  }

  Future<void> speak(String text) async {
    await tts.stop();
    await tts.speak(text);
  }

  Future<void> loadProgress() async {
    final prefs = await SharedPreferences.getInstance();
    int saved = prefs.getInt("cp_${widget.profileId}") ?? 1;

    setState(() {
      currentStep = saved.clamp(1, totalSteps);
    });

    speakCurrent();
  }

  Future<void> saveProgress() async {
    final prefs = await SharedPreferences.getInstance();
    prefs.setInt("cp_${widget.profileId}", currentStep);
  }

  void speakCurrent() {
    final text = lessonData[currentStep - 1]["text"]!;
    speak(text);
  }

  void next(BuildContext context) async {
    if (currentStep < totalSteps) {
      setState(() => currentStep++);
      await saveProgress();
      speakCurrent();
    } else {
      await saveProgress();

      if (!mounted || !context.mounted) return;

      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (_) {
          // 🗣️ SPEAK WHEN POPUP OPENS
          Future.delayed(const Duration(milliseconds: 200), () {
            if (mounted) {
              tts.stop();
              tts.speak(
                "You have 3 hearts! If you get 1 wrong, you will lose 1 heart. Finish the game without losing all hearts. Good luck!",
              );
            }
          });

          return Dialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
            ),
            backgroundColor: const Color.fromARGB(255, 255, 255, 255),
            child: Padding(
              padding: const EdgeInsets.symmetric(
                  horizontal: 20, vertical: 24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text(
                    "Let's Play!",
                    style: TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 16),

                  Image.asset(
                    "assets/correct_answer.png",
                    height: 100,
                  ),

                  const SizedBox(height: 20),

                  const Text(
                    "You have 3 hearts!\n❤️❤️❤️\n\n1 wrong = lose 1 💔\n\nFinish the game without losing all hearts. Good luck!",
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 18,
                      height: 1.4,
                    ),
                  ),

                  const SizedBox(height: 24),

                  Row(
                    children: [
                      // ❌ Not yet
                      Expanded(
                        child: SizedBox(
                          height: 50,
                          child: ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.grey.shade400,
                              foregroundColor: Colors.black,
                            ),
                            onPressed: () {
                              tts.stop();
                              Navigator.pop(context);
                            },
                            child: const Text(
                              "Not yet",
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ),
                      ),

                      const SizedBox(width: 12),

                      // ✅ Start
                      Expanded(
                        child: SizedBox(
                          height: 50,
                          child: ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor:
                                  const Color(0xFFEBD303),
                              foregroundColor: Colors.black,
                            ),
                            onPressed: () {
                              tts.stop();
                              Navigator.pop(context);

                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) =>
                                      ColorsPatternsTest(
                                    profileId: widget.profileId,
                                  ),
                                ),
                              );
                            },
                            child: const Text(
                              "Start!",
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          );
        },
      );
    }
  }

  void previous() {
    if (currentStep > 1) {
      setState(() => currentStep--);
      speakCurrent();
    }
  }

  @override
  Widget build(BuildContext context) {
    final data = lessonData[currentStep - 1];

    final screenHeight = MediaQuery.of(context).size.height;
    final boxHeight = screenHeight * 0.35;

    return Scaffold(
      backgroundColor: const Color(0xFF86D9FF),
      body: SafeArea(
        child: Column(
          children: [
            const SizedBox(height: 12),

            // 🔝 TOP BAR
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                children: [
                  SizedBox(
                    height: 48,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFEBD303),
                        foregroundColor: Colors.black,
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                      ),
                      onPressed: () async {
                        await saveProgress();
                        if (context.mounted) {
                          Navigator.pop(context, true);
                        }
                      },
                      child: const Text(
                        "Back",
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 10),

            // 🔢 STEP + PROGRESS
            Column(
              children: [
                Text(
                  "$currentStep / 10",
                  style: const TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: LinearProgressIndicator(
                    value: currentStep / 10,
                    minHeight: 14,
                    backgroundColor: Colors.grey.shade300,
                    valueColor:
                        const AlwaysStoppedAnimation<Color>(Colors.green),
                  ),
                ),
              ],
            ),

            // 🎯 CONTENT
            Expanded(
              child: Center(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Text(
                        "Colors and Patterns",
                        style: TextStyle(
                          fontSize: 26,
                          fontWeight: FontWeight.w700,
                        ),
                      ),

                      const SizedBox(height: 30),

                      Container(
                        width: double.infinity,
                        height: boxHeight,
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(20),
                          boxShadow: const [
                            BoxShadow(
                              color: Colors.black26,
                              blurRadius: 12,
                              offset: Offset(0, 6),
                            ),
                          ],
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(16),
                          child: Image.asset(
                            data["image"]!,
                            fit: BoxFit.contain,
                          ),
                        ),
                      ),

                      const SizedBox(height: 30),

                      Text(
                        data["text"]!,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w600,
                          height: 1.4,
                        ),
                      ),

                      const SizedBox(height: 20),

                      Image.asset(
                        "assets/explain.png",
                        height: 90,
                      ),
                    ],
                  ),
                ),
              ),
            ),

            // 🔘 BUTTONS
            Padding(
              padding: const EdgeInsets.symmetric(
                  horizontal: 20, vertical: 20),
              child: Row(
                children: [
                  if (currentStep > 1)
                    Expanded(
                      child: SizedBox(
                        height: 60,
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.grey.shade400,
                            foregroundColor: Colors.black,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                          ),
                          onPressed: previous,
                          child: const Text(
                            "Previous",
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                    ),

                  if (currentStep > 1) const SizedBox(width: 12),

                  Expanded(
                    child: SizedBox(
                      height: 60,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFFEBD303),
                          foregroundColor: Colors.black,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                          elevation: 5,
                        ),
                        onPressed: () => next(context),
                        child: Text(
                          currentStep == 10 ? "Let's Play!" : "Next",
                          style: const TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}