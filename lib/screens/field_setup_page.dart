import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../services/field_service.dart';

class FieldSetupScreen extends StatefulWidget {
  final int fieldCount;

  const FieldSetupScreen({super.key, required this.fieldCount});

  @override
  State<FieldSetupScreen> createState() => _FieldSetupScreenState();
}

class _FieldSetupScreenState extends State<FieldSetupScreen> {
  // AGRIVERSE THEME
  static const Color bgColor = Color(0xFFF7F8F3);
  static const Color darkGreen = Color(0xFF1E6B3A);
  static const Color textGreen = Color(0xFF0F4A28);

  late List<Map<String, dynamic>> fields;

  @override
  void initState() {
    super.initState();
    fields = List.generate(widget.fieldCount, (_) {
      return {
        "acres": "",
        "crop": null,
        "date": null,
        "saved": false,
      };
    });
  }

  final List<String> cropList = [
    "Paddy",
    "Cardamom",
    "Cabbage",
    "Cauliflower"
  ];

  Future<void> pickDate(int index) async {
    DateTime? picked = await showDatePicker(
      context: context,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
      initialDate: fields[index]["date"] ?? DateTime.now(),
    );
    if (picked != null) {
      setState(() {
        fields[index]["date"] = picked;
        // mark unsaved when user updates a value
        fields[index]["saved"] = false;
      });
    }
  }

  // Parent-side save logic with validation + snackbar notification + Firestore save
  Future<void> _saveField(int index) async {
    final entry = fields[index];
    final String acres = (entry["acres"] ?? "").toString().trim();
    final String? crop = entry["crop"];
    final DateTime? date = entry["date"];

    // Basic validation
    if (acres.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please enter acres before saving.")),
      );
      return;
    }

