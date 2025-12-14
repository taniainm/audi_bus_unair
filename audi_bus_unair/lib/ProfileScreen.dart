import 'package:flutter/material.dart';
import 'ktm_screen.dart';

class ProfileScreen extends StatelessWidget {
  final String name;
  final String nim;
  final String prodi;
  final String email;

  const ProfileScreen({
    super.key,
    required this.name,
    required this.nim,
    required this.prodi,
    required this.email,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Stack(
        children: [
          Container(
            height: 250,
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(0xFF1565C0), Color(0xFF0D47A1)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
          ),
          SingleChildScrollView(
            child: Column(
              children: [
                const SizedBox(height: 40),
                const CircleAvatar(
                  radius: 48,
                  backgroundColor: Colors.white,
                ),
                const SizedBox(height: 16),
                Text(
                  name,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  nim,
                  style: const TextStyle(color: Colors.white, fontSize: 14),
                ),
                const SizedBox(height: 20),
                GestureDetector(
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => KtmScreen(
                          name: name,
                          nim: nim,
                          prodi: prodi,
                          email: email,
                        ),
                      ),
                    );
                  },
                  child: Container(
                    width: 330,
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: const Color(0xFF4C84E0),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(prodi,
                                style: const TextStyle(
                                    color: Colors.white, fontSize: 16)),
                            Text("Universitas Airlangga",
                                style: const TextStyle(
                                    color: Colors.white70, fontSize: 14)),
                          ],
                        ),
                        Container(
                          width: 70,
                          height: 48,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(10),
                            image: const DecorationImage(
                              image: AssetImage("assets/ktm.png"),
                              fit: BoxFit.cover,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 28),
                sectionTitle("Account"),
                disabledTile(Icons.person, "Account"),
                disabledTile(Icons.group, "Dosen Wali"),
                disabledTile(Icons.cloud, "One Drive"),
                const SizedBox(height: 14),
                sectionTitle("Help"),
                disabledTile(Icons.help_outline, "Help Center"),
                disabledTile(Icons.menu_book, "Procedure Guide"),
                disabledTile(Icons.privacy_tip_outlined, "Privacy Policy"),
                const SizedBox(height: 14),
                sectionTitle("Security"),
                disabledTile(Icons.refresh, "Check Update"),
                disabledTile(Icons.lock_outline, "Change Password"),
                const SizedBox(height: 30),
                TextButton.icon(
                  onPressed: () {
                    Navigator.pop(context);
                  },
                  icon: const Icon(Icons.logout, color: Colors.red),
                  label: const Text("Logout",
                      style: TextStyle(color: Colors.red, fontSize: 16)),
                  style: TextButton.styleFrom(
                    side: const BorderSide(color: Colors.red),
                    padding: const EdgeInsets.symmetric(
                        horizontal: 24, vertical: 10),
                  ),
                ),
                const SizedBox(height: 10),
                const Text("Version 1.1",
                    style: TextStyle(color: Colors.grey, fontSize: 12)),
                const SizedBox(height: 80),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget sectionTitle(String title) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
      child: Text(
        title,
        style: const TextStyle(
            color: Colors.black54, fontSize: 15, fontWeight: FontWeight.bold),
      ),
    );
  }

  Widget disabledTile(IconData icon, String title) {
    return Opacity(
      opacity: 0.35,
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 16),
        decoration: BoxDecoration(
          color: const Color(0xFFF4F0FF),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            Icon(icon, color: Colors.blue, size: 26),
            const SizedBox(width: 14),
            Expanded(
              child: Text(title,
                  style: const TextStyle(
                      fontSize: 15, fontWeight: FontWeight.w500)),
            ),
            const Icon(Icons.arrow_forward_ios, color: Colors.grey, size: 18),
          ],
        ),
      ),
    );
  }
}
