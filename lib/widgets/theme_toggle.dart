import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/theme_provider.dart';

class ThemeToggleButton extends StatelessWidget {
  final Color? iconColor;

  const ThemeToggleButton({super.key, this.iconColor});

  @override
  Widget build(BuildContext context) {
    final theme = context.watch<ThemeProvider>();
    return IconButton(
      tooltip: theme.isDark ? 'Modo claro' : 'Modo oscuro',
      icon: AnimatedSwitcher(
        duration: const Duration(milliseconds: 300),
        child: Icon(
          theme.isDark ? Icons.light_mode_rounded : Icons.dark_mode_rounded,
          key: ValueKey(theme.isDark),
          color: iconColor,
        ),
      ),
      onPressed: () => context.read<ThemeProvider>().toggle(),
    );
  }
}
