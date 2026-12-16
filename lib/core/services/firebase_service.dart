import 'dart:developer' as developer;
import 'package:firebase_core/firebase_core.dart';
import 'package:get/get.dart';
import '../../firebase_options.dart';

class FirebaseService extends GetxService {
  static FirebaseService get to => Get.find<FirebaseService>();

  bool _isFirebaseInitialized = false;
  bool get isFirebaseInitialized => _isFirebaseInitialized;

  Future<FirebaseService> init() async {
    try {
      await Firebase.initializeApp(
        options: DefaultFirebaseOptions.currentPlatform,
      );
      _isFirebaseInitialized = true;
      developer.log('Firebase initialized successfully with options', name: 'FirebaseService');
    } catch (e) {
      _isFirebaseInitialized = false;
      developer.log(
        'Firebase initialization notice: $e\n'
        'The app will run smoothly with local mock data if offline.',
        name: 'FirebaseService',
      );
    }
    return this;
  }
}
