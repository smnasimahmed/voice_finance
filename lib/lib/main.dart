import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'controllers/expense_controller.dart';
import 'controllers/borrow_controller.dart';
import 'controllers/home_controller.dart';
import 'controllers/voice_controller.dart';
import 'screens/home_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await GetStorage.init(); // init local storage
  runApp(const VoiceFinanceApp());
}

class VoiceFinanceApp extends StatelessWidget {
  const VoiceFinanceApp({super.key});

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      title: 'Voice Finance',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: Colors.red,
        scaffoldBackgroundColor: const Color(0xFFF5F5F5),
      ),
      initialBinding: BindingsBuilder(() {
  Get.put(HomeController());
  Get.put(ExpenseController());
  Get.put(BorrowController());
  Get.put(VoiceController()); // add this
}),
      home: const HomeScreen(),
    );
  }
}