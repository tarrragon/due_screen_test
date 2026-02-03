import 'package:flutter/material.dart';
import 'package:external_display/external_display.dart';

void main() {
  runApp(const MyApp());
}

@pragma('vm:entry-point')
void externalDisplayMain() {
  runApp(const MaterialApp(onGenerateRoute: generateRoute));
}

Route<dynamic> generateRoute(RouteSettings settings) {
  return MaterialPageRoute(
    builder: (_) => Scaffold(
      backgroundColor: Colors.blue,
      body: Center(
        child: Text(
          'External Display\nRoute: ${settings.name}',
          style: const TextStyle(color: Colors.white, fontSize: 32),
          textAlign: TextAlign.center,
        ),
      ),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'External Display Test',
      theme: ThemeData(colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple)),
      home: const HomePage(),
    );
  }
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  List<String> screens = [];
  String state = "Unplug";
  String resolution = "";
  String log = "";

  void _log(String msg) {
    setState(() {
      log = "$msg\n$log";
    });
    debugPrint(msg);
  }

  void onDisplayChange(dynamic connecting) {
    if (connecting) {
      setState(() => state = "Plug");
      _log("Display connected");
    } else {
      setState(() {
        state = "Unplug";
        resolution = "";
      });
      _log("Display disconnected");
    }
  }

  @override
  void initState() {
    super.initState();
    externalDisplay.addStatusListener(onDisplayChange);
    _log("Initialized, listening for displays...");
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        title: const Text('External Display Test'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    Text("Status: $state", style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                    if (resolution.isNotEmpty) Text(resolution),
                    if (screens.isNotEmpty) Text("Screens: ${screens.join(', ')}"),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 8),
            ElevatedButton(
              onPressed: () async {
                try {
                  screens = await externalDisplay.getScreen();
                  _log("Screens: ${screens.join(', ')}");
                  setState(() {});
                } catch (e) {
                  _log("getScreen error: $e");
                }
              },
              child: const Text("Get Screens"),
            ),
            const SizedBox(height: 8),
            ElevatedButton(
              onPressed: () async {
                try {
                  await externalDisplay.connect(routeName: "TestRoute", targetScreen: 2);
                  setState(() {
                    resolution =
                        "width:${externalDisplay.resolution?.width}px, height:${externalDisplay.resolution?.height}px";
                  });
                  _log("Connected! $resolution");
                } catch (e) {
                  _log("connect error: $e");
                }
              },
              child: const Text("Connect to External Display"),
            ),
            const SizedBox(height: 16),
            const Text("Log:", style: TextStyle(fontWeight: FontWeight.bold)),
            Expanded(
              child: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.grey[200],
                  borderRadius: BorderRadius.circular(8),
                ),
                child: SingleChildScrollView(child: Text(log, style: const TextStyle(fontSize: 12))),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
