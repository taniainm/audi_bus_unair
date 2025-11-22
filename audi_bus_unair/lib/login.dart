import 'package:flutter/material.dart';
import 'home.dart'; // <-- IMPORT HALAMAN HOME

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});
  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _emailCtrl = TextEditingController();
  final _passCtrl = TextEditingController();
  bool _obscure = true;
  bool _remember = false;

  // ===========================================
  //                LOGIN ACTION
  // ===========================================
  void _onLogin() {
    final email = _emailCtrl.text.trim();
    final pass = _passCtrl.text.trim();

    if (email.isEmpty || pass.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Email dan password wajib diisi")),
      );
      return;
    }

    // Pindah ke halaman Home
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => const HomeScreen()),
    );
  }

  @override
  void dispose() {
    _emailCtrl.dispose();
    _passCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          // BACKGROUND
          Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(0xFF2E6CE4), Color(0xFF3B88F6)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
          ),

          // DEKORASI LINGKARAN
          Positioned(
            left: -90,
            top: -70,
            child: Container(
              width: 260,
              height: 260,
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.08),
                shape: BoxShape.circle,
              ),
            ),
          ),
          Positioned(
            right: -50,
            bottom: -40,
            child: Container(
              width: 220,
              height: 220,
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.06),
                shape: BoxShape.circle,
              ),
            ),
          ),

          // ============================
          //        MAIN CONTENT
          // ============================
          Center(
            child: SingleChildScrollView(
              child: Column(
                children: [
                  // LOGO SEBAGAI GAMBAR
                  SizedBox(
                    width: 140,
                    height: 140,
                    child: Image.asset(
                      'assets/kampus.jpg', // Pastikan file ada
                      fit: BoxFit.contain,
                    ),
                  ),
                  const SizedBox(height: 12),

                  // TEKS JUDUL
                  const Text(
                    "KAMPUS KITA\nMAHASISWA",
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 22,
                      height: 1.2,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 0.7,
                    ),
                  ),

                  const SizedBox(height: 35),

                  // CARD LOGIN
                  Container(
                    width: 330,
                    padding: const EdgeInsets.fromLTRB(20, 26, 20, 18),
                    decoration: BoxDecoration(
                      color: const Color(0xFF213A7A),
                      borderRadius: BorderRadius.circular(28),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.22),
                          blurRadius: 10,
                          offset: const Offset(0, 6),
                        ),
                      ],
                    ),
                    child: Column(
                      children: [
                        const Text(
                          "Silakan masuk dengan akun UNAIR Anda",
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 20),

                        // EMAIL FIELD
                        Container(
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(30),
                          ),
                          child: TextField(
                            controller: _emailCtrl,
                            keyboardType: TextInputType.emailAddress,
                            decoration: const InputDecoration(
                              border: InputBorder.none,
                              prefixIcon: Padding(
                                padding: EdgeInsets.only(left: 14, right: 8),
                                child: Icon(Icons.school,
                                    color: Color(0xFF213A7A)),
                              ),
                              hintText: "nama@fakultas.unair.ac.id",
                              contentPadding:
                                  EdgeInsets.symmetric(vertical: 16),
                            ),
                          ),
                        ),

                        const SizedBox(height: 6),
                        const Align(
                          alignment: Alignment.centerLeft,
                          child: Text(
                            "Gunakan email institusi UNAIR",
                            style: TextStyle(
                              color: Color(0xFFDDE7FF),
                              fontSize: 12,
                            ),
                          ),
                        ),

                        const SizedBox(height: 18),

                        // PASSWORD FIELD
                        Container(
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(30),
                          ),
                          child: TextField(
                            controller: _passCtrl,
                            obscureText: _obscure,
                            decoration: InputDecoration(
                              border: InputBorder.none,
                              prefixIcon: const Padding(
                                padding: EdgeInsets.only(left: 14, right: 8),
                                child: Icon(Icons.vpn_key,
                                    color: Color(0xFF213A7A)),
                              ),
                              hintText: "Password Cybercampus",
                              contentPadding:
                                  const EdgeInsets.symmetric(vertical: 16),
                              suffixIcon: IconButton(
                                icon: Icon(
                                  _obscure
                                      ? Icons.visibility_off
                                      : Icons.visibility,
                                  color: const Color(0xFF213A7A),
                                ),
                                onPressed: () =>
                                    setState(() => _obscure = !_obscure),
                              ),
                            ),
                          ),
                        ),

                        const SizedBox(height: 6),
                        const Align(
                          alignment: Alignment.centerLeft,
                          child: Text(
                            "Masukkan password Cybercampus Anda",
                            style: TextStyle(
                                color: Color(0xFFDDE7FF), fontSize: 12),
                          ),
                        ),

                        const SizedBox(height: 14),

                        // REMEMBER ME
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Checkbox(
                              value: _remember,
                              onChanged: (v) =>
                                  setState(() => _remember = v ?? false),
                              activeColor: Colors.white,
                              checkColor: const Color(0xFF213A7A),
                              side: const BorderSide(color: Colors.white70),
                            ),
                            const Text(
                              "Ingat saya",
                              style:
                                  TextStyle(color: Colors.white, fontSize: 16),
                            ),
                          ],
                        ),

                        const SizedBox(height: 14),

                        // LOGIN BUTTON
                        SizedBox(
                          width: double.infinity,
                          height: 54,
                          child: ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              padding: EdgeInsets.zero,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(28),
                              ),
                              backgroundColor: Colors.transparent,
                              elevation: 6,
                            ),
                            onPressed: _onLogin,
                            child: Ink(
                              decoration: BoxDecoration(
                                gradient: const LinearGradient(
                                  colors: [
                                    Color(0xFFFFCC33),
                                    Color(0xFFFF9A00)
                                  ],
                                  begin: Alignment.topCenter,
                                  end: Alignment.bottomCenter,
                                ),
                                borderRadius: BorderRadius.circular(28),
                              ),
                              child: const Center(
                                child: Text(
                                  "Masuk",
                                  style: TextStyle(
                                    fontSize: 20,
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),

                        const SizedBox(height: 14),
                        const Text(
                          "Versi 2.1.1",
                          style: TextStyle(color: Colors.white70),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 40),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
