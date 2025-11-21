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
        throw UnsupportedError(
          'DefaultFirebaseOptions have not been configured for macos - '
              'you can reconfigure this by running the FlutterFire CLI again.',
        );
      case TargetPlatform.windows:
        throw UnsupportedError(
          'DefaultFirebaseOptions have not been configured for windows - '
              'you can reconfigure this by running the FlutterFire CLI again.',
        );
      case TargetPlatform.linux:
        throw UnsupportedError(
          'DefaultFirebaseOptions have not been configured for linux - '
              'you can reconfigure this by running the FlutterFire CLI again.',
        );
      default:
        throw UnsupportedError(
          'DefaultFirebaseOptions are not supported for this platform.',
        );
    }
  }

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyB0B4-5ftyHIdZBypzGvLoSowqMOd39hNc',
    appId: '1:602698928663:web:e672570f55f5549d278252',
    messagingSenderId: '602698928663',
    projectId: 'meu-app-flutter-d13b1',
    authDomain: 'meu-app-flutter-d13b1.firebaseapp.com',
    storageBucket: 'meu-app-flutter-d13b1.firebasestorage.app',
    measurementId: 'G-5SEEXT5P85',
  );

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyB0B4-5ftyHIdZBypzGvLoSowqMOd39hNc',
    appId: '1:602698928663:android:785520596a046a87278252',
    messagingSenderId: '602698928663',
    projectId: 'meu-app-flutter-d13b1',
    storageBucket: 'meu-app-flutter-d13b1.firebasestorage.app',
  );

  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'AIzaSyB0B4-5ftyHIdZBypzGvLoSowqMOd39hNc',
    appId: '1:602698928663:ios:seu_app_id_ios',
    messagingSenderId: '602698928663',
    projectId: 'meu-app-flutter-d13b1',
    storageBucket: 'meu-app-flutter-d13b1.firebasestorage.app',
    iosClientId: '602698928663-xxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx.apps.googleusercontent.com',
    iosBundleId: 'com.example.healthApp',
  );
}