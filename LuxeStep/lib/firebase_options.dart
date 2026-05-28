import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart' show defaultTargetPlatform, kIsWeb, TargetPlatform;

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) {
      return web;
    }
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return android;
      case TargetPlatform.iOS:
        throw UnsupportedError('DefaultFirebaseOptions have not been configured for ios.');
      case TargetPlatform.macOS:
        throw UnsupportedError('DefaultFirebaseOptions have not been configured for macos.');
      case TargetPlatform.windows:
        throw UnsupportedError('DefaultFirebaseOptions have not been configured for windows.');
      case TargetPlatform.linux:
        throw UnsupportedError('DefaultFirebaseOptions have not been configured for linux.');
      default:
        throw UnsupportedError(
          'DefaultFirebaseOptions are not supported for this platform.',
        );
    }
  }

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyAABP7RKhkE-TiqivWoq-YcF3ye7CQD88o',
    appId: '1:174653279223:web:0000000000000000000000',
    messagingSenderId: '174653279223',
    projectId: 'luxestep-ca7ae',
    authDomain: 'luxestep-ca7ae.firebaseapp.com',
    storageBucket: 'luxestep-ca7ae.firebasestorage.app',
  );

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyAABP7RKhkE-TiqivWoq-YcF3ye7CQD88o',
    appId: '1:174653279223:android:ecf72b2504c6ff4dab3cf2',
    messagingSenderId: '174653279223',
    projectId: 'luxestep-ca7ae',
    storageBucket: 'luxestep-ca7ae.firebasestorage.app',
  );
}
