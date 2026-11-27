import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

class ImageInput extends StatefulWidget {
  const ImageInput({super.key, required this.onPickImage});

  final ValueChanged<File> onPickImage;

  @override
  State<ImageInput> createState() => _ImageInputState();
}

class _ImageInputState extends State<ImageInput> {
  final _picker = ImagePicker();
  File? _selectedImage;
  bool _isPicking = false;

  Future<void> _pickImage(ImageSource source) async {
    if (_isPicking) return;
    setState(() => _isPicking = true);

    try {
      final photo = await _picker.pickImage(source: source, maxWidth: 600);
      if (!mounted || photo == null) return;

      final image = File(photo.path);
      setState(() => _selectedImage = image);
      widget.onPickImage(image);
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not open the photo: $error')),
      );
    } finally {
      if (mounted) setState(() => _isPicking = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final image = _selectedImage;
    final colors = Theme.of(context).colorScheme;
    void Function()? takePicture = _isPicking
        ? null
        : () => _pickImage(ImageSource.camera);
    void Function()? choosePhoto = _isPicking
        ? null
        : () => _pickImage(ImageSource.gallery);

    return Material(
      color: colors.surfaceContainer,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: colors.outlineVariant),
      ),
      child: SizedBox(
        height: 180,
        width: double.infinity,
        child: image == null
            ? Center(
                child: Wrap(
                  alignment: WrapAlignment.center,
                  spacing: 8,
                  children: [
                    TextButton.icon(
                      onPressed: takePicture,
                      icon: const Icon(Icons.camera_alt_outlined),
                      label: const Text('Take Picture'),
                    ),
                    TextButton.icon(
                      onPressed: choosePhoto,
                      icon: const Icon(Icons.photo_library_outlined),
                      label: const Text('Gallery'),
                    ),
                  ],
                ),
              )
            : Stack(
                fit: StackFit.expand,
                children: [
                  GestureDetector(
                    onTap: takePicture,
                    child: Image.file(image, fit: BoxFit.cover),
                  ),
                  Positioned(
                    right: 8,
                    bottom: 8,
                    child: IconButton.filledTonal(
                      onPressed: choosePhoto,
                      tooltip: 'Choose another photo',
                      icon: const Icon(Icons.photo_library_outlined),
                    ),
                  ),
                ],
              ),
      ),
    );
  }
}
