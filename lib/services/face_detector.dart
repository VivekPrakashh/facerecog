import 'package:google_mlkit_face_detection/google_mlkit_face_detection.dart';

class FaceDetectorService {
  static Future<bool> detectFace(String path) async {
    final options = FaceDetectorOptions(enableContours: true);
    final detector = FaceDetector(options: options);
    final inputImage = InputImage.fromFilePath(path);
    final faces = await detector.processImage(inputImage);
    return faces.isNotEmpty;
  }
}
