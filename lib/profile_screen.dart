import 'package:flutter/material.dart';
import 'home.dart';
import 'title_screen.dart';
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';

class Profile {
  final String id;
  final String name;
  final String image;

  Profile({required this.id, required this.name, required this.image});

  Map<String, dynamic> toJson() => {'id': id, 'name': name, 'image': image};

  factory Profile.fromJson(Map<String, dynamic> json) {
    return Profile(id: json['id'], name: json['name'], image: json['image']);
  }
}

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  List<Profile> profiles = [];
  String selectedImageGlobal = "";
  String? selectedProfileId;

  @override
  void initState() {
    super.initState();
    _loadProfiles();
  }

  Future<void> _loadProfiles() async {
    final prefs = await SharedPreferences.getInstance();
    final data = prefs.getString('profiles');

    if (data != null) {
      List decoded = jsonDecode(data);
      setState(() {
        profiles = decoded.map((e) => Profile.fromJson(e)).toList();
      });
    }
  }

  Future<void> _saveProfiles() async {
    final prefs = await SharedPreferences.getInstance();
    List data = profiles.map((e) => e.toJson()).toList();
    prefs.setString('profiles', jsonEncode(data));
  }

  void _showAddProfileDialog({Profile? existing}) {
    String name = existing?.name ?? "";
    selectedImageGlobal = existing?.image ?? "";

    TextEditingController controller = TextEditingController(text: name);

    showDialog(
      context: context,
      builder: (context) {
        return Dialog(
          child: Container(
            width: 400,
            padding: const EdgeInsets.all(20),
            child: StatefulBuilder(
              builder: (context, setStateDialog) {
                return Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      existing == null ? "Create Profile" : "Edit Profile",
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 20),

                    // FIX: Stack keeps preview floating above reserved space
                    Stack(
                      alignment: Alignment.topCenter,
                      children: [
                        Column(
                          children: [
                            const SizedBox(height: 160), // reserved space
                            const Text(
                              "Select a picture",
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            const SizedBox(height: 10),
                            Wrap(
                              spacing: 15,
                              children: [
                                _avatarOption(
                                  "assets/avatar1.png",
                                  setStateDialog,
                                ),
                                _avatarOption(
                                  "assets/avatar2.png",
                                  setStateDialog,
                                ),
                                _avatarOption(
                                  "assets/avatar3.png",
                                  setStateDialog,
                                ),
                              ],
                            ),
                          ],
                        ),
                        if (selectedImageGlobal.isNotEmpty)
                          ClipOval(
                            child: Image.asset(
                              selectedImageGlobal,
                              width: 150,
                              height: 150,
                              fit: BoxFit.cover,
                            ),
                          ),
                      ],
                    ),

                    const SizedBox(height: 25),

                    TextField(
                      controller: controller,
                      onChanged: (value) {
                        setStateDialog(() {
                          name = value;
                        });
                      },
                      decoration: const InputDecoration(
                        hintText: "Enter name",
                        border: OutlineInputBorder(),
                      ),
                    ),

                    const SizedBox(height: 25),

                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        TextButton(
                          onPressed: () => Navigator.pop(context),
                          child: const Text("Cancel"),
                        ),
                        ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor:
                                (name.trim().isNotEmpty &&
                                    selectedImageGlobal.isNotEmpty)
                                ? Colors.yellow
                                : Colors.grey,
                            foregroundColor: Colors.black,
                          ),
                          onPressed:
                              (name.trim().isNotEmpty &&
                                  selectedImageGlobal.isNotEmpty)
                              ? () async {
                                  setState(() {
                                    if (existing == null) {
                                      profiles.add(
                                        Profile(
                                          id: const Uuid().v4(),
                                          name: name,
                                          image: selectedImageGlobal,
                                        ),
                                      );
                                    } else {
                                      profiles[profiles.indexOf(
                                        existing,
                                      )] = Profile(
                                        id: existing.id,
                                        name: name,
                                        image: selectedImageGlobal,
                                      );
                                    }
                                  });

                                  await _saveProfiles();
                                  // ignore: use_build_context_synchronously
                                  Navigator.pop(context);
                                }
                              : null,
                          child: Text(existing == null ? "Save" : "Update"),
                        ),
                      ],
                    ),
                  ],
                );
              },
            ),
          ),
        );
      },
    );
  }

  Widget _avatarOption(String img, StateSetter setStateDialog) {
    bool isSelected =
        img == selectedImageGlobal && selectedImageGlobal.isNotEmpty;

    return GestureDetector(
      onTap: () {
        setStateDialog(() {
          selectedImageGlobal = img;
        });
      },
      child: Container(
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: isSelected ? Border.all(color: Colors.green, width: 3) : null,
        ),
        child: ClipOval(child: Image.asset(img, width: 80, height: 80)),
      ),
    );
  }

  void _openManageProfiles() {
    showDialog(
      context: context,
      builder: (_) {
        return StatefulBuilder(
          builder: (context, setStateDialog) {
            return Dialog(
              child: Container(
                padding: const EdgeInsets.all(20),
                width: 400,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text(
                      "Manage Profiles",
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 20),

                    ...profiles.map((profile) {
                      return ListTile(
                        leading: CircleAvatar(
                          backgroundImage: AssetImage(profile.image),
                        ),
                        title: Text(profile.name),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              icon: const Icon(Icons.edit),
                              onPressed: () {
                                Navigator.pop(context);
                                _showAddProfileDialog(existing: profile);
                              },
                            ),
                            IconButton(
                              icon: const Icon(Icons.delete, color: Colors.red),
                              onPressed: () async {
                                bool? confirmed = await showDialog(
                                  context: context,
                                  builder: (_) => AlertDialog(
                                    title: const Text("Delete Profile"),
                                    content: const Text(
                                      "Are you sure you want to delete this profile?",
                                    ),
                                    actions: [
                                      TextButton(
                                        onPressed: () =>
                                            Navigator.pop(context, false),
                                        child: const Text("Cancel"),
                                      ),
                                      TextButton(
                                        onPressed: () =>
                                            Navigator.pop(context, true),
                                        child: const Text(
                                          "Delete",
                                          style: TextStyle(color: Colors.red),
                                        ),
                                      ),
                                    ],
                                  ),
                                );

                                if (confirmed == true) {
                                  setState(() {
                                    profiles.remove(profile);
                                  });
                                  setStateDialog(() {}); // refresh popup
                                  await _saveProfiles();
                                }
                              },
                            ),
                          ],
                        ),
                      );
                    }),

                    const SizedBox(height: 20),

                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color.fromARGB(
                            255,
                            235,
                            211,
                            3,
                          ),
                          foregroundColor: const Color.fromARGB(255, 0, 0, 0),
                          padding: const EdgeInsets.symmetric(vertical: 15),
                        ),
                        onPressed: () => Navigator.pop(context),
                        child: const Text("Close"),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget _profileItem(Profile profile, double size) {
    bool isSelected = profile.id == selectedProfileId;

    return GestureDetector(
      onTap: () {
        setState(() {
          selectedProfileId = profile.id;
        });

        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => HomeScreen(profile: profile, profileId: '',)),
        );
      },
      child: Column(
        children: [
          AnimatedContainer(
            duration: const Duration(milliseconds: 250),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: isSelected
                  ? Border.all(color: Colors.green, width: 3)
                  : null,
            ),
            child: ClipOval(
              child: Image.asset(
                profile.image,
                width: size,
                height: size,
                fit: BoxFit.cover,
              ),
            ),
          ),
          const SizedBox(height: 10),
          SizedBox(height: 24, child: Center(child: Text(profile.name))),
        ],
      ),
    );
  }

  Widget _addButton(double size) {
    return Column(
      children: [
        GestureDetector(
          onTap: () => _showAddProfileDialog(),
          child: Container(
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(color: Colors.black26, offset: const Offset(2, 4)),
              ],
            ),
            child: CircleAvatar(
              radius: size / 2,
              backgroundColor: Colors.greenAccent.shade400,
              child: const Icon(Icons.add, size: 40),
            ),
          ),
        ),
        const SizedBox(height: 10),
        const Text("Add"),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF86D9FF),
      body: LayoutBuilder(
        builder: (context, constraints) {
          double width = constraints.maxWidth;

          int columns = width < 600
              ? 2
              : width < 900
              ? 3
              : 4;

          double imageSize = width < 600 ? 110 : 130;

          return Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 900),
              child: Column(
                children: [
                  const SizedBox(height: 40),
                  const Text("Profile", style: TextStyle(fontSize: 42)),
                  const SizedBox(height: 40),

                  Expanded(
                    child: GridView.builder(
                      padding: const EdgeInsets.all(20),
                      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: columns,
                        mainAxisSpacing: 30,
                        crossAxisSpacing: 30,
                      ),
                      itemCount: profiles.length + 1,
                      itemBuilder: (context, index) {
                        if (index < profiles.length) {
                          return _profileItem(profiles[index], imageSize);
                        } else {
                          return _addButton(imageSize);
                        }
                      },
                    ),
                  ),

                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    child: SizedBox(
                      width: 220,
                      height: 50,
                      child: TextButton(
                        onPressed: _openManageProfiles,
                        child: const Text("Manage Profiles"),
                      ),
                    ),
                  ),

                  const SizedBox(height: 10),

                  Padding(
                    padding: const EdgeInsets.only(bottom: 30),
                    child: SizedBox(
                      width: 220,
                      height: 55,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.yellow,
                          foregroundColor: Colors.black,
                        ),
                        onPressed: () {
                          Navigator.pushReplacement(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const TitleScreen(),
                            ),
                          );
                        },
                        child: const Text("Back"),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
