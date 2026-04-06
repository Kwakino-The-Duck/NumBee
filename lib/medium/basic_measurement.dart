import 'package:flutter/material.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'basic_measurement_test.dart';

class BasicMeasurement extends StatefulWidget {
  final String profileId;

  const BasicMeasurement({super.key, required this.profileId});

  @override
  State<BasicMeasurement> createState() => _BasicMeasurementState();
}

class _BasicMeasurementState extends State<BasicMeasurement> {
  int currentStep = 1;
  final int totalSteps = 10;
  final FlutterTts tts = FlutterTts();

  final List<Map<String, String>> lessonData = [
    {
      "image": "assets/lessons_and_tests/measurement/m1.png",
      "text": "Measurement helps us know how big or small something is."
    },
    {
      "image": "assets/lessons_and_tests/measurement/m2.png",
      "text": "We measure to compare things. Big or small, tall or short!"
    },
    {
      "image": "assets/lessons_and_tests/measurement/m3.png",
      "text": "Length tells how long something is. We use a ruler to measure length."
    },
    {
      "image": "assets/lessons_and_tests/measurement/m4.png",
      "text": "Some things are long. Some things are short."
    },
    {
      "image": "assets/lessons_and_tests/measurement/m5.png",
      "text": "Height tells how tall something is"
    },
    {
      "image": "assets/lessons_and_tests/measurement/m6.png",
      "text": "A giraffe is tall. A dog is short."
    },
    {
      "image": "assets/lessons_and_tests/measurement/m7.png",
      "text": "Weight tells us how heavy or light something is."
    },
    {
      "image": "assets/lessons_and_tests/measurement/m8.png",
      "text": "Heavy objects weigh more. While light objects weigh less."
    },
    {
      "image": "assets/lessons_and_tests/measurement/m9.png",
      "text": "We use tools like rulers and scales to measure things."
    },
    {
      "image": "assets/lessons_and_tests/measurement/m10.png",
      "text": "Now you know how to measure and compare objects!"
    },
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
    await Future.delayed(const Duration(milliseconds: 100));
    await tts.speak(text);
  }

  Future<void> loadProgress() async {
    final prefs = await SharedPreferences.getInstance();
    int saved = prefs.getInt("bm_${widget.profileId}") ?? 1;

    setState(() {
      currentStep = saved.clamp(1, totalSteps);
    });

    speakCurrent();
  }

  Future<void> saveProgress() async {
    final prefs = await SharedPreferences.getInstance();
    prefs.setInt("bm_${widget.profileId}", currentStep);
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
                "You have 3 hearts! If you get 1 wrong, you lose 1 heart. Finish the game without losing all hearts. Good luck!",
              );
            }
          });

          return Dialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
            ),
            backgroundColor: Colors.white,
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
                    "You have 3 hearts!\n❤️❤️❤️\n\n1 wrong = lose 1 💔\n\nFinish the game without losing all hearts. Goodluck!",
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
                                  fontWeight: FontWeight.bold),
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
                                      BasicMeasurementTest(
                                    profileId: widget.profileId,
                                  ),
                                ),
                              );
                            },
                            child: const Text(
                              "Start!",
                              style: TextStyle(
                                  fontWeight: FontWeight.bold),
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

  void previous() async {
    if (currentStep > 1) {
      setState(() => currentStep--);
      await saveProgress();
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
                        backgroundColor:
                            const Color(0xFFEBD303),
                        foregroundColor: Colors.black,
                        padding: const EdgeInsets.symmetric(
                            horizontal: 20),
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

            // 🎯 CONTENT
            Expanded(
              child: Center(
                child: Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 20),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Text(
                        "Basic Measurement",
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

            // 🔥 BUTTONS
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