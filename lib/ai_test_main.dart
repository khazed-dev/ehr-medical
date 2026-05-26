import 'package:flutter/material.dart';
import 'screens/ai_classification_demo_screen.dart';

/// Test app đơn giản để demo AI Classification
/// Run: flutter run -d chrome --dart-define=GEMINI_API_KEY=your_key_here
void main() {
  runApp(const AIClassificationTestApp());
}

class AIClassificationTestApp extends StatelessWidget {
  const AIClassificationTestApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'AI Classification Demo',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primarySwatch: Colors.blue,
        useMaterial3: true,
      ),
      home: const AIClassificationDemoScreen(),
    );
  }
}
