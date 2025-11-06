import 'package:flutter/material.dart';

import 'core/theme/app_theme.dart';
import 'data/local/spend_store.dart';
import 'features/home/home_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const MyApp());
}

/// Root widget for the spending tracker.  Holds a [SpendStore] and passes it
/// down to the home screen and other pages.
class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  final SpendStore _store = SpendStore();
  bool _initialised = false;

  @override
  void initState() {
    super.initState();
    _store.init().then((_) {
      setState(() => _initialised = true);
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Spending Tracker',
      theme: AppTheme.light,
      debugShowCheckedModeBanner: false,
      home: _initialised
          ? HomeScreen(store: _store)
          : const Scaffold(
              body: Center(child: CircularProgressIndicator()),
            ),
    );
  }
}