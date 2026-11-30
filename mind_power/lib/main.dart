import 'package:flutter/material.dart';

import 'app/app.dart';
import 'app/theme_state.dart';
import 'services/local_storage.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await LocalStorage.init();
  runApp(const MindPowerApp());
}
