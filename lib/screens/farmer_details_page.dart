// lib/screens/farmer_details_page.dart

import 'package:flutter/material.dart';

class FarmerDetailsScreen extends StatefulWidget {
  final String? phoneFromLogin;

  const FarmerDetailsScreen({super.key, this.phoneFromLogin});

  @override
  State<FarmerDetailsScreen> createState() => _FarmerDetailsScreenState();
}

class _FarmerDetailsScreenState extends State<FarmerDetailsScreen> {
  static const Color bgColor = Color(0xFFF7F8F3);
  static const Color cardColor = Color(0xFFF3F7F1);
  static const Color darkGreen = Color(0xFF1E6B3A);
  static const Color textGreen = Color(0xFF0F4A28);

  final TextEditingController nameController = TextEditingController();
  final TextEditingController phoneController = TextEditingController();

  String? district;
  int fieldCount = 1;

  @override
  void initState() {
    super.initState();

    // Autofill phone from login
    if (widget.phoneFromLogin != null && widget.phoneFromLogin!.isNotEmpty) {
      phoneController.text = widget.phoneFromLogin!;
    }

    // Auto-format name (capitalize first letter)
    nameController.addListener(() {
      if (nameController.text.isNotEmpty) {
        String text = nameController.text;
        String formatted =
            text[0].toUpperCase() + text.substring(1).toLowerCase();
        if (formatted != text) {
          nameController.value = nameController.value.copyWith(
            text: formatted,
            selection: TextSelection.collapsed(offset: formatted.length),
          );
        }
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        backgroundColor: bgColor,
        elevation: 0,
        title: const Text(
          "Farmer Details",
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 20,
            color: textGreen,
          ),
        ),
      ),

      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [

            _label("Full Name"),
            _inputBox(nameController),
            const SizedBox(height: 20),

            _label("Phone Number"),
            _inputBox(phoneController, type: TextInputType.phone),
            const SizedBox(height: 20),

            _label("District"),
            _dropdown(
              value: district,
              items: const [
                "North Sikkim",
                "South Sikkim",
                "East Sikkim",
                "West Sikkim",
                "Pakyong",
                "Soreng"
              ],
              onChanged: (v) => setState(() => district = v),
            ),
            const SizedBox(height: 20),

            _label("Number of Fields"),
            _dropdown(
              value: fieldCount.toString(),
              items: ["1", "2", "3", "4", "5"],
              onChanged: (v) =>
                  setState(() => fieldCount = int.parse(v!)),
            ),

            const SizedBox(height: 30),

            _proceedButton(),
          ],
        ),
      ),
    );
  }

  // -------------------------
  // Widgets
  // -------------------------

  Widget _label(String text) {
    return Text(
      text,
      style: const TextStyle(
        color: textGreen,
        fontSize: 15,
        fontWeight: FontWeight.w600,
      ),
    );
  }

  Widget _inputBox(TextEditingController controller,
      {TextInputType type = TextInputType.text}) {
    return Container(
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(14),
      ),
      child: TextField(
        controller: controller,
        keyboardType: type,
        decoration: const InputDecoration(
          contentPadding: EdgeInsets.all(14),
          border: InputBorder.none,
        ),
      ),
    );
  }

  Widget _dropdown({
    required String? value,
    required List<String> items,
    required Function(String?) onChanged,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(14),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: value,
          hint: const Text("Select", style: TextStyle(color: textGreen)),
          items: items
              .map((e) =>
                  DropdownMenuItem(value: e, child: Text(e)))
              .toList(),
          onChanged: onChanged,
        ),
      ),
    );
  }

  Widget _proceedButton() {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        onPressed: () {
          Navigator.pushNamed(
            context,
            "/fieldSetup",
            arguments: {"fieldCount": fieldCount},
          );
        },
        style: ElevatedButton.styleFrom(
          backgroundColor: darkGreen,
          padding: const EdgeInsets.symmetric(vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
        child: const Text(
          "PROCEED",
          style: TextStyle(color: Colors.white, fontSize: 16),
        ),
      ),
    );
  }
}
