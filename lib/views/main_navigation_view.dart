import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../viewmodels/settings_viewmodel.dart';
import '../widgets/custom_bottom_nav_bar.dart';
import 'gate/connect_gate_view.dart';
import 'queue/queue_view.dart';
import 'browse/browse_view.dart';
import 'settings/settings_view.dart';

class MainNavigationView extends StatefulWidget {
  const MainNavigationView({super.key});

  @override
  State<MainNavigationView> createState() => _MainNavigationViewState();
}

class _MainNavigationViewState extends State<MainNavigationView> {
  int _currentIndex = 0;

  final List<Widget> _pages = const [
    QueueView(),
    BrowseView(),
    SettingsView(),
  ];

  @override
  Widget build(BuildContext context) {
    return Consumer<SettingsViewModel>(
      builder: (context, settingsVm, child) {
        if (!settingsVm.isConnectedToKaraoke) {
          return const ConnectGateView();
        }

        final isSelected = _currentIndex == 1;

        return Scaffold(
          body: AnimatedSwitcher(
            duration: const Duration(milliseconds: 250),
            child: _pages[_currentIndex],
          ),
          floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
          floatingActionButton: GestureDetector(
            onTap: () {
              setState(() {
                _currentIndex = 1;
              });
            },
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 250),
              width: 60,
              height: 60,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: const Color(0xFF2196F3),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF2196F3).withValues(alpha: isSelected ? 0.6 : 0.3),
                    blurRadius: isSelected ? 12 : 6,
                    spreadRadius: isSelected ? 2 : 1,
                    offset: const Offset(0, 3),
                  ),
                ],
                // border: Border.all(
                //   color: isSelected ? Colors.white : Colors.transparent,
                //   width: 0,
                // ),
              ),
              child: ClipOval(
                child: Image.asset(
                  'assets/images/logo.png',
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) => const Icon(
                    Icons.explore_rounded,
                    color: Colors.white,
                    size: 28,
                  ),
                ),
              ),
            ),
          ),
          bottomNavigationBar: CustomBottomNavBar(
            currentIndex: _currentIndex,
            onTap: (index) {
              setState(() {
                _currentIndex = index;
              });
            },
          ),
        );
      },
    );
  }
}
