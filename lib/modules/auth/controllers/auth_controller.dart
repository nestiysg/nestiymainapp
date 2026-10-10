import 'package:get/get.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../api/api_client.dart';
import '../../../models/models.dart';
import '../../../shared/widgets/custom_snackbar.dart';

class AuthController extends GetxController {
  // ignore: unused_field
  final ApiClient _apiClient = ApiClient();
  // ignore: unused_field
  final FirebaseFirestore _firebaseFirestore = FirebaseFirestore.instance;

  final isLoading = false.obs;
  final user = Rx<UserResponse?>(null);

  // Login method
  Future<void> login({required String email, required String password}) async {
    try {
      isLoading.value = true;

      // ignore: unused_local_variable
      final request = LoginRequest(email: email, password: password);

      // API call (if using REST API)
      // final response = await _apiClient.post<Map<String, dynamic>>(
      //   '/auth/login',
      //   data: request.toJson(),
      // );

      // Firebase Authentication example
      // await FirebaseAuth.instance.signInWithEmailAndPassword(
      //   email: email,
      //   password: password,
      // );

      // You can store user data in Firestore
      // await _saveUserToFirestore();

      Get.offNamed('/home');
    } catch (e) {
      customSnackBar(text: 'Error', type: SnackBarType.error);
    } finally {
      isLoading.value = false;
    }
  }

  // Register method
  Future<void> register({
    required String email,
    required String password,
    required String fullName,
  }) async {
    try {
      isLoading.value = true;

      // ignore: unused_local_variable
      final request = RegisterRequest(
        email: email,
        password: password,
        fullName: fullName,
      );

      // API call (if using REST API)
      // await _apiClient.post('/auth/register', data: request.toJson());

      // Firebase Authentication example
      // await FirebaseAuth.instance.createUserWithEmailAndPassword(
      //   email: email,
      //   password: password,
      // );

      // You can store user data in Firestore
      // await _saveUserToFirestore();

      Get.offNamed('/home');
    } catch (e) {
      customSnackBar(text: 'Error', type: SnackBarType.error);
    } finally {
      isLoading.value = false;
    }
  }

  // Logout method
  Future<void> logout() async {
    try {
      isLoading.value = true;

      user.value = null;
      Get.offNamed('/login');
    } catch (e) {
      customSnackBar(text: 'Error', type: SnackBarType.error);
    } finally {
      isLoading.value = false;
    }
  }

  // ignore: unused_element
  Future<void> _saveUserToFirestore() async {
    // Implementation for saving user to Firestore
  }
}
