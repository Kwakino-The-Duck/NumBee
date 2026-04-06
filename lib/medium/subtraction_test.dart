import 'package:flutter/material.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:confetti/confetti.dart';

class SubtractionTest extends StatefulWidget {
  final String profileId;

  const SubtractionTest({super.key, required this.profileId});

  @override
  State<SubtractionTest> createState() => _SubtractionTestState();
}

class _SubtractionTestState extends State<SubtractionTest> {
  int currentStep = 1;
  int correctAnswers = 0;
  int chances = 3;

  final FlutterTts tts = FlutterTts();
  late ConfettiController _confettiController;

  List<Map<String, dynamic>> questions = [
    {
      "image": "assets/lessons_and_tests/subtraction/subt1.png",
      "question": "What is 2 - 1?",
      "answer": 1,
      "options": [1, 2, 3]
    },
    {
      "image": "assets/lessons_and_tests/subtraction/subt2.png",
      "question": "What happens when you subtract 2 from 4?",
      "answer": 2,
      "options": [1, 2, 3]
    },
    {
      "image": "assets/lessons_and_tests/subtraction/subt3.png",
      "question": "What will you get?",
      "answer": 3,
      "options": [3, 4, 5]
    },
    {
      "image": "assets/lessons_and_tests/subtraction/subt4.png",
      "question": "8 - 4 is equals to?",
      "answer": 4,
      "options": [3, 2, 4]
    },
    {
      "image": "assets/lessons_and_tests/subtraction/subt5.png",
      "question": "What will 7 - 3 give you?",
      "answer": 4,
      "options": [3, 5, 4]
    },
    {
      "image": "assets/lessons_and_tests/subtraction/subt6.png",
      "question": "What happens when you subtract 4 from 9?",
      "answer": 5,
      "options": [6, 5, 4]
    },
    {
      "image": "assets/lessons_and_tests/subtraction/subt7.png",
      "question": "You will be subtracting 2 from 6",
      "answer": 4,
      "options": [4, 5, 3]
    },
    {
      "image": "assets/lessons_and_tests/subtraction/subt8.png",
      "question": "You will only subtract 1",
      "answer": 6,
      "options": [7, 5, 6]
    },
    {
      "image": "assets/lessons_and_tests/subtraction/subt9.png",
      "question": "You will be subtracting 2 from 8",
      "answer": 6,
      "options": [6, 7, 5]
    },
    {
      "image": "assets/lessons_and_tests/subtraction/subt10.png",
      "question": "What will you get if you subtract?",
      "answer": 5,
      "options": [4, 5, 6]
    },
  ];

  late List<Map<String, dynamic>> shuffledQuestions;

  dynamic correctAnswer;
  List<dynamic> choices = [];

  String currentImage = "";
  String currentQuestionText = "";

  @override
  void initState() {
    super.initState();
    _confettiController =
        ConfettiController(duration: const Duration(seconds: 1));
    shuffledQuestions = List.from(questions)..shuffle();
    loadQuestion();
  }

  @override
  void dispose() {
    _confettiController.dispose();
    tts.stop();
    super.dispose();
  }

  void loadQuestion() {
    final q = shuffledQuestions[currentStep - 1];
    correctAnswer = q["answer"];
    currentImage = q["image"];
    currentQuestionText = q["question"];
    choices = List.from(q["options"])..shuffle();
    speak();
  }

  Future<void> speak() async {
    await tts.stop();
    await tts.speak(currentQuestionText);
  }

  int calculateStars() {
    if (correctAnswers >= 9) return 3;
    if (correctAnswers >= 7) return 2;
    if (correctAnswers >= 5) return 1;
    return 0;
  }

Future<void> saveRewards(int stars, String? badgeName) async {
  final prefs = await SharedPreferences.getInstance();

  int currentStars =
      prefs.getInt("total_stars_${widget.profileId}") ?? 0;

  List<String> badgeList =
      prefs.getStringList("badges_${widget.profileId}") ?? [];

  await prefs.setInt(
      "total_stars_${widget.profileId}", currentStars + stars);

  if (badgeName != null) {
    badgeList.add(badgeName);
    await prefs.setStringList(
        "badges_${widget.profileId}", badgeList);
  }
}

  void resetGame() {
    setState(() {
      currentStep = 1;
      correctAnswers = 0;
      chances = 3;
      shuffledQuestions.shuffle();
      loadQuestion();
    });
  }

