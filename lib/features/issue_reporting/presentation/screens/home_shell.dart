import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/di/service_locator.dart';
import '../../../../core/theme/theme_toggle_button.dart';
import '../bloc/report_list_cubit.dart';
import 'map_tab.dart';
import 'profile_tab.dart';

class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _navIndex = 0;
  late final ReportListCubit _reportListCubit;

  @override
  void initState() {
    super.initState();
    _reportListCubit = sl<ReportListCubit>()..loadReports();
  }

  @override
  void dispose() {
    _reportListCubit.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider.value(
      value: _reportListCubit,
      child: PopScope(
        canPop: _navIndex == 0,
        onPopInvokedWithResult: (didPop, _) {
          if (!didPop) {
            setState(() => _navIndex = 0);
          }
        },
        child: Scaffold(
          appBar: AppBar(
            title: const Text('CivicVoice'),
            actions: const [ThemeToggleButton()],
          ),
          body: IndexedStack(
            index: _navIndex == 2 ? 1 : 0,
            children: const [
              MapTab(),
              ProfileTab(),
            ],
          ),
          bottomNavigationBar: NavigationBar(
            selectedIndex: _navIndex,
            onDestinationSelected: (index) {
              if (index == 1) {
                context.push('/create');
                return;
              }
              setState(() => _navIndex = index);
            },
            destinations: const [
              NavigationDestination(
                icon: Icon(Icons.explore_outlined),
                selectedIcon: Icon(Icons.explore),
                label: 'Explore',
              ),
              NavigationDestination(
                icon: Icon(Icons.add_circle_outline),
                selectedIcon: Icon(Icons.add_circle),
                label: 'Report',
              ),
              NavigationDestination(
                icon: Icon(Icons.person_outline),
                selectedIcon: Icon(Icons.person),
                label: 'You',
              ),
            ],
          ),
        ),
      ),
    );
  }
}
