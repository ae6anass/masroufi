import 'package:flutter/material.dart';
import 'screens/accueil_screen.dart';
import 'screens/auth_screen.dart';
import 'screens/categories_screen.dart';
import 'screens/planif_screen.dart';
import 'screens/stats_screen.dart';
import 'services/budget_service.dart';
import 'theme/masroufi_theme.dart';
import 'widgets/quick_add_sheet.dart';

void main() {
  runApp(const MasroufiApp());
}

class MasroufiApp extends StatefulWidget {
  final BudgetService? service;
  final bool requireAuth;

  const MasroufiApp({
    super.key,
    this.service,
    this.requireAuth = true,
  });

  @override
  State<MasroufiApp> createState() => _MasroufiAppState();
}

class _MasroufiAppState extends State<MasroufiApp> {
  late final BudgetService _service;

  @override
  void initState() {
    super.initState();
    _service = widget.service ?? BudgetService();
  }

  @override
  void dispose() {
    if (widget.service == null) {
      _service.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Masroufi — Budget à la Marocaine',
      debugShowCheckedModeBanner: false,
      theme: MasroufiTheme.buildTheme(),
      home: ListenableBuilder(
        listenable: _service,
        builder: (context, _) {
          if (widget.requireAuth && !_service.isAuthenticated) {
            return AuthScreen(service: _service);
          }
          return MasroufiShell(service: _service);
        },
      ),
    );
  }
}

class MasroufiShell extends StatefulWidget {
  final BudgetService service;

  const MasroufiShell({super.key, required this.service});

  @override
  State<MasroufiShell> createState() => _MasroufiShellState();
}

class _MasroufiShellState extends State<MasroufiShell> {
  int _tabIndex = 0;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.service,
      builder: (context, _) {
        final screens = [
          AccueilScreen(service: widget.service),
          CategoriesScreen(service: widget.service),
          PlanifScreen(
            service: widget.service,
            onNavigateToAccueil: () => setState(() => _tabIndex = 0),
          ),
          StatsScreen(service: widget.service),
        ];

        return Scaffold(
          backgroundColor: MasroufiColors.canvas,
          body: SafeArea(
            bottom: false,
            child: Stack(
              children: [
                IndexedStack(
                  index: _tabIndex,
                  children: screens,
                ),
                Positioned(
                  left: 0,
                  right: 0,
                  bottom: 0,
                  child: _MasroufiBottomBar(
                    selectedIndex: _tabIndex,
                    onSelectTab: (idx) => setState(() => _tabIndex = idx),
                    onTapFab: () => QuickAddSheet.show(
                      context,
                      service: widget.service,
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _MasroufiBottomBar extends StatelessWidget {
  final int selectedIndex;
  final ValueChanged<int> onSelectTab;
  final VoidCallback onTapFab;

  const _MasroufiBottomBar({
    required this.selectedIndex,
    required this.onSelectTab,
    required this.onTapFab,
  });

  @override
  Widget build(BuildContext context) {
    final bottomPadding = MediaQuery.of(context).padding.bottom;

    return Container(
      padding: EdgeInsets.only(bottom: bottomPadding),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.96),
        border: const Border(
          top: BorderSide(color: MasroufiColors.borderSubtle),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 20,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: SizedBox(
        height: 76,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            Expanded(
              child: _NavItem(
                icon: Icons.home_rounded,
                label: 'Accueil',
                active: selectedIndex == 0,
                onTap: () => onSelectTab(0),
              ),
            ),
            Expanded(
              child: _NavItem(
                icon: Icons.grid_view_rounded,
                label: 'Catégories',
                active: selectedIndex == 1,
                onTap: () => onSelectTab(1),
              ),
            ),
            // Centered Elevated "+" FAB
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: Transform.translate(
                offset: const Offset(0, -18),
                child: GestureDetector(
                  onTap: onTapFab,
                  child: Container(
                    width: 56,
                    height: 56,
                    decoration: BoxDecoration(
                      color: MasroufiColors.emeraldMa,
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(
                        color: MasroufiColors.canvas,
                        width: 4,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color:
                              MasroufiColors.emeraldMa.withValues(alpha: 0.38),
                          blurRadius: 18,
                          offset: const Offset(0, 8),
                        ),
                      ],
                    ),
                    child: const Icon(
                      Icons.add_rounded,
                      color: Colors.white,
                      size: 28,
                    ),
                  ),
                ),
              ),
            ),
            Expanded(
              child: _NavItem(
                icon: Icons.tune_rounded,
                label: 'Planif.',
                active: selectedIndex == 2,
                onTap: () => onSelectTab(2),
              ),
            ),
            Expanded(
              child: _NavItem(
                icon: Icons.bar_chart_rounded,
                label: 'Stats',
                active: selectedIndex == 3,
                onTap: () => onSelectTab(3),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool active;
  final VoidCallback onTap;

  const _NavItem({
    required this.icon,
    required this.label,
    required this.active,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final color = active ? MasroufiColors.emeraldMa : MasroufiColors.muted;
    return InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: onTap,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          AnimatedContainer(
            duration: const Duration(milliseconds: 160),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
            decoration: BoxDecoration(
              color: active
                  ? MasroufiColors.emeraldSoft
                  : Colors.transparent,
              borderRadius: BorderRadius.circular(999),
            ),
            child: Icon(icon, size: 21, color: color),
          ),
          const SizedBox(height: 3),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}
