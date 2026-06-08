import 'package:get/get.dart';
import 'package:local_auth/local_auth.dart';
import '../../core/routes/app_routes.dart';
import '../../core/services/haptic_service.dart';
import '../../core/services/storage_service.dart';

enum AuthError { none, biometricNotAvailable, biometricFailed, pinIncorrect, tooManyAttempts }

enum AuthState { idle, authenticating, authenticated, failed }

class AuthController extends GetxController {
  final LocalAuthentication _localAuth = LocalAuthentication();
  final _haptic = Get.find<HapticService>();
  final _storage = Get.find<StorageService>();

  final authState = AuthState.idle.obs;
  final authError = AuthError.none.obs;
  final isAuthenticated = false.obs;
  final pendingRoute = AppRoutes.dashboard.obs;

  final enteredPin = ''.obs;
  final pinAttempts = 0.obs;
  static const _maxPinAttempts = 3;
  static const _pinStorageKey = 'user_pin';

  @override
  void onInit() {
    super.onInit();
    // Worker: reset error display after 3 seconds
    debounce(authError, (_) {
      if (authError.value != AuthError.none && authState.value == AuthState.failed) {
        authError.value = AuthError.none;
        authState.value = AuthState.idle;
      }
    }, time: const Duration(seconds: 3));
  }

  Future<void> authenticateWithBiometric() async {
    authState.value = AuthState.authenticating;
    authError.value = AuthError.none;

    try {
      final canCheck = await _localAuth.canCheckBiometrics;
      final isDeviceSupported = await _localAuth.isDeviceSupported();

      // NOTE: iOS Simulator does not support biometrics — Face ID/Touch ID
      // requires a physical device. On simulator, biometrics will be unavailable.
      // On Android Emulator, fingerprint can be simulated via Extended Controls.
      if (!canCheck || !isDeviceSupported) {
        authError.value = AuthError.biometricNotAvailable;
        authState.value = AuthState.failed;
        await _haptic.errorImpact();
        return;
      }

      final authenticated = await _localAuth.authenticate(
        localizedReason: 'Authenticate to access PulseTrack',
        options: const AuthenticationOptions(
          biometricOnly: false,
          stickyAuth: true,
        ),
      );

      if (authenticated) {
        await _onAuthSuccess();
      } else {
        authError.value = AuthError.biometricFailed;
        authState.value = AuthState.failed;
        await _haptic.errorImpact();
      }
    } catch (e) {
      authError.value = AuthError.biometricFailed;
      authState.value = AuthState.failed;
      await _haptic.errorImpact();
      Get.log('Biometric error: $e');
    }
  }

  void onPinDigitEntered(String digit) {
    if (enteredPin.value.length >= 4) return;
    enteredPin.value += digit;
    _haptic.lightImpact();

    if (enteredPin.value.length == 4) {
      _validatePin();
    }
  }

  void onPinDeleted() {
    if (enteredPin.value.isEmpty) return;
    enteredPin.value = enteredPin.value.substring(0, enteredPin.value.length - 1);
    _haptic.lightImpact();
  }

  void _validatePin() {
    final savedPin = _storage.get('settings', _pinStorageKey, defaultValue: '1234');
    if (enteredPin.value == savedPin) {
      _onAuthSuccess();
    } else {
      pinAttempts.value++;
      enteredPin.value = '';
      authError.value = pinAttempts.value >= _maxPinAttempts
          ? AuthError.tooManyAttempts
          : AuthError.pinIncorrect;
      authState.value = AuthState.failed;
      _haptic.errorImpact();
    }
  }

  Future<void> _onAuthSuccess() async {
    isAuthenticated.value = true;
    authState.value = AuthState.authenticated;
    pinAttempts.value = 0;
    await _haptic.successImpact();
    Get.offAllNamed(pendingRoute.value);
  }

  Future<void> setPin(String pin) async {
    await _storage.put('settings', _pinStorageKey, pin);
  }

  void logout() {
    isAuthenticated.value = false;
    authState.value = AuthState.idle;
    enteredPin.value = '';
    Get.offAllNamed(AppRoutes.auth);
  }
}