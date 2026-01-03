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
      default:
        throw UnsupportedError(
          'DefaultFirebaseOptions are not supported for this platform.',
        );
    }
  }

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyC-K_Rq5yvjP7Wfn7L1Yaf3ddUoIljp_A0',
    appId: '1:159897200964:web:cef678bb8713a2229f8f11',
    messagingSenderId: '159897200964',
    projectId: 'expensetracker-66d38',
    authDomain: 'expensetracker-66d38.firebaseapp.com',
    storageBucket: 'expensetracker-66d38.appspot.com',
  );

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyC-K_Rq5yvjP7Wfn7L1Yaf3ddUoIljp_A0',
    appId: '1:159897200964:android:c795deb3b8189af89f8f11',
    messagingSenderId: '159897200964',
    projectId: 'expensetracker-66d38',
    storageBucket: 'expensetracker-66d38.appspot.com',
  );
}