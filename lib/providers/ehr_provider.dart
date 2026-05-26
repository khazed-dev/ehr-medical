import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/ehr_record_model.dart';
import '../services/firebase_service.dart';
import 'auth_provider.dart';

// Firebase service provider
final firebaseServiceProvider = Provider<FirebaseService>((ref) {
  return FirebaseService();
});

// Patient records stream provider
final patientRecordsProvider = StreamProvider<List<EHRRecordModel>>((ref) {
  final user = ref.watch(currentUserProvider);
  
  return user.when(
    data: (userData) {
      if (userData == null || userData.did.isEmpty) {
        return Stream.value([]);
      }
      return FirebaseService().getPatientRecordsStream(userData.did);
    },
    loading: () => Stream.value([]),
    error: (_, __) => Stream.value([]),
  );
});

// Single EHR record provider
final ehrRecordProvider = FutureProvider.family<EHRRecordModel?, String>((ref, recordId) async {
  final firebaseService = ref.read(firebaseServiceProvider);
  return await firebaseService.getEHRRecord(recordId);
});

// Doctor records provider (records created by doctor)
final doctorRecordsProvider = FutureProvider<List<EHRRecordModel>>((ref) async {
  final user = await ref.watch(currentUserProvider.future);
  
  if (user == null || user.did.isEmpty) {
    return [];
  }
  
  return await FirebaseService().getDoctorRecords(user.did);
});

// Records count provider
final recordsCountProvider = FutureProvider<int>((ref) async {
  final user = await ref.watch(currentUserProvider.future);
  
  if (user == null || user.did.isEmpty) {
    return 0;
  }
  
  if (user.isPatient) {
    final records = await FirebaseService().getPatientRecords(user.did);
    return records.length;
  } else if (user.isDoctor) {
    final records = await FirebaseService().getDoctorRecords(user.did);
    return records.length;
  }
  
  return 0;
});
