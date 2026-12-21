import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, TargetPlatform;

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) return web;
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return android;
      case TargetPlatform.iOS:
        return ios;
      default:
        throw UnsupportedError(
          'DefaultFirebaseOptions have not been configured for '
          '$defaultTargetPlatform - run flutterfire configure to add it.',
        );
    }
  }

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyAKNCT44tyN-znown5zIYBApyQfB9WcNkA',
    appId: '1:817943279021:web:871ab9a4732fe3cdfa1d24',
    messagingSenderId: '817943279021',
    projectId: 'lost-and-found-campus-284f4',
    authDomain: 'lost-and-found-campus-284f4.firebaseapp.com',
    storageBucket: 'lost-and-found-campus-284f4.firebasestorage.app',
  );

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyDFc5QT7kvhEvUwUOJyJQRi2kBhQ_rIrXU',
    appId: '1:817943279021:android:bc1032418624be31fa1d24',
    messagingSenderId: '817943279021',
    projectId: 'lost-and-found-campus-284f4',
    storageBucket: 'lost-and-found-campus-284f4.firebasestorage.app',
  );

  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'AIzaSyCVZ_jzB4EQTuvLWVPnVsuldBUJfVYdOvI',
    appId: '1:817943279021:ios:65813854272794effa1d24',
    messagingSenderId: '817943279021',
    projectId: 'lost-and-found-campus-284f4',
    storageBucket: 'lost-and-found-campus-284f4.firebasestorage.app',
    iosBundleId: 'com.jana.lostAndFoundCampus',
  );
}
