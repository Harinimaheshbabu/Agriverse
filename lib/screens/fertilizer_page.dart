import 'package:flutter/material.dart';

class FertilizerPage extends StatelessWidget {
  const FertilizerPage({super.key});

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
        backgroundColor: bgColor,
        elevation: 0,
        centerTitle: true,
        title: const Text(
          "Fertilizer Recommendation",
          style: TextStyle(
            color: textGreen,
            fontSize: 20,
            fontWeight: FontWeight.w700,
          ),
        ),
        iconTheme: const IconThemeData(color: darkGreen),
      ),

      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [

              const SizedBox(height: 14),

              // --------- NUTRIENT LEVELS ---------
              _sectionCard(
                title: "Nutrient Levels",
                icon: Icons.grain,
                child: Column(
                  children: [
                    nutrientRow("Nitrogen", "LOW", 0.20),
                    const SizedBox(height: 18),
                    nutrientRow("Phosphorus", "NORMAL", 0.60),
                    const SizedBox(height: 18),
                    nutrientRow("Potassium", "LOW", 0.25),
                  ],
                ),
              ),

              const SizedBox(height: 24),

              // --------- RECOMMENDATION ---------
              _sectionCard(
                title: "Recommendation",
                icon: Icons.eco_outlined,
                child: const Text(
                  "• Add Organic Compost (2 kg / 100 sq ft)\n"
                  "• Add Potash-rich Organic Mix",
                  style: TextStyle(
                    color: textGreen,
                    fontSize: 15,
                  ),
                ),
              ),

              const SizedBox(height: 24),

              // --------- ECO-FRIENDLY ALTERNATIVE ---------
              _sectionCard(
                title: "Eco-Friendly Alternative",
                icon: Icons.energy_savings_leaf,
                child: const Text(
                  "• Cow dung slurry (mild)\n"
                  "• Wood ash (natural source of potassium)",
                  style: TextStyle(
                    color: textGreen,
                    fontSize: 15,
                  ),
                ),
              ),

              const SizedBox(height: 24),

              // --------- SAFETY INSTRUCTIONS ---------
              _sectionCard(
                title: "Safety Instructions",
                icon: Icons.shield_outlined,
                child: const Text(
                  "• Wear gloves while applying fertilizer\n"
                  "• Do not apply during peak sunlight\n"
                  "• Wash hands after application",
                  style: TextStyle(
                    color: textGreen,
                    fontSize: 15,
                  ),
                ),
              ),

              const SizedBox(height: 30),

              // APPLY BUTTON
              Center(
                child: ElevatedButton(
                  onPressed: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text("Marked as Applied!"),
                      ),
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: darkGreen,
                    padding: const EdgeInsets.symmetric(
                      vertical: 14,
                      horizontal: 40,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  child: const Text(
                    "APPLY FERTILIZER",
                    style: TextStyle(fontSize: 16, color: Colors.white),
                  ),
                ),
              ),

              const SizedBox(height: 30),
            ],
          ),
        ),
      ),

      // FOOTER NAVIGATION
      bottomNavigationBar: SafeArea(
        minimum: const EdgeInsets.only(bottom: 10),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 10),
          color: bgColor,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              footerItem(Icons.home, "Home", () {
                Navigator.pushNamed(context, "/dashboard");
              }),
              footerItem(Icons.show_chart, "Monitor", () {
                Navigator.pushNamed(context, "/monitoring");
              }),
              footerItem(Icons.water_drop, "Irrigation", () {
                Navigator.pushNamed(context, "/irrigation");
              }),
            ],
          ),
        ),
      ),
    );
  }

  // ============================================================
  //                       REUSABLE WIDGETS
  // ============================================================

  // Soft AGRIVERSE Section Card
  Widget _sectionCard({required String title, required IconData icon, required Widget child}) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),

      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              // White box behind icon
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, size: 26, color: darkGreen),
              ),
              const SizedBox(width: 12),

              Text(
                title,
                style: const TextStyle(
                  color: textGreen,
                  fontSize: 17,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),

          const SizedBox(height: 16),
          child,
        ],
      ),
    );
  }

  // AGRIVERSE style nutrient bar
  Widget nutrientRow(String label, String level, double value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          "$label: $level",
          style: const TextStyle(
            color: darkGreen,
            fontWeight: FontWeight.w600,
            fontSize: 15,
          ),
        ),
        const SizedBox(height: 8),
        ClipRRect(
          borderRadius: BorderRadius.circular(10),
          child: LinearProgressIndicator(
            value: value,
            minHeight: 12,
            backgroundColor: Colors.white,
            valueColor: const AlwaysStoppedAnimation<Color>(darkGreen),
          ),
        ),
      ],
    );
  }

  // Footer item
  Widget footerItem(IconData icon, String label, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: darkGreen),
          const SizedBox(height: 4),
          Text(
            label,
            style: const TextStyle(
              color: darkGreen,
              fontSize: 12,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}
