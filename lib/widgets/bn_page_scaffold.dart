import 'package:flutter/material.dart';

import 'theme_toggle.dart';

/// Scaffold estándar que respeta el tema activo (claro/oscuro).
class BnPageScaffold extends StatelessWidget {
  final String title;
  final Widget body;
  final List<Widget>? extraActions;
  final Widget? floatingActionButton;
  final PreferredSizeWidget? bottom;
  final bool showThemeToggle;

  const BnPageScaffold({
    super.key,
    required this.title,
    required this.body,
    this.extraActions,
    this.floatingActionButton,
    this.bottom,
    this.showThemeToggle = true,
  });

  @override
  Widget build(BuildContext context) {
    final actions = <Widget>[
      if (showThemeToggle) const ThemeToggleButton(),
      ...?extraActions,
    ];

    return Scaffold(
      appBar: AppBar(
        title: Text(title),
        actions: actions.isEmpty ? null : actions,
        bottom: bottom,
      ),
      floatingActionButton: floatingActionButton,
      body: body,
    );
  }
}
