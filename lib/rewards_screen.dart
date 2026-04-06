import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class RewardsScreen extends StatefulWidget {
  final String profileId;

  const RewardsScreen({super.key, required this.profileId});

  @override
  State<RewardsScreen> createState() => _RewardsScreenState();
}

class _RewardsScreenState extends State<RewardsScreen> {
  int stars = 0;
  List<String> badges = [];

  static const int maxVisibleItems = 20;

  @override
  void initState() {
    super.initState();
    loadRewards();
  }

  Future<void> loadRewards() async {
    final prefs = await SharedPreferences.getInstance();

    if (!mounted) return;

    setState(() {
      stars = prefs.getInt("total_stars_${widget.profileId}") ?? 0;
      badges = prefs.getStringList("badges_${widget.profileId}") ?? [];
    });
  }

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

  // ⭐ UPDATED STARS (icon on right, centered)
  Widget buildStars() {
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Text(
              "$stars",
              style: const TextStyle(
                fontSize: 42,
                fontWeight: FontWeight.bold,
                color: Colors.orange,
              ),
            ),
            const SizedBox(width: 8),
            const Icon(Icons.star, color: Colors.orange, size: 40),
          ],
        ),
        const SizedBox(height: 10),
        const Text(
          "You get 3 stars every completed lessons!",
          style: TextStyle(fontSize: 14),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }

  // 🏅 BADGES
  Widget buildBadges() {
    if (badges.isEmpty) {
      return const Text("No badges yet", style: TextStyle(fontSize: 16));
    }

    int visible =
        badges.length > maxVisibleItems ? maxVisibleItems : badges.length;

    return Column(
      children: [
        Text(
          "${badges.length}",
          style: const TextStyle(
            fontSize: 42,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 10),
        const Text(
          "You get a unique badge every completed lessons!",
          style: TextStyle(fontSize: 14),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 20),

        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: visible,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 3,
            mainAxisSpacing: 16,
            crossAxisSpacing: 16,
            childAspectRatio: 1,
          ),
          itemBuilder: (context, index) {
            return Center(
              child: Image.asset(
                "assets/badges/${badges[index]}",
                height: 90,
                width: 90,
                fit: BoxFit.contain,
              ),
            );
          },
        ),

        if (badges.length > maxVisibleItems)
          Padding(
            padding: const EdgeInsets.only(top: 10),
            child: Text(
              "+${badges.length - maxVisibleItems} more",
              style: const TextStyle(fontSize: 14),
            ),
          ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF86D9FF),

appBar: PreferredSize(
  preferredSize: const Size.fromHeight(90),
  child: AppBar(
    backgroundColor: Colors.blue.shade700,
    automaticallyImplyLeading: false,

    flexibleSpace: SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
            12, 18, 12, 0), // ✅ MORE TOP PADDING (CENTERED LOOK)
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            // BACK BUTTON
            TextButton(
              style: TextButton.styleFrom(
                backgroundColor:
                    const Color.fromARGB(255, 235, 211, 3),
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

            // TITLE
            const Text(
              "Your Rewards",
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
              const SizedBox(height: 20),

              buildCard("Stars", buildStars()),
              buildCard("Badges", buildBadges()),

              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }
}