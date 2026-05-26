import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/access_request_model.dart';
import '../services/firebase_service.dart';
import 'auth_provider.dart';

// Patient access requests stream (pending requests)
final patientAccessRequestsProvider = StreamProvider<List<AccessRequestModel>>((ref) {
  final user = ref.watch(currentUserProvider);
  
  return user.when(
    data: (userData) {
      if (userData == null || userData.did.isEmpty) {
        return Stream.value([]);
      }
      return FirebaseService().getPatientAccessRequestsStream(userData.did);
    },
    loading: () => Stream.value([]),
    error: (_, __) => Stream.value([]),
  );
});

// Doctor access requests provider
final doctorAccessRequestsProvider = FutureProvider<List<AccessRequestModel>>((ref) async {
  final user = await ref.watch(currentUserProvider.future);
  
  if (user == null || user.did.isEmpty) {
    return [];
  }
  
  return await FirebaseService().getDoctorAccessRequests(user.did);
});

// Pending requests count for patient
final pendingRequestsCountProvider = Provider<int>((ref) {
  final requests = ref.watch(patientAccessRequestsProvider);
  
  return requests.when(
    data: (requestsList) => requestsList.length,
    loading: () => 0,
    error: (_, __) => 0,
  );
});
