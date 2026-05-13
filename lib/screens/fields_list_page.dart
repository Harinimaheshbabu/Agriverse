import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:intl/intl.dart';
import '../services/field_service.dart';
import '../services/crop_harvest_service.dart';
import '../routes/app_routes.dart';
import 'add_edit_field_page.dart';

class FieldsListPage extends StatelessWidget {
  const FieldsListPage({super.key});

  @override
  Widget build(BuildContext context) {
    final userId = FirebaseAuth.instance.currentUser?.uid;
    
    if (userId == null) {
      return Scaffold(
        appBar: AppBar(
          title: const Text("My Fields"),
          backgroundColor: const Color(0xFF1E6B3A),
          foregroundColor: Colors.white,
        ),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(
                Icons.lock_outline,
                size: 64,
                color: Colors.grey,
              ),
              const SizedBox(height: 16),
              const Text(
                "Please sign in to view your fields",
                style: TextStyle(fontSize: 18, color: Colors.grey),
              ),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: () {
                  Navigator.pushReplacementNamed(context, AppRoutes.signIn);
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF1E6B3A),
                  padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 12),
                ),
                child: const Text(
                  'Sign In',
                  style: TextStyle(color: Colors.white),
                ),
              ),
            ],
          ),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text("My Fields"),
        backgroundColor: const Color(0xFF1E6B3A),
        foregroundColor: Colors.white,
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FieldService.getUserFields(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return Center(
              child: Text('Error: ${snapshot.error}'),
            );
          }

          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(
                    Icons.agriculture_outlined,
                    size: 80,
                    color: Colors.grey,
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    "No fields found",
                    style: TextStyle(fontSize: 18, color: Colors.grey),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    "Add your first field to get started",
                    style: TextStyle(fontSize: 14, color: Colors.grey),
                  ),
                ],
              ),
            );
          }

          final docs = snapshot.data!.docs;

          // Sort by createdAt descending (newest first) client-side
          final sortedDocs = docs.toList()
            ..sort((a, b) {
              final aData = a.data() as Map<String, dynamic>;
              final bData = b.data() as Map<String, dynamic>;
              final aTime = aData['createdAt'] as Timestamp?;
              final bTime = bData['createdAt'] as Timestamp?;
              
              if (aTime == null && bTime == null) return 0;
              if (aTime == null) return 1;
              if (bTime == null) return -1;
              
              return bTime.compareTo(aTime); // Descending order
            });

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: sortedDocs.length,
            itemBuilder: (context, index) {
              final doc = sortedDocs[index];
              final data = doc.data() as Map<String, dynamic>;

              return _FieldCard(
                fieldId: doc.id,
                fieldName: data['fieldName'] ?? 'Unnamed Field',
                acres: (data['acres'] ?? 0).toDouble(),
                crop: data['crop'] ?? 'Unknown',
                sowedDate: data['sowedDate'] != null
                    ? (data['sowedDate'] as Timestamp).toDate()
                    : null,
                district: data['district'] ?? '',
                notes: data['notes'] ?? '',
              );
            },
          );
        },
      ),
      floatingActionButton: FirebaseAuth.instance.currentUser != null
          ? FloatingActionButton.extended(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const AddEditFieldPage(),
                  ),
                );
              },
              backgroundColor: const Color(0xFF1E6B3A),
              icon: const Icon(Icons.add, color: Colors.white),
              label: const Text(
                'Add Field',
                style: TextStyle(color: Colors.white),
              ),
            )
          : null,
    );
  }
}

class _FieldCard extends StatelessWidget {
  final String fieldId;
  final String fieldName;
  final double acres;
  final String crop;
  final DateTime? sowedDate;
  final DateTime? expectedHarvestDate;
  final String district;
  final String notes;

  const _FieldCard({
    required this.fieldId,
    required this.fieldName,
    required this.acres,
    required this.crop,
    this.sowedDate,
    this.expectedHarvestDate,
    required this.district,
    required this.notes,
  });

