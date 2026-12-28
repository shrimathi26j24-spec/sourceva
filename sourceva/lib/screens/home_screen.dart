import 'package:material_ui/material_ui.dart';

import '../utils/app_constants.dart';
import '../widgets/section_card.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final TextTheme textTheme = Theme.of(context).textTheme;
    final ColorScheme colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text(AppConstants.appName),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Text(
              'Welcome to ${AppConstants.appName}',
              style: textTheme.headlineMedium?.copyWith(
                fontWeight: FontWeight.w600,
                color: colorScheme.onSurface,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Project setup complete with Material Design 3.',
              style: textTheme.bodyLarge?.copyWith(
                color: colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 24),
            const SectionCard(
              icon: Icons.android_outlined,
              title: 'Android Package',
              subtitle: AppConstants.packageName,
            ),
            const SizedBox(height: 12),
            const SectionCard(
              icon: Icons.palette_outlined,
              title: 'Design System',
              subtitle: 'Material Design 3 (Light & Dark themes)',
            ),
            const SizedBox(height: 12),
            const SectionCard(
              icon: Icons.storage_outlined,
              title: 'Local Storage',
              subtitle: 'SQLite (${AppConstants.databaseName}) & Local JSON assets',
            ),
            const SizedBox(height: 12),
            const SectionCard(
              icon: Icons.folder_outlined,
              title: 'Project Structure',
              subtitle: 'screens, widgets, models, services, data, utils',
            ),
          ],
        ),
      ),
    );
  }
}
