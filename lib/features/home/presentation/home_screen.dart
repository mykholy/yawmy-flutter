import 'package:flutter/material.dart';
import '../../../core/theme/yawmy_theme.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.check_circle_rounded,
                    size: 72, color: YawmyTheme.forest),
                const SizedBox(height: 20),
                Text('يومي', style: Theme.of(context).textTheme.displaySmall),
                const SizedBox(height: 8),
                const Text('يومك أبسط، وإنجازك أكبر.'),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
