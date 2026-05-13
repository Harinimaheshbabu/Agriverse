import 'package:flutter/material.dart';
import 'package:agriverse/routes/app_routes.dart';

class CropIntelligencePage extends StatelessWidget {
  const CropIntelligencePage({super.key});

  // AGRIVERSE THEME
  static const Color bgColor = Color(0xFFF7F8F3);
  static const Color cardColor = Color(0xFFF3F7F1);
  static const Color darkGreen = Color(0xFF1E6B3A);
  static const Color textGreen = Color(0xFF0F4A28);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: bgColor,

      appBar: AppBar(
        backgroundColor: darkGreen,
        elevation: 0,
        centerTitle: true,
        title: const Text(
          "Crop Intelligence",
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),

      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            _infoCard(),
            const SizedBox(height: 16),
            _idealVsCurrentCard(),
            const SizedBox(height: 16),
            _actionButtons(context),
            const SizedBox(height: 120),
          ],
        ),
      ),

      bottomNavigationBar: _bottomNavBar(context),
    );
  }

  // ---------------------------------------------------------
  // CROP INFO CARD (STATIC SAMPLE VALUES)
  // ---------------------------------------------------------
  Widget _infoCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _item("Crop", "Paddy"),
          _item("Growth Stage", "Vegetative"),
          _item("Health Status", "Good"),
          _item("Estimated Harvest", "18 Feb 2026"),

          const SizedBox(height: 8),
          Text(
            "Growth Progress",
            style: TextStyle(
                color: textGreen, fontSize: 15, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: LinearProgressIndicator(
              value: 0.46,
              minHeight: 10,
              backgroundColor: Colors.grey.shade300,
              valueColor: AlwaysStoppedAnimation(darkGreen),
            ),
          ),
          const SizedBox(height: 4),
          Text("46%", style: TextStyle(color: textGreen)),
        ],
      ),
    );
  }

  Widget _item(String title, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          Text(
            "$title: ",
            style: TextStyle(
              color: textGreen,
              fontSize: 15,
              fontWeight: FontWeight.w600,
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: TextStyle(
                color: textGreen,
                fontSize: 15,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ---------------------------------------------------------
  // IDEAL VS CURRENT (STATIC SAMPLE VALUES)
  // ---------------------------------------------------------
  Widget _idealVsCurrentCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            "Ideal vs Current",
            style: TextStyle(
              color: textGreen,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 12),

          _metric(
            "Moisture",
            "65%",
            "42% (LOW)",
          ),

          const SizedBox(height: 12),

          _metric(
            "Temperature",
            "26°C",
            "27°C (GOOD)",
          ),
        ],
      ),
    );
  }

  Widget _metric(String title, String ideal, String current) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text("$title:",
            style: TextStyle(
                color: textGreen,
                fontSize: 16,
                fontWeight: FontWeight.w600)),
        Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text("Ideal: $ideal", style: TextStyle(color: textGreen)),
            Text("Current: $current", style: TextStyle(color: textGreen)),
          ],
        ),
      ],
    );
  }

  // ---------------------------------------------------------
  // ACTION BUTTONS
  // ---------------------------------------------------------
  Widget _actionButtons(BuildContext context) {
    return Column(
      children: [
        _bigButton("Recommended Irrigation"),
        const SizedBox(height: 10),
        _bigButton("Best Practices"),
        const SizedBox(height: 10),

        Row(
          children: [
            Expanded(child: _bigButton("Water Now")),
            const SizedBox(width: 12),
            Expanded(child: _bigButton("Fertilizer Plan")),
          ],
        ),
      ],
    );
  }

  Widget _bigButton(String text) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 14),
      decoration: BoxDecoration(
        color: darkGreen,
        borderRadius: BorderRadius.circular(12),
      ),
      alignment: Alignment.center,
      child: Text(
        text,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 15,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  // ---------------------------------------------------------
  // BOTTOM NAV BAR
  // ---------------------------------------------------------
  Widget _bottomNavBar(BuildContext context) {
    return Container(
      height: 65,
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black12,
            blurRadius: 6,
            offset: Offset(0, -2),
          )
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _navItem(Icons.home, "Home", () {
            Navigator.pushNamed(context, AppRoutes.dashboard);
          }),
          _navItem(Icons.monitor_heart, "Monitor", () {
            Navigator.pushNamed(context, AppRoutes.monitoring);
          }),
          _navItem(Icons.water_drop, "Irrigation", () {
            Navigator.pushNamed(context, AppRoutes.irrigation);
          }),
        ],
      ),
    );
  }

  Widget _navItem(IconData icon, String label, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      child: Column(
        children: [
          Icon(icon, color: darkGreen),
          const SizedBox(height: 4),
          Text(
            label,
            style: TextStyle(
              color: darkGreen,
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
