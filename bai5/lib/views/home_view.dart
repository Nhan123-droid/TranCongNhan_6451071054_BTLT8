import 'package:flutter/material.dart';

import '../controller/dictionary_controller.dart';
import '../controller/image_controller.dart';
import '../utils/app_constants.dart';
import 'dictionary_view.dart';
import 'image_storage_view.dart';

class HomeView extends StatefulWidget {
  const HomeView({super.key});

  @override
  State<HomeView> createState() => _HomeViewState();
}

class _HomeViewState extends State<HomeView> {
  late final DictionaryController _dictionaryController;
  late final ImageController _imageController;

  @override
  void initState() {
    super.initState();
    _dictionaryController = DictionaryController();
    _imageController = ImageController();
    _dictionaryController.init();
    _imageController.init();
  }

  @override
  void dispose() {
    _dictionaryController.dispose();
    _imageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Bai 5 va Bai 6 - Offline'),
          bottom: const TabBar(
            tabs: <Tab>[
              Tab(text: 'Bai 5'),
              Tab(text: 'Bai 6'),
            ],
          ),
        ),
        body: Column(
          children: <Widget>[
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              color: Theme.of(context).colorScheme.surfaceContainerHighest,
              child: const Text(
                'MSSV: ${AppConstants.studentId}',
                style: TextStyle(fontWeight: FontWeight.w600),
              ),
            ),
            Expanded(
              child: TabBarView(
                children: <Widget>[
                  DictionaryView(controller: _dictionaryController),
                  ImageStorageView(controller: _imageController),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
