import 'package:flutter/material.dart';

import '../controller/dictionary_controller.dart';
import '../widget/dictionary_result_item.dart';

class DictionaryView extends StatefulWidget {
  const DictionaryView({super.key, required this.controller});

  final DictionaryController controller;

  @override
  State<DictionaryView> createState() => _DictionaryViewState();
}

class _DictionaryViewState extends State<DictionaryView> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: widget.controller,
      builder: (BuildContext context, Widget? child) {
        if (widget.controller.isLoading) {
          return const Center(child: CircularProgressIndicator());
        }

        if (widget.controller.error != null) {
          return Center(child: Text(widget.controller.error!));
        }

        return Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            children: <Widget>[
              TextField(
                controller: _searchController,
                onChanged: widget.controller.search,
                decoration: const InputDecoration(
                  labelText: 'Nhap tu can tra',
                  prefixIcon: Icon(Icons.search),
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              Expanded(
                child: widget.controller.results.isEmpty
                    ? const Center(child: Text('Khong tim thay ket qua.'))
                    : ListView.builder(
                        itemCount: widget.controller.results.length,
                        itemBuilder: (BuildContext context, int index) {
                          return DictionaryResultItem(
                            entry: widget.controller.results[index],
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
