// File: lib/firebase_options.dart
// Generated for Talky Tails Firebase project

import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, TargetPlatform;

class DefaultFirebaseOptions {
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
        return macos;
      case TargetPlatform.windows:
        return windows;
      case TargetPlatform.linux:
        return linux;
      default:
        throw UnsupportedError(
          'DefaultFirebaseOptions are not supported for this platform.',
        );
    }
  }

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyCNvk-ha0bmgKo1Xe1opotE-GSUCDl_YjY',
    appId: '1:551332296391:web:xxxxxxxxxxxxx', // Replace with web app ID
    messagingSenderId: '551332296391',
    projectId: 'talky-tails',
    authDomain: 'talky-tails.firebaseapp.com',
    storageBucket: 'talky-tails.firebasestorage.app',
    measurementId: 'G-XXXXXXXXXX', // Replace with measurement ID
  );

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyCNvk-ha0bmgKo1Xe1opotE-GSUCDl_YjY',
    appId: '1:551332296391:android:5112800ad4b8039175f0e2',
    messagingSenderId: '551332296391',
    projectId: 'talky-tails',
    storageBucket: 'talky-tails.firebasestorage.app',
  );

  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'AIzaSyCNvk-ha0bmgKo1Xe1opotE-GSUCDl_YjY',
    appId: '1:551332296391:ios:xxxxxxxxxxxxx', // Replace with iOS app ID
    messagingSenderId: '551332296391',
    projectId: 'talky-tails',
    storageBucket: 'talky-tails.firebasestorage.app',
    iosBundleId: 'com.example.talkytailsApp',
  );

  static const FirebaseOptions macos = FirebaseOptions(
    apiKey: 'AIzaSyCNvk-ha0bmgKo1Xe1opotE-GSUCDl_YjY',
    appId: '1:551332296391:ios:xxxxxxxxxxxxx', // Replace with macOS app ID
    messagingSenderId: '551332296391',
    projectId: 'talky-tails',
    storageBucket: 'talky-tails.firebasestorage.app',
    iosBundleId: 'com.example.talkytailsApp',
  );

  static const FirebaseOptions windows = FirebaseOptions(
    apiKey: 'AIzaSyCNvk-ha0bmgKo1Xe1opotE-GSUCDl_YjY',
    appId: '1:551332296391:web:xxxxxxxxxxxxx', // Replace with Windows app ID
    messagingSenderId: '551332296391',
    projectId: 'talky-tails',
    authDomain: 'talky-tails.firebaseapp.com',
    storageBucket: 'talky-tails.firebasestorage.app',
  );

  static const FirebaseOptions linux = FirebaseOptions(
    apiKey: 'AIzaSyCNvk-ha0bmgKo1Xe1opotE-GSUCDl_YjY',
    appId: '1:551332296391:web:xxxxxxxxxxxxx', // Replace with Linux app ID
    messagingSenderId: '551332296391',
    projectId: 'talky-tails',
    authDomain: 'talky-tails.firebaseapp.com',
    storageBucket: 'talky-tails.firebasestorage.app',
  );
}