import 'package:get/get.dart';
import 'package:nestiy_mobile_app/routes/app_routes.dart';

import '../../../models/app_user.dart';
import '../../auth/services/auth_service.dart';

class ProfileController extends GetxController {
  final _auth = Get.find<AuthService>();

  Rxn<AppUser> get user => _auth.user;

  String get displayName => user.value?.displayName ?? 'User';
  String get email => user.value?.email ?? '';
  String get avatarLetter {
    final source = displayName.isNotEmpty ? displayName : email;
    return (source.isNotEmpty ? source[0] : 'U').toUpperCase();
  }

  Future<void> signOut() async {
    await _auth.logout();
    Get.offAllNamed(Routes.LOGIN);
  }
}
