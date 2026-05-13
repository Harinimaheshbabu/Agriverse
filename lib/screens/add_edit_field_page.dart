import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../services/field_service.dart';
import '../services/crop_harvest_service.dart';
import '../routes/app_routes.dart';

class AddEditFieldPage extends StatefulWidget {
  final String? fieldId;
  final String? initialFieldName;
  final double? initialAcres;
  final String? initialCrop;
  final DateTime? initialSowedDate;
  final DateTime? initialExpectedHarvestDate;
  final String? initialDistrict;
  final String? initialNotes;

  const AddEditFieldPage({
    super.key,
    this.fieldId,
    this.initialFieldName,
    this.initialAcres,
    this.initialCrop,
    this.initialSowedDate,
    this.initialExpectedHarvestDate,
    this.initialDistrict,
    this.initialNotes,
  });

  @override
  State<AddEditFieldPage> createState() => _AddEditFieldPageState();
}

class _AddEditFieldPageState extends State<AddEditFieldPage> {
  final _formKey = GlobalKey<FormState>();
  final _fieldNameController = TextEditingController();
  final _acresController = TextEditingController();
  final _notesController = TextEditingController();

  String? _selectedCrop;
  DateTime? _sowedDate;
  DateTime? _expectedHarvestDate;
  String? _selectedDistrict;

  bool _isLoading = false;

  final List<String> _cropList = [
    "Paddy",
    "Cardamom",
    "Cabbage",
    "Cauliflower",
    "Tomato",
    "Potato",
    "Corn",
    "Wheat",
    "Rice",
    "Other"
  ];

  final List<String> _districtList = [
    "North Sikkim",
    "South Sikkim",
    "East Sikkim",
    "West Sikkim",
    "Pakyong",
    "Soreng"
  ];

