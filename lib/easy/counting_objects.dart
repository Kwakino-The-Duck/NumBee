import 'package:flutter/material.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'counting_objects_test.dart';

class CountingObjects extends StatefulWidget {
  final String profileId;

  const CountingObjects({super.key, required this.profileId});

  @override
  State<CountingObjects> createState() => _CountingObjectsState();
}

class _CountingObjectsState extends State<CountingObjects> {
  int currentStep = 1;
  final int totalSteps = 10;
  final FlutterTts tts = FlutterTts();

  final List<Map<String, String>> lessonData = [
    {"image": "assets/lessons_and_tests/counting_objects/1apple.png", "text": "There is only 1 apple."},
    {"image": "assets/lessons_and_tests/counting_objects/2cars.png", "text": "We can see 2 cars."},
    {"image": "assets/lessons_and_tests/counting_objects/3pencils.png", "text": "There are 3 pencils."},
    {"image": "assets/lessons_and_tests/counting_objects/4crayons.png", "text": "We can count 4 crayons."},
    {"image": "assets/lessons_and_tests/counting_objects/5hats.png", "text": "We have 5 hats."},
    {"image": "assets/lessons_and_tests/counting_objects/6balls.png", "text": "6 balls are on the screen."},
    {"image": "assets/lessons_and_tests/counting_objects/7butterflies.png", "text": "Look! There are 7 butterflies!"},
    {"image": "assets/lessons_and_tests/counting_objects/8marbles.png", "text": "We have 8 marbles."},
    {"image": "assets/lessons_and_tests/counting_objects/9fishes.png", "text": "There are 9 fishes swimming."},
    {"image": "assets/lessons_and_tests/counting_objects/10bees.png", "text": "We can see 10 of my friends flying."},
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
    int saved = prefs.getInt("co_${widget.profileId}") ?? 1;

    setState(() {
      currentStep = saved.clamp(1, totalSteps);
    });

    speakCurrent();
  }

  Future<void> saveProgress() async {
    final prefs = await SharedPreferences.getInstance();
    prefs.setInt("co_${widget.profileId}", currentStep);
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
          Future.delayed(const Duration(milliseconds: 200), () {
            if (mounted) {
              tts.stop();
              tts.speak(
                "You have 3 hearts! If you got 1 wrong, you will lose 1 heart. Finish the game without losing all hearts. Good luck!",
              );
            }
          });

          return Dialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
            ),
            backgroundColor: const Color.fromARGB(255, 255, 255, 255),
            child: Padding(
              padding:
                  const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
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

                      Expanded(
                        child: SizedBox(
                          height: 50,
                          child: ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFFEBD303),
                              foregroundColor: Colors.black,
                            ),
                            onPressed: () {
                              tts.stop();
                              Navigator.pop(context);

                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) =>
                                      CountingObjectsTest(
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
                        padding:
                            const EdgeInsets.symmetric(horizontal: 20),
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
                  padding:
                      const EdgeInsets.symmetric(horizontal: 24),
                  child: LinearProgressIndicator(
                    value: currentStep / 10,
                    minHeight: 14,
                    backgroundColor: Colors.grey.shade300,
                    valueColor:
                        const AlwaysStoppedAnimation<Color>(
                            Colors.green),
                  ),
                ),
              ],
            ),

            Expanded(
              child: Center(
                child: Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 20),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Text(
                        "Counting Objects",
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
                          borderRadius:
                              BorderRadius.circular(20),
                          boxShadow: const [
                            BoxShadow(
                              color: Colors.black26,
                              blurRadius: 12,
                              offset: Offset(0, 6),
                            ),
                          ],
                        ),
                        child: ClipRRect(
                          borderRadius:
                              BorderRadius.circular(16),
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
                            backgroundColor:
                                Colors.grey.shade400,
                            foregroundColor: Colors.black,
                            shape: RoundedRectangleBorder(
                              borderRadius:
                                  BorderRadius.circular(16),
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

                  if (currentStep > 1)
                    const SizedBox(width: 12),

                  Expanded(
                    child: SizedBox(
                      height: 60,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor:
                              const Color(0xFFEBD303),
                          foregroundColor: Colors.black,
                          shape: RoundedRectangleBorder(
                            borderRadius:
                                BorderRadius.circular(16),
                          ),
                          elevation: 5,
                        ),
                        onPressed: () => next(context),
                        child: Text(
                          currentStep == 10
                              ? "Let's Play!"
                              : "Next",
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