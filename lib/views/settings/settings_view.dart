import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../controllers/settings_controller.dart';

class SettingsView extends StatelessWidget {
  const SettingsView({super.key});

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsController>();

    return Scaffold(
      appBar: AppBar(title: const Text("Settings")),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text("Theme", style: TextStyle(fontWeight: FontWeight.w700)),
            const SizedBox(height: 10),
            RadioListTile<ThemeMode>(
              title: const Text("System"),
              value: ThemeMode.system,
              groupValue: settings.themeMode,
              onChanged: (v) => settings.setThemeMode(v!),
            ),
            RadioListTile<ThemeMode>(
              title: const Text("Light"),
              value: ThemeMode.light,
              groupValue: settings.themeMode,
              onChanged: (v) => settings.setThemeMode(v!),
            ),
            RadioListTile<ThemeMode>(
              title: const Text("Dark"),
              value: ThemeMode.dark,
              groupValue: settings.themeMode,
              onChanged: (v) => settings.setThemeMode(v!),
            ),
          ],
        ),
      ),
    );
  }
}
