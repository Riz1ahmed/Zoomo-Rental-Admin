import 'package:firebase_core/firebase_core.dart';
import 'package:ebike_admin/data/datasources/remote/firebase_options.dart';

Future<void> initializeFirebase() async {
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
}
