import 'package:flutter/material.dart';
import 'package:laboratory_activity4_1/parent_screen.dart';
import 'package:laboratory_activity4_1/profile_screen.dart';

void main() {
  runApp(
    const MaterialApp(debugShowCheckedModeBanner: false, home: TitleScreen()),
  );
}

class TitleScreen extends StatelessWidget {
  const TitleScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color.fromARGB(255, 134, 217, 255),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              maxWidth: 500, // ✅ prevents stretching on web
            ),
            child: LayoutBuilder(
              builder: (context, constraints) {
                double width = constraints.maxWidth;

                return Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    // 🐝 Title Image
                    Image.asset(
                      'assets/title.png',
                      width: width * 0.7,
                      fit: BoxFit.contain,
                    ),

                    SizedBox(height: width * 0.08),

                    // ▶️ Play Button
                    GestureDetector(
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const ProfileScreen(),
                          ),
                        );
                      },
                      child: Container(
                        width: width * 0.35,
                        height: width * 0.35,
                        decoration: BoxDecoration(
                          color: Colors.greenAccent.shade400,
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              // ignore: deprecated_member_use
                              color: Colors.black.withOpacity(0.2),
                              blurRadius: 10,
                              offset: const Offset(2, 5),
                            ),
                          ],
                        ),
                        child: Icon(
                          Icons.play_arrow,
                          size: width * 0.18,
                          color: Colors.white,
                        ),
                      ),
                    ),

                    SizedBox(height: width * 0.08),

                    // 👨‍👩‍👧 Parent Mode Button
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.grey[300],
                        padding: EdgeInsets.symmetric(
                          horizontal: width * 0.2,
                          vertical: width * 0.04,
                        ),
                      ),
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const ParentModeScreen(),
                          ),
                        );
                      },
                      child: Text(
                        'Parent Mode',
                        style: TextStyle(
                          color: Colors.black,
                          fontSize: width * 0.05,
                        ),
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}
