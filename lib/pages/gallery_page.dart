import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:permission_handler/permission_handler.dart';

class GalleryPage extends StatefulWidget {
  const GalleryPage({super.key});

  @override
  State<GalleryPage> createState() => _GalleryPageState();
}

class _GalleryPageState extends State<GalleryPage> {
  final List<XFile> _images = [];
  final ImagePicker _picker = ImagePicker();

  Future<void> _pickImage() async {
    final status = await Permission.camera.request();
    if (!status.isGranted) return;
    final file = await _picker.pickImage(source: ImageSource.camera, imageQuality: 70);
    if (file != null) {
      setState(() {
        _images.add(file);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              ElevatedButton.icon(
                onPressed: _pickImage,
                icon: const Icon(Icons.camera_alt),
                label: const Text('Take Photo'),
              ),
              const SizedBox(width: 12),
              Text('Total: ${_images.length}'),
            ],
          ),
        ),
        Expanded(
          child: GridView.builder(
            padding: const EdgeInsets.all(8),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 3,
              crossAxisSpacing: 4,
              mainAxisSpacing: 4,
            ),
            itemCount: _images.length,
            itemBuilder: (context, index) {
              final file = File(_images[index].path);
              return ClipRRect(
                borderRadius: BorderRadius.circular(6),
                child: Image.file(file, fit: BoxFit.cover),
              );
            },
          ),
        )
      ],
    );
  }
}


