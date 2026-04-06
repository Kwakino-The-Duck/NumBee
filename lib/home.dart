import 'package:flutter/material.dart';
import 'profile_screen.dart';
import 'rewards_screen.dart';
import 'progress_screen.dart';
import 'settings_screen.dart';

import 'easy/easy_choose.dart' as easy;
import 'medium/medium_choose.dart' as medium;
import 'hard/hard_choose.dart' as hard;

class HomeScreen extends StatefulWidget {
  final Profile profile;

  const HomeScreen({super.key, required this.profile, required String profileId});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen>
    with SingleTickerProviderStateMixin {
  int selectedDifficulty = 0;
  final List<String> difficulties = ["easy", "medium", "hard"];

  late AnimationController _controller;
  late Animation<Offset> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );
    _animation = const AlwaysStoppedAnimation(Offset.zero);
  }

  void navigateTo(String page) {
    Widget screen;

    switch (page) {
      case "Rewards":
        screen = RewardsScreen(profileId: widget.profile.id);
        break;
      case "Progress":
        screen = screen = ProgressScreen(profileId: widget.profile.id);
        break;
      case "Settings":
  showDialog(
    context: context,
    builder: (_) => const SettingsPopup(),
  );
  return;
      default:
        return;
    }

    Navigator.push(context, MaterialPageRoute(builder: (context) => screen));
  }

  void animateChange(bool isNext) {
    final beginOffset = Offset.zero;
    final endOffset = Offset(isNext ? -1.0 : 1.0, 0);

    _animation = Tween<Offset>(
      begin: beginOffset,
      end: endOffset,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeInOut));

    _controller.forward().then((_) {
      setState(() {
        if (isNext) {
          selectedDifficulty = (selectedDifficulty + 1) % difficulties.length;
        } else {
          selectedDifficulty =
              (selectedDifficulty - 1 + difficulties.length) %
              difficulties.length;
        }
      });

      _controller.reset();

      _animation = Tween<Offset>(
        begin: Offset(isNext ? 1.0 : -1.0, 0),
        end: Offset.zero,
      ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOut));

      _controller.forward();
    });
  }

  void nextDifficulty() => animateChange(true);
  void previousDifficulty() => animateChange(false);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  // ✅ NEW FUNCTION FOR NAVIGATION
  void startGame(dynamic profile) {
    Widget screen;

    switch (difficulties[selectedDifficulty]) {
      case "easy":
        screen = easy.EasyChoose(profileId: profile.id);
        break;
      case "medium":
        screen = medium.MediumChoose(profileId: profile.id);
        break;
      case "hard":
        screen = hard.HardChoose(profileId: profile.id);
        break;
      default:
        return;
    }

    Navigator.push(context, MaterialPageRoute(builder: (context) => screen));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          color: Color.fromARGB(255, 134, 217, 255),
        ),
        child: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.all(20),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 16,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.blue.shade700,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          CircleAvatar(
                            radius: 26,
                            backgroundImage: AssetImage(widget.profile.image),
                          ),
                          const SizedBox(width: 14),
                          Text(
                            "Welcome, ${widget.profile.name}!",
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),

                      PopupMenuButton<String>(
                        icon: const Icon(
                          Icons.menu,
                          color: Colors.white,
                          size: 28,
                        ),
                        onSelected: (value) => navigateTo(value),
                        itemBuilder: (context) => const [
                          PopupMenuItem(
                            value: "Rewards",
                            child: Row(
                              children: [
                                Icon(Icons.emoji_events, color: Colors.orange),
                                SizedBox(width: 10),
                                Text("Rewards"),
                              ],
                            ),
                          ),
                          PopupMenuItem(
                            value: "Progress",
                            child: Row(
                              children: [
                                Icon(Icons.bar_chart, color: Colors.blue),
                                SizedBox(width: 10),
                                Text("Progress"),
                              ],
                            ),
                          ),
                          PopupMenuItem(
                            value: "Settings",
                            child: Row(
                              children: [
                                Icon(Icons.settings, color: Colors.grey),
                                SizedBox(width: 10),
                                Text("Settings"),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 20),

              Expanded(
                child: Center(
                  child: SlideTransition(
                    position: _animation,
                    child: Container(
                      width: 360,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 30,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(30),
                        boxShadow: const [
                          BoxShadow(
                            color: Colors.black26,
                            blurRadius: 20,
                            offset: Offset(0, 10),
                          ),
                        ],
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Image.asset(
                            'assets/${difficulties[selectedDifficulty]}.png',
                            width: 240,
                            fit: BoxFit.contain,
                          ),

                          const SizedBox(height: 30),

                          // ✅ UPDATED START BUTTON
                          GestureDetector(
                            onTap: () => startGame(widget.profile),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 80,
                                vertical: 22,
                              ),
                              decoration: BoxDecoration(
                                gradient: const LinearGradient(
                                  colors: [
                                    Color.fromARGB(255, 235, 211, 3),
                                    Color.fromARGB(255, 255, 152, 0),
                                  ],
                                ),
                                borderRadius: BorderRadius.circular(25),
                                boxShadow: const [
                                  BoxShadow(
                                    color: Colors.orange,
                                    blurRadius: 12,
                                  ),
                                ],
                              ),
                              child: const Text(
                                "START",
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 26,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),

              Padding(
                padding: const EdgeInsets.only(bottom: 30),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        CircleAvatar(
                          radius: 30,
                          backgroundColor: Color.fromARGB(255, 235, 211, 3),
                          child: IconButton(
                            iconSize: 30,
                            icon: const Icon(
                              Icons.arrow_back,
                              color: Colors.black,
                            ),
                            onPressed: previousDifficulty,
                          ),
                        ),

                        const SizedBox(width: 30),

                        Row(
                          children: List.generate(3, (index) {
                            return Container(
                              margin: const EdgeInsets.symmetric(horizontal: 8),
                              width: 16,
                              height: 16,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: selectedDifficulty == index
                                    ? const Color.fromARGB(255, 61, 61, 61)
                                    : Colors.white,
                              ),
                            );
                          }),
                        ),

                        const SizedBox(width: 30),

                        CircleAvatar(
                          radius: 30,
                          backgroundColor: Color.fromARGB(255, 235, 211, 3),
                          child: IconButton(
                            iconSize: 30,
                            icon: const Icon(
                              Icons.arrow_forward,
                              color: Colors.black,
                            ),
                            onPressed: nextDifficulty,
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 14),

                    const Text(
                      "Select Difficulty",
                      style: TextStyle(
                        color: Color.fromARGB(255, 59, 59, 59),
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
