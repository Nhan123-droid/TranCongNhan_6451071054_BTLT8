import 'package:flutter/material.dart';

import 'apps/offline_dictionary_app.dart';
import 'utils/app_constants.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  debugPrint('MSSV: ${AppConstants.studentId}');
  runApp(const OfflineDictionaryApp());
}
