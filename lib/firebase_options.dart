import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, TargetPlatform;

class DefaultFirebaseOptions {
  DefaultFirebaseOptions._();

  static FirebaseOptions get currentPlatform {
    if (kIsWeb) {
      return web;
    }

    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return android;
      case TargetPlatform.iOS:
        return ios;
      case TargetPlatform.macOS:
        throw UnsupportedError(
          'DefaultFirebaseOptions have not been configured for macOS.',
        );
      case TargetPlatform.windows:
        return windows;
      case TargetPlatform.linux:
        throw UnsupportedError(
          'DefaultFirebaseOptions have not been configured for Linux.',
        );
      default:
        throw UnsupportedError(
          'DefaultFirebaseOptions are not supported for this platform.',
        );
    }
  }

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyBa_ufKAUuGAHdEhGztVaB9a3AVoqObKNg',
    appId: '1:817263416281:android:8ab0eb6632daeb32d9ffc8',
    messagingSenderId: '817263416281',
    projectId: 'mkopa-attendance-tracker',
    storageBucket: 'mkopa-attendance-tracker.firebasestorage.app',
  );

  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'AIzaSyApdVx76yYTRmFjmzrwJle-vw82s8NL_Gg',
    appId: '1:817263416281:ios:36e2cec5f8dd2a31d9ffc8',
    messagingSenderId: '817263416281',
    projectId: 'mkopa-attendance-tracker',
    storageBucket: 'mkopa-attendance-tracker.firebasestorage.app',
    iosBundleId: 'com.example.attendanceTracker',
  );

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyDTxFrQVMQz9PHA4uN27u1023dSwAWW1Q4',
    appId: '1:817263416281:web:1aebb29dfcb70995d9ffc8',
    messagingSenderId: '817263416281',
    projectId: 'mkopa-attendance-tracker',
    authDomain: 'mkopa-attendance-tracker.firebaseapp.com',
    storageBucket: 'mkopa-attendance-tracker.firebasestorage.app',
  );

  static const FirebaseOptions windows = FirebaseOptions(
    apiKey: 'AIzaSyDTxFrQVMQz9PHA4uN27u1023dSwAWW1Q4',
    appId: '1:817263416281:web:377a602e6a762f09d9ffc8',
    messagingSenderId: '817263416281',
    projectId: 'mkopa-attendance-tracker',
    authDomain: 'mkopa-attendance-tracker.firebaseapp.com',
    storageBucket: 'mkopa-attendance-tracker.firebasestorage.app',
  );
}
