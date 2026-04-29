import 'package:get/get.dart';
import '../../../core/services/auth_service.dart';
import '../../../core/services/firestore_service.dart';
import '../../../routes/app_pages.dart';

class HomeController extends GetxController {
  final AuthService _authService = Get.find<AuthService>();
  final FirestoreService _firestoreService = Get.find<FirestoreService>();
  
  final firstName = ''.obs;
  final lastName = ''.obs;
  final isLoading = true.obs;

  @override
  void onInit() {
    super.onInit();
    fetchUserData();
  }

  Future<void> fetchUserData() async {
    final user = _authService.user;
    if (user != null) {
      final doc = await _firestoreService.getUserData(user.uid);
      if (doc.exists) {
        final data = doc.data() as Map<String, dynamic>;
        firstName.value = data['firstName'] ?? '';
        lastName.value = data['lastName'] ?? '';
      }
    }
    isLoading.value = false;
  }

  Future<void> logout() async {
    await _authService.signOut();
    Get.offAllNamed(Routes.LOGIN);
  }
}
