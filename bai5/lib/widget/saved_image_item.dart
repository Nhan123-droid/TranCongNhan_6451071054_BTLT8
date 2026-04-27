import 'dart:io';

import 'package:flutter/material.dart';

import '../models/saved_image.dart';

class SavedImageItem extends StatelessWidget {
  const SavedImageItem({super.key, required this.image});

  final SavedImage image;

  @override
  Widget build(BuildContext context) {
    final file = File(image.path);
    final exists = file.existsSync();

    return Card(
      margin: const EdgeInsets.symmetric(vertical: 6),
      child: ListTile(
        leading: SizedBox(
          width: 52,
          height: 52,
          child: exists
              ? Image.file(
                  file,
                  fit: BoxFit.cover,
                  errorBuilder:
                      (
                        BuildContext context,
                        Object error,
                        StackTrace? stackTrace,
                      ) {
                        return const Icon(Icons.broken_image_outlined);
                      },
                )
              : const Icon(Icons.broken_image_outlined),
        ),
        title: Text('Image ID: ${image.id ?? '-'}'),
        subtitle: Text(
          image.path,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
      ),
    );
  }
}