  void answer(dynamic value) async {
    bool correct = value.toString() == correctAnswer.toString();

    if (correct) {
      correctAnswers++;
      _confettiController.play();
    } else {
      setState(() {
        chances--;
      });
    }

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Image.asset(
              correct
                  ? "assets/correct_answer.png"
                  : "assets/wrong_answer.png",
              height: 120,
            ),
            const SizedBox(height: 16),
            Text(
              correct
                  ? "Great job! 🎉"
                  : chances > 0
                      ? "Oh no!\n\nYou lost a heart 💔"
                      : "No more hearts! 💔💔💔\n\n Let's try again!",
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 20),
            if (!correct)
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFEBD303),
                  foregroundColor: Colors.black,
                ),
                onPressed: () {
                  Navigator.pop(context);
                  if (chances <= 0) {
                    resetGame();
                  }
                },
                child: const Text(
                  "Try Again",
                  style: TextStyle(
                      fontSize: 20, fontWeight: FontWeight.bold),
                ),
              ),
          ],
        ),
      ),
    );

    if (correct) {
      Future.delayed(const Duration(milliseconds: 1200), () async {
        if (!mounted) return;
        Navigator.pop(context);

        if (currentStep < 10) {
          setState(() {
            currentStep++;
            loadQuestion();
          });
        } else {
          final prefs = await SharedPreferences.getInstance();
          prefs.setInt("sub_test_${widget.profileId}", 10);
          showCompletionDialog();
        }
      });
    }
  }

  void showCompletionDialog() async {
    _confettiController.play();
    int stars = calculateStars();
    int badges = stars == 3 ? 1 : 0;
    await saveRewards(stars, stars == 3 ? "badge8.png" : null);

    if (!mounted) return;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => Dialog(
        backgroundColor: const Color(0xFF86D9FF),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        child: Padding(
          padding:
              const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                "GOOD JOB!",
                style: TextStyle(
                  fontSize: 36,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 16),
              Image.asset("assets/celebrate.png", height: 120),
              const SizedBox(height: 20),
              const Text("You earned:", style: TextStyle(fontSize: 20)),
              const SizedBox(height: 16),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  border: Border.all(color: Colors.black54),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Column(
                  children: [
                    Text("$stars Stars:",
                        style: const TextStyle(fontSize: 20)),
                    const SizedBox(height: 8),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: List.generate(
                        stars,
                        (index) => const Icon(
                          Icons.star,
                          size: 36,
                          color: Colors.orange,
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text("$badges Badge:",
                        style: const TextStyle(fontSize: 20)),
                    const SizedBox(height: 10),
                    if (badges > 0)
                      Image.asset(
                        "assets/badges/badge8.png",
                        height: 120,
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: 160,
                height: 50,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFEBD303),
                    foregroundColor: Colors.black,
                  ),
                  onPressed: () {
                    Navigator.of(context, rootNavigator: true).pop();
                    Navigator.pop(context, true);
                    Navigator.pop(context, true);
                  },
                  child: const Text(
                    "Back",
                    style: TextStyle(
                      fontSize: 20,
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
  }

  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.of(context).size.height;
    final imageHeight = screenHeight * 0.30;

    return Scaffold(
      backgroundColor: const Color(0xFF86D9FF),
      body: SafeArea(
        child: Stack(
          children: [
            Column(
              children: [
                const SizedBox(height: 12),
                Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16),
                  child: Row(
                    children: [
                      ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor:
                              const Color(0xFFEBD303),
                          foregroundColor: Colors.black,
                        ),
                        onPressed: () => Navigator.pop(context),
                        child: const Text("Back"),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  "$currentStep / 10",
                  style: const TextStyle(
                      fontSize: 28, fontWeight: FontWeight.bold),
                ),
                Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 24),
                  child: Column(
                    children: [
                      LinearProgressIndicator(
                        value: currentStep / 10,
                        minHeight: 14,
                        backgroundColor: Colors.white,
                        valueColor:
                            const AlwaysStoppedAnimation<Color>(
                                Colors.green),
                      ),
                      const SizedBox(height: 10),
                      Row(
                        mainAxisAlignment:
                            MainAxisAlignment.center,
                        children: List.generate(3, (index) {
                          return Padding(
                            padding:
                                const EdgeInsets.symmetric(
                                    horizontal: 4),
                            child: Icon(
                              index < chances
                                  ? Icons.favorite
                                  : Icons.favorite_border,
                              color: Colors.red,
                              size: 30,
                            ),
                          );
                        }),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        "Hearts left: $chances",
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: Column(
                    mainAxisAlignment:
                        MainAxisAlignment.center,
                    children: [
                      Container(
                        width: double.infinity,
                        height: imageHeight,
                        margin: const EdgeInsets.symmetric(
                            horizontal: 20),
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius:
                              BorderRadius.circular(20),
                        ),
                        child: Image.asset(
                          currentImage,
                          fit: BoxFit.contain,
                        ),
                      ),
                      const SizedBox(height: 30),
                      Text(
                        currentQuestionText,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 20),
                      Image.asset("assets/explain.png",
                          height: 90),
                      const SizedBox(height: 30),
                      Padding(
                        padding:
                            const EdgeInsets.symmetric(
                                horizontal: 16),
                        child: Wrap(
                          alignment: WrapAlignment.center,
                          spacing: 16,
                          runSpacing: 16,
                          children: choices
                              .map((choice) =>
                                  answerButton(choice))
                              .toList(),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            Align(
              alignment: Alignment.topCenter,
              child: ConfettiWidget(
                confettiController: _confettiController,
                blastDirectionality:
                    BlastDirectionality.explosive,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget answerButton(dynamic value) {
    return ConstrainedBox(
      constraints: const BoxConstraints(
        minWidth: 90,
        minHeight: 70,
        maxWidth: 160,
      ),
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          padding: const EdgeInsets.symmetric(
              horizontal: 16, vertical: 12),
          backgroundColor: const Color(0xFFEBD303),
          foregroundColor: Colors.black,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
        onPressed: () => answer(value),
        child: Text(
          value.toString(),
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }
}