import 'package:flutter/material.dart';
import '../../data/services/gesture_service.dart';


class GestureDemoScreen extends StatefulWidget {
  const GestureDemoScreen({super.key});

  @override
  State<GestureDemoScreen> createState() => _GestureDemoScreenState();
}

class _GestureDemoScreenState extends State<GestureDemoScreen> {
  String _gesture = "waiting...";

  void _fetchGesture() async {
    final result = await GestureService.getGesture();
    setState(() => _gesture = result);
  }

  @override
  void initState() {
    super.initState();
    // fetch every 2 seconds
    Future.doWhile(() async {
      await Future.delayed(const Duration(seconds: 2));
      _fetchGesture();
      return true;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Gesture Demo")),
      body: Center(
        child: Text(
          "Gesture: $_gesture",
          style: const TextStyle(fontSize: 24),
        ),
      ),
    );
  }
}
