import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:cloud_functions/cloud_functions.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'dart:typed_data';
import '../models/user_model.dart';
import '../models/ehr_record_model.dart';
import '../models/access_request_model.dart';

class FirebaseService {
  static final FirebaseService _instance = FirebaseService._internal();
  factory FirebaseService() => _instance;
  FirebaseService._internal();

  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseStorage _storage = FirebaseStorage.instance;
  final FirebaseFunctions _functions = FirebaseFunctions.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  // ========== USER OPERATIONS ==========
  
  /// Get user by ID
  Future<UserModel?> getUser(String userId) async {
    try {
      final doc = await _firestore.collection('users').doc(userId).get();
      if (!doc.exists) return null;
      return UserModel.fromJson(_convertTimestamps(doc.data()!));
    } catch (e) {
      throw Exception('Failed to get user: $e');
    }
  }

  /// Save user
  Future<void> saveUser(String userId, UserModel user) async {
    try {
      await _firestore.collection('users').doc(userId).set(user.toJson());
    } catch (e) {
      throw Exception('Failed to save user: $e');
    }
  }

  /// Update user
  Future<void> updateUser(String userId, Map<String, dynamic> data) async {
    try {
      await _firestore.collection('users').doc(userId).update(data);
    } catch (e) {
      throw Exception('Failed to update user: $e');
    }
  }

  /// Get user by DID
  Future<UserModel?> getUserByDID(String did) async {
    try {
      final query = await _firestore
          .collection('users')
          .where('did', isEqualTo: did)
          .limit(1)
          .get();
      
      if (query.docs.isEmpty) return null;
      return UserModel.fromJson(_convertTimestamps(query.docs.first.data()));
    } catch (e) {
      throw Exception('Failed to get user by DID: $e');
    }
  }

  // ========== EHR OPERATIONS ==========
  
  /// Get EHR record by ID
  Future<EHRRecordModel?> getEHRRecord(String recordId) async {
    try {
      final doc = await _firestore.collection('ehr_records').doc(recordId).get();
      if (!doc.exists) return null;
      return EHRRecordModel.fromJson(_convertTimestamps(doc.data()!));
    } catch (e) {
      throw Exception('Failed to get EHR record: $e');
    }
  }

