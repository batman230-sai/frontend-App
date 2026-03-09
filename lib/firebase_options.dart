import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;

class DefaultFirebaseOptions {
  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyA-L1JZWAUdilSwIRoZ8iwSAPf1kmg-0YY',
    appId: '1:17709626276:android:db0c2c91fe75576c108731',
    messagingSenderId: '17709626276',
    projectId: 'battery-health-demo-de26f',
    databaseURL: 'https://battery-health-demo-de26f-default-rtdb.asia-southeast1.firebasedatabase.app',
    storageBucket: 'battery-health-demo-de26f.firebasestorage.app',
  );

  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'AIzaSyA-L1JZWAUdilSwIRoZ8iwSAPf1kmg-0YY',
    appId: '1:17709626276:ios:db0c2c91fe75576c108731',
    messagingSenderId: '17709626276',
    projectId: 'battery-health-demo-de26f',
    databaseURL: 'https://battery-health-demo-de26f-default-rtdb.asia-southeast1.firebasedatabase.app',
    storageBucket: 'battery-health-demo-de26f.firebasestorage.app',
    iosBundleId: 'com.battery.pred',
  );

  static const FirebaseOptions currentPlatform = android;
}
