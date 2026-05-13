import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class FieldService {
  static final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  static final FirebaseAuth _auth = FirebaseAuth.instance;

  // Collection name
  static const String collectionName = 'fields';

  // Get current user ID
  static String? get currentUserId => _auth.currentUser?.uid;

  // Add a new field
  static Future<String> addField({
    required String fieldName,
    required double acres,
    required String crop,
    required DateTime sowedDate,
    DateTime? expectedHarvestDate,
    String? district,
    String? notes,
  }) async {
    try {
      final userId = currentUserId;
      if (userId == null) {
        throw Exception('User not authenticated');
      }

      final fieldData = {
        'userId': userId,
        'fieldName': fieldName,
        'acres': acres,
        'crop': crop,
        'sowedDate': Timestamp.fromDate(sowedDate),
        if (expectedHarvestDate != null)
          'expectedHarvestDate': Timestamp.fromDate(expectedHarvestDate),
        'district': district ?? '',
        'notes': notes ?? '',
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      };

      final docRef = await _firestore
          .collection(collectionName)
          .add(fieldData);

      return docRef.id;
    } catch (e) {
      throw Exception('Failed to add field: $e');
    }
  }

  // Update an existing field
  static Future<void> updateField({
    required String fieldId,
    String? fieldName,
    double? acres,
    String? crop,
    DateTime? sowedDate,
    DateTime? expectedHarvestDate,
    String? district,
    String? notes,
  }) async {
    try {
      final userId = currentUserId;
      if (userId == null) {
        throw Exception('User not authenticated');
      }

      final updateData = <String, dynamic>{
        'updatedAt': FieldValue.serverTimestamp(),
      };

      if (fieldName != null) updateData['fieldName'] = fieldName;
      if (acres != null) updateData['acres'] = acres;
      if (crop != null) updateData['crop'] = crop;
      if (sowedDate != null) updateData['sowedDate'] = Timestamp.fromDate(sowedDate);
      if (expectedHarvestDate != null) {
        updateData['expectedHarvestDate'] = Timestamp.fromDate(expectedHarvestDate);
      }
      if (district != null) updateData['district'] = district;
      if (notes != null) updateData['notes'] = notes;

      await _firestore
          .collection(collectionName)
          .doc(fieldId)
          .update(updateData);
    } catch (e) {
      throw Exception('Failed to update field: $e');
    }
  }

  // Delete a field
  static Future<void> deleteField(String fieldId) async {
    try {
      final userId = currentUserId;
      if (userId == null) {
        throw Exception('User not authenticated');
      }

      await _firestore
          .collection(collectionName)
          .doc(fieldId)
          .delete();
    } catch (e) {
      throw Exception('Failed to delete field: $e');
    }
  }

  // Get all fields for current user
  static Stream<QuerySnapshot> getUserFields() {
    final userId = currentUserId;
    if (userId == null) {
      throw Exception('User not authenticated');
    }

    // Query without orderBy to avoid index requirement
    // We'll sort client-side if needed
    return _firestore
        .collection(collectionName)
        .where('userId', isEqualTo: userId)
        .snapshots();
  }

  // Get a single field by ID
  static Stream<DocumentSnapshot> getFieldById(String fieldId) {
    return _firestore
        .collection(collectionName)
        .doc(fieldId)
        .snapshots();
  }

  // Get fields count for current user
  static Future<int> getUserFieldsCount() async {
    final userId = currentUserId;
    if (userId == null) return 0;

    final snapshot = await _firestore
        .collection(collectionName)
        .where('userId', isEqualTo: userId)
        .get();

    return snapshot.docs.length;
  }
}

