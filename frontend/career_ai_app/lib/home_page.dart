import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'dart:ui';
import 'api_service.dart';
import 'main.dart';

class HomePage extends StatefulWidget {
  final int userId;
  const HomePage({super.key, required this.userId});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> with TickerProviderStateMixin {
  late AnimationController _bgController;
  final ScrollController _scrollController = ScrollController();

  String selectedRole = "Frontend Developer";
  String selectedCountry = "India";
  String selectedEducation = "College Student";
  final cgpaController = TextEditingController();

  Map<String, bool> skillChecklist = {};
  Map<String, dynamic>? result;

  bool loadingChecklist = false;
  bool loadingRoadmap = false;
  bool showRoadmap = false;

  final List<String> educationLevels = ["School Student", "College Student"];
  final List<String> countries = [
    "India", "USA", "UK", "Canada", "Germany", "Australia", "UAE", "Singapore", "France", "Japan"
  ];

  final List<String> roles = [
    "Frontend Developer", "Backend Developer", "Full Stack Developer", "React Developer", 
    "Angular Developer", "Vue Developer", "Node.js Developer", "PHP Developer", 
    "Laravel Developer", "Ruby on Rails Developer", "ASP.NET Developer", "Web3 Developer", 
    "WordPress Developer", "Flutter Developer", "React Native Developer", "iOS Developer (Swift)", 
    "Android Developer (Kotlin)", "Mobile App Architect", "Unity Game Developer", 
    "Unreal Engine Developer", "Data Scientist", "Machine Learning Engineer", "AI Engineer", 
    "Deep Learning Specialist", "Data Analyst", "Business Intelligence Analyst", "NLP Engineer", 
    "Computer Vision Engineer", "Data Engineer", "Database Administrator", "Big Data Engineer", 
    "AI Ethicist", "Software Engineer", "Systems Architect", "DevOps Engineer", 
    "Site Reliability Engineer (SRE)", "Cloud Engineer (AWS)", "Cloud Engineer (Azure)", 
    "Cloud Engineer (GCP)", "Platform Engineer", "QA Automation Engineer", "Embedded Systems Engineer", 
    "C++ Developer", "Rust Developer", "Golang Developer", "Java Spring Boot Developer", 
    "Python Developer", "Cybersecurity Analyst", "Ethical Hacker", "Security Architect", 
    "Information Security Manager", "SOC Analyst", "Penetration Tester", "Cloud Security Specialist", 
    "Incident Responder", "Identity & Access Manager", "UI Designer", "UX Designer", 
    "Product Designer", "Graphic Designer", "Motion Designer", "Game Designer", "UX Researcher", 
    "Interaction Designer", "Product Manager", "Project Manager", "Technical Program Manager", 
    "Scrum Master", "Engineering Manager", "IT Business Analyst", "Operations Manager", 
    "Digital Transformation Consultant", "Startup Founder", "Blockchain Developer", 
    "Smart Contract Auditor", "Quantum Computing Researcher", "AR/VR Developer", "IoT Engineer", 
    "Robotics Engineer", "Salesforce Developer", "SAP Consultant", "ServiceNow Developer", 
    "ERP Consultant", "CRM Specialist", "SEO Specialist", "Digital Marketing Manager", 
    "Growth Hacker", "Content Strategist", "Social Media Manager", "Email Marketing Specialist", 
    "Network Engineer", "Systems Administrator", "IT Support Specialist", "Customer Success Manager", 
    "Technical Writer", "Solutions Architect", "Presales Engineer", "Hardware Engineer",
    "VLSI Engineer", "Firmware Engineer", "API Developer", "Middleware Engineer"
  ]..sort();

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
    _scrollController.dispose();
    cgpaController.dispose();
    super.dispose();
  }

  // ======================
  // API CALLS (Original Logic Preserved)
  // ======================

  Future<void> fetchSkillAnalysis() async {
    setState(() {
      loadingChecklist = true;
      showRoadmap = false;
    });

    final response = await ApiService.analyze(
      widget.userId,
      selectedRole.toLowerCase(),
      selectedCountry,
      double.tryParse(cgpaController.text) ?? 0.0,
      [], // Initial call with empty skills
    );

    setState(() {
      result = response;
      loadingChecklist = false;
      skillChecklist.clear();
      if (result != null && result!["required_skills"] != null) {
        for (var s in result!["required_skills"]) {
          skillChecklist[s] = false;
        }
      }
    });
  }