    if (crop == null || crop.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please select a crop before saving.")),
      );
      return;
    }

    if (date == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please choose a sowed date before saving.")),
      );
      return;
    }

    // Save to Firestore
    try {
      final acresValue = double.tryParse(acres) ?? 0.0;
      
      await FieldService.addField(
        fieldName: "Field ${index + 1}",
        acres: acresValue,
        crop: crop,
        sowedDate: date,
      );

      // If all good -> mark saved
      setState(() {
        fields[index]["saved"] = true;
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text("Field ${index + 1} saved to Firestore"),
            duration: const Duration(seconds: 2),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Error saving field: $e")),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        backgroundColor: bgColor,
        elevation: 0,
        title: const Text(
          "Field Setup",
          style: TextStyle(
            color: textGreen,
            fontWeight: FontWeight.w700,
            fontSize: 20,
          ),
        ),
      ),

      body: SingleChildScrollView(
        padding: const EdgeInsets.all(18),
        child: Column(
          children: [
            for (int i = 0; i < widget.fieldCount; i++)
              FieldContainer(
                key: ValueKey("field_container_$i"),
                title: "Field ${i + 1}",
                acres: fields[i]["acres"],
                selectedCrop: fields[i]["crop"],
                sowedDate: fields[i]["date"],
                isSaved: fields[i]["saved"] ?? false,
                cropList: cropList,

                // keep parent state in sync (and mark unsaved when changed)
                onAcresChanged: (val) {
                  setState(() {
                    fields[i]["acres"] = val;
                    fields[i]["saved"] = false;
                  });
                },

                onCropChanged: (val) {
                  setState(() {
                    fields[i]["crop"] = val;
                    fields[i]["saved"] = false;
                  });
                },

                onDateTap: () => pickDate(i),

                // parent save callback performs validation + snackbar
                onSave: () => _saveField(i),
              ),

            const SizedBox(height: 20),

            SafeArea(
              child: ElevatedButton(
                onPressed: () {
                  // Optionally verify that all fields are saved before proceeding
                  final unsaved = fields.asMap().entries.where((e) {
                    final map = e.value;
                    return !(map["saved"] ?? false);
                  }).toList();

                  if (unsaved.isNotEmpty) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                          content: Text(
                              "Please save all fields before proceeding.")),
                    );
                    return;
                  }

                  Navigator.pushNamed(context, "/dashboard");
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: darkGreen,
                  padding: const EdgeInsets.symmetric(
                      horizontal: 40, vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                child: const Text(
                  "PROCEED TO DASHBOARD",
                  style: TextStyle(color: Colors.white, fontSize: 16),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class FieldContainer extends StatefulWidget {
  final String title;
  final String? acres;
  final String? selectedCrop;
  final DateTime? sowedDate;
  final bool isSaved;
  final List<String> cropList;

  final Function(String) onAcresChanged;
  final Function(String?) onCropChanged;
  final VoidCallback onDateTap;
  final VoidCallback onSave;

  const FieldContainer({
    super.key,
    required this.title,
    required this.acres,
    required this.selectedCrop,
    required this.sowedDate,
    required this.isSaved,
    required this.cropList,
    required this.onAcresChanged,
    required this.onCropChanged,
    required this.onDateTap,
    required this.onSave,
  });

  static const Color containerColor = Color(0xFFF3F7F1);
  static const Color darkGreen = Color(0xFF1E6B3A);
  static const Color textGreen = Color(0xFF0F4A28);

  @override
  State<FieldContainer> createState() => _FieldContainerState();
}

class _FieldContainerState extends State<FieldContainer> {
  late TextEditingController _acresController;

  @override
  void initState() {
    super.initState();
    _acresController = TextEditingController(text: widget.acres ?? "");
    // listen locally and push changes to parent
    _acresController.addListener(() {
      widget.onAcresChanged(_acresController.text);
    });
  }

  @override
  void didUpdateWidget(covariant FieldContainer oldWidget) {
    super.didUpdateWidget(oldWidget);
    // If parent's acres changed (e.g., programmatically), update controller
    if (oldWidget.acres != widget.acres &&
        widget.acres != _acresController.text) {
      _acresController.text = widget.acres ?? "";
      // keep cursor at end
      _acresController.selection =
          TextSelection.fromPosition(TextPosition(offset: _acresController.text.length));
    }
  }

  @override
  void dispose() {
    _acresController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 20),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: FieldContainer.containerColor,
        borderRadius: BorderRadius.circular(16),
      ),

      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            widget.title,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: FieldContainer.textGreen,
            ),
          ),

          const SizedBox(height: 12),

          // Acres
          TextField(
            controller: _acresController,
            keyboardType: TextInputType.number,
            decoration: InputDecoration(
              labelText: "Acres",
              filled: true,
              fillColor: Colors.white,
              labelStyle: const TextStyle(color: FieldContainer.textGreen),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: const BorderSide(color: FieldContainer.darkGreen),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: BorderSide(color: Colors.grey.shade300),
              ),
            ),
          ),

          const SizedBox(height: 14),

          // Crop Dropdown
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: Colors.grey.shade300),
            ),
            child: DropdownButtonHideUnderline(
              child: DropdownButton<String>(
                value: widget.selectedCrop,
                hint: const Text("Select Crop",
                    style: TextStyle(color: FieldContainer.textGreen)),
                items: widget.cropList
                    .map((item) => DropdownMenuItem(
                          value: item,
                          child: Text(item),
                        ))
                    .toList(),

                onChanged: (val) {
                  widget.onCropChanged(val);
                  // local setState not strictly necessary but will rebuild if UI needs it
                  // mark unsaved happens in parent callback
                  setState(() {});
                },
              ),
            ),
          ),

          const SizedBox(height: 14),

          // Date Picker
          GestureDetector(
            onTap: widget.onDateTap,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: Colors.grey.shade300),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    widget.sowedDate == null
                        ? "Sowed Date"
                        : DateFormat("dd/MM/yyyy").format(widget.sowedDate!),
                    style: TextStyle(
                      color: widget.sowedDate == null ? Colors.grey : FieldContainer.textGreen,
                    ),
                  ),
                  const Icon(Icons.calendar_month, color: FieldContainer.darkGreen),
                ],
              ),
            ),
          ),

          const SizedBox(height: 20),

          // SAVE FIELD BUTTON (shows saved state)
          Center(
            child: StatefulBuilder(
              builder: (context, setLocalState) {
                bool pressed = false;

                return GestureDetector(
                  onTap: widget.isSaved
                      ? null
                      : () async {
                          setLocalState(() => pressed = true);
                          await Future.delayed(const Duration(milliseconds: 150));
                          setLocalState(() => pressed = false);

                          // call parent save handler (parent validates + shows snackbar)
                          widget.onSave();
                        },
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 150),
                    padding: const EdgeInsets.symmetric(
                        horizontal: 20, vertical: 12),
                    decoration: BoxDecoration(
                      color: widget.isSaved
                          ? FieldContainer.darkGreen.withOpacity(0.85)
                          : (pressed
                              ? FieldContainer.darkGreen.withOpacity(0.6)
                              : FieldContainer.darkGreen),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          widget.isSaved ? "SAVED ✓" : "SAVE FIELD",
                          style: const TextStyle(color: Colors.white),
                        ),
                        if (widget.isSaved) const SizedBox(width: 8),
                        if (widget.isSaved)
                          const Icon(Icons.check_circle_outline,
                              color: Colors.white, size: 18),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
