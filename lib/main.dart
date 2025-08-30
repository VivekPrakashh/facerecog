import 'package:facerecognition/services/embedder.dart';
import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:path_provider/path_provider.dart';
import 'screens/capture_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await EmbedderService.loadModel();

  // Initialize Hive with device-safe path
  final dir = await getApplicationDocumentsDirectory();
  await Hive.initFlutter(dir.path);

  // Open required boxes before accessing them
  await Hive.openBox('embeddings');
  await Hive.openBox('face_vectors');

  // Clear storage at start (optional, only if needed)
  Hive.box('embeddings').clear();
  print('Hive storage cleared ✅');

  runApp(FaceRecognitionApp());
}

class FaceRecognitionApp extends StatelessWidget {
  const FaceRecognitionApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Face Recognition MVP',
      theme: ThemeData(
        primarySwatch: Colors.indigo,
        visualDensity: VisualDensity.adaptivePlatformDensity,
      ),
      home: CaptureScreen(),
    );
  }
}