  /// Get patient records stream
  Stream<List<EHRRecordModel>> getPatientRecordsStream(String patientDID) {
    return _firestore
        .collection('ehr_records')
        .where('patientDID', isEqualTo: patientDID)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => EHRRecordModel.fromJson(_convertTimestamps(doc.data())))
            .toList());
  }

  /// Get patient records (one-time)
  Future<List<EHRRecordModel>> getPatientRecords(String patientDID) async {
    try {
      final query = await _firestore
          .collection('ehr_records')
          .where('patientDID', isEqualTo: patientDID)
          .orderBy('createdAt', descending: true)
          .get();
      
      return query.docs
          .map((doc) => EHRRecordModel.fromJson(_convertTimestamps(doc.data())))
          .toList();
    } catch (e) {
      throw Exception('Failed to get patient records: $e');
    }
  }

  /// Get doctor created records
  Future<List<EHRRecordModel>> getDoctorRecords(String doctorDID) async {
    try {
      final query = await _firestore
          .collection('ehr_records')
          .where('creatorDID', isEqualTo: doctorDID)
          .orderBy('createdAt', descending: true)
          .get();
      
      return query.docs
          .map((doc) => EHRRecordModel.fromJson(_convertTimestamps(doc.data())))
          .toList();
    } catch (e) {
      throw Exception('Failed to get doctor records: $e');
    }
  }

  // ========== STORAGE OPERATIONS ==========
  
  /// Upload encrypted file to Storage
  Future<String> uploadEncryptedFile(
    String path,
    Uint8List encryptedData,
  ) async {
    try {
      final ref = _storage.ref().child(path);
      await ref.putData(encryptedData);
      final downloadUrl = await ref.getDownloadURL();
      return downloadUrl;
    } catch (e) {
      throw Exception('Failed to upload file: $e');
    }
  }

  /// Download encrypted file from Storage
  Future<Uint8List> downloadEncryptedFile(String url) async {
    try {
      final ref = _storage.refFromURL(url);
      final data = await ref.getData();
      if (data == null) throw Exception('File not found');
      return data;
    } catch (e) {
      throw Exception('Failed to download file: $e');
    }
  }

  // ========== ACCESS REQUESTS ==========
  
  /// Get access requests for patient
  Stream<List<AccessRequestModel>> getPatientAccessRequestsStream(String patientDID) {
    return _firestore
        .collection('access_requests')
        .where('patientDID', isEqualTo: patientDID)
        .where('status', isEqualTo: 'pending')
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => AccessRequestModel.fromJson(_convertTimestamps(doc.data())))
            .toList());
  }

  /// Get access requests by doctor
  Future<List<AccessRequestModel>> getDoctorAccessRequests(String doctorDID) async {
    try {
      final query = await _firestore
          .collection('access_requests')
          .where('doctorDID', isEqualTo: doctorDID)
          .orderBy('createdAt', descending: true)
          .get();
      
      return query.docs
          .map((doc) => AccessRequestModel.fromJson(_convertTimestamps(doc.data())))
          .toList();
    } catch (e) {
      throw Exception('Failed to get doctor access requests: $e');
    }
  }

  // ========== CLOUD FUNCTIONS ==========
  
  /// Call createDID cloud function
  Future<Map<String, dynamic>> createDID(String publicKey, String role) async {
    try {
      final callable = _functions.httpsCallable('createDID');
      final result = await callable.call({
        'publicKey': publicKey,
        'role': role,
      });
      return Map<String, dynamic>.from(result.data);
    } catch (e) {
      throw Exception('Failed to create DID: $e');
    }
  }

  /// Call createEHR cloud function
  Future<Map<String, dynamic>> createEHR(
    String patientDID,
    Map<String, dynamic> ehrData,
    Map<String, dynamic> metadata,
  ) async {
    try {
      final callable = _functions.httpsCallable('createEHR');
      final result = await callable.call({
        'patientDID': patientDID,
        'ehrData': ehrData,
        'metadata': metadata,
      });
      return Map<String, dynamic>.from(result.data);
    } catch (e) {
      throw Exception('Failed to create EHR: $e');
    }
  }

  /// Call requestAccess cloud function
  Future<Map<String, dynamic>> requestAccess(
    String recordId,
    String reason,
  ) async {
    try {
      final callable = _functions.httpsCallable('requestAccess');
      final result = await callable.call({
        'recordId': recordId,
        'reason': reason,
      });
      return Map<String, dynamic>.from(result.data);
    } catch (e) {
      throw Exception('Failed to request access: $e');
    }
  }

  /// Call approveAccess cloud function
  Future<Map<String, dynamic>> approveAccess(
    String requestId,
    int expiresAt,
  ) async {
    try {
      final callable = _functions.httpsCallable('approveAccess');
      final result = await callable.call({
        'requestId': requestId,
        'expiresAt': expiresAt,
      });
      return Map<String, dynamic>.from(result.data);
    } catch (e) {
      throw Exception('Failed to approve access: $e');
    }
  }

  /// Call revokeAccess cloud function
  Future<Map<String, dynamic>> revokeAccess(
    String doctorDID,
    String recordId,
  ) async {
    try {
      final callable = _functions.httpsCallable('revokeAccess');
      final result = await callable.call({
        'doctorDID': doctorDID,
        'recordId': recordId,
      });
      return Map<String, dynamic>.from(result.data);
    } catch (e) {
      throw Exception('Failed to revoke access: $e');
    }
  }

  /// Call getEHRData cloud function
  Future<Map<String, dynamic>> getEHRData(String recordId) async {
    try {
      final callable = _functions.httpsCallable('getEHRData');
      final result = await callable.call({
        'recordId': recordId,
      });
      return Map<String, dynamic>.from(result.data);
    } catch (e) {
      throw Exception('Failed to get EHR data: $e');
    }
  }

  /// Call verifyEHRIntegrity cloud function
  Future<Map<String, dynamic>> verifyEHRIntegrity(
    String recordId,
    String dataHash,
  ) async {
    try {
      final callable = _functions.httpsCallable('verifyEHRIntegrity');
      final result = await callable.call({
        'recordId': recordId,
        'dataHash': dataHash,
      });
      return Map<String, dynamic>.from(result.data);
    } catch (e) {
      throw Exception('Failed to verify EHR integrity: $e');
    }
  }

  /// Get access logs
  Future<List<Map<String, dynamic>>> getAccessLogs() async {
    try {
      final callable = _functions.httpsCallable('getAccessLogs');
      final result = await callable.call({});
      return List<Map<String, dynamic>>.from(result.data);
    } catch (e) {
      throw Exception('Failed to get access logs: $e');
    }
  }

  // ========== HELPER METHODS ==========
  
  /// Convert Firestore Timestamps to ISO 8601 strings (recursive for nested objects)
  Map<String, dynamic> _convertTimestamps(Map<String, dynamic> data) {
    final converted = Map<String, dynamic>.from(data);
    converted.forEach((key, value) {
      if (value is Timestamp) {
        // Convert Timestamp to ISO 8601 string
        converted[key] = value.toDate().toIso8601String();
      } else if (value is Map<String, dynamic>) {
        // Recursively convert nested maps
        converted[key] = _convertTimestamps(value);
      } else if (value is List) {
        // Convert lists that might contain maps with Timestamps
        converted[key] = value.map((item) {
          if (item is Map<String, dynamic>) {
            return _convertTimestamps(item);
          } else if (item is Timestamp) {
            return item.toDate().toIso8601String();
          }
          return item;
        }).toList();
      }
    });
    return converted;
  }
}
