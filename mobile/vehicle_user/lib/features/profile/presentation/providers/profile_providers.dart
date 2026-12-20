import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../shared/providers/app_providers.dart';
import '../../data/models/user_profile_model.dart';
import '../../data/services/profile_api_service.dart';

final profileApiProvider = Provider<ProfileApiService>((ref) {
  return ProfileApiService(ref.watch(dioClientProvider).dio);
});

final myProfileProvider = FutureProvider<UserProfileModel?>((ref) {
  return ref.watch(profileApiProvider).getMyProfile();
});
