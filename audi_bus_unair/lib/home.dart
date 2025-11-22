import 'package:flutter/material.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  // editable fields
  String _name = 'AURORA PUTRI';
  String _nim = '11122233XX';
  String _major = 'Sastra Mesin';

  // Edit dialog
  Future<void> _showEditDialog(String field) async {
    String initial = field == 'name'
        ? _name
        : field == 'nim'
            ? _nim
            : _major;

    final controller = TextEditingController(text: initial);

    await showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text("Edit ${field.toUpperCase()}"),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(border: OutlineInputBorder()),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: const Text("Batal")),
          ElevatedButton(
              onPressed: () {
                final v = controller.text.trim();
                if (v.isNotEmpty) {
                  setState(() {
                    if (field == 'name') _name = v;
                    if (field == 'nim') _nim = v;
                    if (field == 'major') _major = v;
                  });
                  Navigator.of(ctx).pop();
                }
              },
              child: const Text("Simpan"))
        ],
      ),
    );
  }

  // Header background
  Widget _buildTopHeader(double height) {
    return Container(
      height: height,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFF2E6CE4), Color(0xFF3B88F6)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
    );
  }

  // Profile Card WITHOUT IMAGE
  Widget _buildProfileCard(double width) {
    return Container(
      width: width,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFF213A7A),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
              color: Colors.black.withOpacity(0.2),
              blurRadius: 10,
              offset: const Offset(0, 6))
        ],
      ),
      child: Column(
        children: [
          // NAME + EDIT
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(_name,
                  style: const TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.bold)),
              const SizedBox(width: 8),
              _editButton("name"),
            ],
          ),

          const SizedBox(height: 8),

          // NIM + EDIT
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(_nim,
                  style: const TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.w600)),
              const SizedBox(width: 8),
              _editButton("nim"),
            ],
          ),

          const SizedBox(height: 8),

          // MAJOR + EDIT
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(_major,
                  style: const TextStyle(
                      color: Color(0xFFFFD966),
                      fontSize: 15,
                      fontWeight: FontWeight.w600)),
              const SizedBox(width: 8),
              _editButton("major"),
            ],
          ),

          const SizedBox(height: 20),

          // Normal Study Tag
          Container(
            height: 36,
            width: double.infinity,
            decoration: BoxDecoration(
              color: const Color(0xFF2E6CE4),
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Center(
              child: Text("Normal Study",
                  style: TextStyle(
                      color: Colors.white, fontWeight: FontWeight.bold)),
            ),
          ),

          const SizedBox(height: 20),

          // Stats Row
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _smallStat("Credit\nSemester", "24/13"),
              _smallStat("Total\nCredits", "80/40"),
              _smallStat("% Low\nMarks", "%"),
              _smallStat("SKP", "210"),
            ],
          ),
        ],
      ),
    );
  }

  Widget _editButton(String field) {
    return GestureDetector(
      onTap: () => _showEditDialog(field),
      child: Container(
        padding: const EdgeInsets.all(6),
        decoration: BoxDecoration(
            color: Colors.white24, borderRadius: BorderRadius.circular(6)),
        child: const Icon(Icons.edit, size: 16, color: Colors.white),
      ),
    );
  }

  Widget _smallStat(String label, String value) {
    return Expanded(
      child: Column(
        children: [
          Text(value,
              style: const TextStyle(
                  color: Colors.white, fontWeight: FontWeight.bold)),
          const SizedBox(height: 6),
          Text(label,
              textAlign: TextAlign.center,
              style: const TextStyle(color: Color(0xFFDDE7FF), fontSize: 12)),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final w = MediaQuery.of(context).size.width;

    return Scaffold(
      backgroundColor: Colors.white,
      body: Column(children: [
        _buildTopHeader(160),
        Expanded(
          child: SingleChildScrollView(
            child: Column(
              children: [
                const SizedBox(height: 20),
                _buildProfileCard(w - 40),
                const SizedBox(height: 40),
              ],
            ),
          ),
        ),
      ]),
    );
  }
}