  @override
  void initState() {
    super.initState();
    // Check authentication
    if (FirebaseAuth.instance.currentUser == null && widget.fieldId == null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        Navigator.pushReplacementNamed(context, AppRoutes.signIn);
      });
    }
    
    _fieldNameController.text = widget.initialFieldName ?? '';
    _acresController.text = widget.initialAcres?.toStringAsFixed(2) ?? '';
    _notesController.text = widget.initialNotes ?? '';
    _selectedCrop = widget.initialCrop;
    _sowedDate = widget.initialSowedDate;
    _selectedDistrict = widget.initialDistrict;
    
    // Use initial expected harvest date if provided, otherwise calculate
    if (widget.initialExpectedHarvestDate != null) {
      _expectedHarvestDate = widget.initialExpectedHarvestDate;
    } else if (_selectedCrop != null && _sowedDate != null) {
      _expectedHarvestDate = CropHarvestService.calculateExpectedHarvestDate(
        crop: _selectedCrop!,
        sowedDate: _sowedDate!,
      );
    }
  }

  @override
  void dispose() {
    _fieldNameController.dispose();
    _acresController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
      initialDate: _sowedDate ?? DateTime.now(),
    );
    if (picked != null) {
      setState(() {
        _sowedDate = picked;
        // Recalculate expected harvest date if crop is selected
        if (_selectedCrop != null) {
          _expectedHarvestDate = CropHarvestService.calculateExpectedHarvestDate(
            crop: _selectedCrop!,
            sowedDate: picked,
          );
        }
      });
    }
  }
  
  void _updateHarvestDate() {
    if (_selectedCrop != null && _sowedDate != null) {
      setState(() {
        _expectedHarvestDate = CropHarvestService.calculateExpectedHarvestDate(
          crop: _selectedCrop!,
          sowedDate: _sowedDate!,
        );
      });
    } else {
      setState(() {
        _expectedHarvestDate = null;
      });
    }
  }

  Future<void> _saveField() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() => _isLoading = true);

    try {
      final fieldName = _fieldNameController.text.trim();
      final acres = double.tryParse(_acresController.text.trim()) ?? 0.0;
      final notes = _notesController.text.trim();

      if (widget.fieldId != null) {
        // Update existing field
        await FieldService.updateField(
          fieldId: widget.fieldId!,
          fieldName: fieldName,
          acres: acres,
          crop: _selectedCrop,
          sowedDate: _sowedDate,
          expectedHarvestDate: _expectedHarvestDate,
          district: _selectedDistrict,
          notes: notes.isEmpty ? null : notes,
        );
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Field updated successfully')),
          );
          Navigator.pop(context);
        }
      } else {
        // Add new field
        if (_selectedCrop == null || _selectedCrop!.isEmpty) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Please select a crop')),
          );
          setState(() => _isLoading = false);
          return;
        }

        if (_sowedDate == null) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Please select a sowed date')),
          );
          setState(() => _isLoading = false);
          return;
        }

        await FieldService.addField(
          fieldName: fieldName,
          acres: acres,
          crop: _selectedCrop!,
          sowedDate: _sowedDate!,
          expectedHarvestDate: _expectedHarvestDate,
          district: _selectedDistrict,
          notes: notes.isEmpty ? null : notes,
        );
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Field added successfully')),
          );
          Navigator.pop(context);
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e')),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEditMode = widget.fieldId != null;

    return Scaffold(
      appBar: AppBar(
        title: Text(isEditMode ? 'Edit Field' : 'Add Field'),
        backgroundColor: const Color(0xFF1E6B3A),
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _buildTextField(
                controller: _fieldNameController,
                label: 'Field Name',
                hint: 'e.g., Field 1, North Field',
                icon: Icons.agriculture,
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Please enter field name';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              _buildTextField(
                controller: _acresController,
                label: 'Acres',
                hint: 'e.g., 2.5',
                icon: Icons.square_foot,
                keyboardType: TextInputType.numberWithOptions(decimal: true),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Please enter acres';
                  }
                  final acres = double.tryParse(value);
                  if (acres == null || acres <= 0) {
                    return 'Please enter a valid number';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              _buildDropdown(
                label: 'Crop',
                value: _selectedCrop,
                items: _cropList,
                icon: Icons.eco,
                onChanged: (value) {
                  setState(() {
                    _selectedCrop = value;
                  });
                  // Calculate expected harvest date when crop is selected
                  _updateHarvestDate();
                },
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please select a crop';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              _buildDatePicker(
                label: 'Sowed Date',
                date: _sowedDate,
                icon: Icons.calendar_today,
                onTap: _pickDate,
                validator: () {
                  if (_sowedDate == null) {
                    return 'Please select a sowed date';
                  }
                  return null;
                },
              ),
              if (_expectedHarvestDate != null) ...[
                const SizedBox(height: 16),
                _buildDateDisplay(
                  label: 'Expected Harvest Date',
                  date: _expectedHarvestDate!,
                  icon: Icons.event,
                ),
              ],
              const SizedBox(height: 16),
              _buildDropdown(
                label: 'District (Optional)',
                value: _selectedDistrict,
                items: _districtList,
                icon: Icons.location_on,
                onChanged: (value) {
                  setState(() {
                    _selectedDistrict = value;
                  });
                },
              ),
              const SizedBox(height: 16),
              _buildTextField(
                controller: _notesController,
                label: 'Notes (Optional)',
                hint: 'Add any additional notes...',
                icon: Icons.note,
                maxLines: 3,
              ),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: _isLoading ? null : _saveField,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF1E6B3A),
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: _isLoading
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                        ),
                      )
                    : Text(
                        isEditMode ? 'Update Field' : 'Add Field',
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required String hint,
    required IconData icon,
    TextInputType? keyboardType,
    int maxLines = 1,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      maxLines: maxLines,
      validator: validator,
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        prefixIcon: Icon(icon, color: const Color(0xFF1E6B3A)),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFF1E6B3A), width: 2),
        ),
      ),
    );
  }

  Widget _buildDropdown({
    required String label,
    required String? value,
    required List<String> items,
    required IconData icon,
    required Function(String?) onChanged,
    String? Function(String?)? validator,
  }) {
    return FormField<String>(
      initialValue: value,
      validator: validator,
      builder: (field) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            InputDecorator(
              decoration: InputDecoration(
                labelText: label,
                prefixIcon: Icon(icon, color: const Color(0xFF1E6B3A)),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: Color(0xFF1E6B3A), width: 2),
                ),
                errorText: field.errorText,
              ),
              child: DropdownButtonHideUnderline(
                child: DropdownButton<String>(
                  value: value,
                  hint: Text('Select $label'),
                  isExpanded: true,
                  items: items.map((item) {
                    return DropdownMenuItem(
                      value: item,
                      child: Text(item),
                    );
                  }).toList(),
                  onChanged: (newValue) {
                    field.didChange(newValue);
                    onChanged(newValue);
                  },
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildDatePicker({
    required String label,
    required DateTime? date,
    required IconData icon,
    required VoidCallback onTap,
    String? Function()? validator,
  }) {
    return FormField<DateTime>(
      initialValue: date,
      validator: (_) {
        if (validator != null) {
          return validator();
        }
        return null;
      },
      builder: (field) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            InkWell(
              onTap: onTap,
              child: InputDecorator(
                decoration: InputDecoration(
                  labelText: label,
                  prefixIcon: Icon(icon, color: const Color(0xFF1E6B3A)),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: Color(0xFF1E6B3A), width: 2),
                  ),
                  errorText: field.errorText,
                  suffixIcon: const Icon(Icons.calendar_today),
                ),
                child: Text(
                  date != null
                      ? DateFormat('dd MMM yyyy').format(date)
                      : 'Select date',
                  style: TextStyle(
                    color: date != null ? Colors.black : Colors.grey[600],
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildDateDisplay({
    required String label,
    required DateTime date,
    required IconData icon,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      decoration: BoxDecoration(
        color: Colors.green[50],
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.green[200]!),
      ),
      child: Row(
        children: [
          Icon(icon, color: const Color(0xFF1E6B3A)),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey[600],
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  DateFormat('dd MMM yyyy').format(date),
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF1E6B3A),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

