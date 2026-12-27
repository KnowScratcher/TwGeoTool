import 'dart:async';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_compass/flutter_compass.dart';
import 'package:image_picker/image_picker.dart';

class CaptureOrSelectPage extends StatefulWidget {
  const CaptureOrSelectPage({super.key});

  @override
  State<CaptureOrSelectPage> createState() => _CaptureOrSelectPageState();
}

class _CaptureOrSelectPageState extends State<CaptureOrSelectPage> {
  final ImagePicker _picker = ImagePicker();
  File? _selectedImage;
  double? _currentHeading;
  StreamSubscription<CompassEvent>? _compassSubscription;
  bool _isSaving = false;

  Future<void> _pickImage(ImageSource source) async {
    try {
      final XFile? media = await _picker.pickImage(
        source: source,
        imageQuality: 85, // reduce image size
      );

      if (media == null) {
        if (mounted) Navigator.of(context).pop();
        return;
      }

      setState(() {
        _selectedImage = File(media.path);
      });

      _startCompass();
    } catch (e) {
      if (mounted) Navigator.of(context).pop();
    }
  }

  void _startCompass() {
    _compassSubscription = FlutterCompass.events?.listen((CompassEvent event) {
      if (mounted) {
        setState(() {
          double? heading = event.heading;
          if (heading != null && heading < 0) {
            heading += 360;
          }
          _currentHeading = heading;
        });
      }
    });
  }

  Future<void> _saveToDatabase() async {
    if (_selectedImage == null || _currentHeading == null) return;

    setState(() {
      _isSaving = true;
    });

    try {
      await Future.delayed(const Duration(milliseconds: 400));
      debugPrint(
        'Saved path: ${_selectedImage!.path} heading: $_currentHeading',
      );

      if (mounted) {
        Navigator.of(context).pop(true);
      }
    } finally {
      if (mounted) {
        setState(() {
          _isSaving = false;
        });
      }
    }
  }

  @override
  void dispose() {
    _compassSubscription?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Direction Capture')),
      body: _selectedImage == null
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(24.0),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.photo_camera_outlined, size: 64),
                    const SizedBox(height: 16),
                    const Text(
                      'Choose an image source to begin.',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w500,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 32),
                    SizedBox(
                      width: double.infinity,
                      height: 50,
                      child: FilledButton.icon(
                        onPressed: () => _pickImage(ImageSource.camera),
                        icon: const Icon(Icons.camera_alt),
                        label: const Text('Take New Photo'),
                      ),
                    ),
                    const SizedBox(height: 16),
                    SizedBox(
                      width: double.infinity,
                      height: 50,
                      child: OutlinedButton.icon(
                        onPressed: () => _pickImage(ImageSource.gallery),
                        icon: const Icon(Icons.photo_library),
                        label: const Text('Load from Files'),
                      ),
                    ),
                  ],
                ),
              ),
            )
          : Column(
              children: [
                Expanded(
                  child: Container(
                    width: double.infinity,
                    color: Colors.black,
                    child: Image.file(_selectedImage!, fit: BoxFit.contain),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.all(24.0),
                  color: Theme.of(context).colorScheme.surface,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(Icons.explore, size: 32),
                          const SizedBox(width: 12),
                          Text(
                            _currentHeading != null
                                ? '${_currentHeading!.toStringAsFixed(1)}°'
                                : 'Reading compass...',
                            style: const TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        'Align your device direction and save the record.',
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 20),
                      SizedBox(
                        width: double.infinity,
                        height: 50,
                        child: FilledButton.icon(
                          onPressed: (_currentHeading == null || _isSaving)
                              ? null
                              : _saveToDatabase,
                          icon: _isSaving
                              ? const SizedBox(
                                  width: 20,
                                  height: 20,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: Colors.white,
                                  ),
                                )
                              : const Icon(Icons.check),
                          label: Text(
                            _isSaving
                                ? 'Saving...'
                                : 'Confirm Direction & Save',
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
    );
  }
}
