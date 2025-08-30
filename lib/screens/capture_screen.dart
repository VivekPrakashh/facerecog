import 'dart:io';
import 'package:facerecognition/services/embedder.dart';
import 'package:facerecognition/services/face_detector.dart';
import 'package:facerecognition/services/matcher.dart';
import 'package:facerecognition/services/storage_service.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

class CaptureScreen extends StatefulWidget {
  const CaptureScreen({super.key});

  @override
  _CaptureScreenState createState() => _CaptureScreenState();
}

class _CaptureScreenState extends State<CaptureScreen> {
  XFile? _image;
  String _result = '';

  /// Function to capture image from camera
  Future<XFile?> _captureImage() async {
    final picker = ImagePicker();
    final image = await picker.pickImage(source: ImageSource.camera);
    return image;
  }

  /// Button 1 → Enroll face and store vector
  Future<void> _enrollFace() async {
    final image = await _captureImage();
    if (image == null) return;

    setState(() => _image = image);

    final faceFound = await FaceDetectorService.detectFace(image.path);
    if (!faceFound) {
      setState(() => _result = 'No face detected. Try again.');
      return;
    }

    final vector = await compute(EmbedderService.generateEmbedding, image.path);

    //  Debug: Log the generated vector
    print('Generated embedding vector for enrollment: $vector');

    await StorageService.storeVector('test_user', vector);

    //  Confirm storage
    final stored = await StorageService.getVector('test_user');
    print('Stored vector: $stored');

    if (stored == null || stored.isEmpty) {
      setState(() => _result = 'Failed to store face vector.');
    } else {
      setState(() => _result = 'Face enrolled successfully!');
    }
  }

  /// Button 2 → Match captured face with stored vector
  Future<void> _matchFace() async {
    final image = await _captureImage();
    if (image == null) return;

    setState(() => _image = image);

    final faceFound = await FaceDetectorService.detectFace(image.path);
    if (!faceFound) {
      setState(() => _result = 'No face detected. Try again.');
      return;
    }

    final vector = await EmbedderService.generateEmbedding(image.path);

    //  Debug: Log stored and captured vectors
    final stored = await StorageService.getVector('test_user');
    print('Stored vector: $stored');
    print('Captured vector: $vector');

    final match = await MatcherService.matchVector(vector);
    print('Match result: $match');

    setState(() => _result = match ?? 'No match found');
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Face Recognition MVP')),
        body: Column(
          children: [
            if (_image != null) Image.file(File(_image!.path), height: 200),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: _enrollFace,
              child: const Text('Enroll Face'),
            ),
            ElevatedButton(
                onPressed: _matchFace, child: const Text('Match Face')),
            const SizedBox(height: 20),
            Text(
              _result,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
          ],
        ),
      );
}
