import 'package:flutter/material.dart';
import 'package:laboratory_activity4_1/title_screen.dart';

// ==========================================
// 1. DATA (THE CONTENT OF YOUR SCREENS)
// ==========================================
class OnboardingContent {
  String title;
  String description;
  IconData? icon;
  String? imagePath;

  OnboardingContent({
    required this.title,
    required this.description,
    this.icon,
    this.imagePath,
  });
}

// 📝 EDIT TEXT AND ICONS HERE:
// Change the titles, descriptions, and icons to match your specific app idea.
List<OnboardingContent> contents = [
  OnboardingContent(
    title: 'Welcome to NumBee',
    description: 'Learn math with your companion NumBee',
    imagePath: 'assets/welcome.png', // Put your welcome.png here
  ),
  OnboardingContent(
    title: 'Your Goal',
    description: 'NumBee will help you become a math expert',
    imagePath: 'assets/improvement.png', // Replace with your improvement.png
  ),
  OnboardingContent(
    title: 'Get Rewarded',
    description:
        'Learning will reward you with stars and badges. Show to others that you are a math expert!',
    imagePath: 'assets/celebrate.png', // Put your celebrate.png here
  ),
];

// ==========================================
// 2. THE SCREEN UI & BEHAVIOR
// ==========================================
class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  // This variable remembers which page the user is currently looking at (0, 1, or 2).
  int currentIndex = 0;
  late PageController _controller;

  @override
  void initState() {
    super.initState();
    _controller = PageController(initialPage: 0);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  // HCI Principle: System Feedback.
  // We build little animated dots to show the user exactly where they are.
  Widget buildDot(int index, BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      height: 10,
      // If this dot matches the current screen, make it wider!
      width: currentIndex == index ? 25 : 10,
      margin: const EdgeInsets.only(right: 5),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        // 🎨 EDIT DOT COLORS HERE:
        color: currentIndex == index
            ? const Color.fromARGB(255, 72, 71, 71) // Color of the active dot
            : Colors.grey.shade200, // Color of the inactive dots
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // Scaffold provides the blank canvas for our screen.
    return Scaffold(
      // 🎨 EDIT BACKGROUND COLOR HERE:
      // Change Colors.white to Colors.black, Colors.blue.shade50, etc.
      backgroundColor: const Color.fromARGB(255, 134, 217, 255),

      // SafeArea keeps our design from hiding behind the phone's camera notch.
      body: SafeArea(
        child: Column(
          children: [
            // The PageView lets the user swipe horizontally.
            Expanded(
              child: PageView.builder(
                controller: _controller,
                itemCount: contents.length,
                onPageChanged: (int index) {
                  // When the user swipes, update our currentIndex variable.
                  setState(() {
                    currentIndex = index;
                  });
                },
                itemBuilder: (_, i) {
                  return Padding(
                    padding: const EdgeInsets.all(40.0),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        // 🎨 EDIT ICON/IMAGE APPEARANCE HERE:
                        if (contents[i].imagePath != null)
                          Image.asset(
                            contents[i].imagePath!,
                            width: 150, // Change how big the image is
                            height: 150,
                            fit: BoxFit.contain,
                            errorBuilder: (context, error, stackTrace) => Icon(
                              contents[i].icon ?? Icons.help_outline,
                              size: 150,
                              color: Theme.of(context).primaryColor,
                            ),
                          )
                        else
                          Icon(
                            contents[i].icon ?? Icons.help_outline,
                            size: 150, // Change how big the icon is
                            color: Theme.of(context).primaryColor,
                          ),
                        const SizedBox(height: 40), // Adds empty space
                        // 🎨 EDIT TITLE TEXT APPEARANCE HERE:
                        Text(
                          contents[i].title,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontSize: 28,
                            fontWeight: FontWeight.bold,
                            // You can add color: Colors.black, here!
                          ),
                        ),
                        const SizedBox(height: 20),

                        // 🎨 EDIT DESCRIPTION TEXT APPEARANCE HERE:
                        Text(
                          contents[i].description,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontSize: 16,
                            color: Color.fromARGB(
                              255,
                              130,
                              124,
                              15,
                            ), // Changes the description text color
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),

            // ==========================================
            // 3. BOTTOM BUTTONS (SKIP, DOTS, NEXT)
            // ==========================================
            Padding(
              padding: const EdgeInsets.all(20.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  // HCI Principle: User Control. Let the user skip if they want to.
                  TextButton(
                    style: TextButton.styleFrom(
                      minimumSize: const Size(120, 52),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 14,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                    onPressed: () {
                      Navigator.pushReplacement(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const TitleScreen(),
                        ),
                      );
                    },
                    // 🎨 EDIT SKIP BUTTON TEXT COLOR HERE:
                    child: const Text(
                      "SKIP",
                      style: TextStyle(
                        color: Color.fromARGB(255, 130, 124, 15),
                      ),
                    ),
                  ),

                  // Shows the dots we built earlier
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(
                      contents.length,
                      (index) => buildDot(index, context),
                    ),
                  ),

                  // The main Call to Action button (NEXT / START)
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      minimumSize: const Size(120, 52),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 14,
                      ),
                      backgroundColor: Color.fromARGB(
                        255,
                        235,
                        211,
                        3,
                      ), // Button background color
                      foregroundColor: Colors.black, // Button text color
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(
                          20,
                        ), // Makes the button rounded
                      ),
                    ),
                    onPressed: () {
                      if (currentIndex == contents.length - 1) {
                        Navigator.pushReplacement(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const TitleScreen(),
                          ),
                        );
                      } else {
                        // Animate to the next screen smoothly
                        _controller.nextPage(
                          duration: const Duration(milliseconds: 300),
                          curve: Curves.easeInOut,
                        );
                      }
                    },
                    child: Text(
                      currentIndex == contents.length - 1 ? "START" : "NEXT",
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
