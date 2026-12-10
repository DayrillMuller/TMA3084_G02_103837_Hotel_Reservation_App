import 'package:material_ui/material_ui.dart';

import '../booking_form_page.dart';
import '../main.dart';
import '../services/ai_service.dart';
import '../services/auth_service.dart';
import '../services/hotel_repository.dart';
import 'ai_concierge_screen.dart';
import 'reservations_screen.dart';

class HomeShell extends StatefulWidget {
  const HomeShell({
    super.key,
    required this.user,
    required this.authService,
    required this.repository,
    required this.aiService,
    this.mapTab,
  });

  final AppUser user;
  final AuthService authService;
  final HotelRepository repository;
  final AiService aiService;
  final Widget? mapTab;

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _selectedIndex = 0;

  @override
  void initState() {
    super.initState();
    widget.repository.seedDefaultHotelsIfEmpty().catchError((_) {});
  }

  @override
  Widget build(BuildContext context) {
    final pages = <Widget>[
      BookingFormPage(
        repository: widget.repository,
        currentUser: widget.user,
        onSignOut: widget.authService.signOut,
      ),
      ReservationsScreen(
        repository: widget.repository,
        userId: widget.user.uid,
        userEmail: widget.user.email,
      ),
      AiConciergeScreen(service: widget.aiService),
      if (widget.mapTab != null) widget.mapTab!,
    ];

    final destinations = <NavigationDestination>[
      const NavigationDestination(
        icon: Icon(Icons.bed_outlined),
        selectedIcon: Icon(Icons.bed_rounded),
        label: 'Book',
      ),
      const NavigationDestination(
        icon: Icon(Icons.cloud_done_outlined),
        selectedIcon: Icon(Icons.cloud_done_rounded),
        label: 'Bookings',
      ),
      const NavigationDestination(
        icon: Icon(Icons.auto_awesome_outlined),
        selectedIcon: Icon(Icons.auto_awesome_rounded),
        label: 'AI',
      ),
      if (widget.mapTab != null)
        const NavigationDestination(
          icon: Icon(Icons.map_outlined),
          selectedIcon: Icon(Icons.map_rounded),
          label: 'Map',
        ),
    ];

    return Scaffold(
      body: IndexedStack(
        index: _selectedIndex,
        children: pages,
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        indicatorColor: HotelReservationApp.goldAccent.withValues(alpha: 0.28),
        onDestinationSelected: (index) =>
            setState(() => _selectedIndex = index),
        destinations: destinations,
      ),
    );
  }
}
