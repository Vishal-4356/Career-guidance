import 'package:flutter/material.dart';
import 'dart:ui';
import 'dart:math' as math;
import 'api_service.dart';
import 'home_page.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage>
    with SingleTickerProviderStateMixin {
  final usernameCtrl = TextEditingController();
  final passwordCtrl = TextEditingController();
  late AnimationController _bgController;

  bool loading = false;
  String? error;

  @override
  void initState() {
    super.initState();
    _bgController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 25),
    )..repeat();
  }

  @override
  void dispose() {
    _bgController.dispose();
    usernameCtrl.dispose();
    passwordCtrl.dispose();
    super.dispose();
  }

  Future<void> login() async {
    if (usernameCtrl.text.isEmpty || passwordCtrl.text.isEmpty) {
      setState(() => error = "Please fill in all fields");
      return;
    }

    setState(() {
      loading = true;
      error = null;
    });

    try {
      final res = await ApiService.login(
        usernameCtrl.text.trim(),
        passwordCtrl.text.trim(),
      );

      setState(() => loading = false);

      // ✅ FIX IS HERE
      if (res.containsKey("user_id")) {
       final int userIdFromApi = res["user_id"]; 

        if (!mounted) return;

        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (_) => HomePage(userId: userIdFromApi), // <-- PASS IT
          ),
        );
      } else {
        setState(() => error = res["error"] ?? "Invalid credentials");
      }
    } catch (e) {
      setState(() {
        loading = false;
        error = "Connection failed. Please check your API.";
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          Positioned.fill(
            child: AnimatedBuilder(
              animation: _bgController,
              builder: (context, _) =>
                  CustomPaint(painter: LoginGlowPainter(_bgController.value)),
            ),
          ),
          Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(30),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(30),
                child: BackdropFilter(
                  filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
                  child: Container(
                    padding: const EdgeInsets.all(32),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.05),
                      borderRadius: BorderRadius.circular(30),
                      border:
                          Border.all(color: Colors.white.withOpacity(0.1)),
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.rocket_launch,
                            size: 50, color: Colors.blueAccent),
                        const SizedBox(height: 20),
                        const Text(
                          "CAREER CATALYST",
                          style: TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.w900,
                            letterSpacing: 2,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(height: 8),
                        const Text(
                          "Sign in to accelerate your future",
                          style:
                              TextStyle(color: Colors.white54, fontSize: 12),
                        ),
                        const SizedBox(height: 40),
                        _buildTextField(
                            "Username", usernameCtrl, Icons.person_outline),
                        const SizedBox(height: 20),
                        _buildTextField("Password", passwordCtrl,
                            Icons.lock_outline,
                            obscure: true),
                        if (error != null) ...[
                          const SizedBox(height: 20),
                          Text(error!,
                              style: const TextStyle(
                                  color: Colors.redAccent, fontSize: 13)),
                        ],
                        const SizedBox(height: 40),
                        SizedBox(
                          width: double.infinity,
                          height: 55,
                          child: ElevatedButton(
                            onPressed: loading ? null : login,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.blueAccent,
                              foregroundColor: Colors.white,
                              shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(15)),
                              elevation: 0,
                            ),
                            child: loading
                                ? const SizedBox(
                                    height: 20,
                                    width: 20,
                                    child: CircularProgressIndicator(
                                        color: Colors.white, strokeWidth: 2),
                                  )
                                : const Text("LOGIN",
                                    style: TextStyle(
                                        fontWeight: FontWeight.bold,
                                        letterSpacing: 1.2)),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTextField(
    String label,
    TextEditingController controller,
    IconData icon, {
    bool obscure = false,
  }) {
    return TextField(
      controller: controller,
      obscureText: obscure,
      style: const TextStyle(color: Colors.white, fontSize: 14),
      decoration: InputDecoration(
        prefixIcon:
            Icon(icon, color: Colors.blueAccent, size: 20),
        labelText: label,
        labelStyle:
            const TextStyle(color: Colors.white38, fontSize: 14),
        enabledBorder: UnderlineInputBorder(
            borderSide:
                BorderSide(color: Colors.white.withOpacity(0.1))),
        focusedBorder: const UnderlineInputBorder(
            borderSide: BorderSide(color: Colors.blueAccent)),
      ),
    );
  }
}

class LoginGlowPainter extends CustomPainter {
  final double val;
  LoginGlowPainter(this.val);

  @override
  void paint(Canvas canvas, Size size) {
    final paint =
        Paint()..maskFilter = const MaskFilter.blur(BlurStyle.normal, 100);
    paint.color = Colors.blueAccent.withOpacity(0.15);
    canvas.drawCircle(
        Offset(size.width * 0.8,
            size.height * (0.2 + 0.05 * math.sin(val * 2 * math.pi))),
        200,
        paint);
    paint.color = Colors.indigoAccent.withOpacity(0.1);
    canvas.drawCircle(
        Offset(size.width * 0.2,
            size.height * (0.8 + 0.05 * math.cos(val * 2 * math.pi))),
        250,
        paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}
