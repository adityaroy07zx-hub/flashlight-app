import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:torch_light/torch_light.dart';
import 'dart:async';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const FlashlightApp());
}

class FlashlightApp extends StatelessWidget {
  const FlashlightApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'ফ্ল্যাশলাইট',
      debugShowCheckedModeBanner: false,
      home: const FlashlightScreen(),
    );
  }
}

class FlashlightScreen extends StatefulWidget {
  const FlashlightScreen({super.key});
  @override
  State<FlashlightScreen> createState() => _FlashlightScreenState();
}

class _FlashlightScreenState extends State<FlashlightScreen> {
  bool _isOn = false;
  bool _sosActive = false;
  Timer? _sosTimer;
  int _sosStep = 0;

  final List<Map<String, dynamic>> _sos = [
    {'on': true, 'ms': 150}, {'on': false, 'ms': 100},
    {'on': true, 'ms': 150}, {'on': false, 'ms': 100},
    {'on': true, 'ms': 150}, {'on': false, 'ms': 400},
    {'on': true, 'ms': 450}, {'on': false, 'ms': 100},
    {'on': true, 'ms': 450}, {'on': false, 'ms': 100},
    {'on': true, 'ms': 450}, {'on': false, 'ms': 400},
    {'on': true, 'ms': 150}, {'on': false, 'ms': 100},
    {'on': true, 'ms': 150}, {'on': false, 'ms': 100},
    {'on': true, 'ms': 150}, {'on': false, 'ms': 1500},
  ];

  Future<void> _toggle() async {
    if (_sosActive) { _stopSOS(); return; }
    HapticFeedback.mediumImpact();
    try {
      _isOn ? await TorchLight.disableTorch() : await TorchLight.enableTorch();
    } catch (_) {}
    setState(() => _isOn = !_isOn);
  }

  void _toggleSOS() {
    if (_sosActive) { _stopSOS(); return; }
    HapticFeedback.heavyImpact();
    setState(() { _sosActive = true; _sosStep = 0; });
    _runSOS();
  }

  void _runSOS() {
    if (!_sosActive) return;
    final s = _sos[_sosStep];
    try { s['on'] ? TorchLight.enableTorch() : TorchLight.disableTorch(); } catch (_) {}
    setState(() => _isOn = s['on'] as bool);
    _sosTimer = Timer(Duration(milliseconds: s['ms'] as int), () {
      _sosStep = (_sosStep + 1) % _sos.length;
      _runSOS();
    });
  }

  void _stopSOS() {
    _sosTimer?.cancel();
    try { TorchLight.disableTorch(); } catch (_) {}
    setState(() { _sosActive = false; _isOn = false; });
  }

  @override
  void dispose() {
    _sosTimer?.cancel();
    try { TorchLight.disableTorch(); } catch (_) {}
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _isOn ? Colors.white : const Color(0xFF0A0A0F),
      body: SafeArea(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text('ফ্ল্যাশলাইট',
              style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold,
                color: _isOn ? Colors.brown : Colors.white)),
            const SizedBox(height: 60),
            Text(_sosActive ? 'SOS চলছে...' : (_isOn ? 'চালু' : 'বন্ধ'),
              style: TextStyle(fontSize: 18,
                color: _isOn ? Colors.orange : Colors.white54)),
            const SizedBox(height: 40),
            GestureDetector(
              onTap: _toggle,
              child: Container(
                width: 120, height: 120,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: _isOn ? Colors.amber : const Color(0xFF1E1E2E),
                  boxShadow: _isOn ? [BoxShadow(color: Colors.amber.withOpacity(0.8),
                    blurRadius: 40, spreadRadius: 10)] : [],
                ),
                child: Icon(Icons.power_settings_new_rounded, size: 60,
                  color: _isOn ? Colors.brown : Colors.white54),
              ),
            ),
            const SizedBox(height: 60),
            GestureDetector(
              onTap: _toggleSOS,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 14),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(30),
                  color: _sosActive ? Colors.red : Colors.transparent,
                  border: Border.all(color: Colors.red, width: 2),
                ),
                child: Text(_sosActive ? 'SOS বন্ধ করুন' : 'SOS সিগন্যাল',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold,
                    color: _sosActive ? Colors.white : Colors.red)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
