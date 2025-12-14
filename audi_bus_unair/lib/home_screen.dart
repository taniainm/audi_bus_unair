import 'package:flutter/material.dart';
import 'audi_bus_screen.dart';
import 'ProfileScreen.dart';

class HomeScreen extends StatelessWidget {
  final String name;
  final String nim;
  final String prodi;
  final String email;

  const HomeScreen({
    super.key,
    required this.name,
    required this.nim,
    required this.prodi,
    required this.email,
  });

  @override
  Widget build(BuildContext context) {
    final w = MediaQuery.of(context).size.width;

    return Scaffold(
      backgroundColor: Colors.white,
      body: Column(
        children: [
          // Header
          Container(
            height: 180,
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(0xFF0D47A1), Color(0xFF1976D2)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
          ),

          // Kartu profil
          Transform.translate(
            offset: const Offset(0, -60),
            child: Container(
              width: w - 40,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: const Color(0xFF213A7A),
                borderRadius: BorderRadius.circular(26),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      // FOTO
                      Container(
                        width: 70,
                        height: 70,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      const SizedBox(width: 12),

                      // Data
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            name,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            nim,
                            style: const TextStyle(color: Colors.white),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            prodi,
                            style: const TextStyle(
                              color: Color(0xFFFFD966),
                              fontSize: 13,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      )
                    ],
                  ),

                  const SizedBox(height: 16),

                  // Normal study
                  Container(
                    height: 40,
                    width: double.infinity,
                    decoration: BoxDecoration(
                      color: const Color(0xFF2E6CE4),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Center(
                      child: Text(
                        "Normal Study",
                        style: TextStyle(color: Colors.white, fontSize: 15),
                      ),
                    ),
                  ),

                  const SizedBox(height: 16),

                  Row(
                    children: [
                      _infoBox(Icons.calendar_today, "Study period",
                          "1 / 8 Semester"),
                      const SizedBox(width: 12),
                      _infoBox(Icons.star, "GPA", "-"),
                    ],
                  ),

                  const SizedBox(height: 16),

                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      _stat("-/13", "Credit\nSemester"),
                      _stat("-/40", "Total\nCredits"),
                      _stat("%", "Low Marks"),
                      _stat("-", "SKP"),
                    ],
                  ),
                ],
              ),
            ),
          ),

          // Menu
          Transform.translate(
            offset: const Offset(0, -40),
            child: Expanded(
              child: SingleChildScrollView(
                child: Column(
                  children: [
                    // Academic
                    const Padding(
                      padding: EdgeInsets.symmetric(horizontal: 16),
                      child: Align(
                        alignment: Alignment.centerLeft,
                        child: Text(
                          "Academic",
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 18,
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(height: 12),

                    SizedBox(
                      height: 90,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: [
                          _menuDisabled(Icons.calendar_month, "Class"),
                          _menuDisabled(Icons.person, "Attendance"),
                          _menuDisabled(Icons.check, "Validation"),
                          _menuDisabled(Icons.grade, "Grade"),
                          _menuDisabled(Icons.date_range, "Calendar"),
                        ],
                      ),
                    ),

                    const SizedBox(height: 20),

                    const Padding(
                      padding: EdgeInsets.symmetric(horizontal: 16),
                      child: Align(
                        alignment: Alignment.centerLeft,
                        child: Text(
                          "Services",
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 18,
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(height: 12),

                    SizedBox(
                      height: 90,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: [
                          _menuDisabled(Icons.language, "ELPT"),
                          _menuDisabled(Icons.school, "Hebat"),
                          _menuActive(
                              context, Icons.directions_bus, "Audi Bus"),
                          _menuDisabled(Icons.person, "Portfolio"),
                          _menuDisabled(Icons.wallet, "Wallet"),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),

      // Navbar
      bottomNavigationBar: BottomAppBar(
        shape: const CircularNotchedRectangle(),
        child: SizedBox(
          height: 60,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              const Icon(Icons.home, color: Color(0xFF2E6CE4)),
              const Icon(Icons.feed_outlined, color: Colors.grey),
              const SizedBox(width: 40),
              const Icon(Icons.payment, color: Colors.grey),
              GestureDetector(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => ProfileScreen(
                        name: name,
                        nim: nim,
                        prodi: prodi,
                        email: email,
                      ),
                    ),
                  );
                },
                child: const Icon(Icons.person_outline, color: Colors.grey),
              ),
            ],
          ),
        ),
      ),

      // Floating QR button
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
      floatingActionButton: FloatingActionButton(
        backgroundColor: const Color(0xFF2E6CE4),
        child: const Icon(Icons.qr_code_scanner),
        onPressed: () {},
      ),
    );
  }

  // Component
  Widget _infoBox(IconData icon, String title, String value) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Row(
          children: [
            Icon(icon, color: Colors.blue),
            const SizedBox(width: 8),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(color: Colors.grey)),
                Text(
                  value,
                  style: const TextStyle(
                      fontWeight: FontWeight.bold, fontSize: 13),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _stat(String value, String label) {
    return Column(
      children: [
        Text(value,
            style: const TextStyle(
                color: Colors.white, fontWeight: FontWeight.bold)),
        const SizedBox(height: 4),
        Text(label,
            textAlign: TextAlign.center,
            style: const TextStyle(color: Colors.white70, fontSize: 10)),
      ],
    );
  }

  Widget _menuDisabled(IconData icon, String label) {
    return Opacity(
      opacity: 0.35,
      child: Column(
        children: [
          CircleAvatar(
            radius: 26,
            backgroundColor: Colors.white,
            child: Icon(icon, color: Colors.blue),
          ),
          const SizedBox(height: 6),
          Text(label),
        ],
      ),
    );
  }

  Widget _menuActive(BuildContext context, IconData icon, String label) {
    return GestureDetector(
      onTap: () {
        Navigator.push(
            context, MaterialPageRoute(builder: (_) => const AudiBusScreen()));
      },
      child: Column(
        children: [
          CircleAvatar(
            radius: 26,
            backgroundColor: const Color(0xFFFFD966),
            child: Icon(icon, color: Colors.blue),
          ),
          const SizedBox(height: 6),
          Text(label),
        ],
      ),
    );
  }
}
