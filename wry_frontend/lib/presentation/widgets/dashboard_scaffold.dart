import 'package:flutter/material.dart';

class DashboardTab {
  final IconData icon;
  final String label;

  const DashboardTab({required this.icon, required this.label});
}

class DashboardScaffold extends StatelessWidget {
  final String title;
  final int index;
  final List<DashboardTab> tabs;
  final ValueChanged<int> onIndexChanged;
  final VoidCallback onLogout;
  final Widget body;
  final Widget? floatingActionButton;
  final Widget? banner;

  const DashboardScaffold({
    required this.title,
    required this.index,
    required this.tabs,
    required this.onIndexChanged,
    required this.onLogout,
    required this.body,
    this.floatingActionButton,
    this.banner,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final wide = constraints.maxWidth >= 900;

        return Scaffold(
          appBar: AppBar(
            title: Text(title),
            actions: [
              IconButton(
                tooltip: 'Cerrar sesión',
                onPressed: onLogout,
                icon: const Icon(Icons.logout),
              ),
            ],
          ),
          floatingActionButton: floatingActionButton,
          body: wide
              ? Row(
                  children: [
                    NavigationRail(
                      selectedIndex: index,
                      onDestinationSelected: onIndexChanged,
                      labelType: NavigationRailLabelType.all,
                      destinations: [
                        for (final tab in tabs)
                          NavigationRailDestination(
                            icon: Icon(tab.icon),
                            label: Text(tab.label),
                          ),
                      ],
                    ),
                    const VerticalDivider(width: 1),
                    Expanded(child: _withBanner(body)),
                  ],
                )
              : _withBanner(body),
          bottomNavigationBar: wide
              ? null
              : NavigationBar(
                  selectedIndex: index,
                  onDestinationSelected: onIndexChanged,
                  destinations: [
                    for (final tab in tabs)
                      NavigationDestination(
                        icon: Icon(tab.icon),
                        label: tab.label,
                      ),
                  ],
                ),
        );
      },
    );
  }

  Widget _withBanner(Widget child) {
    if (banner == null) return child;
    return Column(
      children: [banner!, Expanded(child: child)],
    );
  }
}