  Future<void> _deleteField(BuildContext context) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Field'),
        content: const Text('Are you sure you want to delete this field?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirm == true) {
      try {
        await FieldService.deleteField(fieldId);
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Field deleted successfully')),
          );
        }
      } catch (e) {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Error deleting field: $e')),
          );
        }
      }
    }
  }

  Color _getCountdownColor() {
    if (expectedHarvestDate == null) return Colors.grey;
    final days = CropHarvestService.getDaysUntilHarvest(expectedHarvestDate);
    if (days == null) return Colors.grey;
    if (days < 0) return Colors.orange; // Harvested
    if (days <= 7) return Colors.red; // Less than a week
    if (days <= 30) return Colors.orange; // Less than a month
    return Colors.green; // More than a month
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: InkWell(
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => FieldDetailsPage(fieldId: fieldId),
            ),
          );
        },
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      fieldName,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF0F4A28),
                      ),
                    ),
                  ),
                  PopupMenuButton(
                    icon: const Icon(Icons.more_vert),
                    itemBuilder: (context) => [
                      PopupMenuItem(
                        child: const Row(
                          children: [
                            Icon(Icons.edit, size: 20),
                            SizedBox(width: 8),
                            Text('Edit'),
                          ],
                        ),
                        onTap: () {
                          Future.delayed(Duration.zero, () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => AddEditFieldPage(
                                  fieldId: fieldId,
                                  initialFieldName: fieldName,
                                  initialAcres: acres,
                                  initialCrop: crop,
                                  initialSowedDate: sowedDate,
                                  initialExpectedHarvestDate: expectedHarvestDate,
                                  initialDistrict: district,
                                  initialNotes: notes,
                                ),
                              ),
                            );
                          });
                        },
                      ),
                      PopupMenuItem(
                        child: const Row(
                          children: [
                            Icon(Icons.delete, size: 20, color: Colors.red),
                            SizedBox(width: 8),
                            Text('Delete', style: TextStyle(color: Colors.red)),
                          ],
                        ),
                        onTap: () => _deleteField(context),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 12),
              _InfoRow(
                icon: Icons.agriculture,
                label: 'Crop',
                value: crop,
              ),
              const SizedBox(height: 8),
              _InfoRow(
                icon: Icons.square_foot,
                label: 'Acres',
                value: '${acres.toStringAsFixed(2)} acres',
              ),
              if (sowedDate != null) ...[
                const SizedBox(height: 8),
                _InfoRow(
                  icon: Icons.calendar_today,
                  label: 'Sowed Date',
                  value: DateFormat('dd MMM yyyy').format(sowedDate!),
                ),
              ],
              if (expectedHarvestDate != null) ...[
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: _getCountdownColor().withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: _getCountdownColor().withOpacity(0.3),
                      width: 1,
                    ),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.event_available,
                        size: 18,
                        color: _getCountdownColor(),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Expected Harvest',
                              style: TextStyle(
                                fontSize: 12,
                                color: Colors.grey[600],
                              ),
                            ),
                            const SizedBox(height: 4),
                            Row(
                              children: [
                                Text(
                                  DateFormat('dd MMM yyyy').format(expectedHarvestDate!),
                                  style: TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w600,
                                    color: _getCountdownColor(),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 2,
                                  ),
                                  decoration: BoxDecoration(
                                    color: _getCountdownColor(),
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Text(
                                    CropHarvestService.getCountdownText(expectedHarvestDate),
                                    style: const TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.white,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
              if (district.isNotEmpty) ...[
                const SizedBox(height: 8),
                _InfoRow(
                  icon: Icons.location_on,
                  label: 'District',
                  value: district,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _InfoRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 16, color: Colors.grey[600]),
        const SizedBox(width: 8),
        Text(
          '$label: ',
          style: TextStyle(
            fontSize: 14,
            color: Colors.grey[600],
          ),
        ),
        Text(
          value,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }
}

/// DETAIL PAGE
class FieldDetailsPage extends StatelessWidget {
  final String fieldId;

  const FieldDetailsPage({super.key, required this.fieldId});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Field Details"),
        backgroundColor: const Color(0xFF1E6B3A),
        foregroundColor: Colors.white,
      ),
      body: StreamBuilder<DocumentSnapshot>(
        stream: FieldService.getFieldById(fieldId),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          }

          if (!snapshot.hasData || !snapshot.data!.exists) {
            return const Center(child: Text("Field not found"));
          }

          final data = snapshot.data!.data() as Map<String, dynamic>;

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          data['fieldName'] ?? 'Unnamed Field',
                          style: const TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF0F4A28),
                          ),
                        ),
                        const SizedBox(height: 20),
                        _DetailRow(
                          label: 'Crop',
                          value: data['crop'] ?? 'Unknown',
                          icon: Icons.agriculture,
                        ),
                        const SizedBox(height: 12),
                        _DetailRow(
                          label: 'Acres',
                          value: '${(data['acres'] ?? 0).toDouble().toStringAsFixed(2)} acres',
                          icon: Icons.square_foot,
                        ),
                        if (data['sowedDate'] != null) ...[
                          const SizedBox(height: 12),
                          _DetailRow(
                            label: 'Sowed Date',
                            value: DateFormat('dd MMMM yyyy').format(
                              (data['sowedDate'] as Timestamp).toDate(),
                            ),
                            icon: Icons.calendar_today,
                          ),
                        ],
                        if (data['expectedHarvestDate'] != null) ...[
                          const SizedBox(height: 12),
                          _HarvestDateRow(
                            expectedHarvestDate: (data['expectedHarvestDate'] as Timestamp).toDate(),
                          ),
                        ],
                        if (data['district'] != null && data['district'].toString().isNotEmpty) ...[
                          const SizedBox(height: 12),
                          _DetailRow(
                            label: 'District',
                            value: data['district'],
                            icon: Icons.location_on,
                          ),
                        ],
                        if (data['notes'] != null && data['notes'].toString().isNotEmpty) ...[
                          const SizedBox(height: 12),
                          _DetailRow(
                            label: 'Notes',
                            value: data['notes'],
                            icon: Icons.note,
                          ),
                        ],
                        if (data['createdAt'] != null) ...[
                          const SizedBox(height: 12),
                          _DetailRow(
                            label: 'Created At',
                            value: DateFormat('dd MMM yyyy, hh:mm a').format(
                              (data['createdAt'] as Timestamp).toDate(),
                            ),
                            icon: Icons.access_time,
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;

  const _DetailRow({
    required this.label,
    required this.value,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 20, color: const Color(0xFF1E6B3A)),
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
                value,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _HarvestDateRow extends StatelessWidget {
  final DateTime expectedHarvestDate;

  const _HarvestDateRow({
    required this.expectedHarvestDate,
  });

  Color _getCountdownColor() {
    final days = CropHarvestService.getDaysUntilHarvest(expectedHarvestDate);
    if (days == null) return Colors.grey;
    if (days < 0) return Colors.orange; // Harvested
    if (days <= 7) return Colors.red; // Less than a week
    if (days <= 30) return Colors.orange; // Less than a month
    return Colors.green; // More than a month
  }

  @override
  Widget build(BuildContext context) {
    final countdownColor = _getCountdownColor();
    
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: countdownColor.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: countdownColor.withOpacity(0.3),
          width: 2,
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            Icons.event_available,
            size: 24,
            color: countdownColor,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Expected Harvest Date',
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey[600],
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  DateFormat('dd MMMM yyyy').format(expectedHarvestDate),
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: countdownColor,
                  ),
                ),
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: countdownColor,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Text(
                    CropHarvestService.getCountdownText(expectedHarvestDate),
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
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
