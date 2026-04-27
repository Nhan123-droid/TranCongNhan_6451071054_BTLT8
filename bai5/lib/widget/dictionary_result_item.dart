import 'package:flutter/material.dart';

import '../models/dictionary_entry.dart';

class DictionaryResultItem extends StatelessWidget {
  const DictionaryResultItem({super.key, required this.entry});

  final DictionaryEntry entry;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 6),
      child: ListTile(
        title: Text(
          entry.word,
          style: const TextStyle(fontWeight: FontWeight.w700),
        ),
        subtitle: Text(entry.meaning),
      ),
    );
  }
}