  Future<void> generateFinalRoadmap() async {
    setState(() => loadingRoadmap = true);

    final selectedSkills = skillChecklist.entries
        .where((e) => e.value)
        .map((e) => e.key)
        .toList();

    final response = await ApiService.analyze(
      widget.userId,
      selectedRole.toLowerCase(),
      selectedCountry,
      double.tryParse(cgpaController.text) ?? 0.0,
      selectedSkills,
    );

    setState(() {
      result = response;
      loadingRoadmap = false;
      showRoadmap = true;
    });
  }

  // ======================
  // UI HELPERS
  // ======================

  Widget glassCard(Widget child) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 12),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.white.withOpacity(0.1)),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Colors.white.withOpacity(0.08), Colors.white.withOpacity(0.03)],
        ),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 15, sigmaY: 15),
          child: Padding(padding: const EdgeInsets.all(24), child: child),
        ),
      ),
    );
  }

  InputDecoration customInput(String label, IconData icon) {
    return InputDecoration(
      labelText: label,
      prefixIcon: Icon(icon, size: 20, color: Colors.blueAccent),
      labelStyle: const TextStyle(color: Colors.white60, fontSize: 14),
      enabledBorder: const UnderlineInputBorder(borderSide: BorderSide(color: Colors.white10)),
      focusedBorder: const UnderlineInputBorder(borderSide: BorderSide(color: Colors.blueAccent)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDark ? const Color(0xFF020617) : const Color(0xFFF8FAFC),
      body: Stack(
        children: [
          Positioned.fill(
            child: AnimatedBuilder(
              animation: _bgController,
              builder: (_, __) => CustomPaint(painter: DeepGlowPainter(_bgController.value, isDark)),
            ),
          ),
          SafeArea(
            child: SingleChildScrollView(
              controller: _scrollController,
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildHeader(isDark),
                  const SizedBox(height: 20),
                  const Text("AI CAREER INTELLIGENCE",
                      style: TextStyle(color: Colors.blueAccent, fontSize: 10, letterSpacing: 3, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  Text("Ignite Your Growth",
                      style: TextStyle(fontSize: 36, fontWeight: FontWeight.bold, color: isDark ? Colors.white : Colors.black87)),
                  const SizedBox(height: 30),

                  glassCard(Column(children: [
                    dropdown("Education Level", Icons.school_outlined, educationLevels, selectedEducation,
                        (v) => setState(() => selectedEducation = v!)),
                    const SizedBox(height: 16),
                    dropdown("Target Job Role", Icons.rocket_launch_outlined, roles, selectedRole,
                        (v) => setState(() => selectedRole = v!)),
                    const SizedBox(height: 16),
                    dropdown("Location Preference", Icons.public_outlined, countries, selectedCountry,
                        (v) => setState(() => selectedCountry = v!)),
                    if (selectedEducation == "College Student") ...[
                      const SizedBox(height: 16),
                      TextField(
                        controller: cgpaController,
                        style: TextStyle(color: isDark ? Colors.white : Colors.black),
                        decoration: customInput("Current CGPA", Icons.analytics_outlined),
                        keyboardType: TextInputType.number,
                      ),
                    ]
                  ])),

                  const SizedBox(height: 24),

                  _buildActionButton(
                    onPressed: loadingChecklist ? null : fetchSkillAnalysis,
                    isLoading: loadingChecklist,
                    text: "Analyze My Profile",
                    color: Colors.blueAccent,
                  ),

                  if (result != null && !showRoadmap) ...[
                    const SizedBox(height: 30),
                    _buildSkillChecklist(),
                    const SizedBox(height: 24),
                    _buildActionButton(
                      onPressed: loadingRoadmap ? null : generateFinalRoadmap,
                      isLoading: loadingRoadmap,
                      text: "Generate Roadmap",
                      color: Colors.indigoAccent,
                    ),
                  ],

                  if (showRoadmap) ...[
                    const SizedBox(height: 40),
                    _buildMatchScore(),
                    _buildLearningRoadmap(),
                    _buildCertificationsCard(),
                    _buildJobOpeningsCard(),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ======================
  // SUB-WIDGETS
  // ======================

  Widget _buildActionButton({required VoidCallback? onPressed, required bool isLoading, required String text, required Color color}) {
    return SizedBox(
      width: double.infinity,
      height: 56,
      child: ElevatedButton(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: color,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          elevation: 0,
        ),
        child: isLoading
            ? const SizedBox(width: 24, height: 24, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
            : Text(text, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
      ),
    );
  }

  Widget _buildHeader(bool isDark) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        const Text("CAREER CATALYST", style: TextStyle(fontWeight: FontWeight.w900, letterSpacing: 1.5, fontSize: 16)),
        IconButton(
          icon: Icon(isDark ? Icons.light_mode_rounded : Icons.dark_mode_rounded, size: 22, color: Colors.blueAccent),
          onPressed: () => themeNotifier.value = isDark ? ThemeMode.light : ThemeMode.dark,
        ),
      ],
    );
  }

  Widget dropdown(String label, IconData icon, List<String> items, String value, Function(String?) onChange) {
    return DropdownButtonFormField<String>(
      value: value,
      items: items.map((e) => DropdownMenuItem(value: e, child: Text(e, style: const TextStyle(fontSize: 14)))).toList(),
      onChanged: onChange,
      isExpanded: true,
      menuMaxHeight: 350,
      dropdownColor: const Color(0xFF1E293B),
      style: const TextStyle(color: Colors.white),
      decoration: customInput(label, icon),
    );
  }

  Widget _buildSkillChecklist() {
    return glassCard(Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text("SKILL INVENTORY", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: Colors.blueAccent)),
        const SizedBox(height: 10),
        ...result!["required_skills"].map<Widget>((s) => CheckboxListTile(
              title: Text(s, style: const TextStyle(fontSize: 14, color: Colors.white70)),
              value: skillChecklist[s] ?? false,
              activeColor: Colors.blueAccent,
              contentPadding: EdgeInsets.zero,
              onChanged: (v) => setState(() => skillChecklist[s] = v!),
            )).toList(),
      ],
    ));
  }

  Widget _buildMatchScore() {
    double score = (result!["match_score"] as num).toDouble();
    return glassCard(Row(
      children: [
        Stack(
          alignment: Alignment.center,
          children: [
            SizedBox(width: 70, height: 70, child: CircularProgressIndicator(value: score/100, strokeWidth: 8, color: Colors.greenAccent, backgroundColor: Colors.white10)),
            Text("${score.toInt()}%", style: const TextStyle(fontWeight: FontWeight.bold)),
          ],
        ),
        const SizedBox(width: 20),
        const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text("MATCH SCORE", style: TextStyle(fontSize: 10, color: Colors.white54, letterSpacing: 1.5)),
            Text("Ready to Hire", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          ],
        )
      ],
    ));
  }

  Widget _buildLearningRoadmap() {
    final missing = result!["missing_skills_ranked"] as List? ?? [];
    return glassCard(Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text("LEARNING ROADMAP", style: TextStyle(fontWeight: FontWeight.bold, color: Colors.blueAccent)),
        const SizedBox(height: 15),
        Wrap(
          spacing: 8, runSpacing: 8,
          children: missing.map<Widget>((s) => Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(color: Colors.blueAccent.withOpacity(0.1), borderRadius: BorderRadius.circular(8), border: Border.all(color: Colors.blueAccent.withOpacity(0.3))),
            child: Text(s.toString(), style: const TextStyle(fontSize: 12, color: Colors.blueAccent)),
          )).toList(),
        )
      ],
    ));
  }

  Widget _buildCertificationsCard() {
    final courses = result!["recommended_courses_ranked"] as List? ?? [];
    return glassCard(Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text("TOP CERTIFICATIONS", style: TextStyle(fontWeight: FontWeight.bold, color: Colors.blueAccent)),
        ...courses.map<Widget>((c) => ListTile(
              title: Text(c["title"], style: const TextStyle(fontSize: 14, color: Colors.white)),
              trailing: const Icon(Icons.open_in_new, size: 16, color: Colors.white38),
              contentPadding: EdgeInsets.zero,
              onTap: () => launchUrl(Uri.parse(c["link"])),
            ))
      ],
    ));
  }

  Widget _buildJobOpeningsCard() {
    final jobs = result!["job_openings_ranked"] as List? ?? [];
    return glassCard(Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text("LIVE JOB MARKET", style: TextStyle(fontWeight: FontWeight.bold, color: Colors.blueAccent)),
        ...jobs.map<Widget>((j) => ListTile(
              title: Text(j["platform"], style: const TextStyle(fontSize: 14, color: Colors.white)),
              trailing: const Icon(Icons.link, size: 16, color: Colors.white38),
              contentPadding: EdgeInsets.zero,
              onTap: () => launchUrl(Uri.parse(j["link"])),
            ))
      ],
    ));
  }
}

class DeepGlowPainter extends CustomPainter {
  final double val;
  final bool isDark;
  DeepGlowPainter(this.val, this.isDark);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..maskFilter = const MaskFilter.blur(BlurStyle.normal, 120);
    paint.color = Colors.blueAccent.withOpacity(0.15);
    canvas.drawCircle(Offset(size.width * 0.1, size.height * 0.2), 200, paint);
    paint.color = Colors.indigoAccent.withOpacity(0.1);
    canvas.drawCircle(Offset(size.width * 0.9, size.height * 0.7), 250, paint);
  }

  @override
  bool shouldRepaint(CustomPainter oldDelegate) => true;
}