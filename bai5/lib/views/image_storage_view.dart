import 'package:flutter/material.dart';

import '../controller/image_controller.dart';
import '../widget/saved_image_item.dart';

class ImageStorageView extends StatelessWidget {
  const ImageStorageView({super.key, required this.controller});

  final ImageController controller;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: controller,
      builder: (BuildContext context, Widget? child) {
        if (controller.isLoading) {
          return const Center(child: CircularProgressIndicator());
        }

        return Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            children: <Widget>[
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: controller.isSaving
                      ? null
                      : controller.saveFakeImage,
                  icon: const Icon(Icons.save_alt),
                  label: Text(
                    controller.isSaving
                        ? 'Dang luu anh...'
                        : 'Luu anh offline (gia lap byte)',
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Align(
                alignment: Alignment.centerLeft,
                child: Text('So anh da luu: ${controller.images.length}'),
              ),
              if (controller.error != null) ...<Widget>[
                const SizedBox(height: 8),
                Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    controller.error!,
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.error,
                    ),
                  ),
                ),
              ],
              const SizedBox(height: 8),
              Expanded(
                child: controller.images.isEmpty
                    ? const Center(child: Text('Chua co anh nao duoc luu.'))
                    : ListView.builder(
                        itemCount: controller.images.length,
                        itemBuilder: (BuildContext context, int index) {
                          return SavedImageItem(
                            image: controller.images[index],
                          );
                        },
                      ),
              ),
            ],
          ),
        );
      },
    );
  }
}
