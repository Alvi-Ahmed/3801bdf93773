import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../application/providers/background_logging_provider.dart';

/// Settings screen for configuring background vital logging
class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isLoggingEnabled = ref.watch(backgroundLoggingEnabledProvider);
    final backgroundService = ref.watch(backgroundLoggingServiceProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Settings'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16.0),
        children: [
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.schedule, color: Colors.blue),
                  title: const Text('Auto-Logging'),
                  subtitle: const Text('Log vitals every 15 minutes (foreground & background)'),
                  trailing: Switch(
                    value: isLoggingEnabled,
                    onChanged: (value) async {
                      if (value) {
                        // Start background logging
                        await backgroundService.startPeriodicLogging();
                        ref.read(backgroundLoggingEnabledProvider.notifier).state = true;
                        
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Auto-logging started (every 15 minutes)'),
                              backgroundColor: Colors.green,
                            ),
                          );
                        }
                      } else {
                        // Stop background logging
                        await backgroundService.stopPeriodicLogging();
                        ref.read(backgroundLoggingEnabledProvider.notifier).state = false;
                        
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Auto-logging stopped'),
                              backgroundColor: Colors.orange,
                            ),
                          );
                        }
                      }
                    },
                  ),
                ),
                const Divider(height: 1),
                
              ],
            ),
          ),
          const SizedBox(height: 16),
          
          
          
         
         
        ],
      ),
    );
  }
}
