import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/farmer.dart';

class FirebaseDatabaseHelper {
  final CollectionReference _farmersCollection = FirebaseFirestore.instance.collection('farmers');

  Future<int> insertFarmer(Farmer farmer) async {
    try {
      await _farmersCollection.add(farmer.toMap());
      return 1; // Return 1 to indicate success
    } catch (e) {
      print('Error adding farmer: $e');
      rethrow;
    }
  }

  Future<List<Farmer>> getFarmers() async {
    try {
      QuerySnapshot querySnapshot = await _farmersCollection.get();
      return querySnapshot.docs.map((doc) {
        Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
        data['id'] = doc.id; // Add document ID to the data
        return Farmer.fromMap(data);
      }).toList();
    } catch (e) {
      print('Error getting farmers: $e');
      rethrow;
    }
  }

  Future<int> updateFarmer(Farmer farmer) async {
    try {
      await _farmersCollection.doc(farmer.id.toString()).update(farmer.toMap());
      return 1; // Return 1 to indicate success
    } catch (e) {
      print('Error updating farmer: $e');
      rethrow;
    }
  }

  Future<int> deleteFarmer(String id) async {
    try {
      await _farmersCollection.doc(id).delete();
      return 1; // Return 1 to indicate success
    } catch (e) {
      print('Error deleting farmer: $e');
      rethrow;
    }
  }
}