import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

void main() => runApp(const MyApp());

class MyApp extends StatelessWidget {
  const MyApp({super.key});
  @override
  Widget build(BuildContext context) {
    return const MaterialApp(home: BatteryDemo());
  }
}

class BatteryDemo extends StatefulWidget {
  const BatteryDemo({super.key});
  @override
  State<BatteryDemo> createState() => _BatteryDemoState();
}

class _BatteryDemoState extends State<BatteryDemo> {
  // TODO 1.0 MethodChannel para comunicarte desde flutter con nativo 
  static const MethodChannel _channel = MethodChannel('demo.battery/channel');

  // TODO 2.3 EventChannel para recibir eventos en tiempo real desde Android
  static const EventChannel _eventChannel = EventChannel('demo.battery/events');

  String _batteryLevel = 'Desconocido';

  String _batteryStatus = 'Sin escuchar';

  @override
  void initState() {
    super.initState();
    // TODO 2.4 Listener para eventos de batería en tiempo real (Android → Flutter)
    _eventChannel.receiveBroadcastStream().listen((event) {
      setState(() => _batteryStatus = 'Batería: $event%');
    });
  }

  Future<void> _getBatteryLevel() async {
    try {
      // TODO 1.1 invokeMethod para disparar método
      final result = await _channel.invokeMethod<int>('getBatteryLevel');
      setState(() => _batteryLevel = '$result%');
    } on PlatformException catch (e) {
      setState(() => _batteryLevel = 'Error: ${e.message}');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Demo Flutter ↔ Nativo')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Nivel actual: $_batteryLevel', style: const TextStyle(fontSize: 18)),
            Text('Estado en vivo: $_batteryStatus', style: const TextStyle(fontSize: 18)),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: _getBatteryLevel,
              child: const Text('Obtener batería desde nativo'),
            ),
          ],
        ),
      ),
    );
  }
}
