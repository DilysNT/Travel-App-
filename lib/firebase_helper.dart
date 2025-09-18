import 'package:firebase_core/firebase_core.dart';
import 'package:synchronized/synchronized.dart';
import 'firebase_options.dart';

bool _isFirebaseInitialized = false;
final _lock = Lock();

Future<void> initializeFirebase() async {
  await _lock.synchronized(() async {
    if (_isFirebaseInitialized) {
      print('FirebaseHelper: Firebase already initialized, skipping. StackTrace: ${StackTrace.current}');
      return;
    }
    try {
      print('FirebaseHelper: Starting Firebase initialization. StackTrace: ${StackTrace.current}');
      await Firebase.initializeApp(
        options: DefaultFirebaseOptions.currentPlatform,
      );
      _isFirebaseInitialized = true;
      print('FirebaseHelper: Firebase initialized successfully');
    } catch (e, stackTrace) {
      print('FirebaseHelper: Firebase initialization error: $e, stackTrace: $stackTrace');
      rethrow;
    }
  });
}

bool isFirebaseInitialized() {
  print('FirebaseHelper: Checking initialized status: $_isFirebaseInitialized. StackTrace: ${StackTrace.current}');
  return _isFirebaseInitialized;
}