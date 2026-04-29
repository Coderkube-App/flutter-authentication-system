import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../core/services/auth_service.dart';
import '../../../routes/app_pages.dart';

class LoginController extends GetxController {
  final AuthService _authService = Get.find<AuthService>();
  
  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  
  final isLoading = false.obs;

  Future<void> login() async {
    if (emailController.text.isEmpty || passwordController.text.isEmpty) {
      Get.snackbar('Error', 'Please fill all fields');
      return;
    }
    
    isLoading.value = true;
    final user = await _authService.loginWithEmail(
      emailController.text.trim(),
      passwordController.text.trim(),
    );
    isLoading.value = false;
    
    if (user != null) {
      Get.offAllNamed(Routes.HOME);
    }
  }

  Future<void> loginWithGoogle() async {
    isLoading.value = true;
    final user = await _authService.signInWithGoogle();
    isLoading.value = false;
    if (user != null) {
      Get.offAllNamed(Routes.HOME);
    }
  }

  Future<void> loginWithApple() async {
    isLoading.value = true;
    final user = await _authService.signInWithApple();
    isLoading.value = false;
    if (user != null) {
      Get.offAllNamed(Routes.HOME);
    }
  }
}
