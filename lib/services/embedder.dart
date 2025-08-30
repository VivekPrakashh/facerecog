import 'dart:io';
import 'package:image/image.dart' as img;
import 'package:tflite_flutter/tflite_flutter.dart';

class EmbedderService {
  static Interpreter? _interpreter;

  /// Load the MobileFaceNet model (only once)
  static Future<void> loadModel() async {
    _interpreter ??= await Interpreter.fromAsset('models/mobilefacenet.tflite');
  }

  /// Generate a real face embedding from an image
  static Future<List<double>> generateEmbedding(String imagePath) async {
    if (_interpreter == null) {
      await loadModel();
    }

    // Load and preprocess image
    File imageFile = File(imagePath);
    img.Image? image = img.decodeImage(imageFile.readAsBytesSync());
    if (image == null) throw Exception("Unable to decode image");

    // Resize to 112x112 as required by MobileFaceNet
    img.Image resized = img.copyResize(image, width: 112, height: 112);

    // Normalize pixels to [-1, 1] using Pixel.r/g/b
    var input = List.generate(
      1,
      (_) => List.generate(
        112,
        (y) => List.generate(
          112,
          (x) {
            final pixel = resized.getPixel(x, y);
            return [
              pixel.r / 127.5 - 1.0, // Red
              pixel.g / 127.5 - 1.0, // Green
              pixel.b / 127.5 - 1.0, // Blue
            ];
          },
        ),
      ),
    );

    // Output vector of size 128
    var output = List.generate(1, (_) => List.filled(128, 0.0));

    // Run model
    _interpreter!.run(input, output);

    return output[0];
  }
}
