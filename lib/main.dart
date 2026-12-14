import 'package:flutter/material.dart';
import 'app.dart';
import 'storage_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await StorageService.init();
  runApp(const CineScopeApp());
}